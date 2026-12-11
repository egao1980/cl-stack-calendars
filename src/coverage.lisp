(in-package #:cl-stack-calendars)

;;;; Population-ordered normative coverage index.

(defun load-formation-years (&optional (path (data-path "formation-years.sexp")))
  "Alist CODE → (YEAR . NOTE)."
  (mapcar (lambda (row)
            (destructuring-bind (code year note) row
              (cons code (cons year note))))
          (read-data-form path)))

(defvar *formation-years* nil)

(defun formation-years ()
  (or *formation-years*
      (setf *formation-years* (load-formation-years))))

(defun country-formation-year (code)
  "Independence / modern-state year for CODE, or NIL."
  (car (cdr (assoc code (formation-years) :test #'string=))))

(defun civil-research-from-year (code)
  "Start of the normative research window for CODE: max(1900, formation)."
  (max 1900 (or (country-formation-year code) 1900)))

(defun civil-from-year (code &optional introduced-year)
  "Rule :FROM year: INTRODUCED-YEAR if the holiday was created later than the
research window start; otherwise CIVIL-RESEARCH-FROM-YEAR."
  (let ((floor (civil-research-from-year code)))
    (if introduced-year (max floor introduced-year) floor)))

(defun load-population-order (&optional (path (data-path "population-order.sexp")))
  "List of (CODE POPULATION-MILLIONS NAME) in descending population order."
  (read-data-form path))

(defvar *population-order* nil)

(defun population-order ()
  (or *population-order*
      (setf *population-order* (load-population-order))))

(defun %coverage-status (calendar)
  ":MISSING, :CORPUS, :CORPUS-DERIVED, :ATTESTED or :NORMATIVE for a
registered CALENDAR (or NIL), from its CALENDAR-PROVENANCE."
  (if (null calendar)
      :missing
      (case (calendar-provenance calendar)
        (:corpus :corpus)
        (:corpus-derived :corpus-derived)
        (:attested :attested)
        (t :normative))))

(defun normative-calendar-codes ()
  "Registry codes whose calendar is a hand-maintained starter: neither the
date-holidays corpus (:CORPUS), rules inferred from it (:CORPUS-DERIVED) nor
attested facts over it (:ATTESTED)."
  (remove-if (lambda (c)
               (member (%coverage-status (find-calendar c :errorp nil))
                       '(:corpus :corpus-derived :attested :missing)))
             (list-registered-calendars)))

(defun normative-coverage-by-population ()
  "Alist (CODE POP NAME :status S) in population order. S is :NORMATIVE (a
hand starter citing statutes), :CORPUS-DERIVED (rules inferred from the
corpus), :ATTESTED (dated facts with their sources over the corpus), :CORPUS
(the corpus table) or :MISSING."
  (mapcar
   (lambda (row)
     (destructuring-bind (code pop name) row
       (list code pop name
             :status (%coverage-status (find-calendar code :errorp nil)))))
   (population-order)))

(defun next-normative-gaps (&optional (n 20))
  "First N population-ordered codes still on corpus or missing."
  (let ((out '()))
    (dolist (row (normative-coverage-by-population))
      (unless (eq (getf (cdddr row) :status) :normative)
        (push row out)
        (when (>= (length out) n)
          (return))))
    (nreverse out)))

(defun %holiday-rule-from-year (rule)
  "Year component of a rule's :FROM bound, or NIL."
  (let ((from (holiday-rule-from rule)))
    (cond ((null from) nil)
          ((integerp from) from)
          ((typep from 'date) (date-year from))
          (t nil))))

(defun calendar-earliest-from-year (calendar)
  "Earliest :FROM year among RULE-CALENDAR rules, or NIL."
  (when (typep calendar 'rule-calendar)
    (let ((years (remove nil (mapcar #'%holiday-rule-from-year
                                     (calendar-rules calendar)))))
      (when years (reduce #'min years)))))

(defun major-history-gaps (&optional (min-population 50))
  "Population-ordered ≥MIN-POPULATION normative codes whose earliest rule
:FROM is more than 5 years after CIVIL-RESEARCH-FROM-YEAR (history hole)."
  (let ((out '()))
    (dolist (row (normative-coverage-by-population))
      (destructuring-bind (code pop name &key status) row
        (when (and (>= pop min-population) (eq status :normative))
          (let* ((cal (find-calendar code :errorp nil))
                 (floor (civil-research-from-year code))
                 (earliest (calendar-earliest-from-year cal)))
            (when (and earliest (> (- earliest floor) 5))
              (push (list code pop name :floor floor :earliest earliest
                          :gap (- earliest floor))
                    out))))))
    (nreverse out)))
