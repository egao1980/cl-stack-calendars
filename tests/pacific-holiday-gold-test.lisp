(in-package #:cl-stack-calendars/tests)

;;;; #166, Pacific / Asia / Gulf and Dutch Caribbean batches: each calendar
;;;; against the official lists (data/tests/<cc>-holiday-gold.sexp) and statute
;;;; spot dates at each era boundary. The macro and %SPOT come from
;;;; caribbean-holiday-gold-test.lisp.

(defun %corpus-answers-p (code y m d)
  "COUNTRY-CALENDAR CODE answers a year outside the starter's coverage."
  (handler-case (progn (holiday-p (country-calendar code) (make-date y m d)) t)
    (calendar-out-of-range () nil)))

;;; --- Cocos (Keeling) Islands ---------------------------------------------------

(define-caribbean-gold-tests "CC" cocos-keeling-islands-holidays-calendar)

(deftest cc-statute-spot-dates
  (%spot "CC" '((2025 1 27 t "item 13: Australia Day Sunday 26 January -> Monday")
                (2025 1 26 nil "the notices print only the Monday")
                (2026 4 7 t "notice 02/2025: Self-Determination Day on the Tuesday")
                (2026 4 6 t "Easter Monday")
                (2019 4 10 t "notice 01/2019 supersedes 02/2018")
                (2019 4 8 nil "the superseded date")
                (2023 4 21 t "notice 01/2023: Hari Raya Puasa")
                (2023 4 24 nil "the superseded 03/2022 date")
                (2016 12 26 t "item 13: Christmas Sunday -> Monday")
                (2016 12 27 t "item 15: Boxing Day Monday -> Tuesday")
                (2021 12 27 t "item 13: Christmas Saturday -> Monday")
                (2021 12 28 t "item 15: Boxing Day Sunday -> Tuesday")
                (2020 6 8 t "Queen's Birthday proclaimed from 2020")
                (2019 6 10 nil "not proclaimed 2007-2019")
                (2017 9 22 t "Islamic New Year, notice 02/2016 (ss 7-8)")
                (2025 1 29 nil "Chinese New Year is a Christmas Island day")
                (2022 9 22 t "National Day of Mourning, notice 04/2022")))
  (ok (eq :primary (cc-confidence 2020)))
  (ok (eq :provisional (cc-confidence 2014)) "no notice found for 2014")
  (ok (cc-provisional-year-p 2028))
  (ok (signals (holiday-p (find-calendar "CC") (make-date 2006 1 2)) 'calendar-out-of-range))
  (ok (%corpus-answers-p "CC" 2006 1 2) "before 2007 the corpus answers"))

;;; --- Christmas Island ----------------------------------------------------------

(define-caribbean-gold-tests "CX" christmas-island-holidays-calendar)

(deftest cx-statute-spot-dates
  (%spot "CX" '((2013 2 11 t "Chinese New Year Day 1 (Sunday 10 Feb) -> Monday, notice 07/2012")
                (2013 2 12 t "Day 2 (Monday) -> Tuesday, item 15")
                (2026 4 27 t "item 13: Anzac Day Saturday -> Monday")
                (2026 12 28 t "item 14: Boxing Day Saturday -> Monday")
                (2026 10 5 t "Territory Day, first Monday in October")
                (2026 10 6 nil "not 6 October")
                (2020 1 27 nil "Australia Day is not in item 13: no substitute")
                (2023 6 28 t "notice 02/2023 moved Hari Raya Haji")
                (2023 6 29 nil "the superseded date")
                (2025 4 21 nil "no Easter Monday on Christmas Island")
                (2022 9 22 t "National Day of Mourning, notice 03/2022")))
  (ok (eq :primary (cx-confidence 2016)))
  (ok (eq :provisional (cx-confidence 2018)) "no notice found for 2018")
  (ok (%corpus-answers-p "CX" 2005 3 1) "before 2007 the corpus answers"))

;;; --- Guam ----------------------------------------------------------------------

(deftest gu-registration
  (ok (eq :normative (calendar-provenance (find-calendar "GU"))))
  (ok (eq :normative (calendar-provenance (country-calendar "GU")))))

(deftest gu-statute-spot-dates
  ;; 1 GCA § 1000; no yearly list was collected.
  (%spot "GU" '((2004 7 5 nil "P.L. 26-157 § 1000(b): no Monday for a Sunday holiday")
                (2004 12 24 nil "P.L. 27-153 in force only from 30 December 2004")
                (2004 12 31 t "federal practice: New Year 2005 Saturday -> Friday")
                (2010 7 5 t "federal practice: Sunday -> Monday")
                (2023 11 10 t "Veterans' Day Saturday -> Friday")
                (2008 1 21 nil "MLK Day only from P.L. 29-066 (2008-04-25)")
                (2009 1 19 t "MLK Day")
                (2014 3 3 nil "Heritage Day only from P.L. 32-145 (2014-04-28)")
                (2015 3 2 t "Guam History and CHamoru Heritage Day")
                (2022 7 21 t "Liberation Day")
                (2025 11 2 nil "All Souls' Day on a Sunday: federal practice moves it")
                (2025 11 3 t "All Souls' Day, federal practice Monday")
                (2021 6 18 nil "Juneteenth: federal only, not in § 1000")
                (2020 10 12 nil "Columbus Day: removed by P.L. 26-157")))
  (ok (signals (holiday-p (find-calendar "GU") (make-date 2002 7 4)) 'calendar-out-of-range))
  (ok (%corpus-answers-p "GU" 2002 7 4) "before 2003 the corpus answers"))

;;; --- Sint Maarten --------------------------------------------------------------

(define-caribbean-gold-tests "SX" sint-maarten-holidays-calendar)

(deftest sx-statute-spot-dates
  (%spot "SX" '((2016 5 2 t "art. 23(2): Labour Day Sunday -> next working day")
                (2016 5 1 nil "the schedule prints only the Monday")
                (2018 7 2 t "art. 23(3a): Emancipation Day Sunday -> Monday")
                (2017 7 1 t "Emancipation Day on a Saturday stays")
                (2018 11 11 t "Sint Maarten Day on a Sunday stays")
                (2014 12 15 t "Kingdom Day, last kept 2014")
                (2015 12 15 nil "AB 2015, no. 24: Constitution Day instead")
                (2015 10 12 t "Constitution Day, second Monday in October")
                (2025 4 26 t "King's Day Sunday 27 April -> Saturday")
                (2025 4 30 t "Carnival Day ESTIMATE (no schedule found)")))
  (ok (eq :primary (sx-confidence 2020)))
  (ok (sx-provisional-year-p 2025) "Carnival Day 2025 is an estimate")
  (ok (%corpus-answers-p "SX" 2012 4 30) "before 2014 the corpus answers"))

;;; --- Bonaire, Sint Eustatius and Saba --------------------------------------------

(define-caribbean-gold-tests "BQ" bonaire-sint-eustatius-saba-holidays-calendar)

(deftest bq-statute-spot-dates
  ;; Arbeidswet 2000 BES art. 23; no yearly list found.
  (%spot "BQ" '((2014 4 26 t "King's Day Sunday 27 April -> Saturday (NL practice)")
                (2014 4 27 nil "the Sunday is not King's Day")
                (2016 5 2 t "art. 23(2): Labour Day Sunday -> Monday")
                (2016 5 1 nil "1 May 2016 is a Sunday")
                (2021 5 1 t "Labour Day on a Saturday stays")
                (2016 3 27 t "Eerste Paasdag")
                (2016 5 15 t "Eerste Pinksterdag")
                (2010 12 15 nil "Kingdom Day: not in the BES law (civil service only)")
                (2023 9 6 nil "Dia di Himno y Bandera: Bonaire only")
                (2020 4 30 nil "Dia di Rincon: Bonaire only")))
  (ok (eq :secondary (bq-confidence 2025)) "BES Sunday practice for King's Day not confirmed")
  (ok (eq :primary (bq-confidence 2020)))
  (ok (%corpus-answers-p "BQ" 2009 4 30) "before 2010 the corpus answers"))

