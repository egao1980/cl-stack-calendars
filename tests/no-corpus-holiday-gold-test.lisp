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
  (dolist (code '("WS" "MH" "TV" "TL" "MO" "KI" "FM" "SB" "NR" "PW" "MV" "BT"))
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
  (%check-uncovered "WS" 2007 6 1)
  (%check-uncovered "WS" 2007 6 2))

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
  (dolist (pair '(("TP" "TL" (2024 5 20) "Restoration of Independence Day")
                  ("TPTL" "TL" (2024 5 20) "Restoration of Independence Day")
                  ("GEHH" "KI" (2024 7 12) "National Day - Independence Anniversary")))
    (destructuring-bind (alias target (y m d) probe) pair
      (ok (eq (find-calendar alias) (find-calendar target)) (format nil "~a → ~a" alias target))
      (ok (eq (country-calendar alias) (country-calendar target)))
      (ok (string= target (country-calendar-code (country-calendar alias))))
      (ok (holiday-p (find-calendar alias) (make-date y m d)) probe))))

;;; --- Kiribati ----------------------------------------------------------------------

(define-caribbean-gold-tests "KI" kiribati-holidays-calendar)

(deftest ki-statute-spot-dates
  (%spot "KI" '((2000 1 1 t "first covered year: New Year's Day (Act 11 of 1992 Schedule)")
                (2000 1 3 t "s. 2(1): New Year on a Saturday adds Monday 3 January")
                (2000 4 22 t "the day after Good Friday (Act 11 of 1992)")
                (2004 4 10 nil "no day after Good Friday in the 2002 Schedule")
                (2001 3 8 nil "International Women's Day: not before Act 4 of 2002")
                (2003 3 8 t "International Women's Day (Act 4 of 2002)")
                (2003 3 10 t "s. 2(1): 8 March on a Saturday adds Monday 10 March")
                (2002 4 19 nil "National Health Day: Act 4 of 2002 assented 2002-06-22")
                (2003 4 21 t "Easter Monday; also s. 2(1) for Health Day on Saturday 19 April")
                (2001 5 9 t "9 May (Act 11 of 1992)")
                (2003 5 9 nil "no 9 May in the 2002 Schedule")
                (2002 7 11 t "Gospel Day, first year after the 2002 assent")
                (2024 7 15 t "National Day (Unimwane)")
                (2024 7 16 t "National Day (Unaine)")
                (2026 7 13 t "s. 2(1): 11 July Saturday and 12 July Sunday give Monday 13 July")
                (2026 7 14 nil "s. 2(1) names only the Monday next following")
                (2001 8 6 t "first Monday in August (Act 11 of 1992)")
                (2003 8 4 nil "no first Monday in August after Act 4 of 2002")
                (2003 8 5 t "Youth Day, 5 August (Act 4 of 2002)")
                (2023 8 7 t "s. 2(1): Youth Day on a Saturday adds Monday 7 August")
                (2001 12 10 t "10 December (Act 11 of 1992)")
                (2003 12 10 nil "no 10 December after Act 4 of 2002")
                (2003 12 9 t "Human Rights and Peace Day (Act 4 of 2002)")
                (2002 12 9 t "Human Rights and Peace Day, 2002")
                (2002 12 10 nil "10 December gone after the 2002 assent")
                (2020 12 28 t "s. 2(1): Boxing Day on a Saturday adds Monday 28 December")
                (2020 12 29 nil "and no Tuesday")
                (2021 12 27 t "s. 2(3): Boxing Day on a Sunday gives Monday 27 December")
                (2021 12 28 t "s. 2(3): and Tuesday 28 December")
                (2022 12 27 t "s. 2(3): Boxing Day on a Monday adds Tuesday 27 December")))
  (ok (eq :primary (ki-confidence 2001)))
  (ok (eq :secondary (ki-confidence 2002)) "Act 4 of 2002 commencement day not printed")
  (ok (eq :primary (ki-confidence 2004)))
  (ok (eq :secondary (ki-confidence 2010)) "s. 9 Gazette notices (Act 14 of 2005) not found")
  (%check-uncovered "KI" 1999 7 12))

;;; --- Micronesia (Federated States of) ----------------------------------------------

(define-caribbean-gold-tests "FM" micronesia-holidays-calendar)

