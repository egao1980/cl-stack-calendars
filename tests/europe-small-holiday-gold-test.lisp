(in-package #:cl-stack-calendars/tests)

;;;; Small European states and territories (#166): each calendar against the
;;;; official lists (data/tests/<cc>-holiday-gold.sexp, gaps for years with no
;;;; list) and statute spot dates at each era boundary. The macro and %SPOT
;;;; come from caribbean-holiday-gold-test.lisp.

;;; --- Gibraltar -----------------------------------------------------------------

(define-caribbean-gold-tests "GI" gibraltar-holidays-calendar)

(deftest gi-statute-spot-dates
  (%spot "GI" '((2011 4 28 nil "Workers' Memorial Day only from LN. 2012/002")
                (2012 4 30 t "Workers' Memorial Day Saturday 28 April -> Monday")
                (2013 4 26 t "LN. 2012/146: the Friday before a Sunday 28 April")
                (2013 4 29 nil "not the Monday in 2013")
                (2016 9 5 t "National Day moved by LN. 2016/005")
                (2016 9 12 nil "not the Monday after in 2016")
                (2008 5 5 t "May Day on the first Monday 2007-2011")
                (2008 5 1 nil "not 1 May in 2008")
                (2020 12 28 t "Boxing Day Saturday -> Monday")
                (2020 12 26 nil "the Orders list only the day kept")
                (2021 3 8 nil "Commonwealth Day in March only to 2020")
                (2025 2 17 t "Winter Midterm Bank Holiday, LN. 2024/216")
                (2023 6 19 t "King's Birthday moved by LN. 2023/039")
                (2023 6 12 nil "the first date of the 2023 Order")))
  (ok (eq :provisional (gi-confidence 2002)) "no Order for 2002 found")
  (ok (eq :primary (gi-confidence 2015)))
  (ok (gi-provisional-year-p 2027) "the 2027 Order was not found")
  (let ((e (first (explain-holiday (find-calendar "GI") (make-date 2022 9 12)))))
    (ok (find-if (lambda (a) (search "1973-20" a)) (holiday-explanation-authorities e))
        "the substitute day cites the Act and the Orders")))

;;; --- Jersey ----------------------------------------------------------------------

(define-caribbean-gold-tests "JE" jersey-holidays-calendar)

(deftest je-statute-spot-dates
  (%spot "JE" '((2000 1 3 t "R&O.9317 (1998)")
                (2002 6 4 t "R&O.90/2001: Spring Bank Holiday on 4 June 2002")
                (2002 5 27 nil "not the last Monday of May in 2002")
                (2004 12 27 t "1952 Act: Boxing Day on a Sunday -> 27 December")
                (2004 12 28 t "R&O.123/2004: Christmas on a Saturday -> 28 December")
                (2005 1 3 t "R&O.123/2004: New Year's Day on a Saturday -> 3 January")
                (2006 1 2 t "1952 Act: New Year's Day on a Sunday -> 2 January")
                (2009 12 28 t "R&O.108/2009: 28 December for Saturday 26 December")
                (2009 12 26 nil "R&O.108/2009 replaced the 26th")
                (2016 12 27 t "2010 Act para 7(5): 26 December a Monday -> Tuesday 27th also")
                (2021 5 9 nil "Liberation Day on a Sunday: no holiday, no substitute")
                (2021 5 10 nil "no Monday for Liberation Day")
                (2026 5 9 t "Liberation Day on a Saturday is kept")
                (2020 5 4 t "Early May Bank Holiday not moved in 2020")
                (2020 5 8 t "R&O.87/2019: VE Day 75")
                (2024 7 15 t "R&O.36/2024: royal visit")))
  (ok (eq :secondary (je-confidence 2005)) "1952 Act: whether a week day includes a Saturday")
  (ok (eq :primary (je-confidence 2020))))

;;; --- Guernsey --------------------------------------------------------------------

(define-caribbean-gold-tests "GG" guernsey-holidays-calendar)

