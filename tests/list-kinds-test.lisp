(in-package #:cl-stack-calendars/tests)

;;;; Date-list kinds on the logic engine (#150): corpus country calendars,
;;;; data calendars and exchange calendars answer from logic year models.
;;;; Their old Lisp lookups stay behind *CALENDAR-ENGINE* :LEGACY for 0.55.x;
;;;; here both must agree. Also EXPLAIN-HOLIDAY for listed days, aliases for
;;;; renamed states and the proclaimed-days loader for new countries.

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

(defun %engine-diffs (calendar y0 y1)
  "Days of Y0..Y1 where the logic and legacy answers differ, and :LISTING
when HOLIDAYS-BETWEEN differs."
  (let ((bad (loop for rd from (date-rd (make-date y0 1 1)) to (date-rd (make-date y1 12 31))
                   for d = (date-from-rd rd)
                   for new = (let ((*calendar-engine* :logic)) (%day-answers calendar d))
                   for old = (let ((*calendar-engine* :legacy)) (%day-answers calendar d))
                   unless (equal new old) collect (list (suite-date-iso d) old new))))
    (unless (equal (let ((*calendar-engine* :logic)) (%listing calendar y0 y1))
                   (let ((*calendar-engine* :legacy)) (%listing calendar y0 y1)))
      (push :listing bad))
    bad))

(defun %check-same (label calendar y0 y1)
  (let ((bad (%engine-diffs calendar y0 y1)))
    (when bad (format t "~&;; ~a: ~s~%" label (subseq bad 0 (min 5 (length bad)))))
    (ok (null bad) label)))

(deftest corpus-calendars-match-legacy
  ;; Strict corpus codes, outside coverage too (1995-2045 crosses 2000-2040).
  (dolist (code '("GT" "AO" "IS" "XK" "BA" "AG" "BH"))
    (%check-same code (country-calendar code) 1995 2045))
  (%check-same "GT :types (:bank)" (country-calendar "GT" :types '(:bank)) 2000 2010)
  (%check-same "GT :strict nil" (country-calendar "GT" :strict nil) 1998 2002)
  (%check-same "PS stub" (country-calendar "PS") 2020 2020)
  (%check-same "PS stub :strict nil" (country-calendar "PS" :strict nil) 2020 2020))

(deftest normative-wrappers-with-types-match-legacy
  (dolist (code '("DE" "FI" "RU" "NL"))
    (dolist (types '((:public) (:bank) (:public :bank)))
      (%check-same (format nil "~a ~s" code types) (country-calendar code :types types) 2015 2030))))

(deftest data-calendars-match-legacy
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

(defun %old-exchange-answers (c d)
  (let ((*calendar-engine* :logic))
    (flet ((try (thunk) (handler-case (funcall thunk) (calendar-out-of-range () :oor))))
      (let* ((hol (try (lambda ()
                         (multiple-value-list
                          (if (calendar-coverage c)
                              (cl-stack-calendars::call-with-coverage
                               c d (calendar-strict-p c)
                               (lambda () (cl-stack-calendars::%legacy-exchange-holiday-p c d)))
                              (cl-stack-calendars::%legacy-exchange-holiday-p c d))))))
             (weekend (and (not (exchange-calendar-opened-p c d))
                           (member (date-day-of-week d) (weekend-days-on c d)) t)))
        ;; BUSINESS-DAY-P asks HOLIDAY-P only on a day that is no weekend day.
        (list hol (cond (weekend nil) ((eq hol :oor) :oor) (t (not (first hol)))) weekend)))))

(defun %new-exchange-answers (c d)
  (let ((*calendar-engine* :logic))
    (flet ((try (thunk) (handler-case (funcall thunk) (calendar-out-of-range () :oor))))
      (list (try (lambda () (multiple-value-list (holiday-p c d))))
            (try (lambda () (and (business-day-p c d) t)))
            (and (weekend-day-p c d) t)))))

(defun exchange-model-diffs (c y0 y1)
  (loop for rd from (date-rd (make-date y0 1 1)) to (date-rd (make-date y1 12 31))
        for d = (date-from-rd rd)
        for old = (%old-exchange-answers c d)
        for new = (%new-exchange-answers c d)
        unless (equal old new) collect (list (suite-date-iso d) old new)))

(deftest exchange-models-match-the-lisp-lookup
  ;; NYSE (notices, rules), XPAR (family include), XWBO (base), XICE (a
  ;; strict corpus base, 2000-2040), XTAI (make-up Saturdays), XKRX.
  (dolist (mic '("NYSE" "XPAR" "XWBO" "XICE" "XTAI" "XKRX"))
    (let ((bad (exchange-model-diffs (find-calendar mic) 1995 2045)))
      (when bad (format t "~&;; ~a: ~s~%" mic (subseq bad 0 (min 5 (length bad)))))
      (ok (null bad) mic))))

(deftest exchange-base-outside-its-coverage-signals
  ;; XICE follows IS, a corpus calendar for 2000-2040: a 1999 weekday that no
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
    (ok (eq :listed (holiday-explanation-status (first es))) "an IS corpus day as XICE's base")
    (ok (find-if (lambda (a) (search "every listed Iceland closure" a)) (%all-citations es))
        "with the base row's authority")))

;;; --- aliases for renamed states ---------------------------------------------

(deftest renamed-state-aliases
  (dolist (pair '(("BU" "MM") ("BUMM" "MM") ("ZR" "CD") ("ZRCD" "CD") ("HV" "BF") ("HVBF" "BF")
                  ("DY" "BJ") ("DYBJ" "BJ") ("RH" "ZW") ("RHZW" "ZW") ("NH" "VU") ("NHVU" "VU")
                  ("AIDJ" "DJ")))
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
  ;; No calendar for KI or TL: the normal not-found.
  (ok (signals (find-calendar "GEHH") 'calendar-not-found))
  (ok (signals (find-calendar "TPTL") 'calendar-not-found))
  (ng (find-calendar "TP" :errorp nil))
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