(deftest fm-statute-spot-dates
  (%spot "FM" '((1992 1 1 t "§ 601(1): the first covered year")
                (1992 10 23 t "§ 602: UN Day on a Saturday is observed on Friday 23 October")
                (1992 10 24 nil "§ 602: the Saturday itself is not a holiday")
                (1993 10 25 t "§ 602: UN Day on a Sunday is observed on Monday 25 October")
                (1993 10 24 nil "§ 602: the Sunday itself is not a holiday")
                (2003 11 11 nil "no 11 November before PL 13-38")
                (2004 11 11 t "PL 13-38 (2004-06-23): the first FSM Veterans of Foreign Wars Day")
                (2009 3 31 nil "no 31 March before PL 16-27")
                (2010 3 31 t "PL 16-27 (2010-03-17): the first Culture and Tradition Day")
                (2012 3 30 t "§ 602: 31 March on a Saturday gives Friday 30 March")
                (2020 11 11 t "the last FSM Veterans of Foreign Wars Day")
                (2021 11 11 t "Veterans Day, renamed by PL 21-209")
                (2020 11 23 nil "PL 21-209 approved 2020-11-24: no Presidents Day in 2020")
                (2021 11 23 t "PL 21-209: the first Presidents Day")
                (2025 11 24 t "§ 602: Presidents Day on a Sunday gives Monday 24 November")
                (2021 12 31 t "§ 602: New Year 2022 on a Saturday gives Friday 31 December 2021")
                (2022 1 1 nil "§ 602: that Saturday is not a holiday")
                (2021 12 24 t "§ 602: Christmas on a Saturday gives Friday 24 December")
                (2022 12 26 t "§ 602: Christmas on a Sunday gives Monday 26 December")
                (2020 5 11 t "§ 602: FSM Day on a Sunday gives Monday 11 May")
                (2025 5 9 t "§ 602: FSM Day on a Saturday gives Friday 9 May")
                (2024 3 1 nil "Yap Day is a state day, out of scope")))
  (ok (eq :primary (fm-confidence 1992)))
  (ok (eq :primary (fm-confidence 2024)))
  (%check-uncovered "FM" 1991 6 3))
;;; --- Solomon Islands --------------------------------------------------------------

(define-caribbean-gold-tests "SB" solomon-islands-holidays-calendar)

(deftest sb-statute-spot-dates
  (%spot "SB" '((2000 1 1 t "Cap. 151 Schedule: New Year's Day, the first covered year")
                (2000 1 3 nil "New Year on a Saturday: no substitute (s. 2(1) moves Sundays only)")
                (2023 1 2 t "s. 2(1): New Year on a Sunday adds Monday 2 January")
                (2024 3 30 t "Schedule: the day after Good Friday")
                (2024 5 20 t "Schedule: Whit Monday")
                (2019 7 8 t "s. 2(1): Independence Day on a Sunday adds Monday 8 July")
                (2021 12 24 nil "Christmas on a Saturday: no substitute")
                (2010 12 27 t "s. 2(1): 26 December on a Sunday adds Monday 27 December")
                (2011 12 26 t "26 December on a Monday (Christmas on the Sunday)")
                (2011 12 27 t "s. 2(2): 26 December on a Monday adds Tuesday 27 December")
                (2005 12 27 t "s. 2(2): the same in 2005")
                (2017 6 17 t "Sovereign's Birthday, Saturday 17 June (LN 68 of 2016)")
                (2017 6 16 t "LN 68 of 2016: Friday 16 June observed")
                (2018 6 16 t "Sovereign's Birthday (estimated): third Saturday in June")
                (2018 6 15 nil "no Friday without a notice")
                (2007 4 23 t "s. 6: LN 137 of 2007")
                (2008 7 8 t "s. 6: LN 481 of 2008")
                (2010 8 4 t "s. 6: LN 72 of 2010, general election")
                (2010 12 24 t "s. 6: LN 179 of 2010 (Christmas)")
                (2010 12 31 t "s. 6: LN 179 of 2010 (New Year)")
                (2014 11 19 t "s. 6: LN 217 of 2014, general election")))
  (ok (eq :primary (sb-confidence 2017)) "LN 68 of 2016 appoints the Sovereign's Birthday")
  (ok (eq :provisional (sb-confidence 2010)) "Sovereign's Birthday estimated")
  (ok (eq :provisional (sb-confidence 2024)) "Sovereign's Birthday estimated")
  (%check-uncovered "SB" 1999 7 7))