;;; --- Paraguay ------------------------------------------------------------------

(define-caribbean-gold-tests "PY" paraguay-holidays-calendar)

(deftest py-statute-spot-dates
  (%spot "PY" '((2010 5 14 nil "14 May not a holiday under Ley 8/90")
                (2011 5 14 t "Ley 4316/2011: Bicentenario")
                (2011 5 16 t "Ley 4316/2011: Monday 16 May")
                (2012 5 14 t "Ley 4531/2011: from 2012")
                (2013 3 4 t "Decreto 9393: Héroes to Monday 4 March")
                (2013 3 1 nil "the moved day")
                (2017 8 14 t "Decreto 6292: Asunción to Monday 14 August")
                (2017 8 15 nil "the moved day")
                (2025 12 26 t "Decreto 5040/2025, Ley 7544 art. 4")
                (2026 6 22 t "Decreto 6215/2026: 20 June to Monday 22")
                (2026 6 20 nil "the moved day")
                (2026 6 30 t "one-off national holiday (decree reported by the press)")
                (2026 9 28 t "Boquerón moved to Monday 28 (press)")
                (2024 12 31 nil "asueto: a working day (Ley 7544/2025 art. 7)")
                (2020 3 1 t "Héroes on a Sunday stays: no automatic substitute")
                (2020 3 2 nil "no substitute")))
  (ok (eq :primary (py-confidence 2000)))
  (ok (eq :secondary (py-confidence 2005)) "no decree found; Ley 1723/2001 allowed moves")
  (ok (eq :provisional (py-confidence 2015)) "moves known only from aggregators")
  (ok (eq :secondary (py-confidence 2026)) "one decree read, two from the press"))

