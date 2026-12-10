(in-package #:cl-stack-calendars/logic)

;;;; CL-STACK-CALENDARS:EXPLAIN-HOLIDAY: why a day is a holiday, a substitute,
;;;; a decree day off, a decree working day, a weekend day or a plain business
;;;; day, from the proof of the logic engine. The statutes come from the rule
;;;; modules the proof used (their :AUTHORITY) and from the data rows at its
;;;; leaves (a holiday rule's :AUTHORITY, a decree row's authority).

(defclass cal:holiday-explanation ()
  ((status :initarg :status :reader cal:holiday-explanation-status
           :documentation ":HOLIDAY (the rule's own date), :SUBSTITUTE (a day a
statute derives from other holidays: substitute, in lieu, 振替休日, 国民の休日),
:DECREE (a decree day off), :WORKING-DAY (a decree makes a weekend day a
working day), :WEEKEND, :SUPPRESSED (a proclamation removed the rule's day)
or :BUSINESS-DAY.")
   (name :initarg :name :initform nil :reader cal:holiday-explanation-name
         :documentation "The holiday name, NIL for a day that is no holiday.")
   (authorities :initarg :authorities :initform '()
                :reader cal:holiday-explanation-authorities
                :documentation "Citations, statutes first, then the data rows;
(\"no rule applies\") for a plain business day.")
   (modules :initarg :modules :initform '() :reader cal:holiday-explanation-modules
            :documentation "The rule modules the proof used.")
   (proof :initarg :proof :initform nil :reader cal:holiday-explanation-proof
          :documentation "A LOGIC-PROTOCOL:PROOF (cut at :DEPTH when given), or
NIL when the calendar has no rule program."))
  (:documentation "One reason for a day's status (EXPLAIN-HOLIDAY)."))

(defmethod print-object ((e cal:holiday-explanation) stream)
  (print-unreadable-object (e stream :type t)
    (format stream "~s~@[ ~s~] (~d citation~:p)" (cal:holiday-explanation-status e)
            (cal:holiday-explanation-name e) (length (cal:holiday-explanation-authorities e)))))

(defgeneric cal:explain-holiday (calendar date &key depth)
  (:documentation "A list of HOLIDAY-EXPLANATION for DATE: one per holiday name
on DATE, else one for the day's status (:WORKING-DAY, :WEEKEND, :SUPPRESSED,
:BUSINESS-DAY). For a RULE-CALENDAR each carries the logic proof (cut at
DEPTH when given) and the statutes and data rows it rests on, whatever
*CALENDAR-ENGINE* is. Other calendar kinds explain through their parts
(composite constituents, the current snapshot, an exchange's rules) or give
the status alone. Signals like HOLIDAY-P outside a strict calendar's
coverage."))

(defun %flat-citations (authority)
  (remove nil (if (listp authority) authority (list authority))))

(defparameter *contract-modules* '(:core-precedence :business-day)
  "Modules whose authority is the engine's own contract, not a statute: listed
in MODULES, left out of AUTHORITIES.")

(defun %proof-modules-and-statutes (proof)
  (let ((modules '()) (statutes '()))
    (dolist (r (lp:proof-rules proof))
      (let* ((props (lp:rule-properties r))
             (m (getf props :module)))
        (pushnew m modules)
        (unless (member m *contract-modules*)
          (dolist (a (%flat-citations (getf props :authority)))
            (pushnew a statutes :test #'equal)))))
    (values (nreverse modules) (nreverse statutes))))

(defun %row-citations (calendar facts)
  "Citations of the data rows behind FACTS (base facts of a proof)."
  (let ((out '()))
    (flet ((add (authority)
             (dolist (a (%flat-citations authority)) (pushnew a out :test #'equal))))
      (dolist (f facts)
        (case (first f)
          (nominal
           (let ((rd (second f)) (name (third f)))
             (loop for y from (1- (dt:date-year (dt:date-from-rd rd))) to (1+ (dt:date-year (dt:date-from-rd rd)))
                   do (loop for (rule . nominal) in (%year-nominals calendar y)
                            when (and (= (dt:date-rd nominal) rd)
                                      (equal (or (cal:holiday-rule-name rule) "") name))
                              do (add (cal:holiday-rule-authority rule))))))
          (transfer-to
           (dolist (tr (cal:calendar-transfers calendar))
             (when (and (= (dt:date-rd (cal:calendar-transfer-to tr)) (second f))
                        (equal (or (cal:calendar-transfer-name tr) "перенос выходного") (third f)))
               (add (cal:calendar-transfer-authority tr))))))))
    (nreverse out)))

(defun %explanation (calendar status name proof depth &optional extra)
  (multiple-value-bind (modules statutes) (%proof-modules-and-statutes proof)
    (make-instance 'cal:holiday-explanation
                   :status status :name name :modules modules
                   :authorities (remove-duplicates
                                 (append statutes (%row-citations calendar (lp:proof-base-facts proof))
                                         extra)
                                 :test #'equal :from-end t)
                   :proof (if depth (lp:truncate-proof proof depth) proof))))

(defmethod cal:explain-holiday ((calendar cal:rule-calendar) date &key depth)
  (let ((cal:*calendar-engine* :logic))
    (cal:holiday-p calendar date))      ; the coverage check
  (let ((rd (dt:date-rd date)) (year (dt:date-year date)))
    (multiple-value-bind (facts modules) (calendar-year-facts calendar year)
      (let ((program (lp:copy-program (%rule-program modules) :facts facts))
            (model (calendar-year-model calendar year)))
        (flet ((prove (fact) (lp:explain program fact))
               (base-p (fact) (member fact facts :test #'equal)))
          (let ((names (gethash rd (year-model-holidays model))))
            (cond
              (names
               (loop for name in names
                     for proof = (prove (list 'holiday rd name))
                     for leaves = (lp:proof-base-facts proof)
                     collect (%explanation
                              calendar
                              (cond ((find-if (lambda (f) (and (eq (first f) 'nominal) (= (second f) rd)
                                                               (equal (third f) name)))
                                              leaves)
                                     :holiday)
                                    ((find (list 'transfer-to rd name) leaves :test #'equal) :decree)
                                    (t :substitute))
                              (if (string= name "") nil name) proof depth)))
              ((gethash rd (year-model-rest model))
               (list (%explanation calendar :weekend nil (prove (list 'day-status rd :rest)) depth)))
              ((base-p (list 'working-override rd))
               (list (%explanation
                      calendar :working-day nil (prove (list 'day-status rd 0)) depth
                      (loop for wd in (cal:calendar-working-days calendar)
                            when (= (dt:date-rd (cal:calendar-working-day-date wd)) rd)
                              append (%flat-citations (cal::calendar-working-day-authority wd))))))
              ((base-p (list 'suppressed rd))
               (list (%explanation
                      calendar :suppressed nil (prove (list 'day-status rd 0)) depth
                      (%row-citations calendar (remove-if-not (lambda (f) (and (eq (first f) 'nominal)
                                                                                (= (second f) rd)))
                                                              facts)))))
              (t
               (let ((e (%explanation calendar :business-day nil (prove (list 'day-status rd 0)) depth)))
                 (setf (slot-value e 'authorities) (list "no rule applies"))
                 (list e))))))))))

(defun %status-explanation (calendar date)
  "The day's status alone, for a calendar with no rule program."
  (multiple-value-bind (hp name) (cal:holiday-p calendar date)
    (list (make-instance 'cal:holiday-explanation
                         :status (cond (hp :holiday)
                                       ((cal:weekend-day-p calendar date) :weekend)
                                       (t :business-day))
                         :name (and hp name)))))

(defmethod cal:explain-holiday ((calendar cal:holiday-calendar) date &key depth)
  (declare (ignore depth))
  (%status-explanation calendar date))

(defmethod cal:explain-holiday ((calendar cal::versioned-calendar) date &key depth)
  (cal:explain-holiday (cal:calendar-as-of calendar) date :depth depth))

(defmethod cal:explain-holiday ((calendar cal::composite-calendar) date &key depth)
  "The constituents' explanations of their holidays on DATE when the composite
has one, else the composite's status."
  (if (cal:holiday-p calendar date)
      (loop for c in (cal::composite-calendar-calendars calendar)
            when (cal:holiday-p c date)
              append (cal:explain-holiday c date :depth depth))
      (%status-explanation calendar date)))

(defmethod cal:explain-holiday ((calendar cal::exchange-holiday-calendar) date &key depth)
  "Through the exchange's rule set when it makes DATE a holiday."
  (let ((rules (cal::exchange-calendar-rules calendar)))
    (multiple-value-bind (hp name) (cal:holiday-p calendar date)
      (if (and hp rules (equal (nth-value 1 (cal:holiday-p rules date)) name))
          (cal:explain-holiday rules date :depth depth)
          (%status-explanation calendar date)))))