;;; --- Nauru -------------------------------------------------------------------------

(define-caribbean-gold-tests "NR" nauru-holidays-calendar)

(deftest nr-statute-spot-dates
  (%spot "NR" '((2016 1 1 nil "1 January 2016 predates the Act (in force 2016-01-29)")
                (2016 2 1 t "s. 81(2)(b): Independence Day on a Sunday gives Monday 1 February (also s. 81(1)(c))")
                (2016 2 2 t "s. 81(2)(b): and Tuesday 2 February")
                (2016 2 3 nil "and no Wednesday")
                (2026 2 2 t "s. 81(2)(b): Independence Day on a Saturday gives Monday 2 February; 1 February (Sunday) moves there too")
                (2026 2 3 t "s. 81(2)(b): and Tuesday 3 February")
                (2026 2 4 nil "the 1 February move adds no third day")
                (2020 2 3 t "s. 81(2)(a): 1 February on a Saturday gives Monday 3 February")
                (2017 1 2 t "s. 81(2)(a): New Year on a Sunday gives Monday 2 January")
                (2022 1 3 t "s. 81(2)(a): New Year on a Saturday gives Monday 3 January")
                (2024 4 2 t "s. 81(1)(f): the Tuesday following Easter Monday")
                (2025 5 19 t "s. 81(2)(a): Constitution Day on a Saturday gives Monday 19 May")
                (2026 5 18 t "s. 81(2)(a): Constitution Day on a Sunday gives Monday 18 May")
                (2019 10 28 t "s. 81(2)(a): Angam Day on a Saturday gives Monday 28 October")
                (2025 10 27 t "s. 81(2)(a): Angam Day on a Sunday gives Monday 27 October")
                (2022 12 26 t "Boxing Day on a Monday")
                (2022 12 27 t "s. 81(2)(c): Christmas on a Sunday gives Tuesday 27 December")
                (2021 12 25 nil "s. 81(2)(d): no holiday on the Saturday")
                (2021 12 27 t "s. 81(2)(d): Christmas on a Saturday gives Monday 27 December")
                (2021 12 28 t "s. 81(2)(d): and Tuesday 28 December")
                (2021 12 29 nil "and no Wednesday")
                (2020 12 28 t "s. 81(2)(a): Boxing Day on a Saturday gives Monday 28 December")
                (2020 12 29 nil "and no Tuesday")))
  (ok (eq :secondary (nr-confidence 2016)) "1 January 2016 predates the Act")
  (ok (eq :primary (nr-confidence 2020)))
  (%check-uncovered "NR" 2015 6 1))
;;; --- Palau ------------------------------------------------------------------------

(define-caribbean-gold-tests "PW" palau-holidays-calendar)

(deftest pw-statute-spot-dates
  (%spot "PW" '((2004 3 15 t "1 PNCA § 701(b): Youth Day, the first covered year")
                (2004 12 31 t "§ 702: New Year 2005 on a Saturday gives Friday 31 December")
                (2005 1 1 t "§ 701(a): the Saturday stays a holiday")
                (2020 3 16 t "§ 702: Youth Day on a Sunday gives Monday 16 March")
                (2018 5 4 t "§ 702: Senior Citizens Day on a Saturday gives Friday 4 May")
                (2019 5 6 t "§ 702: Senior Citizens Day on a Sunday gives Monday 6 May")
                (2022 7 8 t "§ 702: Constitution Day on a Saturday gives Friday 8 July")
                (2020 10 23 t "§ 702: United Nations Day on a Saturday gives Friday 23 October")
                (2021 12 24 t "§ 702: Christmas on a Saturday gives Friday 24 December")
                (2022 12 26 t "§ 702: Christmas on a Sunday gives Monday 26 December")
                (2023 1 2 t "§ 702: New Year on a Sunday gives Monday 2 January")
                (2016 11 25 nil "no Family Day before RPPL 10-15")
                (2017 11 24 t "RPPL 10-15: Family Day, its first year (approval day illegible)")
                (2018 11 23 t "§ 701(h): Family Day, the day after Thanksgiving")
                (2024 11 22 t "§ 701(h): the fourth Friday of November (1 November a Friday)")
                (2024 11 28 t "§ 701(g): Thanksgiving, fourth Thursday")
                (2024 11 29 nil "the day after Thanksgiving is not the fourth Friday in 2024")
                (2024 12 26 nil "no Boxing Day")))
  (ok (eq :primary (pw-confidence 2010)))
  (ok (eq :secondary (pw-confidence 2017)) "RPPL 10-15 approval day illegible")
  (ok (eq :primary (pw-confidence 2024)))
  (%check-uncovered "PW" 2003 6 2))

