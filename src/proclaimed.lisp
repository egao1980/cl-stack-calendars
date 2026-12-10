(in-package #:cl-stack-calendars)

;;;; Proclaimed days of a country calendar from a per-year data file
;;;; (docs/NEW-COUNTRY.md). Statute days are DEFINE-CALENDAR rules; the days a
;;;; government proclaims year by year (extra days off, moved or cancelled
;;;; rule days, working weekend days) come from data/<cc>/proclaimed.sexp:
;;;;
;;;;   ((:year 2024 :confidence :primary            ; :secondary, :provisional
;;;;     :authority "Decree No. 12/2023" :uri "https://…"
;;;;     :issued (2023 11 2) :published (2023 11 3) ; or NIL + :dates-note
;;;;     :holidays ((:date (2024 4 10) :name "Day off" [:authority :uri
;;;;                 :issued :published :confidence]) …)
;;;;     :suppressed ((:date (2024 5 1) [:name …]) …)   ; rule days cancelled
;;;;     :working ((:date (2024 4 13) [:name …]) …)     ; weekend days worked
;;;;     :appointed ((:date (2024 11 1) :name "Divali") …)) ; a statute day's date
;;;;    …)
;;;;
;;;; A row without its own :AUTHORITY, :URI, :ISSUED, :PUBLISHED or
;;;; :CONFIDENCE takes the block's. Rows become CALENDAR-TRANSFERs,
;;;; CALENDAR-WORKING-DAYs and suppressed dates of the RULE-CALENDAR, so the
;;;; logic engine reads them as (TRANSFER-TO …), (WORKING-OVERRIDE …) and
;;;; (SUPPRESSED …) facts, each with its (KNOWN KIND D ISSUED PUBLISHED) fact
;;;; (#93). Shape of TH's data/th files, which predate this loader.
;;;;
;;;; :APPOINTED rows are no transfers: they give the date the authority
;;;; appoints for a day the statute names without a date (TT Divali "date to
;;;; be appointed by the President by Notification"). A DEFINE-CALENDAR rule
;;;; reads them with APPOINTED-DATES, so the day is a nominal rule day and the
;;;; statute's observance module (a Sunday, a collision) applies to it.

(defparameter *proclaimed-row-keys* '(:holidays :suppressed :working :appointed))

(defun %proclaimed-error (path fmt &rest args)
  (error 'invalid-holiday-rule
         :message (format nil "~a: ~?" path fmt args)))

(defun %proclaimed-ymd (spec path)
  (unless (and (consp spec) (= 3 (length spec)) (every #'integerp spec))
    (%proclaimed-error path "a date must be (Y M D), got ~s" spec))
  (apply #'make-date spec))

(defun %check-confidence (value path)
  ;; :provisional: a year whose rules still lean on an estimate (a notice not found).
  (unless (member value '(:primary :secondary :provisional))
    (%proclaimed-error path ":confidence must be :primary, :secondary or :provisional, got ~s" value))
  value)

(defstruct (proclaimed-row (:constructor %make-proclaimed-row))
  "One row of a proclaimed-days file, block values filled in."
  kind date name authority uri issued published confidence year)

(defun %proclaimed-citation (row)
  "The citation EXPLAIN-HOLIDAY shows for ROW: authority, URI, dates, confidence."
  (format nil "~a~@[ (~a)~]~@[; issued ~a~]~@[; published ~a~]; ~(~a~)"
          (proclaimed-row-authority row) (proclaimed-row-uri row)
          (let ((d (proclaimed-row-issued row))) (and d (date-iso-string d)))
          (let ((d (proclaimed-row-published row))) (and d (date-iso-string d)))
          (proclaimed-row-confidence row)))

(defun date-iso-string (date)
  (format nil "~4,'0d-~2,'0d-~2,'0d" (date-year date) (date-month date) (date-day date)))

(defun load-proclaimed-days (path)
  "The blocks of the proclaimed-days file PATH (a data designator) as an alist
YEAR → plist (:CONFIDENCE :AUTHORITY :URI :ROWS), :ROWS a list of
PROCLAIMED-ROW. Signals INVALID-HOLIDAY-RULE for a malformed file: a block
without :YEAR, :AUTHORITY or a valid :CONFIDENCE, a row without (Y M D)
:DATE, a row dated outside its block's year, two blocks for one year."
  (let ((form (read-data-form path)) (seen '()))
    (unless (listp form) (%proclaimed-error path "the file must be a list of year blocks"))
    (loop for block in form
          for year = (getf block :year)
          do (unless (integerp year) (%proclaimed-error path "a block without :year: ~s" block))
             (when (member year seen) (%proclaimed-error path "two blocks for ~d" year))
             (push year seen)
             (unless (stringp (getf block :authority))
               (%proclaimed-error path "block ~d has no :authority" year))
             (%check-confidence (getf block :confidence) path)
          collect
          (cons year
                (list :confidence (getf block :confidence)
                      :authority (getf block :authority)
                      :uri (getf block :uri)
                      :issued (and (getf block :issued) (%proclaimed-ymd (getf block :issued) path))
                      :published (and (getf block :published)
                                      (%proclaimed-ymd (getf block :published) path))
                      :rows
                      (loop for kind in *proclaimed-row-keys*
                            append
                            (loop for row in (getf block kind)
                                  for date = (%proclaimed-ymd (getf row :date) path)
                                  do (unless (= (date-year date) year)
                                       (%proclaimed-error path "row ~s is not in block ~d" row year))
                                  collect
                                  (flet ((field (key) (or (getf row key) (getf block key))))
                                    (%make-proclaimed-row
                                     :kind kind :date date :name (getf row :name) :year year
                                     :authority (field :authority) :uri (field :uri)
                                     :issued (let ((d (field :issued))) (and d (%proclaimed-ymd d path)))
                                     :published (let ((d (field :published)))
                                                  (and d (%proclaimed-ymd d path)))
                                     :confidence (%check-confidence (field :confidence) path))))))))))

(defvar *proclaimed-days* (make-hash-table :test 'equal #+sbcl :synchronized #+sbcl t)
  "PATH → (GENERATION . BLOCKS).")

(defun proclaimed-days (path)
  "LOAD-PROCLAIMED-DAYS of PATH, cached until CLEAR-DATA-CACHES."
  (let ((hit (gethash path *proclaimed-days*)))
    (if (and hit (eql (car hit) *data-generation*))
        (cdr hit)
        (cdr (setf (gethash path *proclaimed-days*)
                   (cons *data-generation* (load-proclaimed-days (data-path path))))))))

(defun proclaimed-rows (path &optional year)
  "Every PROCLAIMED-ROW of PATH, or those of YEAR's block."
  (loop for (y . plist) in (proclaimed-days path)
        when (or (null year) (= y year))
          append (getf plist :rows)))

(defun proclaimed-years (path)
  "(FIRST . LAST): the years PATH has a block for."
  (let ((years (mapcar #'car (proclaimed-days path))))
    (and years (cons (reduce #'min years) (reduce #'max years)))))

(defun %range-confidence (years year)
  "The confidence of the first (FROM TO CONFIDENCE) of YEARS that holds YEAR
(TO NIL = open-ended), or NIL."
  (loop for (from to confidence) in years
        when (and (>= year from) (or (null to) (<= year to)))
          return confidence))

(defun proclaimed-provisional-year-p (path year &optional years)
  "True for a year after PATH's last block: statute rules only, no proclaimed
days. With YEARS (DEFINE-PROCLAIMED-DAYS :YEARS), only when YEARS also call
that year :PROVISIONAL."
  (let ((blocks (proclaimed-years path)))
    (and (or (null blocks) (> year (cdr blocks)))
         (if years
             (eq :provisional (%range-confidence years year))
             (and blocks t)))))

(defun proclaimed-confidence (path year &optional years)
  "The block's :CONFIDENCE (:PRIMARY or :SECONDARY) for YEAR. A year with no
block: its range in YEARS, a list of (FROM TO CONFIDENCE) (DEFINE-PROCLAIMED-DAYS
:YEARS); without YEARS, :PROVISIONAL after the last block, else NIL."
  (cond ((getf (cdr (assoc year (proclaimed-days path))) :confidence))
        (years (%range-confidence years year))
        ((proclaimed-provisional-year-p path year) :provisional)))

(defun appointed-dates (path name &key estimate)
  "A COMPUTE function for a DEFINE-CALENDAR :COMPUTED rule: the dates of the
:APPOINTED rows of PATH named NAME in the year asked. ESTIMATE, a function of
the year, answers a year with no such row (and then the rule's :AUTHORITY
must say it is an estimate); without it such a year has no date."
  (lambda (year)
    (let ((dates (loop for row in (proclaimed-rows path year)
                       when (and (eq :appointed (proclaimed-row-kind row))
                                 (string= name (proclaimed-row-name row)))
                         collect (proclaimed-row-date row))))
      (cond (dates dates)
            (estimate (funcall estimate year))))))

(defun appointed-year-p (path name year)
  "True when PATH has an :APPOINTED row named NAME in YEAR."
  (and (find-if (lambda (row) (and (eq :appointed (proclaimed-row-kind row))
                                   (string= name (proclaimed-row-name row))))
                (proclaimed-rows path year))
       t))

(defun unless-appointed (path name estimate)
  "A COMPUTE function: ESTIMATE's dates in a year with no :APPOINTED row named
NAME. For an estimate kept as its own rule, named as an estimate."
  (lambda (year)
    (unless (appointed-year-p path name year)
      (funcall estimate year))))

(defun make-proclaimed-calendar (class path &key year)
  "An instance of CLASS (a DEFINE-CALENDAR class) with the proclaimed days of
PATH: every year's, or only YEAR's. Each row keeps its issued and published
dates for (KNOWN …) facts and its citation for EXPLAIN-HOLIDAY."
  (let ((transfers '()) (working '()) (suppressed '())
        (provenance (make-hash-table :test 'equal)))
    (dolist (row (proclaimed-rows path year))
      (let ((date (proclaimed-row-date row)))
        (ecase (proclaimed-row-kind row)
          (:holidays
           (push (make-calendar-transfer :to date :name (proclaimed-row-name row)
                                         :authority (%proclaimed-citation row))
                 transfers)
           (setf (gethash (cons :transfer-to (date-rd date)) provenance) row))
          (:working
           (push (make-calendar-working-day :date date :authority (%proclaimed-citation row))
                 working)
           (setf (gethash (cons :working-override (date-rd date)) provenance) row))
          (:suppressed
           (push date suppressed)
           (setf (gethash (cons :suppressed (date-rd date)) provenance) row))
          ;; Read by the rules (APPOINTED-DATES), not a transfer.
          (:appointed nil))))
    (make-instance class
                   :transfers (nreverse transfers)
                   :working-days (nreverse working)
                   :suppressed-dates (nreverse suppressed)
                   :row-provenance provenance)))

(defmacro define-proclaimed-days (code constructor path &key years)
  "Define CONSTRUCTOR (&key YEAR) → MAKE-PROCLAIMED-CALENDAR of the class of
the same name and PATH, and <CODE>-CONFIDENCE / <CODE>-PROVISIONAL-YEAR-P,
which docs/COVERAGE.md reads. Pair it with
  (define-calendar CONSTRUCTOR (:register CODE :constructor CONSTRUCTOR) rules…)

YEARS, a list of (FROM TO CONFIDENCE), says how sure a year with no block is
(TO NIL = open-ended): :PRIMARY where the statute alone settles the year,
:SECONDARY where only secondary sources back it, :PROVISIONAL where a day
depends on a proclamation not yet found (estimates stand in). Without YEARS,
a year after the last block is :PROVISIONAL and any other is NIL."
  (flet ((sym (suffix) (intern (format nil "~:@(~a~)-~a" code suffix))))
    `(progn
       (defun ,constructor (&key year)
         ,(format nil "~a holidays: the statute rules and the proclaimed days of
data/~a (every year's, or only YEAR's)." code path)
         (make-proclaimed-calendar ',constructor ,path :year year))
       (defun ,(sym "CONFIDENCE") (year)
         (proclaimed-confidence ,path year ',years))
       (defun ,(sym "PROVISIONAL-YEAR-P") (year)
         (proclaimed-provisional-year-p ,path year ',years))
       ',constructor)))
