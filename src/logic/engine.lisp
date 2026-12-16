(in-package #:cl-stack-calendars/logic)

;;;; Per-year materialisation with a cache, and the protocol-shaped queries.
;;;;
;;;; One shared rules-only program per module set (rules checked and compiled
;;;; once); each (calendar, year) is a COPY-PROGRAM of it with the year
;;;; window's base facts. The DAY-STATUS facts are read once into hash tables
;;;; and the copy is dropped (kept only for explanations); HOLIDAY-P, BUSINESS-DAY-P and
;;;; WEEKEND-DAY-P of RULE-CALENDAR (CL-STACK-CALENDARS:*CALENDAR-ENGINE*
;;;; :LOGIC) are then hash lookups.

(defstruct (year-model (:constructor %make-year-model))
  (year 0 :type integer)
  program
  (holidays (make-hash-table :test 'eql) :type hash-table)   ; RD → names
  (business (make-hash-table :test 'eql) :type hash-table)   ; RD → T
  (rest (make-hash-table :test 'eql) :type hash-table)      ; RD → T: a rest day of the week
  (rows nil)                                                 ; list kinds: row id → LIST-ROW
  (ask nil))                                                 ; exchanges: RD → T, a base decides outside its coverage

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
stratified once. Year facts are never written into it: each year copies it
(COPY-PROGRAM, a read), so one program serves every calendar and year that
loads the same modules, from any thread.")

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

(defun %solve-year (rule-program facts year &key keep-program)
  "The YEAR-MODEL of RULE-PROGRAM (rules only, shared) with FACTS: a copy of
it with the facts, read once. The copy is kept in the model with
KEEP-PROGRAM, for EXPLAIN. Measured faster than QUERY … :ASSUME, which also
sorts its answers into binding lists (docs/LOGIC-MIGRATION.md §5)."
  (let* ((program (lp:copy-program rule-program :facts facts))
         (model (%model-from-day-status (%model-facts program 'day-status) year)))
    (when keep-program
      (setf (year-model-program model) program))
    model))

(defun %rule-program (modules)
  (or (cdr (assoc modules (stack-atomic:atomic-reference-value *rule-programs*) :test #'equal))
      (let ((program (lp:make-program :rules (%rules-for modules))))
        (stack-atomic:atomic-reference-update
         *rule-programs* (lambda (old) (acons modules program old)))
        program)))

(defun %model-from-day-status (facts year)
  "A YEAR-MODEL from (DAY-STATUS RD N) facts: N is a holiday name, 0 for a
business day, :REST for a weekend day no decree made a working day."
  (let ((model (%make-year-model :year year))
        (lo (dt:date-rd (dt:make-date year 1 1)))
        (hi (dt:date-rd (dt:make-date year 12 31))))
    (dolist (f facts)
      (let ((rd (second f)) (n (third f)))
        (when (<= lo rd hi)
          (cond ((eql n 0) (setf (gethash rd (year-model-business model)) t))
                ((eq n :rest) (setf (gethash rd (year-model-rest model)) t))
                ((eq n :unplaced)
                 (error 'cal:calendar-error
                        :message (format nil "no free day in the window for the substitute of ~a"
                                         (dt:date-from-rd rd))))
                (t (push n (gethash rd (year-model-holidays model))))))))
    (maphash (lambda (rd names)
               (setf (gethash rd (year-model-holidays model)) (sort names #'string<)))
             (year-model-holidays model))
    model))

(defun build-year-model (calendar year &key keep-program)
  "A fresh YEAR-MODEL for CALENDAR (a RULE-CALENDAR) and YEAR, from a copy
of the shared rule program for its modules. With KEEP-PROGRAM the copy (with
the :BUSINESS-DAY module too) is kept in the model, for EXPLAIN."
  (multiple-value-bind (facts modules) (calendar-year-facts calendar year)
    (%solve-year (%rule-program (if keep-program (append modules '(:business-day)) modules))
                 facts year :keep-program keep-program)))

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

(defun logic-weekend-day-p (calendar date)
  "As CL-STACK-CALENDARS:WEEKEND-DAY-P: a weekend day in force on DATE that no
decree working day overrides (REST-DOW), from the logic model."
  (values (gethash (dt:date-rd date)
                   (year-model-rest (calendar-year-model calendar (dt:date-year date))))))

(defun logic-holidays-between (calendar start end)
  "As CL-STACK-CALENDARS:HOLIDAYS-BETWEEN: HOLIDAY-OBSERVANCEs in [START, END],
by date, one year model at a time (names as LOGIC-HOLIDAY-P gives them)."
  (let ((lo (dt:date-rd start)) (hi (dt:date-rd end)) (out '()))
    (loop for y from (dt:date-year start) to (dt:date-year end)
          do (let ((table (year-model-holidays (calendar-year-model calendar y))))
               (maphash (lambda (rd names)
                          (when (<= lo rd hi)
                            (push (cons rd names) out)))
                        table)))
    (loop for (rd . names) in (sort out #'< :key #'car)
          collect (cal:make-holiday-observance
                   (dt:date-from-rd rd)
                   (let ((v (%names-value names))) (if (equal v "") nil v))))))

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
  "(HOLIDAYS BUSINESS) tables for one constituent: RD → (NAME), NAME as the
composite names it (the constituent's HOLIDAY-P name, else its
CALENDAR-NAME), and RD → T. A RULE-CALENDAR without coverage gives its logic
model; any other calendar its HOLIDAY-P / BUSINESS-DAY-P day by day (so a
strict calendar still signals outside its coverage)."
  (let ((h (make-hash-table)) (b (make-hash-table)))
    (if (and (typep calendar 'cal:rule-calendar)
             (null (cal::%rule-calendar-coverage calendar)))
        (let ((m (calendar-year-model calendar year)))
          (maphash (lambda (rd names)
                     (let ((v (%names-value names)))
                       (setf (gethash rd h)
                             (list (if (and v (string/= v "")) v (cal:calendar-name calendar))))))
                   (year-model-holidays m))
          (setf b (year-model-business m)))
        (loop for rd from (dt:date-rd (dt:make-date year 1 1))
                to (dt:date-rd (dt:make-date year 12 31))
              for d = (dt:date-from-rd rd)
              do (multiple-value-bind (hp name) (cal:holiday-p calendar d)
                   (when hp (setf (gethash rd h) (list (or name (cal:calendar-name calendar))))))
                 (when (cal:business-day-p calendar d) (setf (gethash rd b) t))))
    (values h b)))

(defun %composite-year (calendars mode year)
  "The YEAR-MODEL of the composite of CALENDARS under MODE, and the list of
the constituents' holiday tables (RD → (NAME)), in constituent order."
  (let ((facts '()) (tables '()))
    (loop for rd from (dt:date-rd (dt:make-date year 1 1)) to (dt:date-rd (dt:make-date year 12 31))
          do (push (list 'day rd) facts))
    (loop for c in calendars
          for i from 0
          do (push (list 'constituent i) facts)
             (multiple-value-bind (h b) (%member-year c year)
               (push h tables)
               (maphash (lambda (rd names)
                          (dolist (n names) (push (list 'member-holiday i rd (or n "")) facts)))
                        h)
               (maphash (lambda (rd v) (declare (ignore v))
                          (push (list 'member-business i rd) facts))
                        b)))
    (values
     (%solve-year (%rule-program (list (ecase mode
                                         (:union :composite-union)
                                         (:intersection :composite-intersection))))
                  facts year)
     (nreverse tables))))

(defun composite-year-model (calendars mode year)
  "A YEAR-MODEL for the composite of CALENDARS under MODE (:UNION or
:INTERSECTION), with the rule module :COMPOSITE-UNION / -INTERSECTION."
  (values (%composite-year calendars mode year)))

(defun logic-composite-holiday-p (calendars mode date)
  (let ((names (gethash (dt:date-rd date)
                        (year-model-holidays (composite-year-model calendars mode (dt:date-year date))))))
    (if names (values t (%names-value names)) (values nil nil))))

(defun logic-composite-business-day-p (calendars mode date)
  (values (gethash (dt:date-rd date)
                   (year-model-business (composite-year-model calendars mode (dt:date-year date))))))

;;; COMPOSITE-CALENDAR objects keep their year models, keyed by a stamp of
;;; what they were built from: the constituents' engine caches (replaced when
;;; a constituent changes) and the data generation.

(defgeneric engine-stamp (calendar)
  (:documentation "A value that changes (under EQUAL) when CALENDAR's answers
may have changed: its engine cache, its constituents' stamps, or the data
generation.")
  (:method (calendar) (declare (ignore calendar)) (cal::%data-generation))
  (:method ((calendar cal:rule-calendar)) (cal::%current-calendar-cache calendar))
  (:method ((calendar cal::composite-calendar))
    (mapcar #'engine-stamp (cal::composite-calendar-calendars calendar)))
  (:method ((calendar cal::versioned-calendar))
    (engine-stamp (cal:calendar-as-of calendar)))
  (:method ((calendar cal::exchange-holiday-calendar))
    (list (cal::%data-generation)
          (let ((r (cal::exchange-calendar-rules calendar))) (and r (engine-stamp r))))))

(defun composite-calendar-year (calendar year)
  "The cached (MODEL . MEMBER-TABLES) of COMPOSITE-CALENDAR CALENDAR for YEAR."
  (let* ((ref (cal::%composite-logic-cache calendar))
         (stamp (engine-stamp calendar))
         (old (stack-atomic:atomic-reference-value ref)))
    (or (and old (equal (car old) stamp) (gethash year (cdr old)))
        (let ((entry (multiple-value-bind (model tables)
                         (%composite-year (cal::composite-calendar-calendars calendar)
                                          (cal::composite-calendar-mode calendar) year)
                       (cons model tables))))
          (stack-atomic:atomic-reference-update
           ref (lambda (old)
                 (let ((new (make-hash-table :test 'eql)))
                   (when (and old (equal (car old) stamp))
                     (maphash (lambda (k v) (setf (gethash k new) v)) (cdr old)))
                   (setf (gethash year new) entry)
                   (cons stamp new))))
          entry))))

(defun composite-calendar-year-model (calendar year)
  "The cached YEAR-MODEL of COMPOSITE-CALENDAR CALENDAR for YEAR."
  (car (composite-calendar-year calendar year)))

(defun logic-composite-calendar-holiday-p (calendar date)
  "HOLIDAY-P of a COMPOSITE-CALENDAR from its logic model. The name joins the
distinct names of the constituents with a holiday on DATE, in constituent
order, with \"; \" (:UNION) or \"+\" (:INTERSECTION)."
  (let* ((rd (dt:date-rd date))
         (entry (composite-calendar-year calendar (dt:date-year date))))
    (if (gethash rd (year-model-holidays (car entry)))
        (values t (format nil (ecase (cal::composite-calendar-mode calendar)
                                (:union "~{~a~^; ~}")
                                (:intersection "~{~a~^+~}"))
                          (remove-duplicates
                           (loop for table in (cdr entry)
                                 for names = (gethash rd table)
                                 when names collect (first names))
                           :test #'equal :from-end t)))
        (values nil nil))))

(defun logic-composite-calendar-business-day-p (calendar date)
  "BUSINESS-DAY-P of a COMPOSITE-CALENDAR (no weekend override) from its logic model."
  (values (gethash (dt:date-rd date)
                   (year-model-business (composite-calendar-year-model calendar (dt:date-year date))))))
