(in-package #:cl-stack-calendars/logic/tests)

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
  ;; § 6103(b) reads unconditionally: the in-lieu Friday is the holiday even
  ;; when another holiday is on it. Both names stay.
  (ok (equal (listing (make-instance 'probe-nearest) 2021 12 20 2021 12 31)
             '(("2021-12-24" "Eve; Xmas"))))
  ;; Kept difference: the engine places the in-lieu day on the first free
  ;; weekday before the Saturday, so Xmas moves on to Thursday 23rd.
  (format t "~&;; engine, probe-nearest 2021-12-23: ~s~%"
          (multiple-value-list (cal:holiday-p (make-instance 'probe-nearest) (dt:make-date 2021 12 23)))))

(deftest substitutes-cross-new-year
  (ok (equal (listing (make-instance 'probe-ny) 2022 12 28 2023 1 6)
             '(("2023-01-02" "NYE") ("2023-01-03" "NY")))))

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
  "FAST-DAY-DIFFS over Y0..Y1 for each entry (LABEL . CALENDAR-FOR-YEAR),
with unsupported policies observed on their nominal date (CONTINUE). A
per-year entry is compared on its own year only. Prints one line per entry
with a difference or an unsupported feature, then a summary; returns
((LABEL COUNT UNSUPPORTED) …) for the entries that differ."
  (let ((multi 0) (multi-cals 0) (t-old 0.0) (t-new 0.0) (rows '()))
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
                         append (fast-day-diffs c y y)))))
          (when (plusp here) (incf multi-cals) (incf multi here))
          (when (or diffs unsupported)
            (format stream "~&;; ~a | ~d | ~s | ~s~%" label (length diffs) unsupported
                    (subseq diffs 0 (min 2 (length diffs)))))
          (when diffs (push (list label (length diffs) unsupported) rows)))))
    (format stream "~&;; sweep ~d-~d: ~d calendars, ~d differ (~d days); ~d days keep several names in ~d calendars; ~
year models ~,1f s (logic) vs ~,1f s (engine, 3 maps per year)~%"
            y0 y1 (length entries) (length rows) (reduce #'+ rows :key #'second)
            multi multi-cals t-new t-old)
    (nreverse rows)))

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

(deftest sweep-all-registered-1990-2050
  ;; Every registered RULE-CALENDAR (and exchange rule set), 1990-2050, then
  ;; every per-year constructor on each year. Phase 1 records the counts in
  ;; docs/LOGIC-MIGRATION.md (Phase 2 inventory); phase 2 turns them into an
  ;; exact adjudicated list. Opt-in.
  (if (uiop:getenv "CAL_LOGIC_SWEEP")
      (let ((classes (make-hash-table)))
        (dolist (code (cal:list-registered-calendars))
          (let ((c (cal:find-calendar code)))
            (incf (gethash (if (typep c 'cal::rule-calendar) 'rule-calendar (type-of c)) classes 0))))
        (format t "~&;; registered calendars by class:~%")
        (maphash (lambda (k v) (format t ";;   ~a ~d~%" k v)) classes)))
  (if (uiop:getenv "CAL_LOGIC_SWEEP")
      (let ((rows (progn (print-features (registered-rule-calendars) 1990 2050)
                         (sweep (registered-rule-calendars) 1990 2050)))
            (per-year (sweep (per-year-entries) 1990 2050)))
        (dolist (code '("USFED" "GBLO" "JP" "RU"))
          (ok (not (find code rows :key #'first :test #'string=)) code))
        ;; Phase 1 bound: a calendar differs only through a feature the
        ;; shadow does not have yet (the Phase 2 inventory).
        (ok (every #'third rows) "every registered difference has an unsupported feature")
        (ok (every #'third per-year) "every per-year difference has an unsupported feature")
        (sweep-composites 1990 2050)
        (ok (not (find "russian-holidays-calendar :year" per-year :key #'first :test #'string=))
            "RU :year"))
      (skip "set CAL_LOGIC_SWEEP=1 for the 1990-2050 sweep of every registered calendar")))

(deftest performance-numbers
  ;; For docs/LOGIC-MIGRATION.md §5: cold HOLIDAYS-BETWEEN 2000-2040 on both
  ;; engines, then warm BUSINESS-DAY-P. Unsupported policies observe their
  ;; nominal date, so KR/CN timings cover the shadow's present rule set.
  (if (uiop:getenv "CAL_LOGIC_SWEEP")
      (with-unsupported-as-nominal
        (dolist (code '("KR" "CN" "JP" "RU" "GBLO" "USFED"))
          (let* ((c (cal:find-calendar code))
                 (a (dt:make-date 2000 1 1)) (b (dt:make-date 2040 12 31))
                 (old (progn (cal:clear-calendar-cache c)
                             (seconds (lambda () (cal:holidays-between c a b)))))
                 (new (progn (clear-logic-cache c)
                             (seconds (lambda () (logic-holidays-between c a b)))))
                 (warm (seconds (lambda ()
                                  (loop for rd from (dt:date-rd a) to (dt:date-rd b)
                                        do (logic-business-day-p c (dt:date-from-rd rd))))))
                 (warm-old (seconds (lambda ()
                                      (loop for rd from (dt:date-rd a) to (dt:date-rd b)
                                            do (cal:business-day-p c (dt:date-from-rd rd)))))))
            (format t "~&;; perf ~a: holidays-between 2000-2040 cold engine ~,3f s, shadow ~,3f s; ~
14975 business-day-p warm engine ~,1f ms, shadow ~,1f ms~%"
                    code old new (* 1000 warm-old) (* 1000 warm))
            (ok t code))))
      (skip "set CAL_LOGIC_SWEEP=1")))
