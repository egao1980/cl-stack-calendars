(in-package #:cl-stack-calendars/tests)

;;;; #166, codes date-holidays lacks (no corpus twin): each calendar against
;;;; the official lists (data/tests/<cc>-holiday-gold.sexp) and statute spot
;;;; dates. Outside a starter's :COVERAGE nothing answers: the years signal
;;;; CALENDAR-OUT-OF-RANGE with the starter's coverage. The gold macro and
;;;; %SPOT come from caribbean-holiday-gold-test.lisp.

(defun %uncovered-signals-p (calendar y m d)
  "The CALENDAR-OUT-OF-RANGE HOLIDAY-P signals on Y-M-D, or NIL."
  (handler-case (progn (holiday-p calendar (make-date y m d)) nil)
    (calendar-out-of-range (c) c)))

(defun %check-uncovered (code y m d)
  "Y-M-D is outside CODE's coverage: FIND-CALENDAR and COUNTRY-CALENDAR signal
with the starter's coverage, BUSINESS-DAY-P and HOLIDAYS-BETWEEN too, and
:STRICT NIL answers NIL (never a silent \"no holidays\" when strict)."
  (let* ((starter (find-calendar code))
         (country (country-calendar code))
         (coverage (calendar-coverage starter))
         (date (make-date y m d)))
    (ok (equal coverage (calendar-coverage country))
        (format nil "~a country-calendar reports the starter's coverage" code))
    (ok (%uncovered-signals-p starter y m d) (format nil "~a starter ~d signals" code y))
    (let ((c (%uncovered-signals-p country y m d)))
      (ok c (format nil "~a country-calendar ~d signals" code y))
      (when c
        (ok (equal coverage (calendar-out-of-range-coverage c))
            (format nil "~a: the condition carries the starter's coverage" code))
        (ok (search "covers" (princ-to-string c)) "the report names the covered years")))
    (ok (signals (business-day-p country date) 'calendar-out-of-range)
        (format nil "~a business-day-p ~d signals" code y))
    (ok (signals (holidays-between country date (+ date 3)) 'calendar-out-of-range)
        (format nil "~a holidays-between ~d signals" code y))
    (ok (null (handler-bind ((calendar-out-of-range #'continue))
                (holiday-p country date)))
        "CONTINUE: not a holiday")
    (ng (holiday-p (country-calendar code :strict nil) date) ":strict nil answers NIL")))

(deftest no-corpus-codes-are-indexed
  "Each code with no corpus is in the index (with its name), loads through
COUNTRY-CALENDAR as the normative starter, and is a normative code."
  (dolist (code '("WS" "MH" "TV" "TL" "MO"))
    (let ((row (assoc code (list-country-calendars t) :test #'string=)))
      (ok row (format nil "~a in the country index" code))
      (ok (stringp (second row)) (format nil "~a has a name" code)))
    (let ((cal (country-calendar code)))
      (ok (typep cal 'cl-stack-calendars::normative-country-calendar))
      (ok (eq :normative (calendar-provenance cal))))
    (ok (member code (normative-calendar-codes) :test #'string=)
        (format nil "~a normative" code))))

(deftest multi-range-coverage-report
  "A list of ranges reads as such in the condition's report."
  (let ((c (make-condition 'calendar-out-of-range
                           :calendar (find-calendar "FJ") :date (make-date 2020 1 1)
                           :coverage '((2016 . 2017) (2023 . 2027)))))
    (ok (search "covers 2016–2017, 2023–2027" (princ-to-string c)))))

;;; --- Samoa -------------------------------------------------------------------------

(define-caribbean-gold-tests "WS" samoa-holidays-calendar)

(deftest ws-statute-spot-dates
  (%spot "WS" '((2017 1 3 t "para (m)(ii): New Year on a Sunday gives Tuesday 3 January")
                (2022 1 3 t "para (l): 2 January on a Sunday gives Monday 3 January")
                (2022 12 27 t "para (m)(i): Christmas on a Sunday gives Tuesday 27 December")
                (2021 12 27 t "para (l): Boxing Day on a Sunday gives Monday 27 December")
                (2021 12 24 nil "Christmas on a Saturday: no substitute")
                (2025 6 2 t "Independence Day on a Sunday: Monday, as MCIL applies para (l)")
                (2014 6 2 t "the same in 2014 (1 June a Sunday)")
                (2015 4 4 t "para (f): the Saturday after Good Friday")
                (2008 10 13 t "para (k): White Monday, the first statute year")
                (2025 8 28 t "para (n): the day before polling (MCIL)")
                (2025 8 29 t "para (n): polling day (MCIL)")
                (2024 4 25 nil "no Anzac Day under the 2008 Act")))
  (ok (eq :primary (ws-confidence 2018)))
  (ok (eq :secondary (ws-confidence 2013)))
  (ok (eq :provisional (ws-confidence 2021)) "polling days not sourced")
  (%check-uncovered "WS" 2007 6 1))

(deftest ws-skipped-30-december-2011
  ;; Samoa crossed the date line: Thursday 29 December 2011 was followed by
  ;; Saturday 31 December. datetime-protocol dates cannot say a civil day is
  ;; missing in one country, so business-day-p still answers T for it
  ;; (docs/AUTHORITIES.md); the calendar never makes it a holiday.
  (let ((ws (find-calendar "WS")))
    (ng (holiday-p ws (make-date 2011 12 30)) "never a holiday")
    (ng (find (make-date 2011 12 30)
              (holidays-between ws (make-date 2011 12 1) (make-date 2011 12 31))
              :key #'holiday-observance-date))))

;;; --- Marshall Islands --------------------------------------------------------------

(define-caribbean-gold-tests "MH" marshall-islands-holidays-calendar)

(deftest mh-statute-spot-dates
  (%spot "MH" '((2000 3 1 t "Schedule: 1 March, the first covered year")
                (2020 3 2 t "§ 902: 1 March on a Sunday gives Monday 2 March")
                (2021 4 30 t "§ 902: Constitution Day on a Saturday gives Friday 30 April")
                (2021 5 1 t "§ 902: the Saturday stays a holiday")
                (2018 11 16 t "§ 902: President's Day on a Saturday gives Friday 16 November")
                (2021 12 24 t "§ 902: Christmas on a Saturday gives Friday 24 December")
                (2022 12 26 t "§ 902: Christmas on a Sunday gives Monday 26 December")
                (2010 12 31 t "§ 902: New Year 2011 on a Saturday gives Friday 31 December")
                (2024 7 5 t "Schedule: Fisherman's Day, first Friday in July")
                (2024 9 6 t "Schedule: Dri-jerbal Day, first Friday in September")
                (2024 9 27 t "Schedule: Manit Day, last Friday in September")
                (2024 12 6 t "Schedule: Gospel Day, first Friday in December")
                (2024 12 26 nil "no Boxing Day")))
  (ok (eq :primary (mh-confidence 2010)))
  (ok (eq :provisional (mh-confidence 2019)) "General Election Day years not sourced")
  (%check-uncovered "MH" 1999 6 1))
;;; --- Tuvalu ------------------------------------------------------------------------

(define-caribbean-gold-tests "TV" tuvalu-holidays-calendar)

(deftest tv-statute-spot-dates
  (%spot "TV" '((2002 1 1 t "first covered year: New Year's Day")
                (2022 1 3 t "s. 2(1): New Year on a Saturday adds Monday 3 January")
                (2023 1 2 t "s. 2(1): New Year on a Sunday adds Monday 2 January")
                (2020 3 9 t "Commonwealth Day, its last year (Act 13 of 2020 from 2020-12-24)")
                (2021 3 8 nil "no Commonwealth Day after Act 13 of 2020")
                (2025 5 12 t "Gospel Day: the Monday after the second Sunday in May")
                (2025 6 16 t "s. 2(1): the Sovereign's Saturday (14 June) adds Monday 16 June")
                (2018 8 6 t "National Children's Day (1st Monday in August), before Act 9 of 2018")
                (2019 8 5 t "National Youth Day, the same day renamed by Act 9 of 2018")
                (2021 10 4 t "s. 2(1): 2 October on a Saturday adds Monday 4 October")
                (2021 10 5 nil "and no Tuesday")
                (2022 10 3 t "s. 2(3): 2 October on a Sunday gives Monday 3 October")
                (2022 10 4 t "s. 2(3): and Tuesday 4 October")
                (2023 10 2 t "2 October on a Monday")
                (2023 10 3 t "s. 2(3): 2 October on a Monday adds Tuesday 3 October")
                (2020 12 28 t "s. 2(1): Boxing Day on a Saturday adds Monday 28 December")
                (2020 12 29 nil "and no Tuesday")
                (2021 12 27 t "s. 2(1), (3): Christmas Saturday, Boxing Day Sunday: Monday 27")
                (2021 12 28 t "s. 2(3): and Tuesday 28 December")
                (2022 12 27 t "s. 2(3): Boxing Day on a Monday adds Tuesday 27 December")
                (2010 11 8 nil "no Heir to the Throne's birthday after Act 4 of 2001")))
  (ok (eq :secondary (tv-confidence 2005)) "Act 4 of 2001 commencement not read")
  (ok (eq :primary (tv-confidence 2018)))
  (ok (eq :provisional (tv-confidence 2024)) "National Children's Day (White Sunday) left out")
  (%check-uncovered "TV" 2001 10 1))
;;; --- Timor-Leste -------------------------------------------------------------------

(define-caribbean-gold-tests "TL" timor-leste-holidays-calendar)

(deftest tl-statute-spot-dates
  (%spot "TL" '((2006 1 1 t "Lei 10/2005 art. 2(1)(a), the first covered year")
                (2006 1 2 nil "New Year on a Sunday: no substitute")
                (2022 5 2 nil "Labour Day on a Sunday: no substitute")
                (2016 3 3 nil "Veterans' Day: Lei 3/2016 in force 2016-05-26")
                (2017 3 3 t "Veterans' Day, first year")
                (2015 12 7 t "National Heroes' Day (2005 text)")
                (2016 12 7 t "Memorial Day (Lei 3/2016 rename)")
                (2015 12 31 nil "31 December not yet a holiday")
                (2016 12 31 t "National Heroes' Day 31 December (Lei 3/2016)")
                (2022 11 3 nil "National Women's Day a commemorative date before 2023")
                (2023 11 3 t "National Women's Day (Lei 10/2023)")
                (2024 3 29 t "Good Friday (art. 2(2)(a))")
                (2024 3 28 nil "Holy Thursday: commemorative date (art. 5(2)(b))")
                (2024 5 30 t "Corpus Christi, Easter + 60 (art. 2(2)(c))")
                (2024 5 9 nil "Ascension: commemorative date (art. 5(2)(c))")
                (2024 6 1 nil "Children's Day: commemorative date (art. 5(1))")
                (2024 7 4 nil "Persons with Disabilities Day: commemorative date (Lei 10/2023)")
                (2024 8 20 nil "FALINTIL Day: commemorative date (art. 5(1))")
                (2024 12 10 nil "Human Rights Day: commemorative date (art. 5(1))")
                (2024 12 24 nil "Christmas Eve: tolerância de ponto only (art. 7)")))
  (ok (eq :provisional (tl-confidence 2006)) "Eids estimated")
  (ok (eq :provisional (tl-confidence 2026)) "Eids estimated")
  (%check-uncovered "TL" 2005 11 28))
;;; --- Macao -------------------------------------------------------------------------

(define-caribbean-gold-tests "MO" macao-holidays-calendar)

(deftest mo-statute-spot-dates
  (%spot "MO" '((2000 2 5 t "RA 4/1999 art. 1.º 2): 1.º dia do Novo Ano Lunar, 5 February 2000")
                (2000 9 13 t "RA 4/1999 art. 1.º 11): Dia seguinte ao Bolo Lunar")
                (2000 12 21 t "RA 4/1999 art. 1.º 18): Solstício de Inverno, 21 December 2000")
                (2001 1 1 t "OE 60/2000 art. 1.º 1), in force 2001-01-01")
                (2010 10 2 t "OE 60/2000 art. 1.º 1): the day following National Day")
                (2017 4 15 t "OE 60/2000 art. 1.º 2): Véspera da Ressurreição de Cristo, a Saturday")
                (2017 12 22 t "Winter Solstice at UTC+8 (gov.mo 2017 list)")
                (2017 12 21 nil "not the solstice day at Macao time")
                (2017 1 2 nil "New Year on a Sunday: no substitute (the gov.mo exemption is civil-service only)")
                (2020 10 2 t "day following National Day and day following Chong Chao on one date")
                (2020 10 5 nil "the 2020 'overlapping' exemption is civil-service only")
                (2022 10 3 nil "compensatory rest day (ETAPM art. 79.º n.º 4): civil-service only")
                (2025 10 7 t "OE 60/2000 art. 1.º 3): the day following Chong Chao")))
  (ok (eq :primary (mo-confidence 2000)))
  (ok (eq :primary (mo-confidence 2010)) "rule years between the lists")
  (ok (eq :primary (mo-confidence 2027)))
  (%check-uncovered "MO" 1999 6 1))

;;; --- aliases of renamed states (src/aliases.lisp) ------------------------------------

(deftest no-corpus-aliases-resolve
  "The 0.55.0 aliases start resolving once their target has a calendar."
  (dolist (pair '(("TP" "TL") ("TPTL" "TL")))
    (destructuring-bind (alias target) pair
      (ok (eq (find-calendar alias) (find-calendar target)) (format nil "~a → ~a" alias target))
      (ok (eq (country-calendar alias) (country-calendar target)))
      (ok (string= target (country-calendar-code (country-calendar alias))))
      (ok (holiday-p (find-calendar alias) (make-date 2024 5 20)) "Restoration of Independence Day"))))
