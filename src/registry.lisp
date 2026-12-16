(in-package #:cl-stack-calendars)

;;;; Global named registry of HOLIDAY-CALENDAR instances, e.g. "TARGET",
;;;; "USFED", "GBLO" (see starter-calendars.lisp).

(defvar *calendar-registry* (make-shared-table :test 'equal)
  "SHARED-TABLE: registered calendar names (strings) to HOLIDAY-CALENDAR
instances. Lookups may run while another thread registers.")

(defun register-calendar (name calendar)
  "Register CALENDAR (any HOLIDAY-CALENDAR) under the string NAME, replacing
any previous registration under that name. Returns CALENDAR."
  (check-type name string)
  (shared-put name *calendar-registry* calendar))

(defstruct (%calendar-constructor
            (:constructor %make-calendar-constructor (function)))
  "A registry entry that builds its calendar on demand. BUILT is an atomic
reference to (GENERATION . CALENDAR), replaced as one cons so a reader never
pairs one generation with another's calendar."
  (function nil :read-only t)
  (built (stack-atomic:make-atomic-reference :value nil) :read-only t))

(defun register-calendar-constructor (name function)
  "Register FUNCTION, a function designator of no arguments that returns a
HOLIDAY-CALENDAR, under the string NAME. FIND-CALENDAR calls it on the first
lookup and keeps the calendar until CLEAR-DATA-CACHES (or SET-DATA-ROOT) runs,
then builds it again. Use it for calendars whose data comes from data files
(proclamations, decrees, gazettes), so the registered calendar carries every
year of that data under the current data root. Returns NAME."
  (check-type name string)
  (shared-put name *calendar-registry* (%make-calendar-constructor function))
  name)

(defun %resolve-registry-entry (entry)
  "The calendar for registry ENTRY, building a constructor entry when it was
never built or was built under an older data generation. Two threads may
both build it; they build equal calendars and the later one is kept."
  (if (%calendar-constructor-p entry)
      (let* ((ref (%calendar-constructor-built entry))
             (built (stack-atomic:atomic-reference-value ref))
             (generation (%data-generation)))
        (if (and built (eql (car built) generation))
            (cdr built)
            (let ((calendar (funcall (%calendar-constructor-function entry))))
              (setf (stack-atomic:atomic-reference-value ref) (cons generation calendar))
              calendar)))
      entry))

(defun calendar-registered-p (name)
  "True when some calendar is registered under NAME. Unlike FIND-CALENDAR,
this never builds a constructor entry."
  (nth-value 1 (shared-get name *calendar-registry*)))

(defun find-calendar (name &key (errorp t))
  "Look up the calendar registered under NAME. Signals CALENDAR-NOT-FOUND
unless ERRORP is NIL, in which case NIL is returned instead. A name
registered with REGISTER-CALENDAR-CONSTRUCTOR is built on first lookup and
again after CLEAR-DATA-CACHES. An alias (REGISTER-CALENDAR-ALIAS) gives its
target's calendar."
  (multiple-value-bind (entry presentp) (shared-get name *calendar-registry*)
    (cond (presentp (%resolve-registry-entry entry))
          ((calendar-alias-target name)
           (let ((target (calendar-alias-target name)))
             (multiple-value-bind (entry presentp) (shared-get target *calendar-registry*)
               (cond (presentp (%resolve-registry-entry entry))
                     (errorp (%alias-not-found name target))
                     (t nil)))))
          (errorp (error 'calendar-not-found :calendar-name name))
          (t nil))))

(defun unregister-calendar (name)
  "Remove NAME's registration, if any. Returns T if a calendar was removed."
  (shared-remove name *calendar-registry*))

(defun list-registered-calendars ()
  "All currently registered calendar names."
  (shared-keys *calendar-registry*))

;;; --- aliases for renamed states -------------------------------------------
;;;
;;; An alias names the calendar of another code: FIND-CALENDAR and
;;; COUNTRY-CALENDAR give the target's own calendar object, so it answers
;;; exactly as the target and reports the target's code and provenance. The
;;; target is looked up on each call: with no calendar for it the lookup
;;; signals CALENDAR-NOT-FOUND as for any unknown name.

(defvar *calendar-aliases* (make-shared-table :test 'equal)
  "SHARED-TABLE: ALIAS → (TARGET RENAMED NOTE).")

(defun register-calendar-alias (alias target &key renamed note)
  "Make ALIAS name TARGET's calendar. RENAMED is the (Y M D) of the rename,
NOTE says what was renamed. An ALIAS that is itself a registered calendar or
a corpus code (a current code) signals CALENDAR-ERROR; CONTINUE registers it
anyway. Returns ALIAS."
  (check-type alias string)
  (check-type target string)
  (when (or (calendar-registered-p alias)
            (member alias (ignore-errors (country-calendar-codes)) :test #'string=))
    (cerror "Register the alias anyway."
            'calendar-error
            :message (format nil "~a is a current code; an alias would hide it" alias)))
  (shared-put alias *calendar-aliases* (list target renamed note))
  alias)

(defun calendar-alias-target (name)
  "The code NAME is an alias of, or NIL. Second value: (RENAMED NOTE)."
  (let ((entry (shared-get name *calendar-aliases*)))
    (when entry (values (first entry) (rest entry)))))

(defun list-calendar-aliases ()
  "Every alias as (ALIAS TARGET RENAMED NOTE), sorted by alias."
  (sort (loop for k being the hash-keys of (shared-table-snapshot *calendar-aliases*)
                using (hash-value v)
              collect (cons k v))
        #'string< :key #'first))

(defun %alias-not-found (alias target)
  (error 'calendar-not-found
         :calendar-name alias
         :message (format nil "no calendar ~a (alias of ~a, which has none)" alias target)))
