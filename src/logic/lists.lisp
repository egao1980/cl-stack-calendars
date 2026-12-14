(in-package #:cl-stack-calendars/logic)

;;;; Date-list calendars on the logic engine (#150, docs/LOGIC-MIGRATION.md
;;;; §2.8): COUNTRY-HOLIDAY-CALENDAR (the corpus, and a
;;;; NORMATIVE-COUNTRY-CALENDAR loaded with :TYPES), DATA-CALENDAR and
;;;; EXCHANGE-HOLIDAY-CALENDAR. A listed day is a base fact
;;;;
;;;;   (listed D NAME TYPE ROW)   ROW indexes the year model's row vector,
;;;;                              which keeps the row's source for EXPLAIN
;;;;   (row-kind ROW KIND)        :CORPUS, :NORMATIVE (a starter's holiday),
;;;;                              :DATA, :ATTESTED (a dated fact, #249)
;;;;   (stands-for ROW D NAME)    attested ROW stands for corpus row D NAME
;;;;   (counted-type TYPE)        the :TYPES counted (every type when NIL)
;;;;   (normative-starter)        a hand starter replaces the corpus :PUBLIC rows
;;;;
;;;; next to (day D), (weekend-dow D) and (working-override D), and the
;;;; modules below derive the day status. An exchange's year model joins its
;;;; notices, the year model of its rule set and its bases in one program;
;;;; which of them closes or opens a day is module :EXCHANGE-CLOSURES.
;;;; Lisp builds the facts and orders names for display; it decides nothing.

(define-rule-module :listed-days
    (:authority "cl-stack-calendars engine contract: a listed day of a counted type is a holiday unless a hand starter replaces its corpus row or an attested fact overrules it (the fact stands for that corpus row, #249); a holiday is never a business day; a decree working day is not a weekend day")
  (rule (replaced ?r) :- (listed ?d ?n :public ?r) (row-kind ?r :corpus) (normative-starter))
  ;; An attested fact wins over the corpus row it stands for, on its own
  ;; date or another one of that year.
  (rule (overruled ?r) :- (listed ?d ?n ?t ?r) (row-kind ?r :corpus)
        (stands-for ?a ?d ?n) (row-kind ?a :attested))
  (rule (counted ?d ?r) :- (listed ?d ?n ?t ?r) (counted-type ?t) (not (replaced ?r))
        (not (overruled ?r)))
  (rule (holiday-day ?d) :- (counted ?d ?r))
  (rule (rest-dow ?d) :- (weekend-dow ?d) (not (working-override ?d)))
  ;; DAY-STATUS: a counted row id (an integer from 1), 0 for a business
  ;; day, :REST for a rest day of the week.
  (rule (day-status ?d ?r) :- (counted ?d ?r))
  (rule (day-status ?d 0) :- (day ?d) (not (rest-dow ?d)) (not (holiday-day ?d)))
  (rule (day-status ?d :rest) :- (rest-dow ?d)))

(define-rule-module :exchange-closures
    (:authority "An exchange's own precedence (src/exchange-calendar.lisp): a notice's closure, unless a later notice opens the day; else a notice's opening; else the exchange's holiday rules; else the first active civil base with a holiday not in its :EXCEPT list. A notice that opens a weekend day makes it a trading day")
  (rule (notice-reopens ?d) :- (notice-closed ?d ?n ?i) (notice-open ?d ?m ?j) (> ?j ?i))
  (rule (notice-closes ?d ?n) :- (notice-closed ?d ?n ?i) (not (notice-reopens ?d)))
  (rule (notice-closed-day ?d) :- (notice-closes ?d ?n))
  (rule (notice-opens ?d) :- (notice-open ?d ?m ?j) (not (notice-closed-day ?d)))
  (rule (notice-decides ?d) :- (notice-closed-day ?d))
  (rule (notice-decides ?d) :- (notice-opens ?d))
  (rule (rules-close ?d ?n) :- (rule-holiday ?d ?n) (not (notice-decides ?d)))
  (rule (rules-close-day ?d) :- (rules-close ?d ?n))
  (rule (base-day ?d) :- (base-holiday ?d ?n ?b))
  (rule (base-day ?d) :- (base-unknown ?d ?b))
  (rule (base-open-to ?d) :- (base-day ?d) (not (notice-decides ?d)) (not (rules-close-day ?d)))
  (rule (base-closes ?d ?b ?n) :- (base-holiday ?d ?n ?b) (not (base-except ?b ?n)) (base-open-to ?d))
  ;; A base outside its own coverage on D: the day is asked of the base
  ;; itself (it signals CALENDAR-OUT-OF-RANGE as it would).
  (rule (base-asks ?d ?b) :- (base-unknown ?d ?b) (base-open-to ?d))
  (rule (base-turn ?d ?b) :- (base-closes ?d ?b ?n))
  (rule (base-turn ?d ?b) :- (base-asks ?d ?b))
  (rule (first-base ?d ?b) :- (base-open-to ?d) (aggregate :min ?b ?b1 (base-turn ?d ?b1)))
  (rule (closed ?d ?n) :- (notice-closes ?d ?n))
  (rule (closed ?d ?n) :- (rules-close ?d ?n))
  (rule (closed ?d ?n) :- (first-base ?d ?b) (base-closes ?d ?b ?n))
  (rule (asks ?d) :- (first-base ?d ?b) (base-asks ?d ?b))
  (rule (closed-day ?d) :- (closed ?d ?n))
  (rule (rest-dow ?d) :- (weekend-dow ?d) (not (notice-opens ?d)))
  (rule (day-status ?d ?n) :- (closed ?d ?n))
  (rule (day-status ?d :ask) :- (asks ?d))
  (rule (day-status ?d 0) :- (day ?d) (not (rest-dow ?d)) (not (closed-day ?d)) (not (asks ?d)))
  (rule (day-status ?d :rest) :- (rest-dow ?d)))

;;; --- rows -------------------------------------------------------------------

(defstruct (list-row (:constructor make-list-row (rd name type kind source)))
  "One listed day: NAME (or NIL), TYPE (a HOLIDAY-TYPE or NIL), KIND
(:CORPUS, :NORMATIVE, :DATA, :ATTESTED) and SOURCE (what EXPLAIN-HOLIDAY
cites; an ATTESTED-FACT for :ATTESTED)."
  rd name type kind source)

(defun %year-bounds (year)
  (values (dt:date-rd (dt:make-date year 1 1)) (dt:date-rd (dt:make-date year 12 31))))

(defgeneric list-year-rows (calendar year)
  (:documentation "CALENDAR's LIST-ROWs of YEAR, in display order for each
day (strongest type first, then file order)."))

(defmethod list-year-rows ((calendar cal:data-calendar) year)
  (multiple-value-bind (lo hi) (%year-bounds year)
    (let ((rows '()))
      (maphash (lambda (rd name)
                 (when (<= lo rd hi)
                   (push (make-list-row rd (unless (eq name t) name) nil :data calendar) rows)))
               (cal:calendar-holidays-table calendar))
      (sort rows #'< :key #'list-row-rd))))

(defun %corpus-rows (calendar lo hi)
  (let ((table (cal:calendar-holidays-table calendar)))
    (loop for rd from lo to hi
          append (loop for (name . type) in (gethash rd table)
                       collect (make-list-row rd name type :corpus calendar)))))

(defmethod list-year-rows ((calendar cal:country-holiday-calendar) year)
  (multiple-value-bind (lo hi) (%year-bounds year)
    (%corpus-rows calendar lo hi)))

(defmethod list-year-rows ((calendar cal::normative-country-calendar) year)
  "The starter's holidays (typed :PUBLIC), then the corpus rows; rule
REPLACED drops the corpus :PUBLIC rows."
  (multiple-value-bind (lo hi) (%year-bounds year)
    (let ((starter (cal::country-calendar-normative calendar))
          (by-day (make-hash-table)))
      (dolist (o (cal:holidays-between starter (dt:date-from-rd lo) (dt:date-from-rd hi)))
        (let ((rd (dt:date-rd (cal:holiday-observance-date o))))
          (push (make-list-row rd (cal:holiday-observance-name o) :public :normative starter)
                (gethash rd by-day))))
      (loop for rd from lo to hi
            append (append (reverse (gethash rd by-day)) (%corpus-rows calendar rd rd))))))

(defmethod list-year-rows ((calendar cal::attested-country-calendar) year)
  "The attested facts of YEAR (typed :PUBLIC, kind :ATTESTED, the fact as
source), then the corpus rows; rule OVERRULED drops the corpus row each fact
stands for."
  (multiple-value-bind (lo hi) (%year-bounds year)
    (let ((by-day (make-hash-table)))
      (dolist (f (cal::attested-facts (cal::country-calendar-facts-path calendar) year))
        (let ((rd (dt:date-rd (cal::attested-fact-date f))))
          (push (make-list-row rd (cal::attested-fact-name f) :public :attested f)
                (gethash rd by-day))))
      (loop for rd from lo to hi
            append (append (reverse (gethash rd by-day)) (%corpus-rows calendar rd rd))))))

(defgeneric list-rest-day-p (calendar date)
  (:documentation "True when DATE's weekday is a weekend day of CALENDAR on
DATE: a (WEEKEND-DOW D) fact.")
  (:method (calendar date)
    (and (member (dt:date-day-of-week date) (cal:weekend-days-on calendar date)) t))
  (:method ((calendar cal::normative-country-calendar) date)
    (cal:weekend-day-p (cal::country-calendar-normative calendar) date)))

(defgeneric list-counted-types (calendar rows)
  (:documentation "The types whose rows count: the :TYPES a country calendar
was loaded with, else every type in ROWS.")
  (:method (calendar rows)
    (declare (ignore calendar))
    (remove-duplicates (mapcar (lambda (r) (or (list-row-type r) :none)) rows)))
  (:method ((calendar cal:country-holiday-calendar) rows)
    (or (cal::%calendar-types calendar) (call-next-method)))
  (:method ((calendar cal::normative-country-calendar) rows)
    ;; Without :TYPES the starter alone (:PUBLIC).
    (declare (ignore rows))
    (or (cal::%calendar-types calendar) (list :public))))

(defun list-year-facts (calendar year &key days)
  "Base facts of CALENDAR's YEAR and, as a second value, the row vector (row
id I is element I; element 0 unused). DAYS adds a (DAY D) fact per day, for
the business days of an explanation (LIST-BUSINESS-DAY-P). An attested row
adds (STANDS-FOR ROW D NAME) for the corpus row its fact names."
  (multiple-value-bind (lo hi) (%year-bounds year)
    (let* ((rows (list-year-rows calendar year))
           (vector (coerce (cons nil rows) 'simple-vector))
           (facts '()))
      (loop for r in rows
            for id from 1
            do (push (list 'listed (list-row-rd r) (or (list-row-name r) "")
                           (or (list-row-type r) :none) id)
                     facts)
               (push (list 'row-kind id (list-row-kind r)) facts)
               (when (eq (list-row-kind r) :attested)
                 (let ((corpus (cal::attested-fact-corpus (list-row-source r))))
                   (when corpus
                     (push (list 'stands-for id (dt:date-rd (first corpus)) (second corpus))
                           facts)))))
      (dolist (type (list-counted-types calendar rows))
        (push (list 'counted-type type) facts))
      (when (typep calendar 'cal::normative-country-calendar)
        (push (list 'normative-starter) facts))
      (loop for rd from lo to hi
            do (when days (push (list 'day rd) facts))
               (when (list-rest-day-p calendar (dt:date-from-rd rd))
                 (push (list 'weekend-dow rd) facts)))
      (values facts vector))))

;;; --- cache --------------------------------------------------------------------

(defun %cached-model (calendar key year stamp builder)
  "The cached model of CALENDAR for YEAR under cache KEY, built by (FUNCALL
BUILDER) on a miss. STAMP: models built under another STAMP are dropped.
Copy-on-write behind an atomic reference, as CALENDAR-YEAR-MODEL."
  (let* ((ref (cal::%cached (calendar key)
                (stack-atomic:make-atomic-reference
                 :value (cons stamp (make-hash-table :test 'eql)))))
         (old (stack-atomic:atomic-reference-value ref)))
    (or (and (eql (car old) stamp) (gethash year (cdr old)))
        (let ((model (funcall builder)))
          (stack-atomic:atomic-reference-update
           ref (lambda (old)
                 (let ((new (make-hash-table :test 'eql)))
                   (when (eql (car old) stamp)
                     (maphash (lambda (k v) (setf (gethash k new) v)) (cdr old)))
                   (setf (gethash year new) model)
                   (cons stamp new))))
          model))))

;;; --- list models ----------------------------------------------------------------

(defun %build-list-model (calendar year &key keep-program)
  (multiple-value-bind (facts vector) (list-year-facts calendar year :days keep-program)
    (let* ((modules (if keep-program '(:listed-days :business-day) '(:listed-days)))
           (program (lp:copy-program (%rule-program modules) :facts facts))
           (model (%make-year-model :year year :rows vector))
           (ids (make-hash-table)))
      (dolist (f (%model-facts program 'day-status))
        (let ((rd (second f)) (n (third f)))
          (cond ((eql n 0) (setf (gethash rd (year-model-business model)) t))
                ((eq n :rest) (setf (gethash rd (year-model-rest model)) t))
                (t (push n (gethash rd ids))))))
      ;; Rows of a day in display order: type rank, then row id.
      (maphash (lambda (rd row-ids)
                 (setf (gethash rd (year-model-holidays model))
                       (mapcar (lambda (i) (svref vector i))
                               (sort row-ids (lambda (a b)
                                               (let ((ra (cal::%holiday-type-rank
                                                          (list-row-type (svref vector a))))
                                                     (rb (cal::%holiday-type-rank
                                                          (list-row-type (svref vector b)))))
                                                 (or (< ra rb) (and (= ra rb) (< a b)))))))))
               ids)
      (when keep-program (setf (year-model-program model) program))
      (values model facts))))

(defun %list-stamp (calendar)
  (if (typep calendar 'cal:data-calendar)
      (hash-table-count (cal:calendar-holidays-table calendar))
      0))

(defun list-year-model (calendar year)
  "The cached YEAR-MODEL of a date-list CALENDAR for YEAR."
  (%cached-model calendar :logic-list-models year (%list-stamp calendar)
                 (lambda () (%build-list-model calendar year))))

(defun %day-rows (calendar date)
  (gethash (dt:date-rd date) (year-model-holidays (list-year-model calendar (dt:date-year date)))))

(defun %rows-name (rows)
  (let ((names (remove-duplicates (remove nil (mapcar #'list-row-name rows))
                                  :test #'equal :from-end t)))
    (when names (format nil "~{~a~^; ~}" names))))

(defun list-date-rows (calendar date)
  "The (NAME . TYPE) holidays CALENDAR counts on DATE, strongest type first
(no coverage check)."
  (mapcar (lambda (r) (cons (list-row-name r) (list-row-type r))) (%day-rows calendar date)))

(defun list-holiday-p (calendar date)
  "HOLIDAY-P of a date-list calendar from its year model (no coverage check):
every counted name of DATE joined with \"; \", strongest type first."
  (let ((rows (%day-rows calendar date)))
    (if rows (values t (%rows-name rows)) (values nil nil))))

(defun list-business-day-p (calendar date)
  "A day with no status in the year model: neither a counted holiday nor a
rest day. Rule (DAY-STATUS D 0) of :LISTED-DAYS derives exactly these days
when (DAY D) facts are given; the cached model leaves the 365 DAY facts out
and reads the complement (EXPLAIN-HOLIDAY builds them)."
  (let ((m (list-year-model calendar (dt:date-year date))) (rd (dt:date-rd date)))
    (not (or (gethash rd (year-model-rest m)) (gethash rd (year-model-holidays m))))))

(defun list-weekend-day-p (calendar date)
  (values (gethash (dt:date-rd date)
                   (year-model-rest (list-year-model calendar (dt:date-year date))))))

(defun list-holidays-between (calendar start end)
  "HOLIDAY-OBSERVANCEs in [START, END] from the year models: one per day, the
names joined, typed by the strongest counted row."
  (let ((lo (dt:date-rd start)) (hi (dt:date-rd end)) (out '()))
    (loop for y from (dt:date-year start) to (dt:date-year end)
          do (maphash (lambda (rd rows) (when (<= lo rd hi) (push (cons rd rows) out)))
                      (year-model-holidays (list-year-model calendar y))))
    (loop for (rd . rows) in (sort out #'< :key #'car)
          collect (cal:make-holiday-observance (dt:date-from-rd rd) (%rows-name rows)
                                               (list-row-type (first rows))))))

;;; --- exchange models ----------------------------------------------------------

(defun exchange-year-facts (calendar year &key days)
  "Base facts of exchange CALENDAR's YEAR: its notices' closures and
openings, its rule set's holidays (from that rule calendar's own year model),
its bases' holidays on their active days, the weekend. DAYS adds (DAY D)
facts, for an explanation (as LIST-YEAR-FACTS)."
  (multiple-value-bind (lo hi) (%year-bounds year)
    (let ((facts '())
          (closures (cal::%exchange-closures calendar))
          (openings (cal::%exchange-openings calendar))
          (rules (cal::exchange-calendar-rules calendar)))
      (loop for rd from lo to hi
            for date = (dt:date-from-rd rd)
            do (when days (push (list 'day rd) facts))
               (when (member (dt:date-day-of-week date) (cal:weekend-days-on calendar date))
                 (push (list 'weekend-dow rd) facts))
               (let ((c (gethash rd closures)) (o (gethash rd openings)))
                 (when c (push (list 'notice-closed rd (or (first c) "") (third c)) facts))
                 (when o (push (list 'notice-open rd (or (first o) "") (third o)) facts))))
      (when rules
        (dolist (o (cal:holidays-between rules (dt:date-from-rd lo) (dt:date-from-rd hi)))
          (push (list 'rule-holiday (dt:date-rd (cal:holiday-observance-date o))
                      (or (cal:holiday-observance-name o) ""))
                facts)))
      (loop for base in (cal::exchange-calendar-bases calendar)
            for b from 0
            for bc = (cal:find-calendar (getf base :calendar))
            for coverage = (cal:calendar-coverage bc)
            for strict = (and (slot-exists-p bc 'cal::strict) (cal:calendar-strict-p bc))
            do (dolist (name (getf base :except))
                 (push (list 'base-except b name) facts))
               (let ((days (loop for rd from lo to hi
                                 for d = (dt:date-from-rd rd)
                                 when (cal::%base-active-p base d) collect d)))
                 (when days
                   (if (or (not strict)
                           (and (cal:date-covered-p coverage (first days))
                                (cal:date-covered-p coverage (car (last days)))))
                       (dolist (o (cal:holidays-between bc (first days) (car (last days))))
                         (push (list 'base-holiday (dt:date-rd (cal:holiday-observance-date o))
                                     (or (cal:holiday-observance-name o) "") b)
                               facts))
                       (dolist (d days)
                         (if (cal:date-covered-p coverage d)
                             (multiple-value-bind (hp name) (cal:holiday-p bc d)
                               (when hp
                                 (push (list 'base-holiday (dt:date-rd d) (or name "") b) facts)))
                             (push (list 'base-unknown (dt:date-rd d) b) facts)))))))
      facts)))

(defun %build-exchange-model (calendar year &key keep-program)
  (let* ((facts (exchange-year-facts calendar year :days keep-program))
         (modules (if keep-program '(:exchange-closures :business-day) '(:exchange-closures)))
         (program (lp:copy-program (%rule-program modules) :facts facts))
         (model (%make-year-model :year year :ask (make-hash-table))))
    (dolist (f (%model-facts program 'day-status))
      (let ((rd (second f)) (n (third f)))
        (cond ((eql n 0) (setf (gethash rd (year-model-business model)) t))
              ((eq n :rest) (setf (gethash rd (year-model-rest model)) t))
              ((eq n :ask) (setf (gethash rd (year-model-ask model)) t))
              (t (push n (gethash rd (year-model-holidays model)))))))
    (when keep-program (setf (year-model-program model) program))
    (values model facts)))

(defun exchange-year-model (calendar year)
  "The cached YEAR-MODEL of exchange CALENDAR for YEAR. Dropped with the
calendar's cache and when its rule set's cache changes (ENGINE-STAMP)."
  (%cached-model calendar :logic-exchange-models year
                 (let ((r (cal::exchange-calendar-rules calendar)))
                   (and r (cal::%current-calendar-cache r)))
                 (lambda () (%build-exchange-model calendar year))))

(defun exchange-holiday-p (calendar date)
  "HOLIDAY-P of an exchange calendar from its year model (coverage is checked
by the caller)."
  (let* ((m (exchange-year-model calendar (dt:date-year date)))
         (rd (dt:date-rd date)))
    (cond ((gethash rd (year-model-ask m)) (cal::%exchange-bases-holiday-p calendar date))
          ((gethash rd (year-model-holidays m))
           (let ((n (first (gethash rd (year-model-holidays m)))))
             (values t (if (equal n "") nil n))))
          (t (values nil nil)))))

(defun exchange-weekend-day-p (calendar date)
  (values (gethash (dt:date-rd date)
                   (year-model-rest (exchange-year-model calendar (dt:date-year date))))))

(defun exchange-business-day-p (calendar date)
  (let ((m (exchange-year-model calendar (dt:date-year date))) (rd (dt:date-rd date)))
    (if (gethash rd (year-model-ask m))
        (and (not (cal:holiday-p calendar date))
             ;; HOLIDAY-P first: a base outside its coverage signals on weekends too (#283).
             (not (gethash rd (year-model-rest m))))
        ;; The days rule (DAY-STATUS D 0) derives (see LIST-BUSINESS-DAY-P).
        (not (or (gethash rd (year-model-rest m)) (gethash rd (year-model-holidays m)))))))

;;; --- explanations ----------------------------------------------------------------

(defun %iso (rd)
  (let ((d (dt:date-from-rd rd)))
    (format nil "~4,'0d-~2,'0d-~2,'0d" (dt:date-year d) (dt:date-month d) (dt:date-day d))))

(defgeneric row-citation (calendar row)
  (:documentation "What EXPLAIN-HOLIDAY cites for a listed ROW of CALENDAR.")
  (:method ((calendar cal:country-holiday-calendar) row)
    (format nil "date-holidays corpus, not normative: ~a ~a~@[ ~(~s~)~] (~a, ~a; data/countries/~a.sexp)"
            (%iso (list-row-rd row)) (or (list-row-name row) "(no name)") (list-row-type row)
            (or (cal:country-calendar-source calendar) "https://github.com/commenthol/date-holidays")
            (or (cal:country-calendar-license calendar) "CC-BY-SA-3.0")
            (cal:country-calendar-code calendar)))
  (:method ((calendar cal:data-calendar) row)
    (format nil "data-calendar~@[ ~a~] row: ~a~@[ ~a~]~@[ (~a)~]"
            (cal:calendar-name calendar) (%iso (list-row-rd row)) (list-row-name row)
            (cal::data-calendar-source calendar))))

(defmethod row-citation ((calendar cal::attested-country-calendar) row)
  "An attested row cites its fact's source; a corpus row, the corpus."
  (if (eq (list-row-kind row) :attested)
      (cal::attested-citation (list-row-source row))
      (call-next-method)))

(defun %make-explanation (status name authorities modules proof depth)
  (make-instance 'cal:holiday-explanation
                 :status status :name name :authorities authorities :modules modules
                 :proof (if (and proof depth) (lp:truncate-proof proof depth) proof)))

(defun %list-explain (calendar date depth)
  (cal:holiday-p calendar date)        ; the coverage check
  (let* ((year (dt:date-year date)) (rd (dt:date-rd date))
         (model (%build-list-model calendar year :keep-program t))
         (program (year-model-program model))
         (vector (year-model-rows model))
         (rows (gethash rd (year-model-holidays model)))
         ;; A corpus row of RD that an attested fact overrules (#249).
         (overruled (loop for f in (%model-facts program 'overruled)
                          for row = (svref vector (second f))
                          when (eql (list-row-rd row) rd) return (second f))))
    (flet ((prove (fact) (lp:explain program fact))
           (modules-of (proof) (values (%proof-modules-and-statutes proof))))
      (cond
        (rows
         (loop for row in rows
               for id = (position row vector)
               for name = (list-row-name row)
               unless (and name (find name seen :test #'equal))
                 append (if (eq (list-row-kind row) :normative)
                            (cal:explain-holiday (list-row-source row) date :depth depth)
                            (let ((proof (prove (list 'day-status rd id))))
                              (list (%make-explanation :listed name
                                                       (list (row-citation calendar row))
                                                       (modules-of proof) proof depth))))
               collect name into seen))
        (overruled
         ;; Cites the corpus row and the fact that overrules it.
         (let* ((proof (prove (list 'overruled overruled)))
                (leaf (find 'stands-for (lp:proof-base-facts proof) :key #'first))
                (fact (svref vector (second leaf))))
           (list (%make-explanation :suppressed (list-row-name (svref vector overruled))
                                    (list (row-citation calendar (svref vector overruled))
                                          (row-citation calendar fact))
                                    (modules-of proof) proof depth))))
        ((gethash rd (year-model-rest model))
         (let ((proof (prove (list 'day-status rd :rest))))
           (list (%make-explanation :weekend nil '() (modules-of proof) proof depth))))
        (t
         (let ((proof (prove (list 'day-status rd 0))))
           (list (%make-explanation :business-day nil (list "no rule applies")
                                    (modules-of proof) proof depth))))))))

(defmethod cal:explain-holiday ((calendar cal:country-holiday-calendar) date &key depth)
  "A corpus day explains as :LISTED, citing its corpus row (never a statute)."
  (%list-explain calendar date depth))

(defmethod cal:explain-holiday ((calendar cal::normative-country-calendar) date &key depth)
  "Without :TYPES the starter explains; with :TYPES its days explain through
the starter and the other rows as corpus rows."
  (cond ((not (cal::%starter-covers-p calendar date))
         ;; Outside the starter's :COVERAGE the corpus answers, not normative.
         (cal:explain-holiday (cal::country-calendar-corpus calendar) date :depth depth))
        ((cal::%calendar-types calendar)
         (%list-explain calendar date depth))
        (t (cal:explain-holiday (cal::country-calendar-normative calendar) date :depth depth))))

(defmethod cal:explain-holiday ((calendar cal:data-calendar) date &key depth)
  (%list-explain calendar date depth))

(defun %notice-citation (notice)
  (format nil "~@[~a~]~@[ (~a)~]~@[, issued ~{~d-~2,'0d-~2,'0d~}~]"
          (getf notice :title) (getf notice :uri) (getf notice :issued)))

(defun %with-authority (explanation extra)
  (make-instance 'cal:holiday-explanation
                 :status (cal:holiday-explanation-status explanation)
                 :name (cal:holiday-explanation-name explanation)
                 :authorities (append (cal:holiday-explanation-authorities explanation)
                                      (remove nil (list extra)))
                 :modules (cal:holiday-explanation-modules explanation)
                 :proof (cal:holiday-explanation-proof explanation)))

(defmethod cal:explain-holiday ((calendar cal::exchange-holiday-calendar) date &key depth)
  "A notice's closure explains as :LISTED citing the notice; a day the
exchange's rules close, through its rule set; a base's holiday, through the
base calendar plus the base row's :AUTHORITY; a notice that opens a weekend
day or a holiday, :WORKING-DAY citing the notice."
  (cal:holiday-p calendar date)        ; the coverage check
  (let* ((rd (dt:date-rd date)))
    (multiple-value-bind (model facts)
        (%build-exchange-model calendar (dt:date-year date) :keep-program t)
      (let ((program (year-model-program model))
            (names (gethash rd (year-model-holidays model))))
        (flet ((prove (fact) (lp:explain program fact))
               (base-fact (rel) (find-if (lambda (f) (and (eq (first f) rel) (eql (second f) rd)))
                                         facts)))
          (cond
            ((gethash rd (year-model-ask model)) (%status-explanation calendar date))
            (names
             (let* ((name (first names))
                    (proof (prove (list 'day-status rd name)))
                    (leaves (lp:proof-base-facts proof))
                    (leaf (find-if (lambda (f) (member (first f) '(notice-closed rule-holiday base-holiday)))
                                   leaves))
                    (shown (if (equal name "") nil name)))
               (ecase (first leaf)
                 (notice-closed
                  (let ((notice (nth (fourth leaf) (cal::exchange-calendar-notices calendar))))
                    (list (%make-explanation :listed shown (list (%notice-citation notice))
                                             (values (%proof-modules-and-statutes proof))
                                             proof depth))))
                 (rule-holiday
                  (cal:explain-holiday (cal::exchange-calendar-rules calendar) date :depth depth))
                 (base-holiday
                  (let ((base (nth (fourth leaf) (cal::exchange-calendar-bases calendar))))
                    (mapcar (lambda (e) (%with-authority e (getf base :authority)))
                            (cal:explain-holiday (cal:find-calendar (getf base :calendar)) date
                                                 :depth depth)))))))
            ((gethash rd (year-model-rest model))
             (let ((proof (prove (list 'day-status rd :rest))))
               (list (%make-explanation :weekend nil '() (values (%proof-modules-and-statutes proof))
                                        proof depth))))
            ((base-fact 'notice-open)
             (let* ((o (gethash rd (cal::%exchange-openings calendar)))
                    (proof (prove (list 'day-status rd 0))))
               (list (%make-explanation :working-day nil (list (%notice-citation (second o)))
                                        (values (%proof-modules-and-statutes proof)) proof depth))))
            (t
             (let ((proof (prove (list 'day-status rd 0))))
               (list (%make-explanation :business-day nil (list "no rule applies")
                                        (values (%proof-modules-and-statutes proof)) proof depth))))))))))