(deftest gg-statute-spot-dates
  (%spot "GG" '((2000 1 3 t "Ordinance No. XXV of 1998")
                (2002 6 3 t "Ordinance No. IX of 2001: Golden Jubilee")
                (2002 5 27 nil "Ordinance No. IX of 2001: not a public holiday")
                (2004 12 27 t "Boxing Day on a Sunday -> 27 December (1994 Ordinance)")
                (2004 12 28 t "Ordinance No. XXXIII of 2004")
                (2010 5 9 nil "Ordinance No. XXII of 2010")
                (2010 5 10 t "Ordinance 2009 s. 2")
                (2011 1 3 t "2009 s. 1(c): New Year's Day on a Saturday")
                (2011 1 1 nil "2009 s. 1(a): New Year's Day if a weekday")
                (2015 12 28 t "2009 s. 1(k): Boxing Day on a Saturday")
                (2016 12 27 t "2009 s. 1(j): Christmas Day on a Sunday")
                (2020 5 4 nil "Ordinance No. XXIII of 2019")
                (2005 8 29 t "Summer Bank Holiday, s. 1(h) (the corpus has none)")
                (2024 7 16 nil "royal visit: no instrument found, not on the gov.gg list")))
  (ok (eq :secondary (gg-confidence 2007)) "the 1994 text was not read")
  (ok (eq :primary (gg-confidence 2015))))

;;; --- Monaco ----------------------------------------------------------------------

(define-caribbean-gold-tests "MC" monaco-holidays-calendar)

(deftest mc-statute-spot-dates
  (%spot "MC" '((2013 1 27 t "Sainte Dévote on a Sunday stays (circular 2013)")
                (2013 1 28 nil "no Monday for Sainte Dévote")
                (2009 11 2 t "Toussaint reported to the Monday (circular 2009)")
                (2009 11 1 nil "the circular names the Monday only")
                (2000 11 20 t "Fête du Prince on a Sunday -> Monday (Loi 798 art. 1 al. 2)")
                (2013 12 8 t "Immaculée Conception kept on a Sunday in 2013")
                (2019 12 9 t "circular 2019-13: Immaculée Conception on the Monday")
                (2027 12 25 t "Noël on a Saturday is not moved")
                (2027 12 27 nil "no Monday for a Saturday")
                (2011 7 2 t "Loi n° 1.379: princely wedding, a Saturday")))
  (ok (eq :provisional (mc-confidence 2030)) "8 December 2030 is a Sunday: no rule says which day")
  (ok (eq :primary (mc-confidence 2025))))

;;; --- Canary Islands --------------------------------------------------------------

(define-caribbean-gold-tests "IC" canary-islands-holidays-calendar)

(deftest ic-statute-spot-dates
  (%spot "IC" '((2007 4 5 nil "Decreto 126/2006 leaves out Jueves Santo")
                (2005 12 26 nil "Decreto 88/2004: no Monday for Christmas on a Sunday")
                (2011 12 26 t "Decreto 88/2010: Monday after Christmas")
                (2021 5 31 nil "Decreto 110/2020: Día de Canarias on a Sunday not moved")
                (2010 5 31 t "Decreto 120/2009: Día de Canarias on Monday 31 May")
                (2002 7 25 t "Decreto 173/2001: Santiago Apóstol")
                (2006 7 25 nil "from 2006 the island days replace Santiago")
                (2028 1 6 t "a rule day in a provisional year")))
  (ok (eq :primary (ic-confidence 2020)))
  (ok (ic-provisional-year-p 2028) "Mondays for Sunday holidays need the 2028 decree"))

;;; --- Iceland ---------------------------------------------------------------------

(define-caribbean-gold-tests "IS" iceland-holidays-calendar)

(deftest is-statute-spot-dates
  ;; No official yearly list; Act 88/1971 6. gr. and Almanak Háskóla Íslands.
  (%spot "IS" '((2024 4 25 t "Sumardagurinn fyrsti, Almanak 2024")
                (2025 4 24 t "Sumardagurinn fyrsti, Almanak 2025")
                (2026 4 23 t "Sumardagurinn fyrsti, Almanak 2026")
                (2027 4 22 t "Sumardagurinn fyrsti, Almanak 2027")
                (2000 4 20 t "Skírdagur and Sumardagurinn fyrsti on one day, no extra day")
                (2000 4 21 t "Föstudagurinn langi")
                (2025 8 4 t "Frídagur verslunarmanna, first Monday in August")
                (2025 6 17 t "Þjóðhátíðardagurinn")
                (2025 12 24 nil "aðfangadagur only from 13:00, a part day")
                (2025 12 31 nil "gamlársdagur only from 13:00, a part day")
                (2022 12 26 t "Annar dagur jóla on a Monday; no substitutes"))))

;;; --- Liechtenstein ---------------------------------------------------------------

(deftest li-registration
  (ok (eq :normative (calendar-provenance (find-calendar "LI"))))
  (ok (eq :normative (calendar-provenance (country-calendar "LI")))))

