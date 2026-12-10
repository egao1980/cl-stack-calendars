(in-package #:cl-stack-calendars/logic/tests)

;;; Since 0.54.0 the protocol functions (CAL:HOLIDAY-P, …) read the logic
;;; engine. This suite compares the logic year models (LOGIC-HOLIDAY-P, …)
;;; with the old engine, so the protocol side runs under :LEGACY here.
(defvar *saved-engine* nil)
(setup (setf *saved-engine* cal:*calendar-engine* cal:*calendar-engine* :legacy))
(teardown (setf cal:*calendar-engine* *saved-engine*))

;;;; The shadow engine against the current engine, 2000-2040, for USFED (in
;;;; lieu), GBLO (exclusive substitutes), JP (振替休日 + 国民の休日) and RU
;;;; (ТК РФ ст. 112: registered with every decree, statute only, and each
;;;; year's decree alone), plus RU against the production calendar.
;;;;
;;;; Every difference is adjudicated below with its source. The test fails on
;;;; any difference that is not in the list, and on any listed one that went
;;;; away, so the list is the exact record of where the engines disagree.

;;; --- harness ---------------------------------------------------------------

(defun iso (date)
  (format nil "~4,'0d-~2,'0d-~2,'0d" (dt:date-year date) (dt:date-month date) (dt:date-day date)))

(defun day-diffs (calendar y0 y1)
  "Days in Y0..Y1 where HOLIDAY-P or BUSINESS-DAY-P differ between the engine
and the shadow: (ISO OLD-HOLIDAY-NAME NEW-HOLIDAY-NAME OLD-BUSINESS NEW-BUSINESS)."
  (loop for rd from (dt:date-rd (dt:make-date y0 1 1)) to (dt:date-rd (dt:make-date y1 12 31))
        for d = (dt:date-from-rd rd)
        for (oh on) = (multiple-value-list (cal:holiday-p calendar d))
        for (nh nn) = (multiple-value-list (logic-holiday-p calendar d))
        for ob = (and (cal:business-day-p calendar d) t)
        for nb = (and (logic-business-day-p calendar d) t)
        unless (and (eq (not oh) (not nh)) (eq ob nb))
          collect (list (iso d) (and oh (or on t)) (and nh (or nn t)) ob nb)))

(defun name-diffs (calendar y0 y1)
  "Holidays on the same date whose names differ: (ISO OLD NEW)."
  (let ((new (make-hash-table)))
    (dolist (o (logic-holidays-between calendar (dt:make-date y0 1 1) (dt:make-date y1 12 31)))
      (setf (gethash (dt:date-rd (cal:holiday-observance-date o)) new)
            (cal:holiday-observance-name o)))
    (loop for o in (cal:holidays-between calendar (dt:make-date y0 1 1) (dt:make-date y1 12 31))
          for rd = (dt:date-rd (cal:holiday-observance-date o))
          for n = (gethash rd new)
          when (and n (not (equal n (cal:holiday-observance-name o))))
            collect (list (iso (cal:holiday-observance-date o)) (cal:holiday-observance-name o) n))))

(defun ru-decree-diffs (y0 y1)
  "DAY-DIFFS of (RUSSIAN-HOLIDAYS-CALENDAR :YEAR Y) over Y alone, per year."
  (loop for y from y0 to y1
        append (day-diffs (cal:russian-holidays-calendar :year y) y y)))

(defun ru-statute ()
  "RU with no decree at all: ТК РФ ст. 112 alone."
  (make-instance 'cal::russian-holidays-calendar))

(defun report (label got expected)
  "OK when GOT equals EXPECTED; otherwise print GOT so it can be adjudicated."
  (unless (equal got expected)
    (format t "~&;; ~a: ~d differences~%~{;;   ~s~%~}" label (length got) got))
  (ok (equal got expected) label))

;;; --- adjudicated differences, 2000-2040 ------------------------------------

(defparameter *expected-day-diffs*
  '(("USFED" ())
    ("GBLO" ())
    ("JP" ())
    ("RU" ())
    ("RU statute" ())
    ("RU decree" ()))
  "Label → the exact DAY-DIFFS list.")

(defparameter *expected-name-diffs*
  '(("USFED" ())
    ("GBLO" ())
    ("JP" ()))
  "Code → the exact NAME-DIFFS list.")

(defun expected (label table)
  (second (assoc label table :test #'string=)))

(deftest registered-calendars-2000-2040
  (dolist (code '("USFED" "GBLO" "JP" "RU"))
    (report code (day-diffs (cal:find-calendar code) 2000 2040)
            (expected code *expected-day-diffs*))))

(deftest ru-statute-2000-2040
  (report "RU statute" (day-diffs (ru-statute) 2000 2040)
          (expected "RU statute" *expected-day-diffs*)))

(deftest ru-decree-calendars-2000-2040
  (report "RU decree" (ru-decree-diffs 2000 2040) (expected "RU decree" *expected-day-diffs*)))

(deftest names-2000-2040
  (dolist (code '("USFED" "GBLO" "JP"))
    (report (format nil "~a names" code) (name-diffs (cal:find-calendar code) 2000 2040)
            (expected code *expected-name-diffs*))))

;;; --- RU against the production calendar (2000-2027) -------------------------

(defparameter *ru-gold*
  (cal::read-data-form (cal::data-path "tests/ru-production-calendar-gold.sexp")))

(defun ru-gold-mismatches (calendar-for-year y0 y1)
  "(ISO KIND GOLD OURS) where the shadow engine disagrees with the gold codes
(W working day, R rest day, H holiday)."
  (loop for y from y0 to y1
        for cal = (funcall calendar-for-year y)
        for codes = (second (assoc y (getf *ru-gold* :years)))
        append (loop for i from 0 below (length codes)
                     for d = (dt:date-from-rd (+ (dt:date-rd (dt:make-date y 1 1)) i))
                     for code = (char codes i)
                     for gh = (char= code #\H)
                     for gb = (char= code #\W)
                     for h = (and (logic-holiday-p cal d) t)
                     for b = (and (logic-business-day-p cal d) t)
                     unless (eq gh h) collect (list (iso d) :holiday gh h)
                     unless (eq gb b) collect (list (iso d) :business gb b))))

(deftest ru-production-gold
  (report "RU vs gold" (ru-gold-mismatches (constantly (cal:find-calendar "RU")) 2000 2027) '())
  (report "RU :year vs gold"
          (ru-gold-mismatches (lambda (y) (cal:russian-holidays-calendar :year y)) 2000 2027)
          '()))

(deftest ru-decree-cancels-substitute
  ;; ТК РФ ст. 112 ч. 5 (#13): the decree's FROM is the holiday or its ч. 2 day.
  (let ((ru (cal:find-calendar "RU")))
    (dolist (ymd '((2013 2 25) (2014 2 24) (2019 2 25) (2025 2 24) (2025 3 10)))
      (let ((d (apply #'dt:make-date ymd)))
        (ok (not (logic-holiday-p ru d)) (format nil "~a is no holiday" ymd))
        (ok (logic-business-day-p ru d) (format nil "~a is a working day" ymd))))
    (dolist (ymd '((2013 5 10) (2014 11 3) (2019 5 10) (2025 5 8) (2025 6 13)))
      (ok (logic-holiday-p ru (apply #'dt:make-date ymd)) (format nil "~a is the decree's day off" ymd)))))

(deftest ru-january-block-from-2013
  ;; ФЗ № 35-ФЗ: before 2013 a January holiday on a weekend moved by ч. 2.
  (let ((statute (ru-statute)))
    (dolist (ymd '((2005 1 10) (2006 1 9) (2011 1 10) (2012 1 9)))
      (ok (logic-holiday-p statute (apply #'dt:make-date ymd)) (format nil "~a from ч. 2" ymd)))
    (ok (not (logic-holiday-p statute (dt:make-date 2022 1 10))) "2022: decree only")))

(deftest ru-2024-working-saturday
  (let ((ru (cal:russian-holidays-calendar :year 2024)))
    (ok (logic-business-day-p ru (dt:make-date 2024 4 27)) "Sat 27 Apr 2024 works by decree")
    (ok (logic-holiday-p ru (dt:make-date 2024 4 29)) "Mon 29 Apr 2024 is the day off")
    (ok (logic-holiday-p ru (dt:make-date 2024 12 31)) "31 Dec 2024 (from 7 Jan)")
    (ok (not (logic-business-day-p ru (dt:make-date 2024 1 6))) "a holiday beats the decree's FROM mark")))

;;; --- #27: order dependence ---------------------------------------------------

(cal:define-calendar probe-ab ()
  (:fixed "A" 5 1 :observed :ru-tk-112-transfer :authority "x")
  (:fixed "B" 5 2 :authority "x"))
(cal:define-calendar probe-ba ()
  (:fixed "B" 5 2 :authority "x")
  (:fixed "A" 5 1 :observed :ru-tk-112-transfer :authority "x"))
(cal:define-calendar probe-nearest ()
  (:fixed "Eve" 12 24 :authority "x")
  (:fixed "Xmas" 12 25 :observed :us-federal-in-lieu :authority "x"))
(cal:define-calendar probe-ny ()
  (:fixed "NYE" 12 31 :observed :uk-proclamation-substitute :authority "x")
  (:fixed "NY" 1 1 :observed :uk-proclamation-substitute :authority "x"))

(defun listing (calendar y0 m0 d0 y1 m1 d1)
  (mapcar (lambda (o) (list (iso (cal:holiday-observance-date o)) (cal:holiday-observance-name o)))
          (logic-holidays-between calendar (dt:make-date y0 m0 d0) (dt:make-date y1 m1 d1))))

(deftest ru-1994-may-3
  ;; #27: 1 May 1994 (Sunday) moves to the next working day; 2 May is a
  ;; holiday itself, so the substitute is 3 May. The engine agrees since 0.5.
  (let ((ru (cal:find-calendar "RU")))
    (ok (equal (listing ru 1994 4 30 1994 5 12)
               '(("1994-05-01" "Праздник Весны и Труда") ("1994-05-02" "Праздник Весны и Труда")
                 ("1994-05-03" "Праздник Весны и Труда") ("1994-05-09" "День Победы"))))
    (ok (cal:holiday-p ru (dt:make-date 1994 5 3)) "the engine has it too")))

(deftest substitutes-ignore-clause-order
  (let ((ab (listing (make-instance 'probe-ab) 2022 4 30 2022 5 6))
        (ba (listing (make-instance 'probe-ba) 2022 4 30 2022 5 6)))
    (ok (equal ab ba))
    (ok (equal ab '(("2022-05-01" "A") ("2022-05-02" "B") ("2022-05-03" "A"))))))

(deftest in-lieu-never-vanishes
  ;; Decided in phase 2 (docs/LOGIC-MIGRATION.md §4.1): 5 U.S.C. § 6103(b)(1)
  ;; names "the Friday immediately before" and no other day; EO 11582 § 3
  ;; covers Sundays only. So the in-lieu Friday is the holiday even when
  ;; another holiday is on it, and both names stay.
  (ok (equal (listing (make-instance 'probe-nearest) 2021 12 20 2021 12 31)
             '(("2021-12-24" "Eve; Xmas"))))
  (ok (not (logic-holiday-p (make-instance 'probe-nearest) (dt:make-date 2021 12 23)))
      "Thursday 23rd is no holiday")
  (let ((p (year-model-program (build-year-model (make-instance 'probe-nearest) 2021 :keep-program t))))
    (ok (lp:holds-p p (list 'cl-stack-calendars/logic::in-lieu-collision
                            (dt:date-rd (dt:make-date 2021 12 24)) "Xmas" "Eve"))
        "the collision is reported as a fact"))
  ;; The engine moves Xmas on to Thursday 23rd (no registered calendar has
  ;; such a collision in 1990-2050); it is the wrong side (#160).
  (format t "~&;; engine, probe-nearest 2021-12-23: ~s~%"
          (multiple-value-list (cal:holiday-p (make-instance 'probe-nearest) (dt:make-date 2021 12 23)))))

(deftest substitutes-cross-new-year
  (ok (equal (listing (make-instance 'probe-ny) 2022 12 28 2023 1 6)
             '(("2023-01-02" "NYE") ("2023-01-03" "NY")))))

;;; --- phase 2: every policy and pass ---------------------------------------

(defparameter *phase-2-codes*
  '("AU" "KZ" "BG" "LV" "SN" "ZA" "KE" "ZW" "ZM" "SG" "MW" "HK" "KR" "MY" "MY-KUL"
    "TH" "TH-BANK" "TW" "VN" "NYSE rules" "CME rules" "CME-GRAINS rules" "IFEU rules"
    "XSES rules" "XDUB rules" "XTSE rules")
  "One calendar per statute module, pass and exchange atom of phase 2.")

(deftest phase-2-modules-2015-2030
  ;; Each new module against the engine over 16 years (the full 1990-2050
  ;; sweep is opt-in). No calendar may signal UNSUPPORTED-OBSERVANCE.
  (let ((entries (registered-rule-calendars)))
    (dolist (code *phase-2-codes*)
      (let ((c (funcall (cdr (assoc code entries :test #'string=)) 2015)))
        (report code
                (handler-case (fast-day-diffs c 2015 2030)
                  (unsupported-observance (e) (list :unsupported (unsupported-observance-policy e))))
                '())))))

(deftest statute-probes
  (flet ((h (code y m d) (logic-holiday-p (cal:find-calendar code) (dt:make-date y m d))))
    ;; 규정 제3조 (제33448호): 어린이날 and 부처님오신날 on Mon 5 May 2025 → one day, 6 May.
    (ok (equal (multiple-value-list (h "KR" 2025 5 6)) '(t "대체공휴일")) "KR 2025-05-06")
    (ok (not (h "KR" 2025 5 7)) "KR 2025-05-07: one day for the second holiday only")
    ;; 紀念日及節日實施辦法 第5條: 兒童節 Fri 3 April 2020, 民族掃墓節 Sat 4 April → 補假 Thu 2 April.
    (ok (h "TW" 2020 4 3) "TW 2020-04-03 兒童節")
    (ok (equal (nth-value 1 (h "TW" 2020 4 2)) "補假 (民族掃墓節)") "TW 2020-04-02 補假")
    ;; Act 369 s. 3: Sunday 31 Dec 2006 → 1 Jan is New Year's Day → 2 Jan 2007 (#159).
    (ok (h "MY-KUL" 2007 1 2) "MY-KUL 2007-01-02 (adjudicated, engine wrong)")
    ;; 祝日法 第3条第3項 (昭和60年法律第103号): a 振替休日 is no 国民の休日 before 2007.
    (ok (equal (multiple-value-list (h "JP" 1992 5 4)) '(t "振替休日")) "JP 1992-05-04")
    (ok (equal (multiple-value-list (h "JP" 2009 9 22)) '(t "国民の休日")) "JP 2009-09-22"))
  ;; NYSE Rule 7.2: Saturday 1 Jan 2022 leaves Friday 31 Dec 2021 open.
  (let ((nyse (cal::exchange-calendar-rules (cal:find-calendar "NYSE"))))
    (ok (not (logic-holiday-p nyse (dt:make-date 2021 12 31))) "NYSE 2021-12-31 open")
    (ok (logic-holiday-p nyse (dt:make-date 2021 12 24)) "NYSE 2021-12-24 closed (Christmas Sat)")))

(cal:define-calendar probe-bridge ()
  (:fixed "B" 5 2 :bridge :adjacent :authority "x"))

(deftest bridge-adjacent
  ;; No registered calendar has a bridge; the module keeps parity anyway.
  (let ((c (make-instance 'probe-bridge)))
    (ok (equal (listing c 2023 4 28 2023 5 5) '(("2023-05-01" "B") ("2023-05-02" "B")))
        "Tue 2 May 2023 bridges Mon 1 May")
    (ok (equal (listing c 2024 4 28 2024 5 5) '(("2024-05-02" "B") ("2024-05-03" "B")))
        "Thu 2 May 2024 bridges Fri 3 May")
    (ok (null (fast-day-diffs c 2015 2030)) "engine agrees")))

;;; --- #93: knowledge time on data facts -----------------------------------

(deftest decree-facts-carry-issued-and-published
  ;; data/th rows carry :issued and :published; the year facts keep them as
  ;; (KNOWN KIND RD ISSUED PUBLISHED) for a later :as-known-on (#93).
  (let* ((facts (calendar-year-facts (cal:find-calendar "TH") 2024))
         (known (remove 'cl-stack-calendars/logic::known facts :key #'first :test-not #'eq)))
    (ok (find :transfer-to known :key #'second) "TH 2024: a decree day off with its dates")
    (ok (every (lambda (k) (or (integerp (fourth k)) (eq (fourth k) :unknown))) known))
    (ok (find :era known :key #'second) "the substitute-rule eras with the resolutions' dates")))

;;; --- #29: composite precedence --------------------------------------------

(deftest composite-keeps-working-days
  (let ((ru (cal:russian-holidays-calendar :year 2024))
        (sat (dt:make-date 2024 4 27)))
    (ok (logic-composite-business-day-p (list ru) :union sat))
    (ok (eq (and (cal:business-day-p (cal:make-composite-calendar (list ru)) sat) t)
            (and (logic-composite-business-day-p (list ru) :union sat) t))
        "the engine's composite agrees (#29 fixed in place)")
    (ok (not (logic-composite-business-day-p (list ru (cal:weekend-only-calendar)) :union sat))
        "union: a constituent that rests on Saturday closes it")
    (ok (logic-composite-business-day-p (list ru (cal:weekend-only-calendar)) :intersection sat))
    (ok (not (logic-composite-holiday-p '() :intersection (dt:make-date 2024 3 5)))
        "empty intersection: no holidays")))

;;; --- explanations ------------------------------------------------------------

(deftest proofs-cite-statutes
  (let* ((e (first (logic-explain-holiday (cal:find-calendar "RU") (dt:make-date 1994 5 3))))
         (authorities (third e)))
    (ok (typep (second e) 'lp:proof))
    (ok (find-if (lambda (a) (search "ст. 112 ч. 2" a)) authorities))
    (format t "~&;; proof height for RU 1994-05-03: ~d~%" (lp:proof-height (second e))))
  (let ((e (first (logic-explain-holiday (cal:find-calendar "RU") (dt:make-date 1994 5 3) :depth 3))))
    (format t "~&;; proof height with :depth 3: ~d~%" (lp:proof-height (second e)))
    (ok (< (lp:proof-height (second e)) 10) ":depth cuts the queue walk")
    (ok (find-if (lambda (a) (search "ст. 112 ч. 2" a)) (third e)) "authorities from the whole proof"))
  (let ((e (first (logic-explain-holiday (cal:find-calendar "JP") (dt:make-date 2020 5 6)))))
    (ok (equal (first e) "振替休日"))
    (ok (find-if (lambda (a) (search "第3条第2項" a)) (third e))))
  (let* ((ru (cal:russian-holidays-calendar :year 2019))
         (p (year-model-program (build-year-model ru 2019 :keep-program t))))
    (ok (typep (lp:explain p (list 'cl-stack-calendars/logic::holiday
                                   (dt:date-rd (dt:make-date 2019 2 25)) "День защитника Отечества"))
               'lp:why-not)
        "why 2019-02-25 is not a holiday: the decree moved it (ч. 5)")))

;;; --- cache -----------------------------------------------------------------

(deftest cache-follows-the-calendar
  (let ((c (make-instance 'probe-ab)))
    (ok (logic-holiday-p c (dt:make-date 2022 5 3)))
    (setf (cal:calendar-rules c) (list (second (cal:calendar-rules c))))
    (ok (not (logic-holiday-p c (dt:make-date 2022 5 3))) "SETF of the rules drops the year models")))

;;; --- performance -----------------------------------------------------------

(defun seconds (thunk)
  (let ((t0 (get-internal-real-time)))
    (funcall thunk)
    (/ (- (get-internal-real-time) t0) (float internal-time-units-per-second))))

(deftest year-models-are-cheap
  (dolist (code '("USFED" "GBLO" "JP" "RU"))
    (let ((c (cal:find-calendar code)))
      (clear-logic-cache c)
      (let ((s (seconds (lambda () (logic-holidays-between c (dt:make-date 2000 1 1) (dt:make-date 2040 12 31))))))
        (format t "~&;; ~a: 41 year models + listing in ~,1f ms~%" code (* 1000 s))
        (ok (< s 10.0) code)))))

;;; --- full sweep (opt-in) --------------------------------------------------

(defun old-year-holidays (calendar year)
  "RD → name as the engine's HOLIDAY-P sees YEAR (the year maps of YEAR-1,
YEAR and YEAR+1, suppressed dates removed), built 3 times instead of 3 × 365."
  (let ((h (make-hash-table))
        (lo (dt:date-rd (dt:make-date year 1 1)))
        (hi (dt:date-rd (dt:make-date year 12 31))))
    (dolist (y (list (1+ year) year (1- year)) h)
      (maphash (lambda (rd name)
                 (when (and (<= lo rd hi)
                            (not (cal::%suppressed-date-p calendar (dt:date-from-rd rd))))
                   (setf (gethash rd h) name)))
               (cal::%rule-calendar-year-map calendar y)))))

(defun fast-day-diffs (calendar y0 y1)
  "DAY-DIFFS through OLD-YEAR-HOLIDAYS and the year models directly."
  (loop for y from y0 to y1
        for old = (old-year-holidays calendar y)
        for m = (calendar-year-model calendar y)
        append (loop for rd from (dt:date-rd (dt:make-date y 1 1)) to (dt:date-rd (dt:make-date y 12 31))
                     for d = (dt:date-from-rd rd)
                     for on = (gethash rd old)
                     for nn = (gethash rd (year-model-holidays m))
                     for ob = (and (not on) (not (cal:weekend-day-p calendar d)))
                     for nb = (and (gethash rd (year-model-business m)) t)
                     unless (and (eq (not on) (not nn)) (eq ob nb))
                       collect (list (iso d) on nn ob nb))))

(defun old-name (name)
  "The engine's year-map value as HOLIDAY-P names it: NIL for T."
  (if (eq name t) nil name))

(defun fast-name-diffs (calendar y0 y1)
  "Days in Y0..Y1 that both engines call a holiday under different names:
(ISO OLD NEW), NEW as LOGIC-HOLIDAY-P names it."
  (loop for y from y0 to y1
        for old = (old-year-holidays calendar y)
        append (loop for rd from (dt:date-rd (dt:make-date y 1 1)) to (dt:date-rd (dt:make-date y 12 31))
                     for d = (dt:date-from-rd rd)
                     for on = (gethash rd old)
                     when on
                       append (multiple-value-bind (nh nn) (logic-holiday-p calendar d)
                                (when (and nh (not (equal (old-name on) nn)))
                                  (list (list (iso d) (old-name on) nn)))))))

(defun calendar-features (calendar y0 y1)
  "What CALENDAR uses over Y0..Y1, for the phase 2 inventory: statute
OBSERVED keywords, :BRIDGE modes, the whole-year pass, 第3条 flags, decree
data, and :LIST-NOMINALS when a rule has several nominal dates in a year."
  (let ((out '()))
    (dolist (r (cal:calendar-rules calendar))
      (let ((o (cal::rule-observed r)) (b (cal::rule-bridge r)))
        (when o (pushnew o out))
        (when b (pushnew (list :bridge b) out :test #'equal))
        (when (loop for y from y0 to y1 thereis (cdr (cal::rule-nominal-dates r y)))
          (pushnew :list-nominals out))))
    (let ((pass (cal:calendar-observance-pass calendar)))
      (when pass (push (list :pass pass) out)))
    (when (cal::calendar-sandwich-holidays-p calendar) (push :sandwich out))
    (when (cal::calendar-furikae-chain-p calendar) (push :furikae-chain out))
    (when (cal:calendar-transfers calendar) (push :transfers out))
    (when (cal:calendar-working-days calendar) (push :working-days out))
    (when (cal:calendar-suppressed-dates calendar) (push :suppressed out))
    (when (cal::calendar-weekend-eras calendar) (push :weekend-eras out))
    (nreverse out)))

(defun print-features (entries y0 y1 &key (stream *standard-output*))
  (dolist (e entries)
    (format stream "~&;; features ~a | ~s~%" (car e)
            (calendar-features (funcall (cdr e) y1) y0 y1))))

;;; Sweep entries: (LABEL . CALENDAR-FOR-YEAR), a function of the year.

(defun registered-rule-calendars ()
  "Entries for every registered RULE-CALENDAR and for the rule calendars
inside registered exchange calendars (\"XNYS rules\"), by label."
  (sort (loop for code in (cal:list-registered-calendars)
              for c = (cal:find-calendar code :errorp nil)
              when (typep c 'cal::rule-calendar)
                collect (cons code (constantly c))
              when (and (typep c 'cal::exchange-holiday-calendar)
                        (cal::exchange-calendar-rules c))
                collect (cons (format nil "~a rules" code)
                              (constantly (cal::exchange-calendar-rules c))))
        #'string< :key #'car))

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
    "malawi-holidays-calendar" "madagascar-holidays-calendar")
  "Every starter constructor that takes :YEAR (that year's decree data only).")

(defun per-year-entries ()
  "Entries (\"name :year\" . (lambda (y) (name :year y))) for *PER-YEAR-CONSTRUCTORS*."
  (loop for name in *per-year-constructors*
        for f = (find-symbol (string-upcase name) '#:cl-stack-calendars)
        when (and f (fboundp f))
          collect (let ((f f)) (cons (format nil "~a :year" name)
                                     (lambda (y) (funcall f :year y))))))

(defun sweep (entries y0 y1 &key (stream *standard-output*))
  "FAST-DAY-DIFFS over Y0..Y1 for each entry (LABEL . CALENDAR-FOR-YEAR). A
per-year entry is compared on its own year only. Every UNSUPPORTED-OBSERVANCE
is recorded and answered with CONTINUE. Prints one line per entry with a
difference or an unsupported feature, then a summary. Returns two values:
((LABEL ISO OLD NEW OLD-BUSINESS NEW-BUSINESS) …) for every differing day,
and ((LABEL . POLICIES) …) for the entries that signalled."
  (let ((multi 0) (multi-cals 0) (t-old 0.0) (t-new 0.0) (rows '()) (unsupported-rows '())
        (name-rows '()))
    (dolist (entry entries)
      (destructuring-bind (label . cal-for) entry
        (let* ((unsupported '())
               (here 0)
               (diffs
                 (handler-bind ((unsupported-observance
                                  (lambda (e)
                                    (pushnew (unsupported-observance-policy e) unsupported
                                             :test #'equal)
                                    (continue))))
                   (loop for y from y0 to y1
                         for c = (funcall cal-for y)
                         do (clear-logic-cache c)
                            (incf t-new (seconds (lambda () (calendar-year-model c y))))
                            (incf t-old (seconds (lambda () (old-year-holidays c y))))
                            (maphash (lambda (rd names)
                                       (declare (ignore rd))
                                       (when (cdr names) (incf here)))
                                     (year-model-holidays (calendar-year-model c y)))
                         append (fast-day-diffs c y y)
                         do (dolist (n (fast-name-diffs c y y))
                              (push (cons label n) name-rows))))))
          (when (plusp here) (incf multi-cals) (incf multi here))
          (when (or diffs unsupported)
            (format stream "~&;; ~a | ~d | ~s~%~{;;    ~s~%~}" label (length diffs) unsupported diffs))
          (when unsupported (push (cons label unsupported) unsupported-rows))
          (dolist (d diffs) (push (cons label d) rows)))))
    (format stream "~&;; sweep ~d-~d: ~d calendars, ~d differ (~d days); ~d days keep several names in ~d calendars; ~
year models ~,1f s (logic) vs ~,1f s (engine, 3 maps per year)~%"
            y0 y1 (length entries)
            (length (remove-duplicates (mapcar #'first rows) :test #'string=))
            (length rows) multi multi-cals t-new t-old)
    (let ((*print-right-margin* most-positive-fixnum))
      (format stream "~&;; names: ~d days in ~d calendars~%~{;;    ~s~%~}"
              (length name-rows) (length (remove-duplicates (mapcar #'first name-rows) :test #'string=))
              (reverse name-rows)))
    (values (nreverse rows) (nreverse unsupported-rows) (nreverse name-rows))))

(defun composite-diffs (composite y0 y1)
  "Days in Y0..Y1 where the registered COMPOSITE and COMPOSITE-YEAR-MODEL
differ on holiday or business status: (ISO OLD-H NEW-H OLD-B NEW-B)."
  (loop for y from y0 to y1
        for m = (composite-year-model (cal::composite-calendar-calendars composite)
                                      (cal::composite-calendar-mode composite) y)
        append (loop for rd from (dt:date-rd (dt:make-date y 1 1)) to (dt:date-rd (dt:make-date y 12 31))
                     for d = (dt:date-from-rd rd)
                     for oh = (and (cal:holiday-p composite d) t)
                     for nh = (and (gethash rd (year-model-holidays m)) t)
                     for ob = (and (cal:business-day-p composite d) t)
                     for nb = (and (gethash rd (year-model-business m)) t)
                     unless (and (eq oh nh) (eq ob nb))
                       collect (list (iso d) oh nh ob nb))))

(defun sweep-composites (y0 y1 &key (stream *standard-output*))
  "COMPOSITE-DIFFS for every registered COMPOSITE-CALENDAR: ((CODE COUNT) …)."
  (with-unsupported-as-nominal
    (loop for code in (sort (cal:list-registered-calendars) #'string<)
          for c = (cal:find-calendar code :errorp nil)
          when (typep c 'cal::composite-calendar)
            collect (let ((diffs (composite-diffs c y0 y1)))
                      (format stream "~&;; composite ~a (~(~a~), ~d constituents) | ~d | ~s~%"
                              code (cal::composite-calendar-mode c)
                              (length (cal::composite-calendar-calendars c))
                              (length diffs) (subseq diffs 0 (min 2 (length diffs))))
                      (list code (length diffs))))))

(defparameter *adjudicated-file*
  (asdf:system-relative-pathname "cl-stack-calendars" "tests/logic/adjudicated-differences.sexp"))

(defparameter *adjudicated-names-file*
  (asdf:system-relative-pathname "cl-stack-calendars" "tests/logic/adjudicated-name-differences.sexp"))

(defun adjudicated-days (&optional (file *adjudicated-file*))
  "(LABEL ISO) of every entry in FILE (tests/logic/adjudicated-differences.sexp)."
  (with-open-file (in file :external-format :utf-8)
    (let ((*read-eval* nil) (*package* (find-package '#:cl-stack-calendars/logic/tests)))
      (loop for e in (read in)
            collect (list (getf e :calendar) (getf e :date))))))

(defun sweep-days (rows)
  (sort (mapcar (lambda (r) (list (first r) (second r))) rows)
        (lambda (a b) (or (string< (first a) (first b))
                          (and (string= (first a) (first b)) (string< (second a) (second b)))))))

(deftest sweep-all-registered-1990-2050
  ;; Every registered RULE-CALENDAR (and exchange rule set), 1990-2050, then
  ;; every per-year constructor on each year, then the composites. The day
  ;; differences must be exactly the adjudicated list (a new or a vanished
  ;; difference fails), and no calendar may signal UNSUPPORTED-OBSERVANCE.
  ;; Opt-in: about 40 s.
  (if (uiop:getenv "CAL_LOGIC_SWEEP")
      (multiple-value-bind (rows unsupported names)
          (progn (print-features (registered-rule-calendars) 1990 2050)
                 (sweep (registered-rule-calendars) 1990 2050))
        (multiple-value-bind (per-year per-year-unsupported per-year-names)
            (sweep (per-year-entries) 1990 2050)
          (let ((got (sweep-days (append rows per-year)))
                (want (sweep-days (adjudicated-days))))
            (report "day differences = adjudicated list" got want))
          (report "name differences = adjudicated list"
                  (sweep-days (append names per-year-names))
                  (sweep-days (adjudicated-days *adjudicated-names-file*)))
          (report "registered: unsupported-observance" unsupported '())
          (report "per-year: unsupported-observance" per-year-unsupported '())
          (report "composites" (remove 0 (sweep-composites 1990 2050) :key #'second) '())))
      (skip "set CAL_LOGIC_SWEEP=1 for the 1990-2050 sweep of every registered calendar")))

;;; --- the frozen oracle (#150 phase 5) --------------------------------------
;;;
;;; tests/logic/legacy-oracle.sexp: the old engine's answers for every sweep
;;; entry and composite, 1990-2050, written by scripts/freeze-legacy-oracle.lisp
;;; from 0.55.0 (and checked equal to the live old engine there). Since 0.56.0
;;; the old engine is gone and this file is what the logic engine is compared
;;; with; the same two adjudicated files apply.

(defparameter *oracle-file*
  (asdf:system-relative-pathname "cl-stack-calendars" "tests/logic/legacy-oracle.sexp"))

(defun read-oracle (&optional (file *oracle-file*))
  "((LABEL :NAMES … :YEARS …) …), :SAME-AS expanded."
  (let ((entries (with-open-file (in file :external-format :utf-8)
                   (with-standard-io-syntax
                     (let ((*read-eval* nil)
                           (*package* (find-package '#:cl-stack-calendars/logic/tests)))
                       (getf (read in) :entries))))))
    (mapcar (lambda (e)
              (let ((same (getf (rest e) :same-as)))
                (if same
                    (cons (first e) (rest (find same entries :key #'first :test #'string=)))
                    e)))
            entries)))

(defun label-suffix-p (label suffix)
  (let ((n (length label)) (k (length suffix)))
    (and (> n k) (string= suffix label :start2 (- n k)))))

(defun oracle-calendar (label year)
  "The calendar LABEL names (see scripts/freeze-legacy-oracle.lisp) for YEAR."
  (cond ((label-suffix-p label " :year")
         (funcall (find-symbol (string-upcase (subseq label 0 (- (length label) 6)))
                               '#:cl-stack-calendars)
                  :year year))
        ((label-suffix-p label " rules")
         (cal::exchange-calendar-rules (cal:find-calendar (subseq label 0 (- (length label) 6)))))
        ((and (> (length label) 10) (string= "composite " label :end2 10))
         (cal:find-calendar (subseq label 10)))
        (t (cal:find-calendar label))))

(defun spec-weekend-p (calendar date)
  "DATE is a weekend day under CALENDAR's weekend spec, decrees aside."
  (let ((days (and (not (typep calendar 'cal::composite-calendar))
                   (cal:calendar-weekend-days calendar))))
    (if days (cal::weekendp date days) (cal:weekend-day-p calendar date))))

(defun logic-year (calendar year)
  "The year model the sweep compares: a composite's, else CALENDAR's."
  (if (typep calendar 'cal::composite-calendar)
      (composite-year-model (cal::composite-calendar-calendars calendar)
                            (cal::composite-calendar-mode calendar) year)
      (calendar-year-model calendar year)))

(defun oracle-diffs (label names years)
  "Day and name differences of LABEL's logic year models against the frozen
answers: two values, ((LABEL ISO OLD NEW OLD-B NEW-B) …) and ((LABEL ISO OLD NEW) …)."
  (let ((days '()) (renamed '()))
    (dolist (row years)
      (destructuring-bind (year holidays odd) row
        (let* ((c (oracle-calendar label year))
               (m (logic-year c year))
               (old (make-hash-table)))
          (loop for (doy i) on holidays by #'cddr
                do (setf (gethash doy old) (or (svref names i) t)))
          (loop for rd from (dt:date-rd (dt:make-date year 1 1)) to (dt:date-rd (dt:make-date year 12 31))
                for doy from 1
                for d = (dt:date-from-rd rd)
                for on = (gethash doy old)
                for nnames = (gethash rd (year-model-holidays m))
                for nn = (and nnames (let ((v (cl-stack-calendars/logic::%names-value nnames)))
                                       (if (equal v "") t v)))
                for default = (and (not on) (not (spec-weekend-p c d)))
                for ob = (if (member doy odd) (not default) default)
                for nb = (and (gethash rd (year-model-business m)) t)
                do (cond ((not (and (eq (not on) (not nn)) (eq ob nb)))
                          (push (list label (iso d) on nn ob nb) days))
                         ((and on (not (equal (old-name on) (old-name nn))))
                          (push (list label (iso d) (old-name on) (old-name nn)) renamed)))))))
    (values (nreverse days) (nreverse renamed))))

(defun sweep-against-oracle (&key (stream *standard-output*))
  "ORACLE-DIFFS for every entry of the frozen oracle: two values, the day rows
and the name rows. Prints one line per entry with a day difference."
  (let ((days '()) (renamed '()))
    (with-unsupported-as-nominal
      (dolist (e (read-oracle))
        (destructuring-bind (label &key names years &allow-other-keys) e
          (multiple-value-bind (d n) (oracle-diffs label names years)
            (when d
              (format stream "~&;; oracle ~a | ~d~%~{;;    ~s~%~}" label (length d) d))
            (setf days (append days d) renamed (append renamed n))))))
    (format stream "~&;; oracle sweep: ~d entries, ~d day and ~d name differences~%"
            (length (read-oracle)) (length days) (length renamed))
    (values days renamed)))

(deftest sweep-against-frozen-oracle
  ;; The logic engine against the frozen old engine: the day and name
  ;; differences must be exactly the adjudicated lists, and the composites
  ;; must agree. Opt-in (CAL_LOGIC_SWEEP=1): about 20 s.
  (if (uiop:getenv "CAL_LOGIC_SWEEP")
      (multiple-value-bind (days names) (sweep-against-oracle)
        (let ((composite (remove-if-not (lambda (r) (string= "composite " (first r) :end2 (min 10 (length (first r)))))
                                        days)))
          (report "oracle: composites agree" composite '())
          (report "oracle: day differences = adjudicated list"
                  (sweep-days (set-difference days composite))
                  (sweep-days (adjudicated-days)))
          (report "oracle: name differences = adjudicated list"
                  (sweep-days (remove-if (lambda (r) (string= "composite " (first r) :end2 (min 10 (length (first r)))))
                                         names))
                  (sweep-days (adjudicated-days *adjudicated-names-file*)))))
      (skip "set CAL_LOGIC_SWEEP=1 for the sweep against the frozen oracle")))

;;; --- §8 window edge: widening the fact window changes no year model ----------

(defun model-signature (model)
  "YEAR-MODEL's holiday names and business days, sorted, for EQUAL."
  (flet ((alist (table)
           (sort (loop for k being the hash-keys of table using (hash-value v) collect (cons k v))
                 #'< :key #'car)))
    (list (alist (year-model-holidays model)) (alist (year-model-business model)))))

(defun window-edge-failures (entries y0 y1 months)
  "(LABEL YEAR) where CALENDAR's year model under a window of MONTHS months
differs from the default one."
  (with-unsupported-as-nominal
    (loop for (label . cal-for) in entries
          append (loop for y from y0 to y1
                       for c = (funcall cal-for y)
                       unless (equal (model-signature (build-year-model c y))
                                     (let ((*window-months* months))
                                       (model-signature (build-year-model c y))))
                         collect (list label y)))))

(defparameter *window-edge-codes*
  '("USFED" "GBLO" "JP" "RU" "KR" "MY-KUL" "TH" "TW" "VN" "HK" "CN" "AU" "NYSE rules")
  "Calendars whose substitutes, passes or decrees reach across New Year.")

(deftest window-edge
  ;; docs/LOGIC-MIGRATION.md §8: a substitute chain that starts before the
  ;; window is not seen. Property: a window of 3 months on each side (6 with
  ;; CAL_LOGIC_SWEEP=1, every registered calendar, 1990-2050) gives the same
  ;; year model as the default 1 month.
  (let ((entries (registered-rule-calendars)))
    (report "window edge, 3 months, 2000-2030"
            (window-edge-failures
             (mapcar (lambda (code) (assoc code entries :test #'string=)) *window-edge-codes*)
             2000 2030 3)
            '())
    (when (uiop:getenv "CAL_LOGIC_SWEEP")
      (report "window edge, 6 months, every registered calendar, 1990-2050"
              (window-edge-failures entries 1990 2050 6)
              '()))))

;;; Cold and warm timings of both engines through the protocol (phase 4
;;; report, docs/LOGIC-MIGRATION.md §5). Printed, not asserted.

(defun clear-engine-caches (calendar)
  "Drop CALENDAR's year maps and year models (an exchange's rule set's too)."
  (cal:clear-calendar-cache calendar)
  (when (typep calendar 'cal::exchange-holiday-calendar)
    (let ((r (cal::exchange-calendar-rules calendar)))
      (when r (cal:clear-calendar-cache r)))))

(defun engine-timings (calendar engine)
  "(COLD WARM): seconds for HOLIDAYS-BETWEEN 2000-2040 from empty caches, and
for 14,975 BUSINESS-DAY-P calls after it, under ENGINE."
  (let ((cal:*calendar-engine* engine)
        (a (dt:make-date 2000 1 1)) (b (dt:make-date 2040 12 31)))
    (cal:holiday-p calendar (dt:make-date 2005 6 1)) ; shared rule program built
    (clear-engine-caches calendar)
    (list (seconds (lambda () (cal:holidays-between calendar a b)))
          (seconds (lambda ()
                     (loop for rd from (dt:date-rd a) to (dt:date-rd b)
                           do (cal:business-day-p calendar (dt:date-from-rd rd))))))))

(deftest performance-numbers
  (if (uiop:getenv "CAL_LOGIC_SWEEP")
      (dolist (code '("KR" "CN" "JP" "RU" "TH" "USFED" "NYSE"))
        (let* ((c (cal:find-calendar code))
               (old (engine-timings c :legacy))
               (new (engine-timings c :logic)))
          (format t "~&;; perf ~a: holidays-between 2000-2040 cold legacy ~,3f s, logic ~,3f s (~,1fx); ~
14975 business-day-p warm legacy ~,1f ms, logic ~,1f ms~%"
                  code (first old) (first new) (/ (first new) (max (first old) 1e-6))
                  (* 1000 (second old)) (* 1000 (second new)))
          (ok t code)))
      (skip "set CAL_LOGIC_SWEEP=1")))

;;; --- date-list kinds (0.55.0): corpus, normative :TYPES, exchanges ----------
;;;
;;; Every corpus code over its coverage and two years on each side, every
;;; normative code with :TYPES (:BANK) (corpus rows on the starter's weekend),
;;; and every exchange calendar, 1990-2050: the logic year model against the
;;; old Lisp lookup. Exchanges compare with the old lookup run over the same
;;; logic answers of their rule sets and bases, so only the joining is
;;; tested (the rule calendars have their own sweep above). Zero differences.

(defun list-answers (calendar date)
  (flet ((try (thunk) (handler-case (funcall thunk) (cal:calendar-out-of-range () :oor))))
    (list (try (lambda () (multiple-value-list (cal:holiday-p calendar date))))
          (try (lambda () (and (cal:business-day-p calendar date) t)))
          (and (cal:weekend-day-p calendar date) t)
          (try (lambda () (mapcar (lambda (o) (list (cal:holiday-observance-name o)
                                                    (cal:holiday-observance-type o)))
                                  (cal:holiday-info calendar date)))))))

(defun list-kind-diffs (calendar y0 y1)
  (loop for rd from (dt:date-rd (dt:make-date y0 1 1)) to (dt:date-rd (dt:make-date y1 12 31))
        for d = (dt:date-from-rd rd)
        for new = (let ((cal:*calendar-engine* :logic)) (list-answers calendar d))
        for old = (let ((cal:*calendar-engine* :legacy)) (list-answers calendar d))
        unless (equal new old) collect (list (iso d) old new)))

(defun old-exchange-answers (c d)
  (let ((cal:*calendar-engine* :logic))
    (flet ((try (thunk) (handler-case (funcall thunk) (cal:calendar-out-of-range () :oor))))
      (let* ((hol (try (lambda ()
                         (multiple-value-list
                          (cal::call-with-coverage
                           c d (cal:calendar-strict-p c)
                           (lambda () (cal::%legacy-exchange-holiday-p c d)))))))
             (weekend (and (not (cal:exchange-calendar-opened-p c d))
                           (member (dt:date-day-of-week d) (cal:weekend-days-on c d)) t)))
        (list hol (cond (weekend nil) ((eq hol :oor) :oor) (t (not (first hol)))) weekend)))))

(defun new-exchange-answers (c d)
  (let ((cal:*calendar-engine* :logic))
    (flet ((try (thunk) (handler-case (funcall thunk) (cal:calendar-out-of-range () :oor))))
      (list (try (lambda () (multiple-value-list (cal:holiday-p c d))))
            (try (lambda () (and (cal:business-day-p c d) t)))
            (and (cal:weekend-day-p c d) t)))))

(defun sweep-list-kinds ()
  "(LABEL DIFFERENCE-COUNT FIRST) for every list-kind calendar that differs."
  (let ((out '()))
    (flet ((note (label diffs) (when diffs (push (list label (length diffs) (first diffs)) out))))
      (dolist (code (cal:country-calendar-codes))
        (let* ((c (cal:country-calendar code))
               (cov (cal:calendar-coverage c))
               (y0 (if (consp cov) (- (car cov) 2) 2018))
               (y1 (if (consp cov) (+ (cdr cov) 2) 2022)))
          (if (typep c 'cal::normative-country-calendar)
              (note (format nil "~a :bank" code)
                    (list-kind-diffs (cal:country-calendar code :types '(:bank)) 1998 2042))
              (note code (list-kind-diffs c y0 y1)))))
      (dolist (name (cal:exchange-calendar-names))
        (let ((c (cal:find-calendar name)))
          (note name (loop for rd from (dt:date-rd (dt:make-date 1990 1 1))
                             to (dt:date-rd (dt:make-date 2050 12 31))
                           for d = (dt:date-from-rd rd)
                           for old = (old-exchange-answers c d)
                           for new = (new-exchange-answers c d)
                           unless (equal old new) collect (list (iso d) old new))))))
    (nreverse out)))

(deftest sweep-list-kinds-1990-2050
  (if (uiop:getenv "CAL_LOGIC_SWEEP")
      (report "date-list kinds: logic model vs the old lookup" (sweep-list-kinds) '())
      (skip "set CAL_LOGIC_SWEEP=1 for every corpus code and exchange")))

(deftest performance-numbers-list-kinds
  (if (uiop:getenv "CAL_LOGIC_SWEEP")
      (dolist (c (list (cal:country-calendar "GT") (cal:country-calendar "AO")
                       (cal:country-calendar "DE" :types '(:public :bank))
                       (cal:find-calendar "XPAR")))
        (let ((old (engine-timings c :legacy))
              (new (engine-timings c :logic)))
          (format t "~&;; perf ~a: holidays-between 2000-2040 cold legacy ~,3f s, logic ~,3f s (~,1fx); ~
14975 business-day-p warm legacy ~,1f ms, logic ~,1f ms~%"
                  (cal:calendar-name c) (first old) (first new) (/ (first new) (max (first old) 1e-6))
                  (* 1000 (second old)) (* 1000 (second new)))
          (ok t (cal:calendar-name c))))
      (skip "set CAL_LOGIC_SWEEP=1")))
