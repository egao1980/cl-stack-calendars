;;;; Freeze the old engine's answers into tests/logic/legacy-oracle.sexp.
;;;;
;;;;   cl-repo run -- ros -l scripts/freeze-legacy-oracle.lisp -q          ; write
;;;;   CAL_ORACLE_VERIFY=1 cl-repo run -- ros -l scripts/freeze-legacy-oracle.lisp -q
;;;;                                                    ; compare file vs live engine
;;;;
;;;; Needs a release that still has *CALENDAR-ENGINE* :LEGACY (0.55.x): the
;;;; answers come from the old year maps. 0.56.0 deleted them, so the file is
;;;; the record of what they said; the logic sweep compares against it
;;;; (tests/logic/comparison-test.lisp, SWEEP-AGAINST-FROZEN-ORACLE).
;;;;
;;;; Entries, 1990-2050:
;;;;   "CODE"             every registered RULE-CALENDAR
;;;;   "CODE rules"       the rule set of every registered exchange calendar
;;;;   "NAME :year"       every starter constructor taking :YEAR, on that year
;;;;   "composite CODE"   every registered COMPOSITE-CALENDAR
;;;;
;;;; Per entry: :NAMES, a vector of holiday names (index 0 is NIL, an unnamed
;;;; holiday), and :YEARS, one (YEAR HOLIDAYS ODD) per year: HOLIDAYS a flat
;;;; list DOY NAME-INDEX …, ODD the day-of-year numbers whose BUSINESS-DAY-P is
;;;; not "neither a holiday nor a weekend day" (the weekend from the
;;;; calendar's weekend spec): decreed working weekend days.

(setf *debugger-hook*
      (lambda (c h)
        (declare (ignore h))
        (format *error-output* "~&error: ~a~%" c)
        (uiop:quit 1)))

(asdf:load-system "cl-stack-calendars")

(defpackage #:cl-stack-calendars/freeze-oracle
  (:use #:cl)
  (:local-nicknames (#:cal #:cl-stack-calendars) (#:dt #:datetime-protocol)))

(in-package #:cl-stack-calendars/freeze-oracle)

(defparameter *root*
  (uiop:pathname-parent-directory-pathname
   (uiop:pathname-directory-pathname *load-truename*)))

(defparameter *file* (merge-pathnames "tests/logic/legacy-oracle.sexp" *root*))
(defparameter *y0* 1990)
(defparameter *y1* 2050)

(defparameter *per-year-constructors*
  '("china-holidays-calendar" "uk-bank-holidays-calendar" "cambodia-holidays-calendar"
    "singapore-holidays-calendar" "india-holidays-calendar" "thailand-holidays-calendar"
    "thailand-bank-holidays-calendar" "russian-holidays-calendar" "colombia-holidays-calendar"
    "argentina-holidays-calendar" "chile-holidays-calendar" "bangladesh-holidays-calendar"
    "pakistan-holidays-calendar" "target-calendar" "germany-holidays-calendar"
    "italy-holidays-calendar" "netherlands-holidays-calendar" "ireland-holidays-calendar"
    "portugal-holidays-calendar" "croatia-holidays-calendar" "slovenia-holidays-calendar"
    "slovakia-holidays-calendar" "czechia-holidays-calendar" "hungary-holidays-calendar"
    "poland-holidays-calendar" "romania-holidays-calendar" "bulgaria-holidays-calendar"
    "greece-holidays-calendar" "cyprus-holidays-calendar" "estonia-holidays-calendar"
    "latvia-holidays-calendar" "lithuania-holidays-calendar" "sweden-holidays-calendar"
    "finland-holidays-calendar" "indonesia-holidays-calendar" "philippines-holidays-calendar"
    "vietnam-holidays-calendar" "south-korea-holidays-calendar" "malaysia-holidays-calendar"
    "kuala-lumpur-holidays-calendar" "taiwan-holidays-calendar" "nepal-holidays-calendar"
    "sri-lanka-holidays-calendar" "egypt-holidays-calendar" "algeria-holidays-calendar"
    "morocco-holidays-calendar" "kuwait-holidays-calendar" "oman-holidays-calendar"
    "iraq-holidays-calendar" "iran-holidays-calendar" "kazakhstan-holidays-calendar"
    "senegal-holidays-calendar" "south-africa-holidays-calendar" "kenya-holidays-calendar"
    "nigeria-holidays-calendar" "zimbabwe-holidays-calendar" "zambia-holidays-calendar"
    "malawi-holidays-calendar" "madagascar-holidays-calendar"))

(defun entries ()
  "(LABEL . CALENDAR-FOR-YEAR) for every entry, sorted by label."
  (let ((out '()))
    (dolist (code (cal:list-registered-calendars))
      (let ((c (cal:find-calendar code :errorp nil)))
        (typecase c
          (cal::rule-calendar (push (cons code (constantly c)) out))
          (cal::composite-calendar
           (push (cons (format nil "composite ~a" code) (constantly c)) out))
          (cal::exchange-holiday-calendar
           (let ((r (cal::exchange-calendar-rules c)))
             (when r (push (cons (format nil "~a rules" code) (constantly r)) out)))))))
    (dolist (name *per-year-constructors*)
      (let ((f (find-symbol (string-upcase name) '#:cl-stack-calendars)))
        (assert (and f (fboundp f)) () "no constructor ~a" name)
        (push (cons (format nil "~a :year" name) (lambda (y) (funcall f :year y))) out)))
    (sort out #'string< :key #'car)))

(defun per-year-p (label)
  (let ((n (length label)))
    (and (> n 6) (string= ":year" label :start2 (- n 5)))))

(defun weekend-p (calendar date)
  "DATE is a weekend day under CALENDAR's weekend spec, decrees aside."
  (let ((days (if (typep calendar 'cal::composite-calendar)
                  nil
                  (cal:calendar-weekend-days calendar))))
    (if days
        (cal::weekendp date days)
        (cal:weekend-day-p calendar date))))

(defun year-answers (calendar year intern)
  "(HOLIDAYS ODD) of CALENDAR in YEAR under the current engine."
  (let ((holidays '()) (odd '()))
    (loop for rd from (dt:date-rd (dt:make-date year 1 1)) to (dt:date-rd (dt:make-date year 12 31))
          for doy from 1
          for d = (dt:date-from-rd rd)
          do (multiple-value-bind (h name) (cal:holiday-p calendar d)
               (when h
                 (push doy holidays)
                 (push (funcall intern (if (stringp name) name nil)) holidays))
               (unless (eq (and (cal:business-day-p calendar d) t)
                           (and (not h) (not (weekend-p calendar d))))
                 (push doy odd))))
    (list (nreverse holidays) (nreverse odd))))

(defun without-coverage (calendar year intern)
  "YEAR-ANSWERS with CALENDAR's coverage switched off for the call: the year
maps' own answers, as the logic sweep reads the year models."
  (if (and (typep calendar 'cal::rule-calendar) (cal::%rule-calendar-coverage calendar))
      (let ((coverage (cal::%rule-calendar-coverage calendar)))
        (unwind-protect
             (progn (setf (slot-value calendar 'cal::coverage) nil)
                    (year-answers calendar year intern))
          (setf (slot-value calendar 'cal::coverage) coverage)))
      (year-answers calendar year intern)))

(defun entry-answers (label cal-for)
  (let ((names (make-array 1 :adjustable t :fill-pointer 1 :initial-element nil))
        (index (make-hash-table :test #'equal)))
    (flet ((intern-name (n)
             (if (null n)
                 0
                 (or (gethash n index)
                     (setf (gethash n index) (vector-push-extend n names))))))
      (let ((years (loop for y from *y0* to *y1*
                         collect (cons y (without-coverage (funcall cal-for y) y #'intern-name)))))
        (list label :names (coerce names 'simple-vector) :years years)))))

(defun freeze ()
  (let ((cal:*calendar-engine* :legacy))
    (cl-stack-calendars/logic::with-unsupported-as-nominal
      (mapcar (lambda (e) (entry-answers (car e) (cdr e))) (entries)))))

(defun write-oracle (rows)
  "Write ROWS; an entry whose answers equal an earlier one's is written as
(LABEL :SAME-AS EARLIER-LABEL)."
  (let ((seen (make-hash-table :test #'equalp)))
    (with-open-file (out *file* :direction :output :if-exists :supersede :external-format :utf-8)
      (with-standard-io-syntax
        (let ((*print-readably* nil) (*print-pretty* nil)
              (*package* (find-package '#:cl-stack-calendars/freeze-oracle)))
          (format out ";; Old engine (year maps, *calendar-engine* :legacy) answers, ~d-~d.~%" *y0* *y1*)
          (format out ";; Written by scripts/freeze-legacy-oracle.lisp from cl-stack-calendars ~a.~%"
                  (asdf:component-version (asdf:find-system "cl-stack-calendars")))
          (format out ";; Entry: (LABEL :NAMES #(NIL NAME …) :YEARS ((YEAR (DOY NAME-INDEX …) (ODD-DOY …)) …))~%")
          (format out ";;     or (LABEL :SAME-AS EARLIER-LABEL)~%")
          (format out "(:years (~d ~d)~% :entries~% (" *y0* *y1*)
          (dolist (r rows)
            (let* ((key (rest r)) (first (gethash key seen)))
              (if first
                  (prin1 (list (first r) :same-as first) out)
                  (progn (setf (gethash key seen) (first r))
                         (prin1 r out))))
            (terpri out))
          (format out "))~%"))))))

(defun read-oracle ()
  "The entries of the file, :SAME-AS expanded."
  (let ((entries (with-open-file (in *file* :external-format :utf-8)
                   (with-standard-io-syntax
                     (let ((*read-eval* nil)
                           (*package* (find-package '#:cl-stack-calendars/freeze-oracle)))
                       (getf (read in) :entries))))))
    (mapcar (lambda (e)
              (let ((same (getf (rest e) :same-as)))
                (if same
                    (cons (first e) (rest (find same entries :key #'first :test #'string=)))
                    e)))
            entries)))

(cond ((uiop:getenv "CAL_ORACLE_VERIFY")
       (let* ((t0 (get-internal-real-time))
              (live (freeze))
              (frozen (read-oracle))
              (bad (loop for l in live
                         for f = (find (first l) frozen :key #'first :test #'string=)
                         unless (equalp l f) collect (first l))))
         (format t "~&verify: ~d live entries, ~d frozen, ~d differ ~s, ~,1f s~%"
                 (length live) (length frozen) (length bad) bad
                 (/ (- (get-internal-real-time) t0) internal-time-units-per-second))
         (uiop:quit (if (and (null bad) (= (length live) (length frozen))) 0 1))))
      (t
       (let ((rows (freeze)))
         (write-oracle rows)
         (format t "~&wrote ~a: ~d entries, ~d bytes~%" *file* (length rows)
                 (with-open-file (in *file*) (file-length in))))))
(uiop:quit 0)
