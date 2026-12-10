(in-package #:cl-stack-calendars/logic)

;;;; Base facts for one RULE-CALENDAR and one Gregorian year.
;;;;
;;;; The window runs from 1 December of YEAR-1 to 31 January of YEAR+1, and
;;;; nominals of YEAR-1, YEAR and YEAR+1 that fall inside it are asserted, so
;;;; a substitute or in-lieu day that crosses New Year (#27 item 3) sees the
;;;; other year's holidays. Only holidays inside YEAR are read back.
;;;;
;;;; Lisp only builds facts here: dates, names, eras and data rows. Which
;;;; day wins is decided by the rule modules (RULES.LISP).

(define-condition unsupported-observance (cal:calendar-error)
  ((policy :initarg :policy :reader unsupported-observance-policy)
   (rule :initarg :rule :initform nil :reader unsupported-observance-rule))
  (:documentation "The shadow engine has no rule module for a rule's OBSERVED
policy, its :BRIDGE, or the calendar's :OBSERVANCE-PASS (RULE is NIL then).
Restarts: SKIP-RULE drops the rule from this year's facts; CONTINUE observes
the nominal date only (or, for a pass or bridge, leaves it out). Since phase
2 no registered calendar signals it.")
  (:report (lambda (c s)
             (format s "logic shadow engine: no rule module for ~s~@[ (rule ~s)~]"
                     (unsupported-observance-policy c)
                     (let ((r (unsupported-observance-rule c)))
                       (and r (cal:holiday-rule-name r)))))))

(defmacro with-unsupported-as-nominal (&body body)
  "Run BODY, answering every UNSUPPORTED-OBSERVANCE with CONTINUE: such rules
observe their nominal date only, and passes and bridges are left out."
  `(handler-bind ((unsupported-observance
                    (lambda (c) (declare (ignore c)) (continue))))
     ,@body))

;;; --- which modules a calendar loads (data) ---------------------------------

(defparameter *policy-modules*
  '((:none :nominal-observance)
    (:us-federal-in-lieu :us-federal-in-lieu)
    (:uk-proclamation-substitute :substitute-queue :uk-proclamation-substitute)
    (:ru-tk-112-transfer :substitute-queue :ru-tk-112-transfer)
    (:au-substitute-day :substitute-queue :au-substitute-day)
    (:kz-holidays-law-art-5 :substitute-queue :kz-holidays-law-art-5)
    (:bg-kt-154-2 :substitute-queue :bg-kt-154-2)
    (:lv-holidays-law-art-1 :substitute-queue :lv-holidays-law-art-1)
    (:substitute-next :substitute-queue :substitute-next)
    (:sn-loi-74-52-art-2 :substitute-queue :sn-loi-74-52-art-2)
    (:zw-cap-10-21-s-2-1 :substitute-queue :zw-cap-10-21-s-2-1)
    (:zm-cap-272-s-2-2 :substitute-queue :zm-cap-272-s-2-2)
    (:sg-holidays-act-s-4-2 :substitute-queue :sg-holidays-act-s-4-2)
    (:sunday-next :substitute-queue :sunday-next)
    (:jp-furikae :substitute-queue :jp-furikae-rule)
    (:za-public-holidays-act-s-2-1 :za-public-holidays-act-s-2-1)
    (:sunday-monday :sunday-monday)
    (:ke-cap-110-s-4 :substitute-queue :ke-cap-110-s-4)
    (:sunday-to-monday :substitute-queue :sunday-to-monday)
    (:mw-cap-18-05-s-4 :substitute-queue :mw-cap-18-05-s-4)
    (:yu-sfrj-6-73-art-2 :substitute-queue :yu-sfrj-6-73-art-2)
    (:yu-srj-29-97-art-2 :substitute-queue :yu-srj-29-97-art-2)
    (:rs-43-2001-art-3 :rs-43-2001-art-3)
    (:an-pb-1954-92-art-1-2 :substitute-queue :an-pb-1954-92-art-1-2)
    (:tt-chap-19-05-s-3-2 :substitute-queue :tt-chap-19-05-s-3-2)
    (:bb-cap-352-proviso-a :substitute-queue :bb-cap-352-proviso-a)
    (:bb-cap-352-proviso-b :substitute-queue :bb-cap-352-proviso-b)
    (:bb-cap-352-proviso-c :substitute-queue :bb-cap-352-proviso-c)
    (:bs-ch-36-s-3 :bs-ch-36-s-3)
    (:gd-cap-25-schedule :gd-cap-25-schedule)
    (:kn-cap-23-23-schedule :substitute-queue :kn-cap-23-23-schedule)
    (:kn-cap-23-23-boxing-day :substitute-queue :kn-cap-23-23-boxing-day)
    (:kn-cap-23-23-christmas :substitute-queue :kn-cap-23-23-boxing-day)
    (:ms-public-holidays-schedule :substitute-queue :ms-public-holidays-schedule)
    (:ag-cap-354-sunday :substitute-queue :ag-cap-354-sunday)
    (:ag-cap-354-weekend :substitute-queue :ag-cap-354-weekend)
    (:bm-1947-s-5 :substitute-queue :bm-1947-s-5)
    (:bm-1947-bermuda-day :substitute-queue :bm-1947-bermuda-day)
    (:jm-cap-148-schedule-sunday :substitute-queue :jm-cap-148-schedule-sunday)
    (:jm-cap-148-schedule-item-4 :substitute-queue :jm-cap-148-schedule-item-4)
    (:ky-schedule-para-1 :substitute-queue :ky-schedule-para-1-10)
    (:ky-schedule-para-10 :substitute-queue :ky-schedule-para-1-10)
    (:tc-cap-21-02-s-2 :substitute-queue :tc-cap-21-02-s-2)
    (:gy-cap-19-07-s-3-1 :substitute-queue :gy-cap-19-07-s-3-1)
    (:dm-chap-19-10-s-9 :substitute-queue :dm-chap-19-10-s-9)
    (:lc-cap-17-01-schedule :substitute-queue :lc-cap-17-01-schedule)
    (:ai-weekend-monday :substitute-queue :ai-rra-p130-1-reg-1)
    (:ai-boxing-day :substitute-queue :ai-rra-p130-1-reg-1)
    (:ai-previous-friday :backward-substitute :ai-rra-p130-1-reg-1)
    (:bz-sunday-monday :substitute-queue :bz-cap-289-s-3)
    (:bz-mondayised :substitute-queue :bz-cap-289-s-3)
    (:vc-cap-274-sunday :substitute-queue :vc-cap-274-sunday)
    (:vg-cap-199-s-5 :substitute-queue :vg-cap-199-s-5)
    (:gi-bfda-s-2-orders :substitute-queue :gi-bfda-s-2-orders)
    (:je-1952-sunday-moves :substitute-queue :je-1952-schedule)
    (:je-2004-new-year :substitute-queue :je-1952-schedule)
    (:je-1952-christmas :substitute-queue :je-1952-schedule)
    (:je-2004-christmas :substitute-queue :je-1952-schedule)
    (:je-2010-schedule-1 :substitute-queue :je-2010-schedule-1)
    (:je-2010-christmas :substitute-queue :je-2010-schedule-1)
    (:je-liberation-day :je-liberation-day)
    (:gg-1994-sunday :substitute-queue :gg-1994-sunday)
    (:gg-2009-s-1 :substitute-queue :gg-2009-s-1)
    (:gg-2009-christmas :substitute-queue :gg-2009-s-1)
    (:mc-loi-798-art-1-al-2 :substitute-queue :mc-loi-798-art-1-al-2)
    (:ic-et-37-2-decree :ic-et-37-2-decree)
    (:mk-zakon-cl-3 :mk-zakon-cl-3)
    (:me-zakon-cl-3 :substitute-queue :me-zakon-cl-3)
    (:xk-ligji-03-l-064-neni-4 :substitute-queue :xk-ligji-03-l-064-neni-4)
    (:al-ligji-7651 :substitute-queue :al-ligji-7651)
    (:im-gov-lists :substitute-queue :im-gov-lists)
    (:iot-second-schedule-item-13 :iot-second-schedule-item-13)
    (:iot-second-schedule-items-14-15 :iot-second-schedule-items-14-15)
    (:arbeidsregeling-2000-art-23-2 :substitute-queue :arbeidsregeling-2000-art-23-2)
    (:to-cap-8-11-s-2-proviso :to-cap-8-11-s-2-proviso)
    (:to-cap-8-11-s-2-further-proviso :to-cap-8-11-s-2-further-proviso)
    (:ck-pha-1999-s-3-2 :substitute-queue :ck-pha-1999-s-3-2)
    (:nf-ea-s-9-weekend-monday :nf-ea-s-9-weekend-monday)
    (:nf-ea-s-9-sunday-monday :nf-ea-s-9-sunday-monday)
    (:nf-ea-s-9-b :nf-ea-s-9-b)
    (:nf-ea-s-9-k-l :nf-ea-s-9-k-l)
    (:bn-pmo-circular-in-lieu :substitute-queue :bn-pmo-circular-in-lieu)
    (:bh-pm-circular-compensation :substitute-queue :bh-pm-circular-compensation)
    (:aw-av-2013-art-22-2 :substitute-queue :aw-av-2013-art-22-2)
    (:pr-cp-art-387 :pr-cp-art-387)
    (:mu-pha-s-3-3 :mu-pha-s-3-3)
    (:mh-mirc-ch-9-s-902 :mh-mirc-ch-9-s-902)
    (:tv-pha-s-2-1 :tv-pha-s-2-1)
    (:tv-pha-s-2-3 :tv-pha-s-2-3)
    (:ki-pho-cap-81-s-2-1 :ki-pho-cap-81-s-2-1)
    (:ki-pho-cap-81-s-2-3 :ki-pho-cap-81-s-2-3)
    (:fm-fsmc-1-s-602 :fm-fsmc-1-s-602)
    (:sb-pha-cap-151-s-2-1 :sb-pha-cap-151-s-2-1)
    (:sb-pha-cap-151-s-2-2 :sb-pha-cap-151-s-2-2)
    (:nr-psa-2016-s-81-2-a :nr-psa-2016-s-81-2-a)
    (:nr-psa-2016-s-81-2-a-d :nr-psa-2016-s-81-2-a-d)
    (:nr-psa-2016-s-81-2-b :nr-psa-2016-s-81-2-b)
    (:nr-psa-2016-s-81-2-c-d :nr-psa-2016-s-81-2-c-d)
    (:pw-pnca-1-s-702 :pw-pnca-1-s-702)
    (:ws-pha-2008-s-2-l :ws-pha-2008-s-2-l)
    (:ws-pha-2008-s-2-l-m :ws-pha-2008-s-2-l-m)
    (:sz-pha-1938-s-2-a :sz-pha-1938-s-2-a)
    (:sz-pha-1938-s-2-b :sz-pha-1938-s-2-b)
    (:na-pha-1990-s-1-2 :na-pha-1990-s-1-2)
    (:sh-cap-158-s-2-2 :sh-cap-158-s-2-2)
    (:bw-cap-03-07-s-2-1-i :bw-cap-03-07-s-2-1-i)
    (:bw-cap-03-07-s-2-1-ii :bw-cap-03-07-s-2-1-ii)
    (:bw-cap-03-07-s-2-1-iii :bw-cap-03-07-s-2-1-iii)
    (:gq-decreto-9-2007-art-4 :substitute-queue :gq-decreto-9-2007-art-4)
    (:st-ct-2019-art-185-2 :st-ct-2019-art-185-2)
    (:next-weekday :substitute-queue :next-weekday)
    (:monday :substitute-queue :next-weekday)
    (:previous-weekday :backward-substitute :previous-weekday)
    (:nearest-weekday :substitute-queue :backward-substitute :nearest-weekday)
    (:nyse-rule-7-2 :substitute-queue :backward-substitute :nyse-rule-7-2))
  "Statute keyword or mechanical atom → rule modules that implement it. Data:
which modules a calendar loads is a lookup, not a decision chain.")

(defparameter *pass-modules*
  '((cal::hk-cap149-pass :pass-queue :hk-cap149)
    (cal::kr-daeche-gonghyuil-pass :pass-queue :kr-daeche-gonghyuil)
    (cal::my-cuti-ganti-pass :pass-queue :my-cuti-ganti)
    (cal::th-government-substitute-pass :pass-queue :th-substitute :th-government-units)
    (cal::th-bank-substitute-pass :pass-queue :th-substitute :th-bank-units)
    (cal::tw-bujia-pass :pass-queue :tw-bujia)
    (cal::vn-nghi-bu-pass :pass-queue :vn-nghi-bu))
  "The calendar's :OBSERVANCE-PASS → rule modules that replace it.")

(defparameter *statute-eras*
  '((:kr-daeche-gonghyuil
     (:kr-2013 (2013 11 5) "대통령령 제24828호")
     (:kr-2021 (2021 8 4) "대통령령 제31930호")
     (:kr-2023 (2023 5 4) "대통령령 제33448호")
     (:kr-2026 (2026 5 1) "대통령령 제36290호"))
    (:tw-bujia
     (:tw-spring-from (2003 1 1) "公務人員週休二日實施辦法 第3條 (2002-08-30 修正)")
     (:tw-children-from (2013 1 1) "紀念日及節日實施辦法 第5條")
     (:tw-weekend-from (2015 1 1) "紀念日及節日實施辦法 第5條之1"))
    (:vn-nghi-bu
     (:vn-two-day-rest (1999 10 2) "QĐ 188/1999/QĐ-TTg")))
  "Module → (ERA-KEY (Y M D) ACT): the day each cited version starts. The TH
eras come from CL-STACK-CALENDARS::*TH-SUBSTITUTE-ERAS*, which carries the
resolutions' issued and published dates.")

(defvar *window-months* 1
  "Months of YEAR-1 and of YEAR+1 in YEAR's fact window: 1 gives 1 December
of YEAR-1 to 31 January of YEAR+1. At most 12. Widening it must not change
any year model (test WINDOW-EDGE, docs/LOGIC-MIGRATION.md §8).")

(defun year-window (year)
  "Inclusive RD bounds of YEAR's fact window (*WINDOW-MONTHS*)."
  (let ((m *window-months*))
    (check-type m (integer 1 12))
    (values (dt:date-rd (dt:make-date (1- year) (- 13 m) 1))
            (1- (if (= m 12)
                    (dt:date-rd (dt:make-date (+ year 2) 1 1))
                    (dt:date-rd (dt:make-date (1+ year) (1+ m) 1)))))))

(defun %bound-rd (bound default)
  "A :FROM-style bound (NIL, year integer, DATE or (Y M D)) as an RD integer."
  (cond ((null bound) default)
        ((integerp bound) (dt:date-rd (dt:make-date bound 1 1)))
        ((consp bound) (dt:date-rd (apply #'dt:make-date bound)))
        (t (dt:date-rd bound))))

(defun %rule-policy (calendar rule nominal)
  "The statute keyword RULE observes on NOMINAL (a DATE), or :NONE."
  (cond ((cal::calendar-furikae-chain-p calendar) :none) ; calendar-level 第3条 modules
        ((cal::%observed-applies-at-p (cal::rule-observed-from rule) nominal)
         (or (cal::rule-observed rule) :none))
        (t :none)))

(defun %checked-policy (policy rule)
  "POLICY when a module implements it, else what the UNSUPPORTED-OBSERVANCE
restarts choose: :NONE (CONTINUE), or a non-local exit (SKIP-RULE)."
  (if (assoc policy *policy-modules*)
      policy
      (restart-case (error 'unsupported-observance :policy policy :rule rule)
        (continue () :report "Observe the nominal date only." :none))))

(defun %checked-bridge (rule)
  "T when RULE has a bridge the shadow implements (:ADJACENT), NIL when it has
none or the CONTINUE restart leaves an unknown one out."
  (let ((bridge (cal::rule-bridge rule)))
    (cond ((null bridge) nil)
          ((eq bridge :adjacent) t)
          (t (restart-case (error 'unsupported-observance :policy (list :bridge bridge) :rule rule)
               (continue () :report "Leave the bridge out." nil))))))

;;; --- nominal dates, cached per calendar and year ---------------------------

(defun %year-nominals (calendar year)
  "((RULE . DATE) …): every valid nominal date of every rule of CALENDAR in
YEAR, computed once per calendar (the calendar's engine cache, dropped with it).
The table sits behind an atomic reference and is copied on write, so readers
on other threads never see it being written."
  (let ((ref (cal::%cached (calendar :logic-nominals)
               (stack-atomic:make-atomic-reference :value (make-hash-table :test 'eql)))))
    (or (gethash year (stack-atomic:atomic-reference-value ref))
        (let ((nominals (loop for rule in (cal:calendar-rules calendar)
                              append (loop for nominal in (cal::rule-nominal-dates rule year)
                                           when (cal::rule-valid-at-p rule nominal)
                                             collect (cons rule nominal)))))
          (stack-atomic:atomic-reference-update
           ref (lambda (old)
                 (let ((new (make-hash-table :test 'eql :size (1+ (hash-table-count old)))))
                   (maphash (lambda (k v) (setf (gethash k new) v)) old)
                   (setf (gethash year new) nominals)
                   new)))
          nominals))))

(defun %nominal-facts (calendar lo hi)
  "NOMINAL and BRIDGED facts for the rules' dates in [LO, HI]."
  (let ((facts '()) (skipped '()))
    (loop with year0 = (dt:date-year (dt:date-from-rd lo))
          for y from year0 to (+ year0 2)
          do (loop for (rule . nominal) in (%year-nominals calendar y)
                   for rd = (dt:date-rd nominal)
                   when (and (<= lo rd hi) (not (member rule skipped :test #'eq)))
                     do (restart-case
                            (let ((name (or (cal:holiday-rule-name rule) "")))
                              (push (list 'nominal rd name
                                          (%checked-policy (%rule-policy calendar rule nominal) rule))
                                    facts)
                              (when (%checked-bridge rule)
                                (pushnew (list 'bridged name) facts :test #'equal)))
                          (skip-rule ()
                            :report "Leave this rule out of the logic facts."
                            (push rule skipped)))))
    facts))

;;; --- calendar-independent day facts, shared across calendars ---------------

(defvar *day-facts* (stack-atomic:make-atomic-reference :value '())
  "Alist (YEAR MONTHS . KEY) → the fact list of KEY over YEAR's window of
*WINDOW-MONTHS* MONTHS: DAY,
MONTH-START, or (WEEKDAY . W) for one weekday W. The lists are never
modified once published.")

(defun %build-day-facts (year key)
  (multiple-value-bind (lo hi) (year-window year)
    (loop for rd from lo to hi
          for date = (dt:date-from-rd rd)
          when (cond ((eq key 'day) t)
                     ((eq key 'month-start) (= 1 (dt:date-day date)))
                     (t (= (cdr key) (dt:date-day-of-week date))))
            collect (cond ((eq key 'day) (list 'day rd))
                          ((eq key 'month-start) (list 'month-start rd))
                          (t (list 'weekday rd (cdr key)))))))

(defun %day-facts (year key)
  (let ((k (list* year *window-months* key)))
    (or (cdr (assoc k (stack-atomic:atomic-reference-value *day-facts*) :test #'equal))
        (let ((facts (%build-day-facts year key)))
          (stack-atomic:atomic-reference-update
           *day-facts* (lambda (old) (acons k facts old)))
          facts))))

;;; --- module selection ------------------------------------------------------

(defun %pass-modules (calendar)
  "Modules of CALENDAR's whole-year pass; for one the shadow lacks, signal
UNSUPPORTED-OBSERVANCE (CONTINUE leaves it out)."
  (let ((pass (cal:calendar-observance-pass calendar)))
    (when pass
      (or (cdr (assoc pass *pass-modules*))
          (restart-case (error 'unsupported-observance :policy (list :observance-pass pass))
            (continue () :report "Leave the whole-year pass out." nil))))))

(defun calendar-rule-modules (calendar facts)
  "Rule module names CALENDAR needs, given its year FACTS."
  (let ((modules (list :core-precedence :nominal-observance)))
    (dolist (f facts)
      (case (first f)
        (nominal (dolist (m (cdr (assoc (fourth f) *policy-modules*)))
                   (pushnew m modules)))
        (bridged (pushnew :bridge-adjacent modules))))
    (when (cal::calendar-furikae-chain-p calendar)
      (pushnew :jp-shukujitsu modules)
      (pushnew :jp-furikae modules))
    (when (cal::calendar-sandwich-holidays-p calendar)
      ;; :JP-FURIKAE defines FURIKAE-NEXT-DAY, which 第3条第3項 excludes;
      ;; without the furikae eras it derives nothing.
      (pushnew :jp-shukujitsu modules)
      (pushnew :jp-furikae modules)
      (pushnew :jp-kokumin-no-kyujitsu modules))
    (dolist (m (%pass-modules calendar))
      (pushnew m modules))
    (nreverse modules)))

(defun modules-needs (modules)
  "Optional base relations MODULES read: a list of NEXT-DAY, YMD, MONTH-START
and (WEEKDAY . W) for each weekday W some module names."
  (let ((needs '()))
    (dolist (m modules needs)
      (dolist (r (rule-module-needs (find-rule-module m)))
        (if (consp r)
            (dolist (w (rest r)) (pushnew (cons 'weekday w) needs :test #'equal))
            (pushnew r needs))))))

;;; --- facts a pass module needs: eras and day names --------------------------

(defun %ymd-rd (spec)
  (and spec (dt:date-rd (apply #'dt:make-date spec))))

(defgeneric module-facts (module calendar lo hi nominals)
  (:documentation "Extra base facts MODULE needs for CALENDAR's window [LO, HI],
given the window's NOMINAL facts: eras and day names. Default: the module's
*STATUTE-ERAS*.")
  (:method (module calendar lo hi nominals)
    (declare (ignore calendar lo hi nominals))
    (loop for (key ymd) in (cdr (assoc module *statute-eras*))
          collect (list 'era key (%ymd-rd ymd)))))

(defun %name-labels (kind control nominals)
  (let ((out '()))
    (dolist (f nominals out)
      (let ((n (third f)))
        (unless (string= n "")
          (pushnew (list 'label kind n (format nil control n)) out :test #'equal))))))

(defmethod module-facts ((module (eql :hk-cap149)) calendar lo hi nominals)
  (declare (ignore calendar lo hi))
  (%name-labels :hk "The day following ~a" nominals))

(defmethod module-facts ((module (eql :tw-bujia)) calendar lo hi nominals)
  (append (call-next-method) (%name-labels :tw "補假 (~a)" nominals)))

(defmethod module-facts ((module (eql :vn-nghi-bu)) calendar lo hi nominals)
  (append (call-next-method) (%name-labels :vn "Nghỉ bù ~a" nominals)))

(defmethod module-facts ((module (eql :th-substitute)) calendar lo hi nominals)
  (declare (ignore lo hi))
  ;; Eras of the วันหยุดชดเชย rule, with the resolutions' dates (#93).
  (let ((facts '())
        (bank (eq (cal:calendar-observance-pass calendar) 'cal::th-bank-substitute-pass))
        (each nil) (one nil))
    (dolist (era cal::*th-substitute-eras*)
      (let ((from (%ymd-rd (getf era :from))))
        (case (getf era :rule)
          (:each (unless each (setf each from)))
          (:one-per-weekend (unless one (setf one from))))
        (push (list 'known :era from
                    (or (%ymd-rd (getf era :issued)) :unknown)
                    (or (%ymd-rd (getf era :published)) :unknown))
              facts)))
    (push (list 'era :th-each each) facts)
    (push (list 'era :th-one one) facts)
    ;; "Substitute for A and B": the names on each weekend, by date then name.
    (let ((weekends (make-hash-table)))
      (dolist (f nominals)
        (destructuring-bind (rd name) (list (second f) (third f))
          (let ((dow (dt:date-day-of-week (dt:date-from-rd rd))))
            (when (and (>= dow 6) (string/= name "")
                       (not (and bank (string= name cal::*th-mid-year-name*))))
              (push (cons rd name) (gethash (+ rd (- 7 dow)) weekends))))))
      (maphash (lambda (sunday hols)
                 (let ((names (remove-duplicates
                               (mapcar #'cdr (sort (copy-list hols)
                                                   (lambda (a b)
                                                     (or (< (car a) (car b))
                                                         (and (= (car a) (car b))
                                                              (string< (cdr a) (cdr b)))))))
                               :test #'string= :from-end t)))
                   (push (list 'label :th sunday (format nil "Substitute for ~{~a~^ and ~}" names))
                         facts)))
               weekends))
    facts))

;;; --- knowledge time of data rows (#93) ---------------------------------------

(defgeneric calendar-row-provenance (calendar)
  (:documentation "A function of (KIND RD) → (values ISSUED PUBLISHED), RDs of
the act and its publication, for CALENDAR's data rows (KIND :TRANSFER-TO,
:TRANSFER-FROM, :WORKING-OVERRIDE or :SUPPRESSED), or NIL when the loaded data
keeps no such dates. Used for (KNOWN KIND RD ISSUED PUBLISHED) facts.")
  (:method (calendar) (declare (ignore calendar)) nil)
  (:method ((calendar cal:rule-calendar))
    ;; Rows loaded by MAKE-PROCLAIMED-CALENDAR keep their dates.
    (let ((table (cal::%calendar-row-provenance calendar)))
      (when table
        (lambda (kind rd)
          (let ((row (gethash (cons kind rd) table)))
            (if row
                (values (%rd-or-nil (cal::proclaimed-row-issued row))
                        (%rd-or-nil (cal::proclaimed-row-published row)))
                (values nil nil))))))))

(defun %rd-or-nil (date) (and date (dt:date-rd date)))

(defun %th-provenance (blocks)
  "Provenance from data/th block rows (each row and block head has :ISSUED and
:PUBLISHED, possibly NIL)."
  (let ((table (make-hash-table :test 'equal)))
    (loop for (nil . plist) in blocks
          for head = (getf plist :block)
          do (dolist (row (getf plist :rows))
               (let ((kind (if (eq (getf row :kind) :suppressed) :suppressed :transfer-to))
                     (rd (%ymd-rd (getf row :date))))
                 (setf (gethash (cons kind rd) table)
                       (cons (%ymd-rd (or (getf row :issued) (getf head :issued)))
                             (%ymd-rd (or (getf row :published) (getf head :published))))))))
    (lambda (kind rd)
      (let ((e (gethash (cons kind rd) table)))
        (values (car e) (cdr e))))))

(defmethod calendar-row-provenance ((calendar cal::thailand-holidays-calendar))
  (%th-provenance (cal::th-government-blocks)))

(defmethod calendar-row-provenance ((calendar cal::thailand-bank-holidays-calendar))
  (%th-provenance (cal::th-bank-blocks)))

;;; --- the year's facts ---------------------------------------------------------

(defun calendar-year-facts (calendar year)
  "Base facts (a list of ground atoms) for CALENDAR's YEAR window, and as a
second value the rule module names they need."
  (multiple-value-bind (lo hi) (year-window year)
    (let* ((all (%nominal-facts calendar lo hi))
           (nominals (remove 'nominal all :key #'first :test-not #'eq))
           (modules (calendar-rule-modules calendar all))
           (needs (modules-needs modules))
           (facts (copy-list all))
           (label (cal:calendar-substitute-name calendar))
           (provenance (calendar-row-provenance calendar)))
      (flet ((in-window-p (date) (and date (<= lo (dt:date-rd date) hi)))
             (row (kind rd fact)
               (push fact facts)
               (when provenance
                 (multiple-value-bind (issued published) (funcall provenance kind rd)
                   (when (or issued published)
                     (push (list 'known kind rd (or issued :unknown) (or published :unknown))
                           facts))))))
        ;; Substitute labels, one per nominal name.
        (let ((names (remove-duplicates (mapcar #'third nominals) :test #'string=)))
          (dolist (n names)
            (push (list 'sub-label n (if (and label (string/= n "")) (format nil label n) n))
                  facts)))
        ;; The weekend in force on each day (#31 eras).
        (loop for rd from lo to hi
              for date = (dt:date-from-rd rd)
              do (when (member (dt:date-day-of-week date) (cal:weekend-days-on calendar date))
                   (push (list 'weekend-dow rd) facts)))
        (push (list 'window-start lo) facts)
        (dolist (wd (cal:calendar-working-days calendar))
          (let ((d (cal:calendar-working-day-date wd)))
            (when (in-window-p d)
              (row :working-override (dt:date-rd d) (list 'working-override (dt:date-rd d))))))
        (dolist (d (cal:calendar-suppressed-dates calendar))
          (when (in-window-p d)
            (row :suppressed (dt:date-rd d) (list 'suppressed (dt:date-rd d)))))
        (dolist (tr (cal:calendar-transfers calendar))
          (let ((to (cal:calendar-transfer-to tr))
                (from (cal:calendar-transfer-from tr)))
            (when (in-window-p to)
              (row :transfer-to (dt:date-rd to)
                   (list 'transfer-to (dt:date-rd to)
                         (or (cal:calendar-transfer-name tr) "перенос выходного"))))
            (when (in-window-p from)
              (row :transfer-from (dt:date-rd from) (list 'transfer-from (dt:date-rd from))))))
        ;; Calendar-level eras. A missing bound means "always"; a DATE bound
        ;; is honoured to the day.
        (when (cal::calendar-sandwich-holidays-p calendar)
          (push (list 'era :sandwich-from (%bound-rd (cal::calendar-sandwich-from calendar) 0))
                facts))
        (when (cal::calendar-furikae-chain-p calendar)
          (push (list 'era :furikae-from (%bound-rd (cal::calendar-furikae-from calendar) 0)) facts)
          (push (list 'era :furikae-chain-from
                      (%bound-rd (cal::calendar-furikae-chain-from calendar) 0))
                facts))
        (dolist (m modules)
          (setf facts (nconc (module-facts m calendar lo hi nominals) facts))))
      ;; Days a rule may step from: within two days of a nominal date or a
      ;; decree day. NEXT-DAY and YMD are built for those only.
      ;; MONDAY-NEAR: the Monday on or before and the Monday after each
      ;; nominal date (TO Cap. 8.11 s. 2 moves days up to four days away).
      (when (member 'monday-near needs)
        (dolist (f nominals)
          (let* ((rd (second f))
                 (dow (dt:date-day-of-week (dt:date-from-rd rd))))
            (pushnew (list 'monday-before rd (- rd (1- dow))) facts :test #'equal)
            (pushnew (list 'monday-after rd (+ rd (- 8 dow))) facts :test #'equal))))
      (when (or (member 'next-day needs) (member 'ymd needs))
        (let ((near (make-hash-table)))
          (dolist (f facts)
            (when (member (first f) '(nominal transfer-to))
              (loop for rd from (- (second f) 2) to (+ (second f) 2)
                    when (<= lo rd hi) do (setf (gethash rd near) t))))
          (when (member 'next-day needs)
            (maphash (lambda (rd v) (declare (ignore v))
                       (when (< rd hi) (push (list 'next-day rd (1+ rd)) facts)))
                     near))
          (when (member 'ymd needs)
            (dolist (f nominals)
              (let ((d (dt:date-from-rd (second f))))
                (pushnew (list 'ymd (second f) (dt:date-year d) (dt:date-month d) (dt:date-day d))
                         facts :test #'equal))))))
      ;; Calendar-independent day facts, shared (never modified).
      (dolist (k (cons 'day (remove-if-not (lambda (n) (or (consp n) (eq n 'month-start))) needs)))
        (setf facts (append (%day-facts year k) facts)))
      (values facts modules))))
