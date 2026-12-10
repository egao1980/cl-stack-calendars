(in-package #:cl-stack-calendars/logic)

;;;; Per-year materialisation with a cache, and the protocol-shaped queries.
;;;;
;;;; One logic-protocol program per (calendar, year): the year window's base
;;;; facts plus the calendar's rule modules. Its model is read once into
;;;; hash tables; HOLIDAY-P and BUSINESS-DAY-P are then hash lookups. The
;;;; program is kept for EXPLAIN.

(defstruct (year-model (:constructor %make-year-model))
  (year 0 :type integer)
  program
  (holidays (make-hash-table :test 'eql) :type hash-table)   ; RD → names
  (business (make-hash-table :test 'eql) :type hash-table))  ; RD → T

;;; Caches, portable (no weak or synchronized tables): year models live in the
;;; calendar's own engine cache under one key, so they go away with the
;;; calendar and are dropped with it on SETF of a calendar slot, on
;;; CLEAR-CALENDAR-CACHE and on a new data root. The value is an
;;; ATOMIC-REFERENCE to a hash table that is never written after it is
;;; published: a miss stores a copy with the new year (copy-on-write), so
;;; readers on other threads never see a table being written.

(defvar *module-rules* (stack-atomic:make-atomic-reference :value '())
  "Alist: list of module names → parsed RULE objects (parsed once).")

(defvar *rule-programs* (stack-atomic:make-atomic-reference :value '())
  "Alist: list of module names → a program holding only those modules' rules,
stratified once. Year facts are never written into it: each year reads it
with :ASSUME (an overlay), so one program serves every calendar and year
that loads the same modules, from any thread.")

(defun clear-logic-cache (&optional calendar)
  "Drop the parsed rules, and CALENDAR's year models when given. SETF of a
calendar slot drops its year models by itself."
  (stack-atomic:atomic-reference-swap *module-rules* '())
  (stack-atomic:atomic-reference-swap *rule-programs* '())
  (when calendar (cal:clear-calendar-cache calendar))
  nil)

(defun %rules-for (modules)
  (or (cdr (assoc modules (stack-atomic:atomic-reference-value *module-rules*) :test #'equal))
      (let ((rules (loop for m in modules append (module-rules m))))
        (stack-atomic:atomic-reference-update
         *module-rules* (lambda (old) (acons modules rules old)))
        rules)))

(defun %model-facts (program relation)
  "RELATION's facts in PROGRAM's model, unsorted (LOGIC-PROTOCOL:PROGRAM-FACTS
sorts them by TERM<, which costs more than the read)."
  (lp:backend-facts (lp:program-backend program) (lp:program-state program) relation))

(defun %read-model (program year)
  "The YEAR-MODEL of PROGRAM's DAY-STATUS facts (kept in the model for EXPLAIN)."
  (let ((model (%model-from-answers
                (mapcar (lambda (f) (list (cons '?d (second f)) (cons '?n (third f))))
                        (%model-facts program 'day-status))
                year)))
    (setf (year-model-program model) program)
    model))

(defun %rule-program (modules)
  (or (cdr (assoc modules (stack-atomic:atomic-reference-value *rule-programs*) :test #'equal))
      (let ((program (lp:make-program :rules (%rules-for modules))))
        (stack-atomic:atomic-reference-update
         *rule-programs* (lambda (old) (acons modules program old)))
        program)))

(defun %model-from-answers (answers year)
  "A YEAR-MODEL from the bindings of (DAY-STATUS ?D ?N): a holiday name, or 0
for a business day."
  (let ((model (%make-year-model :year year))
        (lo (dt:date-rd (dt:make-date year 1 1)))
        (hi (dt:date-rd (dt:make-date year 12 31))))
    (dolist (a answers)
      (let ((rd (cdr (first a))) (n (cdr (second a))))
        (when (<= lo rd hi)
          (if (eql n 0)
              (setf (gethash rd (year-model-business model)) t)
              (push n (gethash rd (year-model-holidays model)))))))
    (maphash (lambda (rd names)
               (setf (gethash rd (year-model-holidays model)) (sort names #'string<)))
             (year-model-holidays model))
    model))

(defun build-year-model (calendar year &key keep-program)
  "A fresh YEAR-MODEL for CALENDAR (a RULE-CALENDAR) and YEAR. Without
KEEP-PROGRAM the year's facts are an :ASSUME overlay on the shared rule
program (nothing is written). With KEEP-PROGRAM a program of its own is built
and kept in the model, for EXPLAIN."
  (multiple-value-bind (facts modules) (calendar-year-facts calendar year)
    (if keep-program
        (%read-model (lp:make-program :rules (%rules-for (append modules '(:business-day))) :facts facts)
                     year)
        (%model-from-answers
         (lp:query (%rule-program modules) '(day-status ?d ?n) :assume facts)
         year))))

(defun %year-models (calendar)
  "CALENDAR's ATOMIC-REFERENCE to YEAR → YEAR-MODEL, in its engine cache."
  (cal::%cached (calendar :logic-year-models)
    (stack-atomic:make-atomic-reference :value (make-hash-table :test 'eql))))

(defun calendar-year-model (calendar year)
  "The cached YEAR-MODEL of CALENDAR for YEAR."
  (let ((ref (%year-models calendar)))
    (or (gethash year (stack-atomic:atomic-reference-value ref))
        (let ((model (build-year-model calendar year)))
          (stack-atomic:atomic-reference-update
           ref (lambda (old)
                 (let ((new (make-hash-table :test 'eql :size (1+ (hash-table-count old)))))
                   (maphash (lambda (k v) (setf (gethash k new) v)) old)
                   (setf (gethash year new) model)
                   new)))
          model))))

(defun %names-value (names)
  (when names (format nil "~{~a~^; ~}" (remove "" names :test #'string=))))

(defun logic-holiday-p (calendar date)
  "As CL-STACK-CALENDARS:HOLIDAY-P, from the logic model. Coinciding
holidays keep every name, sorted and joined with \"; \" as the engine does."
  (let ((names (gethash (dt:date-rd date)
                        (year-model-holidays (calendar-year-model calendar (dt:date-year date))))))
    (if names
        (values t (let ((v (%names-value names))) (if (equal v "") nil v)))
        (values nil nil))))

(defun logic-business-day-p (calendar date)
  "As CL-STACK-CALENDARS:BUSINESS-DAY-P, from the logic model."
  (values (gethash (dt:date-rd date)
                   (year-model-business (calendar-year-model calendar (dt:date-year date))))))

(defun logic-holidays-between (calendar start end)
  "As CL-STACK-CALENDARS:HOLIDAYS-BETWEEN: HOLIDAY-OBSERVANCEs in [START, END],
by date, one year model at a time."
  (let ((lo (dt:date-rd start)) (hi (dt:date-rd end)) (out '()))
    (loop for y from (dt:date-year start) to (dt:date-year end)
          do (let ((table (year-model-holidays (calendar-year-model calendar y))))
               (maphash (lambda (rd names)
                          (when (<= lo rd hi)
                            (push (cons rd names) out)))
                        table)))
    (loop for (rd . names) in (sort out #'< :key #'car)
          collect (cal:make-holiday-observance (dt:date-from-rd rd) (%names-value names)))))

;;; --- explanations ---------------------------------------------------------

(defun proof-authorities (proof)
  "The distinct :AUTHORITY citations of the rules PROOF used, outermost
first (LOGIC-PROTOCOL:PROOF-RULES walks shared subproofs once)."
  (let ((out '()))
    (dolist (r (lp:proof-rules proof))
      (let ((a (getf (lp:rule-properties r) :authority)))
        (dolist (x (if (listp a) a (list a)))
          (pushnew x out :test #'equal))))
    (nreverse out)))

(defun logic-explain-holiday (calendar date &key depth)
  "For each holiday name on DATE, (NAME PROOF AUTHORITIES). DEPTH cuts the
proof (LOGIC-PROTOCOL:EXPLAIN :DEPTH); AUTHORITIES always come from the whole
proof, since a substitute's queue walk is hundreds of levels deep. Rebuilds the
year's program (the cache does not keep programs). For a date that is not a
holiday, call LOGIC-PROTOCOL:EXPLAIN on (YEAR-MODEL-PROGRAM (BUILD-YEAR-MODEL
CALENDAR YEAR :KEEP-PROGRAM T)) for its WHY-NOT."
  (let* ((rd (dt:date-rd date))
         (model (build-year-model calendar (dt:date-year date) :keep-program t))
         (program (year-model-program model)))
    (loop for name in (gethash rd (year-model-holidays model))
          for proof = (lp:explain program (list 'holiday rd name))
          collect (list name
                        (if depth (lp:truncate-proof proof depth) proof)
                        (proof-authorities proof)))))

;;; --- composite calendars (#29) -------------------------------------------

(defun %member-year (calendar year)
  "(HOLIDAYS BUSINESS) tables for one constituent: its logic model when it
is a RULE-CALENDAR, else the protocol's HOLIDAY-P / BUSINESS-DAY-P."
  (if (typep calendar 'cal::rule-calendar)
      (let ((m (calendar-year-model calendar year)))
        (values (year-model-holidays m) (year-model-business m)))
      (let ((h (make-hash-table)) (b (make-hash-table)))
        (loop for rd from (dt:date-rd (dt:make-date year 1 1))
                to (dt:date-rd (dt:make-date year 12 31))
              for d = (dt:date-from-rd rd)
              do (multiple-value-bind (hp name) (cal:holiday-p calendar d)
                   (when hp (setf (gethash rd h) (list (or name "")))))
                 (when (cal:business-day-p calendar d) (setf (gethash rd b) t)))
        (values h b))))

(defun composite-year-model (calendars mode year)
  "A YEAR-MODEL for the composite of CALENDARS under MODE (:UNION or
:INTERSECTION), with the rule module :COMPOSITE-UNION / -INTERSECTION."
  (let ((facts '()))
    (loop for rd from (dt:date-rd (dt:make-date year 1 1)) to (dt:date-rd (dt:make-date year 12 31))
          do (push (list 'day rd) facts))
    (loop for c in calendars
          for i from 0
          do (push (list 'constituent i) facts)
             (multiple-value-bind (h b) (%member-year c year)
               (maphash (lambda (rd names)
                          (dolist (n names) (push (list 'member-holiday i rd n) facts)))
                        h)
               (maphash (lambda (rd v) (declare (ignore v))
                          (push (list 'member-business i rd) facts))
                        b)))
    (%read-model (lp:make-program
                  :rules (%rules-for (list (ecase mode
                                             (:union :composite-union)
                                             (:intersection :composite-intersection))))
                  :facts facts)
                 year)))

(defun logic-composite-holiday-p (calendars mode date)
  (let ((names (gethash (dt:date-rd date)
                        (year-model-holidays (composite-year-model calendars mode (dt:date-year date))))))
    (if names (values t (%names-value names)) (values nil nil))))

(defun logic-composite-business-day-p (calendars mode date)
  (values (gethash (dt:date-rd date)
                   (year-model-business (composite-year-model calendars mode (dt:date-year date))))))
