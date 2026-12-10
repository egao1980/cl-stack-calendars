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