;;; --- French Polynesia ----------------------------------------------------------

(define-caribbean-gold-tests "PF" french-polynesia-holidays-calendar)

(deftest pf-statute-spot-dates
  ;; Code du travail Lp. 3223-1; no yearly list. No weekend rule.
  (%spot "PF" '((2011 3 5 t "Arrivée de l'Évangile")
                (2024 6 29 t "Fête de l'Autonomie on a Saturday, no substitute")
                (2025 11 20 t "Matari'i, LP 2025-12")
                (2024 11 20 nil "Matari'i only from 2025-06-20")
                (2026 6 29 nil "29 June repealed by LP 2025-12")
                (2025 5 8 t "Fête de la Victoire 1945")
                (2025 6 9 t "Lundi de Pentecôte")))
  (ok (eq :secondary (pf-confidence 2011)) "the pre-code text was not read")
  (ok (eq :primary (pf-confidence 2020)))
  (ok (%corpus-answers-p "PF" 2010 3 5) "before 2011 the corpus answers"))

;;; --- Tonga -------------------------------------------------------------------------

(define-caribbean-gold-tests "TO" tonga-holidays-calendar)

(deftest to-statute-spot-dates
  (%spot "TO" '((2018 11 5 t "s. 2 proviso: Constitution Day Sunday -> next Monday (PMO 2018)")
                (2018 11 4 nil "the day moves")
                (2018 12 3 t "s. 2 proviso: Tupou I Day Tuesday -> the Monday before (PMO 2018)")
                (2018 12 4 nil "the day moves")
                (2020 6 8 t "Emancipation Day Thursday -> next Monday (PMO 2020)")
                (2020 11 2 t "Constitution Day Wednesday -> the Monday before (PMO 2020)")
                (2020 12 7 t "Tupou I Day Friday -> next Monday (PMO 2020)")
                (2022 12 5 t "Tupou I Day Sunday -> Monday")
                (2023 6 5 t "Emancipation Day Sunday -> Monday (PMO 2023)")
                (2023 11 6 t "Constitution Day Saturday -> Monday (PMO 2023)")
                (2021 7 5 t "further proviso: King's birthday Sunday -> Monday")
                (2021 7 4 nil "the Sunday is not kept")
                (2026 9 17 t "Crown Prince's birthday on a Thursday stays")
                (2021 4 25 t "Anzac Day on a Sunday is not moved")
                (2019 9 19 t "Cabinet day: Pōhiva state funeral (RNZ)")))
  (ok (eq :primary (to-confidence 2020)))
  (ok (eq :secondary (to-confidence 2024)) "Cabinet days not collected")
  (ok (%corpus-answers-p "TO" 2012 6 4) "before 2013 the corpus answers"))

