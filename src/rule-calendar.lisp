(in-package #:cl-stack-calendars)

(defun %make-calendar-cache ()
  "A SHARED-TABLE for one calendar's engine cache, safe for concurrent
readers and writers on every Lisp, stamped with the current data generation
under :GENERATION. Entries are computed outside any lock; when two threads
race on a missing key, the first one stored wins."
  (let ((table (make-shared-table)))
    (shared-put :generation table (%data-generation))
    table))

(defun %rule-calendar-cache (calendar)
  "CALENDAR's engine cache (a SHARED-TABLE) as it is now, stale or not."
  (stack-atomic:atomic-reference-value (%rule-calendar-cache-ref calendar)))

(defun (setf %rule-calendar-cache) (cache calendar)
  (setf (stack-atomic:atomic-reference-value (%rule-calendar-cache-ref calendar)) cache))

(defun %current-calendar-cache (calendar)
  "CALENDAR's cache, replaced first when CLEAR-DATA-CACHES (or SET-DATA-ROOT)
ran since it was made: year models built from one data root are not reused
under another."
  (let* ((ref (%rule-calendar-cache-ref calendar))
         (cache (stack-atomic:atomic-reference-value ref)))
    (if (eql (shared-get :generation cache) (%data-generation))
        cache
        (let ((fresh (%make-calendar-cache)))
          (if (stack-atomic:atomic-reference-compare-and-set ref cache fresh)
              fresh
              (stack-atomic:atomic-reference-value ref))))))

(defmacro %cached ((calendar key) &body compute)
  "The cache entry KEY of CALENDAR (an ENGINE-CACHE-MIXIN), computed by COMPUTE when missing."
  (let ((cache (gensym "CACHE")))
    `(let ((,cache (%current-calendar-cache ,calendar)))
       (shared-ensure ,key ,cache (lambda () ,@compute)))))

(defclass engine-cache-mixin ()
  ((cache-ref :initform (stack-atomic:make-atomic-reference :value (%make-calendar-cache))
              :reader %rule-calendar-cache-ref
              :documentation "Atomic reference to the SHARED-TABLE of year models
and day sets (#34). Replaced, never cleared in place, when an input changes
(CLEAR-CALENDAR-CACHE)."))
  (:documentation "A calendar whose answers come from cached logic year
models: rule, country (corpus), data and exchange calendars."))

(defclass rule-calendar (engine-cache-mixin weekend-spec-mixin holiday-calendar)
  ((name :initarg :name :initform nil :accessor calendar-name)
   (rules :initarg :rules :initform nil :accessor calendar-rules)
   ;; Years the rules are known to hold, (FROM . TO), for data-derived rule
   ;; calendars (corpus-inferred starters); NIL = unbounded statute rules.
   (coverage :initarg :coverage :initform nil :reader %rule-calendar-coverage)
   ;; :NORMATIVE for DEFINE-CALENDAR starters, :CORPUS-DERIVED for rules
   ;; inferred from the corpus, NIL when not stated (CALENDAR-PROVENANCE).
   (provenance :initarg :provenance :initform nil :reader calendar-provenance)
   (strict :initarg :strict :initform t :reader calendar-strict-p)
   ;; 祝日法第3条第3項 (and analogues): insert weekdays sandwiched by holidays.
   (sandwich-holidays-p :initarg :sandwich-holidays-p :initform nil
                        :accessor calendar-sandwich-holidays-p)
   (sandwich-authority :initarg :sandwich-authority :initform nil
                       :accessor calendar-sandwich-authority)
   ;; Year/date from which sandwich applies (e.g. JP Art. 3(3) from 1985).
   (sandwich-from :initarg :sandwich-from :initform nil
                  :accessor calendar-sandwich-from)
   ;; 祝日法第3条第2項: Sunday 祝日 → 翌日 (from 1973-04-12); chain over
   ;; consecutive 祝日 only from FURIKAE-CHAIN-FROM (平成19年, 2007-01-01).
   (furikae-chain-p :initarg :furikae-chain-p :initform nil
                    :accessor calendar-furikae-chain-p)
   (furikae-from :initarg :furikae-from :initform nil
                 :accessor calendar-furikae-from)
   (furikae-chain-from :initarg :furikae-chain-from :initform nil
                       :accessor calendar-furikae-chain-from)
   ;; A statute's whole-year substitute rule that looks at every holiday of
   ;; the year at once (관공서의 공휴일에 관한 규정 제3조): a symbol naming its
   ;; rule modules (CL-STACK-CALENDARS/LOGIC::*PASS-MODULES*).
   (observance-pass :initarg :observance-pass :initform nil
                    :accessor calendar-observance-pass)
   (substitute-name :initarg :substitute-name :initform nil
                    :accessor calendar-substitute-name
                    :documentation "A format control with one ~A (the holiday's
name) naming a substitute day placed by an OBSERVED policy, such as
\"~a (observed)\" (USFED) or \"~a (substitute day)\" (AU, as the PM&C data
set names it). NIL keeps the holiday's own name.")
   ;; Decree transfers: TO dates become holidays (перенос выходных).
   (transfers :initarg :transfers :initform nil :accessor calendar-transfers)
   ;; Compensatory working Saturdays/Sundays (override weekend-day-p).
   (working-days :initarg :working-days :initform nil :accessor calendar-working-days)
   ;; Dates that rules would mark as holidays but a proclamation/decree
   ;; suppressed or moved (e.g. UK Spring BH relocated for a Jubilee).
   (suppressed-dates :initarg :suppressed-dates :initform nil
                     :accessor calendar-suppressed-dates)
   (row-provenance :initarg :row-provenance :initform nil
                   :reader %calendar-row-provenance
                   :documentation "NIL, or a table (KIND . RD) → PROCLAIMED-ROW for
the data rows MAKE-PROCLAIMED-CALENDAR loaded (KIND :TRANSFER-TO,
:WORKING-OVERRIDE or :SUPPRESSED): their issued and published dates."))
  (:documentation "A HOLIDAY-CALENDAR driven by a declarative list of holiday
RULES — normally built via DEFINE-CALENDAR. Observance policies on rules must
cite their normative authority (:AUTHORITY). TRANSFERS encode annual Government
decree weekend moves; WORKING-DAYS encode compensatory work weekends;
SUPPRESSED-DATES remove rule holidays relocated by proclamation. :WEEKEND-DAYS
is a weekday list or an era list (WEEKEND-SPEC-MIXIN). :PROVENANCE is what
CALENDAR-PROVENANCE reports; DEFINE-CALENDAR classes default to :NORMATIVE.
:OBSERVANCE-PASS is a symbol naming a statute's whole-year substitute rule
modules (KR-DAECHE-GONGHYUIL-PASS, …); since 0.56.0 it names rule modules,
not a Lisp function."))

(defmethod weekend-day-p ((calendar rule-calendar) date)
  (%check-engine)
  (cl-stack-calendars/logic:logic-weekend-day-p calendar date))

(defun clear-calendar-cache (calendar)
  "Drop CALENDAR's cached year models. SETF of a RULE-CALENDAR
accessor does this itself; call it after changing a rule or a list in place.
Returns CALENDAR."
  (when (typep calendar 'engine-cache-mixin)
    (setf (%rule-calendar-cache calendar) (%make-calendar-cache)))
  calendar)

(macrolet ((invalidate-after (&rest accessors)
             `(progn
                ,@(loop for accessor in accessors
                        collect `(defmethod (setf ,accessor) :after (new (calendar rule-calendar))
                                   (declare (ignore new))
                                   (clear-calendar-cache calendar))))))
  (invalidate-after calendar-rules calendar-transfers calendar-working-days
                    calendar-suppressed-dates calendar-weekend-days
                    calendar-sandwich-holidays-p calendar-sandwich-from
                    calendar-furikae-chain-p calendar-furikae-from
                    calendar-furikae-chain-from calendar-observance-pass
                    calendar-substitute-name))

(defmethod holiday-p ((calendar rule-calendar) date)
  (%check-engine)
  (cl-stack-calendars/logic:logic-holiday-p calendar date))

(defmethod business-day-p ((calendar rule-calendar) date)
  "The year model's business days (a calendar with coverage goes through
HOLIDAY-P, so it still signals outside it)."
  (%check-engine)
  (if (%rule-calendar-coverage calendar)
      (call-next-method)
      (cl-stack-calendars/logic:logic-business-day-p calendar date)))

(defmethod holidays-between ((calendar rule-calendar) start end)
  "The year models' holiday tables, a year at a time, not a HOLIDAY-P call
per day (a calendar with coverage still goes day by day)."
  (%check-engine)
  (if (%rule-calendar-coverage calendar)
      (call-next-method)
      (cl-stack-calendars/logic:logic-holidays-between calendar start end)))

(defmethod calendar-coverage ((calendar rule-calendar))
  (%rule-calendar-coverage calendar))

(defmethod holiday-p :around ((calendar rule-calendar) date)
  (if (%rule-calendar-coverage calendar)
      (call-with-coverage calendar date (calendar-strict-p calendar)
                          (lambda () (call-next-method)))
      (call-next-method)))

;;; --- DEFINE-CALENDAR DSL -----------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun %bound-form (bound)
    "Compile :FROM/:TO: year integer, (Y M D) list → MAKE-DATE, or NIL."
    (cond ((null bound) nil)
          ((integerp bound) bound)
          ((and (consp bound) (= (length bound) 3) (every #'integerp bound))
           `(make-date ,@bound))
          (t `(normalize-rule-bound ,bound))))

  (defun %holiday-rule-constructor-form (clause)
    "Compile one DEFINE-CALENDAR rule CLAUSE into a form that builds the
matching holiday-rule struct. :AUTHORITY is required for observed/bridge
rearrangements in starter calendars (normative source of truth)."
    (destructuring-bind (kind &rest args) clause
      (ecase kind
        (:fixed
         (destructuring-bind (name month day &key observed observed-from bridge from to authority) args
           `(make-fixed-holiday-rule :name ,name :month ,month :day ,day
                                      :observed ,observed
                                      :observed-from ,(%bound-form observed-from)
                                      :bridge ,bridge
                                      :authority ',authority
                                      :from ,(%bound-form from)
                                      :to ,(%bound-form to))))
        (:nth-weekday
         (destructuring-bind (name month weekday nth &key observed observed-from bridge from to authority) args
           `(make-nth-weekday-holiday-rule :name ,name :month ,month
                                            :weekday (normalize-weekday ,weekday)
                                            :nth ,nth
                                            :observed ,observed
                                            :observed-from ,(%bound-form observed-from)
                                            :bridge ,bridge
                                            :authority ',authority
                                            :from ,(%bound-form from)
                                            :to ,(%bound-form to))))
        (:easter
         (destructuring-bind (name offset &key orthodox observed observed-from bridge from to authority) args
           `(make-easter-holiday-rule :name ,name :offset ,offset :orthodox ,orthodox
                                       :observed ,observed
                                       :observed-from ,(%bound-form observed-from)
                                       :bridge ,bridge
                                       :authority ',authority
                                       :from ,(%bound-form from)
                                       :to ,(%bound-form to))))
        (:computed
         (destructuring-bind (name compute &key observed observed-from bridge from to authority) args
           `(make-computed-holiday-rule :name ,name :compute ,compute
                                         :observed ,observed
                                         :observed-from ,(%bound-form observed-from)
                                         :bridge ,bridge
                                         :authority ',authority
                                         :from ,(%bound-form from)
                                         :to ,(%bound-form to))))))))

(defmacro define-calendar (name (&key register constructor
                                      (weekend-days nil weekend-days-p)
                                      sandwich-holidays-p sandwich-authority
                                      sandwich-from
                                      furikae-chain-p furikae-from
                                      furikae-chain-from
                                      observance-pass
                                      substitute-name
                                      coverage)
                                &body rules)
  "Define NAME as a RULE-CALENDAR subclass from RULES. Its instances report
CALENDAR-PROVENANCE :NORMATIVE.

Each clause:

  (:fixed NAME MONTH DAY &key OBSERVED OBSERVED-FROM BRIDGE FROM TO AUTHORITY)
  (:nth-weekday NAME MONTH WEEKDAY NTH &key OBSERVED OBSERVED-FROM BRIDGE FROM TO AUTHORITY)
  (:easter NAME OFFSET &key ORTHODOX OBSERVED OBSERVED-FROM BRIDGE FROM TO AUTHORITY)
  (:computed NAME COMPUTE &key OBSERVED OBSERVED-FROM BRIDGE FROM TO AUTHORITY)
    ;; COMPUTE is a form evaluating to (YEAR) → NIL, a DATE or a list of
    ;; DATEs (equinoxes, Chinese lunar, every Hijri occurrence, …)

AUTHORITY is the normative citation (statute, EO, ECB decision, proclamation).
It is the source of truth for civil :FROM/:TO and for OBSERVED rearrangements.

REGISTER names the calendar in the registry (FIND-CALENDAR). By default the
registered calendar is (MAKE-INSTANCE NAME). With CONSTRUCTOR, a symbol naming
a function of no required arguments, the registry calls that function instead
(REGISTER-CALENDAR-CONSTRUCTOR): starters whose data files add days
(proclamations, decrees, gazettes) register their constructor, so the
registered calendar carries every year of that data.

WEEKEND-DAYS is a form giving a weekday list such as '(5 6) or an era list
such as '((nil 4 5) ((2013 6 29) 5 6)). Without it, a calendar with REGISTER
takes COUNTRY-WEEKEND-DAYS of that code (the cited weekend table; (6 7) for
codes it does not list).

Statute-named OBSERVED (prefer these):

  :US-FEDERAL-IN-LIEU          5 U.S.C. § 6103(b) + EO 11582 § 3(a)
  :UK-PROCLAMATION-SUBSTITUTE  BFDA 1971 + Royal Proclamations / gov.uk
  :JP-FURIKAE                  祝日法第3条第2項 (Sunday only)
  :RU-TK-112-TRANSFER          ТК РФ ст. 112 ч. 2 (except Jan 1–8)

:OBSERVED-FROM limits when OBSERVED applies (year or date) — e.g. JP 振替 from 1973.

COVERAGE, (FROM . TO) years (TO NIL = open-ended), bounds the years the
sources support: HOLIDAY-P signals CALENDAR-OUT-OF-RANGE outside them; a
COUNTRY-CALENDAR that defers to the starter answers those years from the
corpus instead. NIL (default): unbounded
statute rules.

SUBSTITUTE-NAME is a format control with one ~A, the holiday's name, for the
substitute days an OBSERVED policy places: \"~a (observed)\" (USFED),
\"~a (substitute day)\" (AU). NIL (default) keeps the holiday's name, as
gov.uk titles the GB substitute days.

Mechanical primitives (:NEAREST-WEEKDAY, :NEXT-WEEKDAY, …) are implementation
atoms — do not use them in starters without an AUTHORITY that implies them.

:BRIDGE :ADJACENT is not a general legal default; only with AUTHORITY.

:SANDWICH-HOLIDAYS-P with :SANDWICH-AUTHORITY enables 祝日法第3条第3項-style
weekdays sandwiched between two holidays. :SANDWICH-FROM (year) bounds when
sandwich applies (JP Art. 3(3) first GW 1986).

:FURIKAE-CHAIN-P applies Art. 3(2) after sandwich: 翌日 from :FURIKAE-FROM
(1973-04-12); chain over consecutive 祝日 only from :FURIKAE-CHAIN-FROM
(平成19年法律第5号, 2007-01-01).

:OBSERVANCE-PASS names the rule modules of a substitute rule that needs
every holiday of the year at once, such as 관공서의 공휴일에 관한 규정 제3조
(KR-DAECHE-GONGHYUIL-PASS); the names are listed in
CL-STACK-CALENDARS/LOGIC::*PASS-MODULES*. Another symbol signals
UNSUPPORTED-OBSERVANCE.

Annual Government decree transfers are attached at instance time via
CALENDAR-TRANSFERS / MAKE-RUSSIAN-HOLIDAYS-CALENDAR — not in this macro."
  `(progn
     (defclass ,name (rule-calendar) ()
       (:default-initargs
        :name ,(string name)
        :provenance :normative
        :weekend-days ,(cond (weekend-days-p weekend-days)
                             (register `(country-weekend-days ,register))
                             (t ''(6 7)))
        :sandwich-holidays-p ,sandwich-holidays-p
        :sandwich-authority ',sandwich-authority
        :sandwich-from ,(%bound-form sandwich-from)
        :furikae-chain-p ,furikae-chain-p
        :furikae-from ,(%bound-form furikae-from)
        :furikae-chain-from ,(%bound-form furikae-chain-from)
        :observance-pass ,(and observance-pass `',observance-pass)
        :substitute-name ,substitute-name
        ,@(when coverage `(:coverage ',coverage))
        :rules (list ,@(mapcar #'%holiday-rule-constructor-form rules))))
     ,@(when register
         (if constructor
             `((register-calendar-constructor ,register ',constructor))
             `((register-calendar ,register (make-instance ',name)))))
     ',name))
