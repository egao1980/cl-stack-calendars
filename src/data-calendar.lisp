(in-package #:cl-stack-calendars)

(defclass data-calendar (engine-cache-mixin weekend-spec-mixin holiday-calendar)
  ((name :initarg :name :initform nil :accessor calendar-name)
   (source :initarg :source :initform nil :reader data-calendar-source
           :documentation "Where the rows come from (LOAD-DATA-CALENDAR: the
file), cited by EXPLAIN-HOLIDAY; NIL for a calendar built in memory.")
   (holidays :initarg :holidays :initform (make-hash-table :test #'eql)
             :accessor calendar-holidays-table
             :documentation "Hash-table RD-integer → holiday name (or T).
ADD-DATA-CALENDAR-HOLIDAY drops the cached year models; after writing the
table directly, call CLEAR-CALENDAR-CACHE."))
  (:documentation "HOLIDAY-CALENDAR backed by an explicit set of holiday dates.
:WEEKEND-DAYS is a weekday list or an era list (WEEKEND-SPEC-MIXIN). Each
listed date is a (LISTED …) base fact of the logic year model
(docs/LOGIC-MIGRATION.md §2.8)."))

(defun %put-data-row (calendar date name)
  (setf (gethash (date-rd date) (calendar-holidays-table calendar)) (or name t)))

(defun make-data-calendar (&key name (weekend-days '(6 7)) holidays source)
  (let ((cal (make-instance 'data-calendar :name name :weekend-days weekend-days
                                           :source source)))
    (dolist (h holidays)
      (if (consp h)
          (%put-data-row cal (car h) (cdr h))
          (%put-data-row cal h nil)))
    cal))

(defun add-data-calendar-holiday (calendar date &optional name)
  (%put-data-row calendar date name)
  (clear-calendar-cache calendar)
  date)

(defmethod (setf calendar-holidays-table) :after (new (calendar data-calendar))
  (declare (ignore new))
  (clear-calendar-cache calendar))

(defmethod (setf calendar-weekend-days) :after (new (calendar data-calendar))
  (declare (ignore new))
  (clear-calendar-cache calendar))

(defmethod holiday-p ((calendar data-calendar) date)
  (if (%logic-engine-p)
      (cl-stack-calendars/logic:list-holiday-p calendar date)
      (let ((v (gethash (date-rd date) (calendar-holidays-table calendar))))
        (if v (values t (unless (eq v t) v)) (values nil nil)))))

(defmethod weekend-day-p ((calendar data-calendar) date)
  (if (%logic-engine-p)
      (cl-stack-calendars/logic:list-weekend-day-p calendar date)
      (call-next-method)))

(defmethod business-day-p ((calendar data-calendar) date)
  (if (%logic-engine-p)
      (cl-stack-calendars/logic:list-business-day-p calendar date)
      (call-next-method)))

(defmethod holidays-between ((calendar data-calendar) start end)
  (if (%logic-engine-p)
      (cl-stack-calendars/logic:list-holidays-between calendar start end)
      (call-next-method)))

(defun load-data-calendar (path &key name (weekend-days '(6 7)))
  "Load a sexp file ((year month day [name]) ...) into a DATA-CALENDAR."
  (let ((form (read-data-form path))
        (cal (make-data-calendar :name name :weekend-days weekend-days
                                 :source (namestring path))))
    (unless (listp form)
      (error 'invalid-holiday-rule :message "data-calendar file must be a list"))
    (dolist (entry form)
      (destructuring-bind (y m d &optional hname) entry
        (%put-data-row cal (make-date y m d) hname)))
    cal))

(defun write-data-calendar-file (calendar path)
  (with-open-file (out path :direction :output :if-exists :supersede)
    (format out ";; data-calendar holidays~%(~%")
    (let ((rows '()))
      (maphash (lambda (rd name)
                 (let ((d (date-from-rd rd)))
                   (push (list (date-year d) (date-month d) (date-day d)
                               (unless (eq name t) name))
                         rows)))
               (calendar-holidays-table calendar))
      (dolist (row (sort rows #'< :key (lambda (r)
                                         (date-rd (make-date (first r) (second r) (third r))))))
        (format out " ~s~%" (remove nil row))))
    (format out ")~%")))
