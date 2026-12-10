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
