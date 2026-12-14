(in-package #:cl-stack-calendars/tests)

;;;; Date-list kinds on the logic engine (#150): corpus country calendars,
;;;; data calendars and exchange calendars answer from logic year models.
;;;; The oracle is the lookup they used before 0.55.0 (the corpus or data
;;;; table read directly, the exchange precedence in Lisp), kept here when
;;;; 0.56.0 removed it from the library. Also EXPLAIN-HOLIDAY for listed days,
;;;; aliases for renamed states and the proclaimed-days loader.

(defun %day-answers (calendar date)
  "HOLIDAY-P (values), BUSINESS-DAY-P, WEEKEND-DAY-P and HOLIDAY-INFO of DATE,
:OOR where they signal CALENDAR-OUT-OF-RANGE."
  (flet ((try (thunk) (handler-case (funcall thunk) (calendar-out-of-range () :oor))))
    (list (try (lambda () (multiple-value-list (holiday-p calendar date))))
          (try (lambda () (and (business-day-p calendar date) t)))
          (and (weekend-day-p calendar date) t)
          (try (lambda () (mapcar (lambda (o) (list (holiday-observance-name o) (holiday-observance-type o)))
                                  (holiday-info calendar date)))))))

(defun %listing (calendar y0 y1)
  (handler-case
      (mapcar (lambda (o) (list (date-rd (holiday-observance-date o)) (holiday-observance-name o)
                                (holiday-observance-type o)))
              (holidays-between calendar (make-date y0 1 1) (make-date y1 12 31)))
    (calendar-out-of-range () :oor)))

;;; --- the oracle: the pre-0.55 lookups ------------------------------------------

(defun %old-join (entries)
  (let ((names (remove-duplicates (remove nil (mapcar #'car entries)) :test #'equal :from-end t)))
    (when names (format nil "~{~a~^; ~}" names))))

(defun %old-corpus-entries (calendar date)
  (let ((entries (gethash (date-rd date) (calendar-holidays-table calendar)))
        (types (cl-stack-calendars::%calendar-types calendar)))
    (if types (remove-if-not (lambda (e) (member (cdr e) types)) entries) entries)))

(defun %old-entries (calendar date)
  "The (name . type) rows the old lookup counted on DATE. An attested
calendar (#249): its facts of DATE, then the corpus rows no fact of that
year stands for."
  (cond
    ((typep calendar 'cl-stack-calendars::normative-country-calendar)
     (let* ((types (cl-stack-calendars::%calendar-types calendar))
            (starter (cl-stack-calendars::country-calendar-normative calendar))
            (own (when (or (null types) (member :public types))
                   (multiple-value-bind (h name) (holiday-p starter date)
                     (when h (list (cons name :public)))))))
       (if types (append own (remove :public (%old-corpus-entries calendar date) :key #'cdr)) own)))
    ((typep calendar 'attested-country-calendar)
     (let* ((types (cl-stack-calendars::%calendar-types calendar))
            (facts (country-attested-facts (country-calendar-code calendar) (date-year date)))
            (own (when (or (null types) (member :public types))
                   (loop for f in facts
                         when (= (date-rd (attested-fact-date f)) (date-rd date))
                           collect (cons (attested-fact-name f) :public)))))
       (append own
               (remove-if (lambda (e)
                            (find-if (lambda (f)
                                       (let ((c (attested-fact-corpus f)))
                                         (and c (= (date-rd (first c)) (date-rd date))
                                              (equal (second c) (car e)))))
                                     facts))
                          (%old-corpus-entries calendar date)))))
    (t (%old-corpus-entries calendar date))))

(defun %old-holiday (calendar date)
  "(H NAME) as the old lookup answered, or :OOR."
  (flet ((covered-p ()
           (or (not (calendar-strict-p calendar))
               (cl-stack-calendars::date-covered-p (calendar-coverage calendar) date))))
    (cond ((typep calendar 'data-calendar)
           (let ((v (gethash (date-rd date) (calendar-holidays-table calendar))))
             (if v (list t (unless (eq v t) v)) (list nil nil))))
          ((and (typep calendar 'cl-stack-calendars::normative-country-calendar)
                (null (cl-stack-calendars::%calendar-types calendar)))
           ;; A starter with :COVERAGE (#166) signals outside it.
           (handler-case
               (multiple-value-list
                (holiday-p (cl-stack-calendars::country-calendar-normative calendar) date))
             (calendar-out-of-range () :oor)))
          ((not (covered-p)) :oor)
          (t (let ((e (%old-entries calendar date)))
               (if e (list t (%old-join e)) (list nil nil)))))))

(defun %old-weekend (calendar date)
  (if (typep calendar 'cl-stack-calendars::normative-country-calendar)
      (and (weekend-day-p (cl-stack-calendars::country-calendar-normative calendar) date) t)
      (and (member (date-day-of-week date) (weekend-days-on calendar date)) t)))

(defun %old-day-answers (calendar date)
  ;; Outside a bounded starter's :COVERAGE (#166) the corpus answers.
  (when (and (typep calendar 'cl-stack-calendars::normative-country-calendar)
             (not (cl-stack-calendars::%starter-covers-p calendar date)))
    (return-from %old-day-answers
      (%old-day-answers (cl-stack-calendars::country-calendar-corpus calendar) date)))
  (let* ((hol (%old-holiday calendar date))
         (weekend (%old-weekend calendar date))
         (types (and (typep calendar 'country-holiday-calendar)
                     (cl-stack-calendars::%calendar-types calendar)))
         (normative (typep calendar 'cl-stack-calendars::normative-country-calendar))
         (starter (and normative (cl-stack-calendars::country-calendar-normative calendar)))
         (business (cond ((and normative (eq hol :oor)) :oor)
                         ((and normative (null types)) (and (business-day-p starter date) t))
                         ((and normative (member :public types))
                          (and (business-day-p starter date)
                               (null (remove :public (%old-corpus-entries calendar date) :key #'cdr))))
                         (normative (and (not weekend) (not (first hol))))
                         ;; An uncovered weekend day signals too (#283).
                         ((eq hol :oor) :oor)
                         (weekend nil)
                         (t (not (first hol)))))
         (info (cond ((eq hol :oor) :oor)
                     ((not (first hol)) nil)
                     ((typep calendar 'data-calendar) (list (list (second hol) nil)))
                     ((and normative (null types))
                      (list (list (second hol) :public)))
                     (t (or (mapcar (lambda (e) (list (car e) (cdr e))) (%old-entries calendar date))
                            (list (list (second hol) nil)))))))
    (list hol business weekend info)))

(defun %old-listing (calendar y0 y1)
  (loop for rd from (date-rd (make-date y0 1 1)) to (date-rd (make-date y1 12 31))
        for d = (date-from-rd rd)
        for a = (%old-day-answers calendar d)
        when (eq (first a) :oor) do (return :oor)
        when (first (first a))
          collect (list rd (second (first a)) (second (first (fourth a))))))

(defun %engine-diffs (calendar y0 y1)
  "Days of Y0..Y1 where the logic answers differ from the old lookup's, and
:LISTING when HOLIDAYS-BETWEEN differs."
  (let ((bad (loop for rd from (date-rd (make-date y0 1 1)) to (date-rd (make-date y1 12 31))
                   for d = (date-from-rd rd)
                   for new = (%day-answers calendar d)
                   for old = (%old-day-answers calendar d)
                   unless (equal new old) collect (list (suite-date-iso d) old new))))
    (unless (equal (%listing calendar y0 y1) (%old-listing calendar y0 y1))
      (push :listing bad))
    bad))

(defun %check-same (label calendar y0 y1)
  (let ((bad (%engine-diffs calendar y0 y1)))
    (when bad (format t "~&;; ~a: ~s~%" label (subseq bad 0 (min 5 (length bad)))))
    (ok (null bad) label)))

(deftest corpus-calendars-match-the-table
  ;; Strict corpus codes, outside coverage too (1995-2045 crosses 2000-2040).
  ;; ER: attested facts over the corpus (#249).
  (dolist (code '("GT" "AO" "IS" "XK" "BA" "AL" "BH" "ER"))
    (%check-same code (country-calendar code) 1995 2045))
  (%check-same "GT :types (:bank)" (country-calendar "GT" :types '(:bank)) 2000 2010)
  (%check-same "GT :strict nil" (country-calendar "GT" :strict nil) 1998 2002)
  (%check-same "PS stub" (country-calendar "PS") 2020 2020)
  (%check-same "PS stub :strict nil" (country-calendar "PS" :strict nil) 2020 2020))

(deftest normative-wrappers-with-types-match-the-table
  (dolist (code '("DE" "FI" "RU" "NL"))
    (dolist (types '((:public) (:bank) (:public :bank)))
      (%check-same (format nil "~a ~s" code types) (country-calendar code :types types) 2015 2030))))

(deftest data-calendars-match-the-table
  (let ((dc (make-data-calendar :name "D" :weekend-days '((nil 5 6) ((2022 1 1) 6 7))
                                :holidays (list (cons (make-date 2021 12 31) "Eve")
                                                (make-date 2022 1 3)
                                                (cons (make-date 2022 1 3) "Monday")))))
    (%check-same "data-calendar" dc 2021 2022)
    (add-data-calendar-holiday dc (make-date 2022 6 1) "Added")
    (ok (equal '(t "Added") (multiple-value-list (holiday-p dc (make-date 2022 6 1))))
        "ADD-DATA-CALENDAR-HOLIDAY drops the year models")
    (setf (gethash (date-rd (make-date 2022 6 2)) (calendar-holidays-table dc)) "Direct")
    (ok (holiday-p dc (make-date 2022 6 2)) "a direct table write is seen (row count stamp)")))

;;; Exchanges: the old lookup (notices, rules, bases in Lisp) over the same
;;; logic answers for the rule sets and bases, so only the joining differs.

(defun %old-exchange-holiday-p (c d)
  "The pre-0.55 precedence: a notice's closure or opening, else the rules,
else the first active base with a holiday not in its :EXCEPT."
  (multiple-value-bind (state row) (cl-stack-calendars::%notice-day-state c (date-rd d))
    (case state
      (:closed (return-from %old-exchange-holiday-p (values t (first row))))
      (:open (return-from %old-exchange-holiday-p (values nil nil)))))
  (let ((rules (cl-stack-calendars::exchange-calendar-rules c)))
    (when rules
      (multiple-value-bind (hp name) (holiday-p rules d)
        (when hp (return-from %old-exchange-holiday-p (values t name))))))
  (cl-stack-calendars::%exchange-bases-holiday-p c d))

(defun %old-exchange-answers (c d)
  (flet ((try (thunk) (handler-case (funcall thunk) (calendar-out-of-range () :oor))))
    (let* ((hol (try (lambda ()
                       (multiple-value-list
                        (if (calendar-coverage c)
                            (cl-stack-calendars::call-with-coverage
                             c d (calendar-strict-p c)
                             (lambda () (%old-exchange-holiday-p c d)))
                            (%old-exchange-holiday-p c d))))))
           (weekend (and (not (exchange-calendar-opened-p c d))
                         (member (date-day-of-week d) (weekend-days-on c d)) t)))
      ;; BUSINESS-DAY-P asks HOLIDAY-P first: an uncovered weekend day signals (#283).
      (list hol (cond ((eq hol :oor) :oor) (weekend nil) (t (not (first hol)))) weekend))))

(defun %new-exchange-answers (c d)
  (flet ((try (thunk) (handler-case (funcall thunk) (calendar-out-of-range () :oor))))
    (list (try (lambda () (multiple-value-list (holiday-p c d))))
          (try (lambda () (and (business-day-p c d) t)))
          (and (weekend-day-p c d) t))))

(defun exchange-model-diffs (c y0 y1)
  (loop for rd from (date-rd (make-date y0 1 1)) to (date-rd (make-date y1 12 31))
        for d = (date-from-rd rd)
        for old = (%old-exchange-answers c d)
        for new = (%new-exchange-answers c d)
        unless (equal old new) collect (list (suite-date-iso d) old new)))

(deftest exchange-models-match-the-lisp-lookup
  ;; NYSE (notices, rules), XPAR (family include), XWBO (base), XICE (an IS
  ;; rule base from 2000), XTAI (make-up Saturdays), XKRX.
  (dolist (mic '("NYSE" "XPAR" "XWBO" "XICE" "XTAI" "XKRX"))
    (let ((bad (exchange-model-diffs (find-calendar mic) 1995 2045)))
      (when bad (format t "~&;; ~a: ~s~%" mic (subseq bad 0 (min 5 (length bad)))))
      (ok (null bad) mic))))

(deftest sweep-list-kinds-1990-2050
  ;; Every corpus code over its coverage and two years on each side, every
  ;; normative code with :TYPES (:BANK), every exchange calendar 1990-2050,
  ;; against the old lookups above. Opt-in: about 60 s.
  (if (uiop:getenv "CAL_LOGIC_SWEEP")
      (let ((bad '()))
        (flet ((note (label diffs) (when diffs (push (list label (length diffs) (first diffs)) bad))))
          (dolist (code (country-calendar-codes))
            (let* ((c (country-calendar code))
                   ;; One span around a list of ranges (BT: gaps between lists).
                   (cov (coverage-span (calendar-coverage c)))
                   (y0 (if (consp cov) (- (car cov) 2) 2018))
                   (y1 (if (and (consp cov) (cdr cov)) (+ (cdr cov) 2) 2022)))
              (if (typep c 'cl-stack-calendars::normative-country-calendar)
                  (note (format nil "~a :bank" code)
                        (%engine-diffs (country-calendar code :types '(:bank)) 1998 2042))
                  (note code (%engine-diffs c y0 y1)))))
          (dolist (name (exchange-calendar-names))
            (note name (exchange-model-diffs (find-calendar name) 1990 2050))))
        (when bad (format t "~&;; list kinds: ~s~%" (reverse bad)))
        (ok (null bad) "date-list kinds: logic model vs the old lookup"))
      (skip "set CAL_LOGIC_SWEEP=1 for every corpus code and exchange")))

(deftest exchange-base-outside-its-coverage-signals
  ;; XICE follows IS, a rule calendar from 2000: a 1999 weekday that no
  ;; notice or rule decides is asked of IS, which signals.
  (let ((xice (find-calendar "XICE")))
    (ok (signals (holiday-p xice (make-date 1999 6 17)) 'calendar-out-of-range))
    (ng (weekend-day-p xice (make-date 1999 6 17)) "the weekend needs no base")))

;;; --- EXPLAIN-HOLIDAY of listed days -----------------------------------------

(defun %all-citations (explanations)
  (loop for e in explanations append (holiday-explanation-authorities e)))

(deftest explain-corpus-days
  (let ((es (explain-holiday (country-calendar "GT") (make-date 2000 6 30))))
    (ok (= 2 (length es)) "a :PUBLIC and a :BANK row")
    (ok (every (lambda (e) (eq :listed (holiday-explanation-status e))) es))
    (ok (every (lambda (a) (search "date-holidays corpus, not normative" a)) (%all-citations es))
        "every citation says corpus, not normative")
    (ok (typep (holiday-explanation-proof (first es)) 'logic-protocol:proof))
    (ok (member :listed-days (holiday-explanation-modules (first es)))))
  (ok (eq :weekend (holiday-explanation-status
                    (first (explain-holiday (country-calendar "GT") (make-date 2000 7 1))))))
  (ok (equal '("no rule applies")
             (holiday-explanation-authorities
              (first (explain-holiday (country-calendar "GT") (make-date 2000 7 3))))))
  (ok (signals (explain-holiday (country-calendar "GT") (make-date 1990 1 1)) 'calendar-out-of-range)))

(deftest explain-normative-wrapper-with-types
  (let ((c (country-calendar "DE" :types '(:public :bank))))
    (let ((e (first (explain-holiday c (make-date 2020 12 24)))))
      (ok (eq :listed (holiday-explanation-status e)) "Heiliger Abend is a corpus :bank row")
      (ok (search "not normative" (first (holiday-explanation-authorities e)))))
    (let ((e (first (explain-holiday c (make-date 2020 12 25)))))
      (ok (eq :holiday (holiday-explanation-status e)) "the starter explains its own day")
      (ng (find-if (lambda (a) (search "corpus" a)) (holiday-explanation-authorities e))))))

(deftest explain-data-calendar-days
  (let* ((dc (make-data-calendar :name "Office" :holidays (list (cons (make-date 2024 3 5) "Founders"))))
         (e (first (explain-holiday dc (make-date 2024 3 5)))))
    (ok (eq :listed (holiday-explanation-status e)))
    (ok (equal "Founders" (holiday-explanation-name e)))
    (ok (search "data-calendar Office row: 2024-03-05" (first (holiday-explanation-authorities e))))))

(deftest explain-exchange-days
  (let ((nyse (find-calendar "NYSE")))
    (let ((e (first (explain-holiday nyse (make-date 2012 10 30)))))
      (ok (eq :listed (holiday-explanation-status e)) "Hurricane Sandy: a notice's closure")
      (ok (search "Hurricane Sandy" (first (holiday-explanation-authorities e)))))
    (ok (eq :holiday (holiday-explanation-status (first (explain-holiday nyse (make-date 2024 7 4)))))
        "a rule day explains through the exchange's rule set"))
  (let ((es (explain-holiday (find-calendar "XICE") (make-date 2024 6 17))))
    (ok (eq :holiday (holiday-explanation-status (first es))) "an IS rule day as XICE's base")
    (ok (find-if (lambda (a) (search "every listed Iceland closure" a)) (%all-citations es))
        "with the base row's authority")))

;;; --- aliases for renamed states ---------------------------------------------

(deftest renamed-state-aliases
  (dolist (pair '(("BU" "MM") ("BUMM" "MM") ("ZR" "CD") ("ZRCD" "CD") ("HV" "BF") ("HVBF" "BF")
                  ("DY" "BJ") ("DYBJ" "BJ") ("RH" "ZW") ("RHZW" "ZW") ("NH" "VU") ("NHVU" "VU")
                  ("AIDJ" "DJ") ("TP" "TL") ("TPTL" "TL") ("GEHH" "KI")))
    (destructuring-bind (alias target) pair
      (ok (eq (find-calendar alias) (find-calendar target)) (format nil "~a → ~a" alias target))
      (ok (equal target (calendar-alias-target alias)))))
  (ok (eq (country-calendar "ZR") (country-calendar "CD")) "country-calendar follows the alias")
  (ok (equal "CD" (country-calendar-code (country-calendar "ZRCD"))) "reports the target's code")
  (ok (eq (calendar-provenance (find-calendar "BU")) (calendar-provenance (find-calendar "MM"))))
  ;; Current codes are never aliases.
  (ng (calendar-alias-target "AI") "AI is Anguilla")
  (ng (calendar-alias-target "GE") "GE is Georgia")
  (ok (string= "AI" (country-calendar-code (country-calendar "AI"))))
  (ok (signals (register-calendar-alias "GE" "XX") 'calendar-error) "a current code is refused")
  (ok (every (lambda (row) (third row)) (list-calendar-aliases)) "every alias has its rename date"))

;;; --- proclaimed days of a new country (docs/NEW-COUNTRY.md) ------------------

(define-calendar xx-test-holidays-calendar ()
  (:fixed "New Year's Day" 1 1 :authority "test statute art. 1")
  (:fixed "Labour Day" 5 1 :authority "test statute art. 1"))

(define-proclaimed-days "XX-TEST" xx-test-holidays-calendar "tests/proclaimed/xx.sexp")

(deftest proclaimed-days-loader
  (let ((c (xx-test-holidays-calendar)))
    (ok (holiday-p c (make-date 2024 4 10)) "a proclaimed day off")
    (ng (holiday-p c (make-date 2024 5 1)) "a suppressed rule day")
    (ng (weekend-day-p c (make-date 2024 12 28)) "a working Saturday")
    (ok (business-day-p c (make-date 2024 12 28)))
    (ok (holiday-p c (make-date 2025 1 2)))
    (ok (equal '(2024 . 2025) (proclaimed-years "tests/proclaimed/xx.sexp")))
    (ok (eq :primary (xx-test-confidence 2024)))
    (ok (eq :secondary (xx-test-confidence 2025)))
    (ok (eq :provisional (xx-test-confidence 2026)))
    (ok (xx-test-provisional-year-p 2026))
    (ng (xx-test-confidence 2023))
    (let ((e (first (explain-holiday c (make-date 2024 12 30)))))
      (ok (eq :decree (holiday-explanation-status e)))
      (ok (find-if (lambda (a) (and (search "Decree No. 9/2024" a) (search "issued 2024-10-01" a)
                                    (search "primary" a)))
                   (holiday-explanation-authorities e))
          "the row's own authority, dates and confidence"))
    (let ((e (first (explain-holiday c (make-date 2024 5 1)))))
      (ok (eq :suppressed (holiday-explanation-status e)))
      (ok (find-if (lambda (a) (search "Decree No. 1/2023" a)) (holiday-explanation-authorities e))))
    (let ((facts (cl-stack-calendars/logic:calendar-year-facts c 2024)))
      (ok (find (list 'cl-stack-calendars/logic::known :transfer-to (date-rd (make-date 2024 12 30))
                      (date-rd (make-date 2024 10 1)) (date-rd (make-date 2024 10 4)))
                facts :test #'equal)
          "(known …) facts carry the row's issued and published dates")))
  (let ((one (xx-test-holidays-calendar :year 2025)))
    (ng (holiday-p one (make-date 2024 4 10)) ":year keeps only that year's rows")
    (ok (holiday-p one (make-date 2025 1 2)))))

(deftest proclaimed-days-malformed
  (flet ((bad (form)
           (let ((p (merge-pathnames "proclaimed-bad.sexp" (uiop:temporary-directory))))
             (with-open-file (out p :direction :output :if-exists :supersede)
               (prin1 form out))
             (unwind-protect (handler-case (progn (load-proclaimed-days p) nil)
                               (invalid-holiday-rule () t))
               (delete-file p)))))
    (ok (bad '((:year 2024 :authority "a" :confidence :maybe))) "unknown confidence")
    (ok (bad '((:year 2024 :confidence :primary))) "no authority")
    (ok (bad '((:year 2024 :authority "a" :confidence :primary :holidays ((:date (2025 1 1))))))
        "a row outside its block's year")
    (ok (bad '((:year 2024 :authority "a" :confidence :primary :holidays ((:name "x")))))
        "a row without a date")))