;;; --- Maldives -----------------------------------------------------------------------

(define-caribbean-gold-tests "MV" maldives-holidays-calendar)

(deftest mv-statute-spot-dates
  ;; Every day is an MMA list row; gold and rows share that source.
  (%spot "MV" '((2016 1 1 t "MMA 2016: New Year, the first covered year")
                (2016 1 12 t "MMA 2016: the Day Maldives Embraced Islam (1 Rabi al-Akhir 1437)")
                (2016 9 13 t "MMA 2016: Eid al-Adha, the third day")
                (2016 9 14 nil "MMA 2016: three Eid al-Adha days only")
                (2017 9 1 t "MMA 2017: Eid al-Adha on a Friday, no substitute")
                (2017 9 4 t "MMA 2017: the fourth Eid al-Adha day")
                (2018 8 19 t "MMA 2018: 'Public holiday' before Hajj Day")
                (2018 8 22 nil "not on the MMA 2018 list (the 6th consecutive day may be a bank working day)")
                (2020 2 3 t "MMA 2020: Parliament reopening")
                (2021 2 4 t "MMA 2021: Parliament reopening")
                (2022 2 3 nil "no Parliament reopening on the 2022 list")
                (2023 6 25 t "MMA 2023: holiday declared by the President")
                (2025 1 2 t "MMA 2025: holiday declared by the President")
                (2026 7 27 t "MMA 2026: the day after Independence Day")
                (2026 12 31 nil "the year-end bank closure is bank-only, out of scope")))
  (let ((cal (find-calendar "MV")))
    (ng (business-day-p cal (make-date 2024 6 7)) "Friday: MMA works Sunday to Thursday")
    (ng (business-day-p cal (make-date 2024 6 8)) "Saturday")
    (ok (business-day-p cal (make-date 2024 6 9)) "Sunday is a working day"))
  (ok (eq :primary (mv-confidence 2016)))
  (ok (eq :primary (mv-confidence 2026)))
  (%check-uncovered "MV" 2015 7 26)
  (%check-uncovered "MV" 2027 7 26))
;;; --- Bhutan -----------------------------------------------------------------------

(define-caribbean-gold-tests "BT" bhutan-holidays-calendar)

(deftest bt-statute-spot-dates
  (%spot "BT" '((2016 1 2 t "MoHCA list 2016-17: Winter Solstice, the first covered day")
                (2016 10 7 nil "Thimphu Drubchoe: Thimphu only, out of scope")
                (2016 10 11 t "MoHCA list 2016-17: Dassain (Thimphu Tshechu the same day)")
                (2016 10 12 nil "Thimphu Tshechu day 2: Thimphu only")
                (2017 2 27 t "MoHCA list 2017-18: Losar, Fire Female Bird year")
                (2017 12 17 t "MoHCA list 2017-18: National Day, the last covered day before the gap")
                (2025 3 1 t "MoHA list 2025: Losar day 2, a Saturday")
                (2025 7 28 t "MoHA list 2025: First Sermon of Lord Buddha")
                (2025 9 28 nil "Thimphu Drubchoe 2025: Thimphu only")
                (2025 11 11 t "MoHA list 2025: Fourth Druk Gyalpo and Descending Day on one date")
                (2026 1 19 t "MoHA list 2026: Traditional Day of Offering")
                (2026 9 22 nil "Thimphu Tshechu 2026: Thimphu only")
                (2026 11 1 t "MoHA list 2026: Coronation and Descending Day on one date")
                (2026 12 17 t "MoHA list 2026: National Day, the last covered day")))
  (ok (eq :primary (bt-confidence 2016)) "MoHCA list 2016-17")
  (ok (eq :primary (bt-confidence 2017)) "MoHCA list 2017-18")
  (ok (eq :primary (bt-confidence 2025)) "MoHA list 2025")
  (ok (eq :primary (bt-confidence 2026)) "MoHA list 2026")
  (%check-uncovered "BT" 2015 12 17)
  (%check-uncovered "BT" 2018 1 2)
  (%check-uncovered "BT" 2027 1 4))