;;; --- Cook Islands ------------------------------------------------------------------

(define-caribbean-gold-tests "CK" cook-islands-holidays-calendar)

(deftest ck-statute-spot-dates
  ;; Public Holidays Act 1999; no yearly list exists.
  (%spot "CK" '((2022 1 3 t "s. 3(2): New Year's Day Saturday -> Monday")
                (2022 1 4 t "s. 3(2): 2 January Sunday -> Tuesday")
                (2022 1 1 nil "the Saturday is not the holiday")
                (2021 12 27 t "Christmas Saturday -> Monday")
                (2021 12 28 t "Boxing Day Sunday -> Tuesday")
                (2016 12 26 t "Boxing Day on a Monday")
                (2016 12 27 t "Christmas Sunday -> the next free weekday")
                (2021 4 25 t "Anzac Day is not moved")
                (2021 4 26 nil "no Monday for Anzac Day")
                (2013 7 5 t "Ra o te Ui Ariki, first Friday of July (2013 No. 4)")
                (2011 7 1 nil "Ra o te Ui Ariki only from 2012")
                (2023 6 5 t "King's Birthday, first Monday in June")))
  (ok (eq :secondary (ck-confidence 2012)))
  (ok (eq :primary (ck-confidence 2020))))

;;; --- Norfolk Island ----------------------------------------------------------------

(define-caribbean-gold-tests "NF" norfolk-island-holidays-calendar)

(deftest nf-statute-spot-dates
  ;; Employment Act 1988 (NI) s. 9 (from 2017); no yearly list.
  (%spot "NF" '((2017 1 1 t "s. 9(a): New Year's Day is kept")
                (2017 1 2 t "s. 9(a): and the next Monday")
                (2020 1 27 t "s. 9(b): Australia Day Sunday -> Monday")
                (2020 1 26 nil "s. 9(b): 'or' - the day moves")
                (2022 3 7 t "s. 9(c): Foundation Day Sunday adds Monday")
                (2019 6 10 t "s. 9(g): Bounty Day Saturday adds Monday")
                (2019 6 17 t "s. 9(h): Sovereign's Birthday after the Bounty Day Monday")
                (2025 6 16 t "s. 9(h): the first Monday after the second Saturday")
                (2025 6 9 t "s. 9(g): Bounty Day Sunday adds Monday 9 June")
                (2025 6 23 nil "not the fourth Monday")
                (2021 12 27 t "s. 9(k): Christmas Saturday -> 27 December")
                (2021 12 28 t "s. 9(l): Boxing Day Sunday -> 28 December")
                (2017 10 9 t "Show Day, second Monday in October")
                (2022 9 22 t "s. 9A: National Day of Mourning")))
  (ok (%corpus-answers-p "NF" 2016 6 13) "before 2017 the corpus answers"))

;;; --- American Samoa ----------------------------------------------------------------

(define-caribbean-gold-tests "AS" american-samoa-holidays-calendar)

(deftest as-statute-spot-dates
  ;; A.S.C.A. § 1.0501, § 7.1205(b); no yearly list.
  (%spot "AS" '((2022 7 16 t "Manu'a Islands Cession Day on a Saturday: no rule")
                (2022 7 15 nil "not a federal day: no Friday")
                (2021 7 5 t "§ 7.1205(b): Independence Day Sunday -> Monday")
                (2020 7 3 t "§ 7.1205(b): Independence Day Saturday -> Friday")
                (2025 4 16 t "Flag Day 125th anniversary (Talanei)")
                (2025 4 18 t "Good Friday")
                (2024 1 15 nil "MLK Day: federal only")
                (2024 10 14 nil "Columbus Day: federal only")))
  (ok (eq :secondary (as-confidence 2025))))