(deftest li-statute-spot-dates
  ;; ArG Art. 18 Abs. 2; the LLV calendars 2024, 2025, 2027 list these days
  ;; with the state-staff days off, which are out of scope.
  (%spot "LI" '((2024 5 30 t "Fronleichnam, LLV 2024")
                (2025 8 15 t "Maria Himmelfahrt, Staatsfeiertag")
                (2025 11 1 t "Allerheiligen on a Saturday (LLV 2025 leaves weekend days out)")
                (2027 9 8 t "Maria Geburt, LLV 2027")
                (2027 12 8 t "Maria Empfängnis, LLV 2027")
                (2024 3 29 nil "Karfreitag: state staff only, not in Art. 18")
                (2025 5 30 nil "Feiertagsbrücke: state staff only")
                (2027 1 2 nil "Berchtoldstag: state staff only")
                (2025 12 24 nil "Hl. Abend: state staff only"))))

;;; --- Åland -----------------------------------------------------------------------

(deftest ax-registration
  (ok (eq :normative (calendar-provenance (find-calendar "AX"))))
  (ok (eq :normative (calendar-provenance (country-calendar "AX")))))

(deftest ax-statute-spot-dates
  ;; Kyrkolagen and semesterlagen as in FI; no yearly list exists.
  (%spot "AX" '((2025 6 20 t "Midsommarafton, the Friday before 21 June")
                (2025 6 21 t "Midsommardagen, the Saturday after 19 June")
                (2025 11 1 t "Alla helgons dag, the Saturday after 30 October")
                (2024 11 2 t "Alla helgons dag 2024")
                (2023 12 6 t "Självständighetsdagen, lag 388/1937")
                (2025 6 9 nil "självstyrelsedagen: Åland and municipal offices only")
                (2025 3 31 nil "30 March is a flag day only (2025-03-30 is a Sunday)")
                (2025 12 31 nil "nyårsafton has no statutory basis")))
  (dolist (y '(2005 2023 2024 2026))
    (flet ((rds (code)
             (sort (mapcar (lambda (o) (date-rd (holiday-observance-date o)))
                           (holidays-between (find-calendar code)
                                             (make-date y 1 1) (make-date y 12 31)))
                   #'<)))
      (ok (equal (rds "AX") (rds "FI")) (format nil "AX and FI agree in ~d" y)))))

;;; --- North Macedonia -------------------------------------------------------------

(define-caribbean-gold-tests "MK" north-macedonia-holidays-calendar)

(deftest mk-statute-spot-dates
  (%spot "MK" '((2016 5 3 nil "чл. 3: 1 May on a Sunday, 2 May is Easter Monday, no further day")
                (2020 5 25 t "чл. 3: Cyril and Methodius and Ramazan Bajram on Sunday 24 May")
                (2020 5 26 nil "one substitute for both")
                (2025 3 31 t "чл. 3: Ramazan Bajram on Sunday 30 March")
                (2025 5 26 nil "a Saturday holiday is not replaced")
                (2025 1 6 nil "Badnik: чл. 4, Orthodox believers only")
                (2025 6 6 nil "Kurban Bajram: чл. 4, Muslim believers only")))
  (ok (eq :primary (mk-confidence 2015)))
  (ok (mk-provisional-year-p 2026) "Ramazan Bajram estimated: no programme found"))

;;; --- Montenegro ------------------------------------------------------------------

(deftest me-registration
  (ok (eq :normative (calendar-provenance (find-calendar "ME"))))
  (ok (eq :normative (calendar-provenance (country-calendar "ME")))))

(deftest me-statute-spot-dates
  ;; No yearly list; the law and the Ministry of Labour notices.
  (%spot "ME" '((2017 1 2 t "čl. 2: New Year, second day")
                (2017 1 3 t "čl. 3: first day on a Sunday, two following days off")
                (2022 1 3 t "čl. 3: second day on a Sunday, the Monday off")
                (2022 1 4 nil "only one day for a Sunday second day")
                (2022 11 13 t "Njegošev dan 2022: one day (notice 07.11.2022)")
                (2022 11 14 nil "no substitute in 2022 (notice 07.11.2022)")
                (2023 11 14 t "Njegošev dan two days from 2023 (notice 31.10.2023)")
                (2024 5 22 t "Dan nezavisnosti, notice 09.05.2024")
                (2026 7 14 t "Dan državnosti, notice 08.07.2026")
                (2026 11 14 t "Njegošev dan second day on a Saturday (notice 09.11.2026)")
                (2026 11 16 nil "a Saturday is not replaced")
                (2025 1 7 nil "Božić: paid leave for believers only"))))

;;; --- Kosovo ----------------------------------------------------------------------

(define-caribbean-gold-tests "XK" kosovo-holidays-calendar)

(deftest xk-statute-spot-dates
  (%spot "XK" '((2025 4 21 t "neni 2.1 (j)-(k): both Easter Mondays on one day")
                (2025 4 22 nil "one day for both Easters (2025 calendar)")
                (2024 2 19 t "neni 4: Independence Day on a Saturday -> Monday")
                (2022 1 3 t "neni 4: 1-2 January on Saturday and Sunday -> Monday")
                (2022 1 4 t "neni 4: ... and Tuesday (the following working days)")
                (2009 2 17 t "first Independence Day under the law")
                (2024 11 28 nil "neni 5.5: a memorial day, no day off")))
  (ok (eq :primary (xk-confidence 2025)))
  (ok (eq :provisional (xk-confidence 2015)) "Bajram estimated: no calendar found")
  (ok (xk-provisional-year-p 2026) "after the last calendar found"))

