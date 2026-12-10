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