;;; --- Suriname ----------------------------------------------------------------------

(define-caribbean-gold-tests "SR" suriname-holidays-calendar)

(deftest sr-statute-spot-dates
  ;; Besluit Vrije Dagen 1971 as amended; the yearly dates of the religious
  ;; days were not found.
  (%spot "SR" '((2012 2 25 t "S.B. 2012 no. 21: Dag van Bevrijding en Vernieuwing")
                (2011 2 25 nil "not before S.B. 2012 no. 21")
                (2021 2 25 nil "removed by S.B. 2021 no. 27")
                (2007 8 9 t "S.B. 2007 no. 98: Dag der Inheemsen")
                (2011 10 10 nil "Dag der Marrons only from 2012")
                (2012 10 10 t "Dag der Marrons")
                (2021 2 12 nil "Chinese New Year only from 2022")
                (2022 2 1 t "Chinese New Year ESTIMATE")))
  (ok (sr-provisional-year-p 2026) "religious days are estimates")
  (ok (eq :provisional (sr-confidence 2015)))
  (ok (%corpus-answers-p "SR" 2006 11 25) "before 2007 the corpus answers"))

;;; --- Brunei ------------------------------------------------------------------------

(define-caribbean-gold-tests "BN" brunei-holidays-calendar)

(deftest bn-circular-spot-dates
  (%spot "BN" '((2018 6 18 t "Hari Raya Friday 15 June -> Monday 18 (queue)")
                (2018 6 19 t "Hari Raya Sunday 17 June -> Tuesday 19")
                (2018 6 15 nil "Friday: replaced")
                (2006 7 15 t "Saturday holiday stays")
                (2010 9 13 t "Hari Raya: Saturday occupied, Sunday rest -> Monday")))
  (ok (equal '(5 7) (calendar-weekend-days (find-calendar "BN"))) "Friday and Sunday")
  (ok (eq :primary (bn-confidence 2023)))
  (ok (%corpus-answers-p "BN" 2015 2 23) "years with no circular stay on the corpus")
  (ok (%corpus-answers-p "BN" 2021 2 23)))

;;; --- Fiji --------------------------------------------------------------------------

(define-caribbean-gold-tests "FJ" fiji-holidays-calendar)

(deftest fj-gazette-spot-dates
  (%spot "FJ" '((2026 10 12 t "GN 95/2026: Fiji Day (Observed)")
                (2026 10 10 nil "GN 95/2026 rescinds GN 70/2025 (Fiji Day on Saturday)")
                (2023 5 15 t "Day off for Girmit Day")
                (2016 6 24 t "National Sports Day")))
  (ok (%corpus-answers-p "FJ" 2020 9 7) "2018-2022 stay on the corpus")
  (ok (%corpus-answers-p "FJ" 2015 9 7) "before 2016 the corpus answers")
  (ok (%corpus-answers-p "FJ" 2028 10 10) "after 2027 the corpus answers")
  (ok (date-covered-p (calendar-coverage (find-calendar "FJ")) (make-date 2024 1 1)))
  (ng (date-covered-p (calendar-coverage (find-calendar "FJ")) (make-date 2020 1 1)))
  (ok (equal '(2016 . 2027) (coverage-span (calendar-coverage (find-calendar "FJ"))))))

(deftest fj-holidays-between-crosses-the-gaps
  "HOLIDAYS-BETWEEN on COUNTRY-CALENDAR joins starter and corpus pieces."
  (let* ((cc (country-calendar "FJ"))
         (all (holidays-between cc (make-date 2017 12 1) (make-date 2023 1 31)))
         (dates (mapcar (lambda (o) (date-rd (holiday-observance-date o))) all)))
    (ok (member (date-rd (make-date 2017 12 25)) dates) "2017 from the list")
    (ok (member (date-rd (make-date 2023 1 2)) dates) "2023 from the list")
    (ok (every (lambda (o) (holiday-p cc (holiday-observance-date o))) all)
        "each day agrees with HOLIDAY-P")))

;;; --- Curaçao -----------------------------------------------------------------------

(define-caribbean-gold-tests "CW" curacao-holidays-calendar)

(deftest cw-statute-spot-dates
  (%spot "CW" '((2009 12 15 t "Koninkrijksdag, art. 23(1)(j) (P.B. 2008, no. 50)")
                (2011 12 15 nil "left out of the Government list (followed from 2010-10-10)")
                (2011 10 10 t "Dia di Pais Kòrsou (Government list)")
                (2009 10 10 nil "not before country status")
                (2025 4 26 t "King's Day on Sunday -> Saturday before")
                (2016 5 2 t "art. 23(2): Labour Day Sunday -> Monday")
                (2023 5 28 t "Whit Sunday, art. 23(1)(f)")))
  (ok (eq :secondary (cw-confidence 2023)))
  (ok (eq :primary (cw-confidence 2009)))
  (ok (%corpus-answers-p "CW" 2007 10 10) "before 2008 the corpus answers"))

;;; --- Aruba -------------------------------------------------------------------------

(define-caribbean-gold-tests "AW" aruba-holidays-calendar)

(deftest aw-statute-spot-dates
  (%spot "AW" '((2022 5 2 t "art. 22(2): Labour Day Sunday -> Monday")
                (2022 5 1 nil "the Sunday is not kept")
                (2025 4 26 t "King's Day Sunday -> Saturday (DAO)")
                (2017 3 18 t "Flag Day on a Saturday, no substitute")
                (2017 3 17 nil "no Friday substitute")
                (2023 4 9 nil "no Easter Sunday in Aruba")))
  (ok (eq :secondary (aw-confidence 2013)))
  (ok (%corpus-answers-p "AW" 2012 1 25) "before 2013 the corpus answers"))

;;; --- Puerto Rico -------------------------------------------------------------------

(define-caribbean-gold-tests "PR" puerto-rico-holidays-calendar)

(deftest pr-statute-spot-dates
  ;; Ley 111-2014 text (LexJuris); no list.
  (%spot "PR" '((2017 1 1 t "art. 387: Sundays are días de fiesta")
                (2017 1 2 t "art. 387: Sunday -> the next Monday")
                (2022 12 26 t "Christmas Sunday -> Monday")
                (2021 12 25 t "Christmas on a Saturday stays")
                (2021 12 24 nil "no Saturday rule; Christmas Eve is a half day")
                (2015 10 12 t "Día de la Raza, second Monday of October")
                (2015 7 27 nil "Barbosa repealed by Ley 111-2014")
                (2024 3 29 t "Viernes Santo")))
  (ok (eq :secondary (pr-confidence 2020)))
  (ok (%corpus-answers-p "PR" 2014 7 27) "before 2015 the corpus answers"))

;;; --- Bahrain -----------------------------------------------------------------------

(define-caribbean-gold-tests "BH" bahrain-holidays-calendar)

(deftest bh-circular-spot-dates
  (%spot "BH" '((2022 1 2 t "New Year on Saturday compensated on Sunday 2 January")
                (2022 8 8 t "Ashura 2022 (circular)")
                (2022 8 9 t "Ashura 2022 (circular)")
                (2025 7 7 t "Ashura Saturday compensated on Monday 7 July")
                (2026 5 26 t "Arafah Day 2026")
                (2026 5 31 t "Eid al-Adha on Friday compensated on Sunday 31 May")
                (2026 6 16 t "Hijri New Year 1448")))
  (ok (equal '(5 6) (calendar-weekend-days (find-calendar "BH"))) "Friday and Saturday")
  (ok (eq :secondary (bh-confidence 2024)))
  (ok (%corpus-answers-p "BH" 2021 12 16) "before 2022 the corpus answers"))
