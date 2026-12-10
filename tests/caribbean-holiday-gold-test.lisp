(in-package #:cl-stack-calendars/tests)

;;;; Commonwealth Caribbean (#166): each calendar against the official lists
;;;; (data/tests/<cc>-holiday-gold.sexp, gaps for years with no list), the
;;;; secondary lists, and statute spot dates at each era boundary.

(defun %caribbean-gold (name)
  "The fixture data/tests/NAME, or NIL when the code has none."
  (when (probe-file (asdf:system-relative-pathname "cl-stack-calendars"
                                                   (format nil "data/tests/~a" name)))
    (read-data-form (data-path (format nil "tests/~a" name)))))

(defmacro define-caribbean-gold-tests (code constructor)
  "The registered calendar, the :YEAR calendars and COUNTRY-CALENDAR of CODE
against its primary gold, and the registered calendar against its secondary
gold. A code with no list of that kind skips that test."
  (let ((primary (format nil "~(~a~)-holiday-gold.sexp" code))
        (secondary (format nil "~(~a~)-secondary-holiday-gold.sexp" code)))
    `(progn
       (deftest ,(intern (format nil "~a-CARIBBEAN-REGISTRATION" code))
         (let ((cal (find-calendar ,code)))
           (ok (typep cal ',constructor) "find-calendar gives the starter")
           (ok (eq :normative (calendar-provenance cal)))
           (ok (eq :normative (calendar-provenance (country-calendar ,code)))
               "country-calendar defers to the starter")))
       (deftest ,(intern (format nil "~a-CARIBBEAN-GOLD" code))
         (let ((gold (%caribbean-gold ,primary)))
           (if (null gold)
               (skip ,(format nil "~a: no official list found" code))
               (progn
                 (ok (string= ,code (getf gold :country)))
                 (ok (every (lambda (s) (getf s :uri)) (getf gold :sources)))
                 (%report-holiday-gold ,code (%holiday-gold-mismatches
                                              gold (constantly (find-calendar ,code))))
                 (%report-holiday-gold ,(format nil "~a :year" code)
                                       (%holiday-gold-mismatches
                                        gold (lambda (y) (,constructor :year y))))
                 (%report-holiday-gold ,(format nil "country-calendar ~a" code)
                                       (%holiday-gold-mismatches
                                        gold (constantly (country-calendar ,code))))))))
       (deftest ,(intern (format nil "~a-CARIBBEAN-SECONDARY-GOLD" code))
         "LOWER CONFIDENCE: lists that are not the official text."
         (let ((gold (%caribbean-gold ,secondary)))
           (if (null gold)
               (skip ,(format nil "~a: no secondary list" code))
               (progn
                 (ok (eq :secondary (getf gold :confidence)))
                 (%report-holiday-gold ,(format nil "~a (secondary lists)" code)
                                       (%holiday-gold-mismatches
                                        gold (constantly (find-calendar ,code)))))))))))

(defun %spot (code expectations)
  "EXPECTATIONS: ((Y M D HOLIDAYP WHY) …) against FIND-CALENDAR CODE."
  (let ((cal (find-calendar code)))
    (loop for (y m d expected why) in expectations
          do (ok (eq expected (and (holiday-p cal (make-date y m d)) t))
                 (format nil "~a ~4,'0d-~2,'0d-~2,'0d ~:[not a holiday~;holiday~]: ~a"
                         code y m d expected why)))))

;;; --- Trinidad and Tobago -----------------------------------------------------

(define-caribbean-gold-tests "TT" trinidad-and-tobago-holidays-calendar)

(deftest tt-statute-spot-dates
  ;; No official yearly list was found; s. 3(2) and the Notifications.
  (%spot "TT" '((2024 5 31 t "s. 3(2): Corpus Christi and Indian Arrival Day on 30 May (LN 90/2024 names the day)")
                (2025 4 1 t "s. 3(2): Spiritual Baptist Sunday 30 Mar, Eid Mon 31 Mar")
                (2025 3 31 t "Eid-ul-Fitr, LN 108/2025")
                (2018 3 31 t "s. 3(2): Good Friday and Spiritual Baptist on 30 Mar; a Saturday counts")
                (2019 10 28 t "Divali Sunday 27 Oct (LN 296/2019), s. 3(2)")
                (2023 4 22 t "Eid-ul-Fitr appointed for a Saturday, LN 97/2023")
                (2023 4 21 nil "the tabular Eid; the Notification wins")
                (2012 8 13 t "LN 321/2012, s. 4(1)")
                (2017 10 13 t "LN 60/2017, s. 4(1)")
                (2023 8 1 t "Emancipation Day to 2023")
                (2024 8 1 t "African Emancipation Day from LN 68/2024")
                (2025 4 20 nil "Easter Sunday is not scheduled")))
  (ok (eq :provisional (tt-confidence 2005)) "2000-2007: Eid and Divali estimated")
  (ok (eq :primary (tt-confidence 2015)))
  (ok (tt-provisional-year-p 2027))
  (let ((e (first (explain-holiday (find-calendar "TT") (make-date 2025 4 1)))))
    (ok (find-if (lambda (a) (search "19:05 s. 3(2)" a)) (holiday-explanation-authorities e))
        "the substitute day cites s. 3(2)")))

;;; --- Barbados ------------------------------------------------------------------

(define-caribbean-gold-tests "BB" barbados-holidays-calendar)

(deftest bb-statute-spot-dates
  (%spot "BB" '((2012 1 1 nil "'if a week day': a Sunday 1 January is not the holiday")
                (2012 1 2 t "proviso (a)")
                (2010 8 3 t "proviso (b): 1 August on a Sunday, Monday is Kadooment")
                (2016 8 2 t "proviso (b): 1 August on a Monday")
                (2022 12 27 t "proviso (c): Christmas on a Sunday")
                (2021 12 27 t "Boxing Day on a Sunday: proviso (a)")
                (2021 12 26 nil "Boxing Day 'if a week day'")
                (2023 7 31 t "CARICOM 50th, s. 3(2)(a)")
                (2024 5 19 nil "Whit Sunday is not scheduled"))))

;;; --- The Bahamas ---------------------------------------------------------------

(define-caribbean-gold-tests "BS" bahamas-holidays-calendar)

(deftest bs-statute-spot-dates
  ;; No official yearly list was found; the Act, the 2013 and 2016 Acts, S.I.
  ;; 1/2015 and the s. 6 shop-opening notices (which name the holiday).
  (%spot "BS" '((2013 1 10 nil "Majority Rule Day from 2014 (Act 40 of 2013)")
                (2014 1 10 t "Majority Rule Day")
                (2015 1 10 nil "S.I. 1/2015: not a holiday that Saturday")
                (2015 1 12 t "S.I. 1/2015")
                (2012 10 12 t "Discovery Day, 12 October, to 2012")
                (2016 10 12 nil "the second Monday of October from the 2016 Act")
                (2016 10 10 t "National Heroes Day, National Honours Act 2016 s. 10")
                (2022 10 10 t "S.I. 97/2022 shop-opening notice")
                (2023 10 9 t "S.I. 69/2023 shop-opening notice")
                (2021 12 27 t "s. 3 proviso: Boxing Day on a Sunday")
                (2022 12 27 nil "Christmas on a Sunday: the following day is Boxing Day already")
                (2021 7 12 nil "no Saturday substitute (Independence Day Saturday 10 July)")
                (2013 6 7 t "Randol Fawkes Labour Day, Act 9 of 2013")))
  (ok (eq :secondary (bs-confidence 2014)) "National Heroes Day 2013-2015: Act not found")
  (ok (eq :primary (bs-confidence 2020))))

;;; --- Grenada -------------------------------------------------------------------

(define-caribbean-gold-tests "GD" grenada-holidays-calendar)

(deftest gd-statute-spot-dates
  (%spot "GD" '((2020 8 10 nil "Carnival cancelled, Act 3 of 2020")
                (2021 8 10 nil "Carnival cancelled, Act 6 of 2021")
                (2019 8 13 t "Carnival Tuesday (the morning by S.R.O. 15 of 2019)")
                (2024 10 19 t "National Heroes' Day by S.R.O. 29 of 2024")
                (2025 10 20 t "National Heroes' Day Sunday 19 October, Cap. 25 Schedule note")
                (2024 8 5 t "Emancipation Holiday, the first Monday in August, to 2024")
                (2025 8 1 t "Emancipation Day, 1 August, Act 11 of 2025")
                (2025 8 4 nil "the first Monday is no longer the holiday")
                (2033 12 27 nil "Christmas on a Sunday: 27 December only by proclamation")
                (2022 12 27 t "S.R.O. 43 of 2022"))))

;;; --- Saint Kitts and Nevis -------------------------------------------------------

(define-caribbean-gold-tests "KN" saint-kitts-and-nevis-holidays-calendar)

(deftest kn-statute-spot-dates
  (%spot "KN" '((2017 1 3 t "Carnival Day proclaimed for 3 January (New Year's Day kept Monday 2 January)")
                (2017 1 2 t "New Year's Day on a Sunday: the Monday")
                (2016 12 27 t "Christmas on a Sunday: Monday and Tuesday")
                (2021 12 26 nil "Boxing Day moves to the Monday when Christmas is a Saturday")
                (2021 12 27 t "Boxing Day (observed)")
                (2023 8 8 t "Culturama Day: the Tuesday after Emancipation Day (estimated)")
                (2023 8 1 nil "not 1 August")
                (2027 1 28 t "Buckley's Uprising Day from 2027")
                (2026 1 28 nil "not before 2027")
                (2022 8 8 t "post-election holiday 2022")))
  (ok (eq :provisional (kn-confidence 2010)) "Carnival and Culturama estimated"))

;;; --- Montserrat ----------------------------------------------------------------

(define-caribbean-gold-tests "MS" montserrat-holidays-calendar)

(deftest ms-statute-spot-dates
  (%spot "MS" '((2013 3 18 t "St. Patrick's Day Sunday 17 March (S.R.O. 26 of 2013)")
                (2016 12 31 t "Festival Day proclaimed, S.R.O. 2 of 2017")
                (2012 12 31 nil "Festival Day before the Schedule (2017): no proclamation found")
                (2018 12 31 t "Festival Day in the Schedule from Act 3 of 2017")
                (2023 7 12 t "National Day of Prayer and Thanksgiving, S.R.O. 15 of 2023")
                (2022 6 13 nil "Queen's Birthday moved to 2 June (S.R.O. 15 of 2022)")
                (2001 8 6 t "August Monday, the first Monday in August (1999 Schedule)")
                (2024 3 17 nil "a Sunday holiday is kept on the Monday only")
                (2024 3 18 t "St. Patrick's Day kept on Monday 18 March (2024 list)"))))

;;; --- Antigua and Barbuda ---------------------------------------------------------

(define-caribbean-gold-tests "AG" antigua-and-barbuda-holidays-calendar)

(deftest ag-statute-spot-dates
  ;; Only a secondary 2026 list; the Schedule by era.
  (%spot "AG" '((2000 7 3 t "Caricom Day, first Monday of July, 2000")
                (2000 8 1 nil "Carnival Tuesday only from Act 19 of 2000 (28 Dec 2000)")
                (2002 7 1 t "Vere Cornwall Bird (Snr.) Day, July, 2001-2003")
                (2004 12 9 t "Act 1 of 2004: 9 December")
                (2005 1 3 t "Act 10 of 2003: Saturday New Year -> Monday")
                (2011 1 3 nil "Act 8 of 2005: Sunday only (1 Jan 2011 a Saturday)")
                (2015 11 2 t "Independence on a Sunday -> Monday")
                (2010 12 27 t "Christmas Saturday: Boxing Day Sunday -> Monday")
                (2010 12 28 nil "before Act 23 of 2019 only the Monday")
                (2021 12 28 t "Act 23 of 2019: Christmas Saturday -> Monday and Tuesday")
                (2023 12 11 t "Act 23 of 2019: 9 December Saturday -> Monday")
                (2025 11 3 t "Independence Saturday -> Monday (Cabinet confirmation 9 Oct 2025)")
                (2024 5 6 t "Labour Day, first Monday in May")))
  (ok (eq :primary (ag-confidence 2010)))
  (ok (eq :secondary (ag-confidence 2026)))
  (ok (eq :provisional (ag-confidence 2030)) "National Day of Prayer and election days not known ahead"))

;;; --- Bermuda -------------------------------------------------------------------

(define-caribbean-gold-tests "BM" bermuda-holidays-calendar)

(deftest bm-statute-spot-dates
  (%spot "BM" '((2000 5 24 t "Bermuda Day, 24 May (a Wednesday)")
                (2003 5 26 t "Bermuda Day: Saturday 24 May -> Monday")
                (2003 5 24 nil "the Monday is Bermuda Day")
                (2005 6 13 t "Queen's Birthday: the Monday after the second Saturday in June")
                (2007 6 5 t "BR 41/2007")
                (2008 10 13 t "National Heroes Day, second Monday in October, 2008 only")
                (2009 6 15 t "National Heroes Day, third Monday in June, from 2009")
                (2019 5 31 nil "BR 149/2018: not kept")
                (2019 5 24 t "BR 149/2018: kept instead")
                (2024 5 24 t "Friday before the last Monday in May (2020 : 6)")
                (2024 5 31 nil "not the last Friday")))
  (ok (eq :secondary (bm-confidence 2010)) "no list before 2016; Saturday practice")
  (ok (eq :primary (bm-confidence 2024))))

;;; --- Jamaica -------------------------------------------------------------------

(define-caribbean-gold-tests "JM" jamaica-holidays-calendar)

(deftest jm-statute-spot-dates
  (%spot "JM" '((2009 5 25 t "Labour Day Saturday -> Monday (JIS)")
                (2009 5 23 nil "the Monday is Labour Day")
                (2010 12 27 t "s. 7 order (JIS 24 Dec 2010)")
                (2015 12 28 nil "JIS: Boxing Day kept on Saturday 26, no Monday")
                (2020 12 28 nil "JIS: no Monday")
                (2022 8 8 nil "JIS: Independence Day Saturday, Monday a working day")
                (2022 9 19 nil "JIS: no holiday for the Queen's funeral")
                (2016 12 26 t "Christmas Sunday: 26 and 27 (JIS)")
                (2016 12 27 t "Christmas Sunday: 26 and 27 (JIS)")
                (2004 12 27 nil "no s. 7 order found for 2004")))
  (ok (eq :provisional (jm-confidence 2032)) "Boxing Day on a Sunday: needs an order")
  (ok (eq :primary (jm-confidence 2030))))

;;; --- Cayman Islands -------------------------------------------------------------

(define-caribbean-gold-tests "KY" cayman-islands-holidays-calendar)

(deftest ky-statute-spot-dates
  (%spot "KY" '((2010 11 15 t "Remembrance Day: the Monday after the second Sunday")
                (2010 11 8 nil "not the second Monday")
                (2022 1 3 t "para 1: Saturday New Year -> Monday")
                (2022 1 1 nil "the Monday is the holiday")
                (2022 6 3 t "SL 79 of 2021: Platinum Jubilee")
                (2022 6 6 t "SL 79 of 2021: Queen's Birthday")
                (2022 9 19 t "SL 39 of 2022")
                (2024 5 6 t "SL 4 of 2024: Emancipation Day")
                (2022 12 27 t "para 10: Christmas Sunday -> Monday and Tuesday")))
  (ok (handler-case (progn (holiday-p (find-calendar "KY") (make-date 2005 1 1)) nil)
        (calendar-out-of-range () t))
      "rules before the 2007 Revision were not checked")
  (ok (eq :provisional (ky-confidence 2024)) "King's Birthday 2024 estimated")
  (ok (eq :primary (ky-confidence 2022))))

;;; --- Turks and Caicos Islands ---------------------------------------------------

(define-caribbean-gold-tests "TC" turks-and-caicos-islands-holidays-calendar)

(deftest tc-statute-spot-dates
  (%spot "TC" '((2000 8 7 t "Emancipation Day, first Monday in August, 1998 Revision")
                (2010 10 25 t "International Human Rights Day Sunday 24 Oct -> Monday")
                (2014 10 24 nil "repealed by Ord. 2 of 2014")
                (2015 8 3 t "Emancipation Saturday -> Monday (Press Office)")
                (2015 11 27 t "National Day of Thanksgiving, fourth Friday")
                (2019 11 29 t "L.N. 44 of 2019")
                (2019 11 22 nil "L.N. 44 of 2019")
                (2022 6 3 t "L.N. 10 of 2022: Queen's Birthday Friday")
                (2022 6 13 nil "L.N. 10 of 2022: instead of the Monday")
                (2024 11 29 t "last Friday in November (Ord. 5 of 2020)")
                (2025 6 23 t "L.N. 18 of 2025")
                (2026 8 31 t "Constitution Day (Act 16 of 2025)")
                (2026 11 27 nil "Day of Prayer deleted by Act 16 of 2025")))
  (ok (eq :provisional (tc-confidence 2024)) "King's Birthday 2024 estimated")
  (ok (eq :primary (tc-confidence 2022))))

;;; --- Guyana --------------------------------------------------------------------

(define-caribbean-gold-tests "GY" guyana-holidays-calendar)

(deftest gy-statute-spot-dates
  (%spot "GY" '((2021 3 29 t "Phagwah Sunday 28 March: Monday (notice 4 Mar 2021)")
                (2021 10 19 t "Youman Nabi notice")
                (2022 12 27 t "Christmas Sunday: notice of 29 Nov 2022")
                (2023 1 2 t "first week-day of January")
                (2026 11 9 t "Deepavali Sunday 8 November: Monday (notice)")
                (2022 5 2 t "Labour Day Sunday -> Monday")
                (2019 5 6 nil "no Arrival Day substitute before the 2024 notices")))
  (ok (equal '(2026 3 3) (let ((d (gy-phagwah-estimate 2026)))
                          (list (date-year d) (date-month d) (date-day d))))
      "Phagwah estimate")
  (ok (eq :provisional (gy-confidence 2010)) "Hindu and Islamic days estimated")
  (ok (eq :primary (gy-confidence 2024))))

;;; --- Dominica -------------------------------------------------------------------

(define-caribbean-gold-tests "DM" dominica-holidays-calendar)

(deftest dm-statute-spot-dates
  ;; No yearly list found; s. 9 and the confirmatory Orders.
  (%spot "DM" '((2013 11 5 t "s. 9: Independence Sunday 3 Nov, 4 Nov Community Day (S.R.O. 2013)")
                (2017 1 2 t "s. 9: New Year Sunday (Order 2017)")
                (2018 11 5 t "s. 9: Community Day Sunday 4 Nov (Order 2018)")
                (2021 12 27 t "s. 9: Boxing Day Sunday (Order 2021)")
                (2022 12 27 t "s. 9: Christmas Sunday (Order 2022)")
                (2016 5 2 t "s. 9: Labour Day Sunday")
                (2019 9 19 t "S.R.O. 35 of 2019")
                (2020 2 24 t "Carnival Monday")))
  (ok (eq :primary (dm-confidence 2010))))

;;; --- Saint Lucia ----------------------------------------------------------------

(define-caribbean-gold-tests "LC" saint-lucia-holidays-calendar)

(deftest lc-statute-spot-dates
  (%spot "LC" '((2004 2 23 t "Schedule note: Independence Sunday (Cabinet notice 2004)")
                (2004 12 27 t "Schedule note: Boxing Day Sunday (GIS 2004)")
                (2005 1 3 t "Schedule note: 2 January Sunday (GIS 2004)")
                (2023 1 3 t "Schedule note: 1 January Sunday, 2 January a holiday (ECCB)")
                (2003 5 21 t "Cabinet one-off")
                (2024 9 27 t "Act 13 of 2024")
                (2009 7 21 nil "bank-only notice: not a public holiday here")))
  (ok (eq :secondary (lc-confidence 2010)) "Thanksgiving date and Carnival unsettled"))

;;; --- Anguilla -------------------------------------------------------------------

(define-caribbean-gold-tests "AI" anguilla-holidays-calendar)

(deftest ai-statute-spot-dates
  (%spot "AI" '((2039 5 31 t "reg. 1(1)(d): Whit Monday on 30 May, Anguilla Day on 31 May")
                (2026 12 18 t "reg. 1(1)(f): 19 December Saturday, the previous Friday")
                (2015 12 21 t "2015 list: kept on the Monday")))
  (ok (handler-case (progn (holiday-p (find-calendar "AI") (make-date 2005 1 1)) nil)
        (calendar-out-of-range () t))
      "no list before 2011")
  (ok (eq :provisional (ai-confidence 2030)))
  (ok (eq :primary (ai-confidence 2020))))

;;; --- Belize ---------------------------------------------------------------------

(define-caribbean-gold-tests "BZ" belize-holidays-calendar)

(deftest bz-statute-spot-dates
  (%spot "BZ" '((2028 3 6 t "s. 3(4): 9 March Thursday, the preceding Monday")
                (2029 10 15 t "s. 3(4): 12 October Friday, the following Monday")
                (2033 12 25 t "s. 3(2): Christmas Sunday stays, Monday is Boxing Day")))
  (ok (eq :primary (bz-confidence 2024)))
  (ok (eq :provisional (bz-confidence 2030)) "the Minister moves days by notice each year"))

;;; --- Saint Vincent and the Grenadines --------------------------------------------

(define-caribbean-gold-tests "VC" saint-vincent-and-the-grenadines-holidays-calendar)

(deftest vc-statute-spot-dates
  (%spot "VC" '((2020 7 6 nil "S.R.&O. 21 of 2020: Carnival moved")
                (2020 8 3 t "S.R.&O. 21 of 2020")
                (2025 5 21 t "Act 14 of 2024: Spiritual Baptist Liberation Day")))
  (ok (equal '(2028 7 10) (let ((d (vc-carnival-monday-estimate 2028)))
                           (list (date-year d) (date-month d) (date-day d)))))
  (ok (eq :secondary (vc-confidence 2022)) "the Act's text was not seen"))

;;; --- British Virgin Islands --------------------------------------------------------

(define-caribbean-gold-tests "VG" british-virgin-islands-holidays-calendar)

(deftest vg-statute-spot-dates
  (%spot "VG" '((2026 6 30 t "S.I. 2025 No. 94: Nottingham Estate 250th")
                (2027 12 28 t "S.I. 2026 No. 79: Boxing Day Sunday")))
  (ok (eq :secondary (vg-confidence 2020)))
  (ok (eq :provisional (vg-confidence 2030))))