;;; --- Moldova ---------------------------------------------------------------------

(deftest md-statute-spot-dates
  ;; No yearly list; Codul muncii art. 111 alin. (1).
  (%spot "MD" '((2025 1 8 t "lit. b): 7 and 8 January")
                (2025 4 28 t "lit. e): Paştele Blajinilor, Monday a week after Easter (20 Apr)")
                (2013 12 25 nil "25 December only from LP310/2013")
                (2014 12 25 t "lit. i1), from 2014")
                (2025 8 31 t "lit. i): Limba noastră")
                (2025 3 10 nil "no weekend rule: 8 March on a Saturday is not replaced")))
  (ok (eq :normative (calendar-provenance (country-calendar "MD"))))
  (ok (eq :secondary (md-confidence 2020)) "government transfers (alin. 5) not collected"))

;;; --- Albania ---------------------------------------------------------------------

(define-caribbean-gold-tests "AL" albania-holidays-calendar)

(deftest al-statute-spot-dates
  (%spot "AL" '((2025 4 21 t "both Easters on 20 April: one Monday")
                (2025 4 22 nil "no second Monday in 2025")
                (2022 1 4 t "1-2 January on the weekend -> Monday and Tuesday")
                (2022 5 3 t "1 May on a Sunday, Monday 2 May is Bajram -> Tuesday")
                (2023 11 22 nil "Dita e Alfabetit from 2024")
                (2025 5 15 nil "VKM day for some state institutions only")
                (2020 10 19 nil "19 October replaced by 5 September (Law 1/2018)")))
  (ok (eq :provisional (al-confidence 2020)) "no 2020 list: Bajram estimated")
  (ok (eq :primary (al-confidence 2024)))
  (ok (eq :provisional (al-confidence 2026)) "the lists give provisional Bajram dates")
  (ok (al-provisional-year-p 2028) "after the last list"))

;;; --- Holy See --------------------------------------------------------------------

(deftest va-statute-spot-dates
  ;; RGCR art. 50; no yearly list.
  (%spot "VA" '((2025 8 14 t "n. 7: the eve of the Assumption")
                (2025 8 16 t "n. 7: the day after (a Saturday)")
                (2025 12 27 t "n. 9: San Giovanni")
                (2025 4 22 t "n. 6: Easter Tuesday")
                (2025 2 11 t "n. 3: founding of the State")
                (2025 3 13 t "n. 1: Francis's anniversary (died 21 Apr 2025)")
                (2025 5 8 nil "the election day is no anniversary")
                (2026 5 8 t "n. 1: Leo XIV's first anniversary")
                (2013 3 13 nil "the election day itself")
                (2005 10 16 nil "John Paul II died 2 Apr 2005")))
  (ok (eq :normative (calendar-provenance (country-calendar "VA"))))
  (ok (eq :secondary (va-confidence 2025)) "no official yearly list"))

;;; --- Isle of Man -----------------------------------------------------------------

(define-caribbean-gold-tests "IM" isle-of-man-holidays-calendar)

(deftest im-statute-spot-dates
  (%spot "IM" '((2025 7 7 t "Tynwald Day on a Saturday -> Monday (gov.im 2025)")
                (2025 7 5 nil "the list names only the Monday")
                (2021 8 27 t "TT replacement bank holiday")
                (2021 6 4 nil "no TT holiday in June 2021")
                (2027 6 4 t "TT estimate: first Friday of June")))
  (ok (eq :secondary (im-confidence 2020)) "the Act was not read")
  (ok (im-provisional-year-p 2027) "the 2027 TT day is not published"))
