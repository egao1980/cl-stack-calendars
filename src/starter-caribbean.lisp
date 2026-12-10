(in-package #:cl-stack-calendars)

;;;; Commonwealth Caribbean public holidays (egao1980/cl-stack-calendars#166).
;;;; docs/NEW-COUNTRY.md: statute days as rules citing the Act and Schedule,
;;;; observance as the statute's own rule module (src/logic/rules.lisp),
;;;; proclaimed and appointed days from data/<cc>/proclaimed.sexp. Research:
;;;; one primary-source file per code (acts, eras, yearly notices, official
;;;; lists); docs/AUTHORITIES.md has the sources and what stays open.

;;; --- Trinidad and Tobago ---------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +tt-act+
    "Public Holidays and Festivals Act Chap. 19:05 s. 3(1) and Schedule (laws.gov.tt revision to 31 Dec 2014)"))

(define-calendar trinidad-and-tobago-holidays-calendar
    (:register "TT" :constructor trinidad-and-tobago-holidays-calendar :coverage (2000))
  (:fixed "New Year's Day" 1 1 :observed :tt-chap-19-05-s-3-2 :authority #.+tt-act+)
  (:fixed "Spiritual Baptist Liberation Day" 3 30 :observed :tt-chap-19-05-s-3-2
   :authority "Chap. 19:05 Schedule (LN 32/1996)")
  (:easter "Good Friday" -2 :observed :tt-chap-19-05-s-3-2 :authority #.+tt-act+)
  (:easter "Easter Monday" 1 :observed :tt-chap-19-05-s-3-2 :authority #.+tt-act+)
  (:fixed "Indian Arrival Day" 5 30 :observed :tt-chap-19-05-s-3-2
   :authority "Chap. 19:05 Schedule (58/1996)")
  (:easter "Corpus Christi" 60 :observed :tt-chap-19-05-s-3-2
   :authority "Chap. 19:05 Schedule: the first Thursday after Trinity Sunday")
  (:fixed "Labour Day" 6 19 :observed :tt-chap-19-05-s-3-2 :authority #.+tt-act+)
  (:fixed "Emancipation Day" 8 1 :to 2023 :observed :tt-chap-19-05-s-3-2 :authority #.+tt-act+)
  (:fixed "African Emancipation Day" 8 1 :from 2024 :observed :tt-chap-19-05-s-3-2
   :authority "Public Holidays and Festivals (Amendment to Schedule) Order, 2024 (LN 68/2024, 18 Apr 2024)")
  (:fixed "Independence Day" 8 31 :observed :tt-chap-19-05-s-3-2 :authority #.+tt-act+)
  (:fixed "Republic Day" 9 24 :observed :tt-chap-19-05-s-3-2 :authority #.+tt-act+)
  (:fixed "Christmas Day" 12 25 :observed :tt-chap-19-05-s-3-2 :authority #.+tt-act+)
  (:fixed "Boxing Day" 12 26 :observed :tt-chap-19-05-s-3-2 :authority #.+tt-act+)
  (:computed "Eid-ul-Fitr" (appointed-dates "tt/proclaimed.sexp" "Eid-ul-Fitr")
   :observed :tt-chap-19-05-s-3-2
   :authority "Chap. 19:05 Schedule: Eid-ul-Fitr, date appointed by the President by Notification (data/tt/proclaimed.sexp, each with its Legal Notice)")
  (:computed "Eid-ul-Fitr (estimated)" (unless-appointed "tt/proclaimed.sexp" "Eid-ul-Fitr" #'eid-al-fitr)
   :observed :tt-chap-19-05-s-3-2
   :authority "Chap. 19:05 Schedule: Eid-ul-Fitr; ESTIMATE, the tabular 1 Shawwal, only in a year with no Notification found (the Notifications are often a day later)")
  (:computed "Divali" (appointed-dates "tt/proclaimed.sexp" "Divali")
   :observed :tt-chap-19-05-s-3-2
   :authority "Chap. 19:05 Schedule: Divali, date appointed by the President by Notification (data/tt/proclaimed.sexp, each with its Legal Notice)")
  (:computed "Divali (estimated)" (unless-appointed "tt/proclaimed.sexp" "Divali" #'my-deepavali-estimate)
   :observed :tt-chap-19-05-s-3-2
   :authority "Chap. 19:05 Schedule: Divali; ESTIMATE (MY-DEEPAVALI-ESTIMATE), only in a year with no Notification found"))

(define-proclaimed-days "TT" trinidad-and-tobago-holidays-calendar "tt/proclaimed.sexp"
  :years ((2000 2007 :provisional) (2027 nil :provisional)))

;;; --- Barbados --------------------------------------------------------------

(define-calendar barbados-holidays-calendar
    (:register "BB" :constructor barbados-holidays-calendar :coverage (2000))
  (:fixed "New Year's Day" 1 1 :observed :bb-cap-352-proviso-a
   :authority "Public Holidays Act Cap. 352 s. 3(1), First Schedule item 1")
  (:fixed "Errol Barrow Day" 1 21 :observed :bb-cap-352-proviso-a
   :authority "Cap. 352 First Schedule item 2 (in the L.R.O. 1998 Schedule)")
  (:easter "Good Friday" -2 :authority "Cap. 352 First Schedule item 3")
  (:easter "Easter Monday" 1 :authority "Cap. 352 First Schedule item 4")
  (:fixed "National Heroes Day" 4 28 :observed :bb-cap-352-proviso-a
   :authority "Cap. 352 First Schedule item 5")
  (:fixed "May Day" 5 1 :observed :bb-cap-352-proviso-a :authority "Cap. 352 First Schedule item 6")
  (:easter "Whit Monday" 50 :authority "Cap. 352 First Schedule item 7")
  (:fixed "Emancipation Day" 8 1 :observed :bb-cap-352-proviso-b :authority "Cap. 352 First Schedule item 8")
  (:nth-weekday "Kadooment Day" 8 :monday 1 :authority "Cap. 352 First Schedule item 9: the first Monday in August")
  (:fixed "Independence Day" 11 30 :observed :bb-cap-352-proviso-a
   :authority "Cap. 352 First Schedule item 10")
  (:fixed "Christmas Day" 12 25 :observed :bb-cap-352-proviso-c :authority "Cap. 352 First Schedule item 11")
  (:fixed "Boxing Day" 12 26 :observed :bb-cap-352-proviso-a :authority "Cap. 352 First Schedule item 12"))

(define-proclaimed-days "BB" barbados-holidays-calendar "bb/proclaimed.sexp"
  :years ((2000 nil :primary)))

;;; --- The Bahamas -------------------------------------------------------------

(define-calendar bahamas-holidays-calendar
    (:register "BS" :constructor bahamas-holidays-calendar :coverage (2000))
  (:fixed "New Year's Day" 1 1 :observed :bs-ch-36-s-3
   :authority "Public Holidays Act Ch. 36 s. 3, First Schedule (LRO 1/2017)")
  (:fixed "Majority Rule Day" 1 10 :from 2014 :observed :bs-ch-36-s-3
   :authority "Majority Rule Public Holiday Act, 2013 (No. 40 of 2013) ss. 2-3; first 10 January 2014")
  (:easter "Good Friday" -2 :authority "Ch. 36 First Schedule")
  (:easter "Easter Monday" 1 :authority "Ch. 36 First Schedule: the 1st Monday after Easter")
  (:easter "Whit Monday" 50 :authority "Ch. 36 First Schedule: the 1st Monday after Whitsunday (43 of 1964)")
  (:nth-weekday "Labour Day" 6 :friday 1 :to 2012
   :authority "Ch. 36 First Schedule: Labour Day, the first Friday in June (57 of 1961)")
  (:nth-weekday "Randol Fawkes Labour Day" 6 :friday 1 :from 2013
   :authority "Randol Fawkes Labour Day Act, 2013 (No. 9 of 2013) ss. 2-3, in force 17 May 2013")
  (:fixed "Independence Day" 7 10 :observed :bs-ch-36-s-3 :authority "Ch. 36 First Schedule (11 of 1973)")
  (:nth-weekday "Emancipation Day" 8 :monday 1 :authority "Ch. 36 First Schedule: the 1st Monday in August")
  (:fixed "Discovery Day" 10 12 :to 2012 :observed :bs-ch-36-s-3
   :authority "Ch. 36 First Schedule: 12th of October (the Schedule was not amended; the 2016 Act moved the holiday)")
  (:nth-weekday "National Heroes Day" 10 :monday 2 :from 2013
   :authority "National Honours Act, 2016 (No. 1 of 2016) s. 10: the second Monday in October; 2013-2015 presumed under the National Heroes Act, 2007 (No. 28 of 2007), whose text was not found (secondary)")
  (:fixed "Christmas Day" 12 25 :observed :bs-ch-36-s-3 :authority "Ch. 36 First Schedule")
  (:fixed "Boxing Day" 12 26 :observed :bs-ch-36-s-3 :authority "Ch. 36 First Schedule: Boxing Day (26th of December)"))

(define-proclaimed-days "BS" bahamas-holidays-calendar "bs/proclaimed.sexp"
  :years ((2000 2012 :primary) (2013 2015 :secondary) (2016 nil :primary)))

;;; --- Grenada -----------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +gd-act+
    "Bank Holidays Act Cap. 25, Schedule (as amended to Act 19 of 1999); s. 6: bank holidays are public holidays in all public offices"))

(define-calendar grenada-holidays-calendar
    (:register "GD" :constructor grenada-holidays-calendar :coverage (2000))
  (:fixed "New Year's Day" 1 1 :observed :gd-cap-25-schedule :authority #.+gd-act+)
  (:fixed "Independence Day" 2 7 :observed :gd-cap-25-schedule :authority #.+gd-act+)
  (:easter "Good Friday" -2 :authority #.+gd-act+)
  (:easter "Easter Monday" 1 :authority #.+gd-act+)
  (:fixed "Labour Day" 5 1 :to (2017 5 11) :observed :gd-cap-25-schedule :authority #.+gd-act+)
  (:fixed "Labour Day and Indian Arrival Day" 5 1 :from (2017 5 12) :observed :gd-cap-25-schedule
   :authority "Bank Holidays (Amendment) Act, 2017 (Act No. 2 of 2017), in force 12 May 2017")
  (:easter "Whit Monday" 50 :authority #.+gd-act+)
  (:easter "Corpus Christi" 60 :authority #.+gd-act+)
  (:nth-weekday "Emancipation Holiday" 8 :monday 1 :to 2024
   :authority "Cap. 25 Schedule: the first Monday in August, known as Emancipation Holiday")
  (:fixed "Emancipation Day" 8 1 :from (2025 7 4) :observed :gd-cap-25-schedule
   :authority "Bank Holidays (Amendment) Act, 2025 (Act No. 11 of 2025, 4 July 2025): the first day in August")
  (:nth-weekday "Carnival Monday" 8 :monday 2
   :authority "Cap. 25 Schedule: the second Monday in August (Carnival August Celebrations)")
  (:computed "Carnival Tuesday" (lambda (y) (+ (nth-weekday-of-month y 8 1 2) 1))
   :authority "Cap. 25 Schedule: the day after Carnival Monday, from noon until Act No. 9 of 2023 (in force 1 Sep 2023) made it the whole day; before 2024 the morning was added each year by s. 7 proclamation (S.R.O.s 2011-2023 found, e.g. S.R.O. 26 of 2023), so the whole day is modelled")
  (:fixed "National Heroes' Day" 10 19 :from 2025 :observed :gd-cap-25-schedule
   :authority "Bank Holidays (Amendment) Act, 2024 (passed by the Senate 10 Dec 2024; Act number and assent not found); Cabinet Office lists 2025 and 2026")
  (:fixed "Thanksgiving Day" 10 25 :observed :gd-cap-25-schedule :authority #.+gd-act+)
  (:fixed "Christmas Day" 12 25 :observed :gd-cap-25-schedule :authority #.+gd-act+)
  (:fixed "Boxing Day" 12 26 :observed :gd-cap-25-schedule :authority #.+gd-act+))

(define-proclaimed-days "GD" grenada-holidays-calendar "gd/proclaimed.sexp"
  :years ((2000 2026 :primary) (2027 nil :secondary)))

;;; --- Saint Kitts and Nevis ---------------------------------------------------

(defun kn-carnival-day-estimate (year)
  "2 January, or 3 January when New Year's Day is a Sunday and kept on the
Monday 2 January: the date of every Carnival Day proclamation found."
  (let ((jan-1 (make-date year 1 1)))
    (if (= 7 (date-day-of-week jan-1)) (make-date year 1 3) (make-date year 1 2))))

(defun kn-culturama-day-estimate (year)
  "The Tuesday after Emancipation Day (the first Monday in August): the date
of every Culturama Day proclamation found."
  (+ (nth-weekday-of-month year 8 1 1) 1))

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +kn-act+
    "Public Holidays Act Cap. 23.23, Schedule (s. 2; Revised Edition to 31 Dec 2002)"))

(define-calendar saint-kitts-and-nevis-holidays-calendar
    (:register "KN" :constructor saint-kitts-and-nevis-holidays-calendar :coverage (2000))
  (:fixed "New Year's Day" 1 1 :observed :kn-cap-23-23-schedule :authority #.+kn-act+)
  (:computed "Carnival Day (Last Lap)" (appointed-dates "kn/proclaimed.sexp" "Carnival Day (Last Lap)")
   :authority "Cap. 23.23 s. 5(a): proclaimed each year (data/kn/proclaimed.sexp)")
  (:computed "Carnival Day (Last Lap) (estimated)"
   (unless-appointed "kn/proclaimed.sexp" "Carnival Day (Last Lap)" #'kn-carnival-day-estimate)
   :authority "Cap. 23.23 s. 5(a); ESTIMATE (KN-CARNIVAL-DAY-ESTIMATE), only in a year with no proclamation found")
  (:fixed "Buckley's Uprising Day" 1 28 :from 2027
   :authority "Cabinet decision announced 28 Jan 2026 (PMO release 29 Jan 2026); SKNIS 2027 national holidays; the legal instrument was not found")
  (:easter "Good Friday" -2 :authority "Common-law holiday (Cap. 23.23 Schedule note)")
  (:easter "Easter Monday" 1 :authority #.+kn-act+)
  (:nth-weekday "Labour Day" 5 :monday 1 :authority "Cap. 23.23 Schedule: the first Monday in May")
  (:easter "Whit Monday" 50 :authority #.+kn-act+)
  (:nth-weekday "Emancipation Day" 8 :monday 1
   :authority "Cap. 23.23 Schedule: the first Monday in August, known as Emancipation Day (Act 14 of 1998)")
  (:computed "Culturama Day" (appointed-dates "kn/proclaimed.sexp" "Culturama Day")
   :authority "Cap. 23.23 s. 5(a): proclaimed each year (data/kn/proclaimed.sexp)")
  (:computed "Culturama Day (estimated)"
   (unless-appointed "kn/proclaimed.sexp" "Culturama Day" #'kn-culturama-day-estimate)
   :authority "Cap. 23.23 s. 5(a); ESTIMATE (KN-CULTURAMA-DAY-ESTIMATE), only in a year with no proclamation found")
  (:fixed "National Heroes Day" 9 16 :observed :kn-cap-23-23-schedule
   :authority "Cap. 23.23 Schedule (Act 14 of 1998)")
  (:fixed "Independence Day" 9 19 :observed :kn-cap-23-23-schedule
   :authority "Cap. 23.23 Schedule (Act 17 of 1983)")
  (:fixed "Christmas Day" 12 25 :observed :kn-cap-23-23-christmas
   :authority "Common-law holiday (Cap. 23.23 Schedule note)")
  (:fixed "Boxing Day" 12 26 :observed :kn-cap-23-23-boxing-day :authority #.+kn-act+))

(define-proclaimed-days "KN" saint-kitts-and-nevis-holidays-calendar "kn/proclaimed.sexp"
  :years ((2000 nil :provisional)))

;;; --- Montserrat --------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +ms-act+
    "Public Holidays Act Cap. 6.09, Schedule (Act 14 of 1999; Act 3 of 2017); Public Holidays Act 2024 (Act 13 of 2024), Schedule"))

(define-calendar montserrat-holidays-calendar
    (:register "MS" :constructor montserrat-holidays-calendar :coverage (2000))
  (:fixed "New Year's Day" 1 1 :observed :ms-public-holidays-schedule :authority #.+ms-act+)
  (:fixed "St. Patrick's Day" 3 17 :observed :ms-public-holidays-schedule :authority #.+ms-act+)
  (:easter "Good Friday" -2 :observed :ms-public-holidays-schedule
   :authority "Cap. 6.09 Schedule; from 2024 appointed under Act 13 of 2024 s. 4 (e.g. S.R.O. 11 of 2026)")
  (:easter "Easter Monday" 1 :observed :ms-public-holidays-schedule
   :authority "Cap. 6.09 Schedule; from 2024 appointed under Act 13 of 2024 s. 4 (e.g. S.R.O. 12 of 2026)")
  (:nth-weekday "Labour Day" 5 :monday 1 :observed :ms-public-holidays-schedule
   :authority "Cap. 6.09 Schedule: Labour Monday, the first Monday in May")
  (:easter "Whit Monday" 50 :observed :ms-public-holidays-schedule
   :authority "Cap. 6.09 Schedule; from 2024 appointed under Act 13 of 2024 s. 4 (e.g. S.R.O. 13 of 2026)")
  (:nth-weekday "National Day of Prayer and Thanksgiving" 7 :wednesday 2 :from 2023
   :observed :ms-public-holidays-schedule
   :authority "Public Holidays (Amendment of Schedule) Order 2023 (S.R.O. 15 of 2023, published 31 May 2023); Act 13 of 2024 Schedule (h)")
  (:nth-weekday "August Monday" 8 :monday 1 :to 2016 :observed :ms-public-holidays-schedule
   :authority "Cap. 6.09 Schedule (Act 14 of 1999): the first Monday in August")
  (:nth-weekday "Emancipation Day" 8 :monday 1 :from 2017 :observed :ms-public-holidays-schedule
   :authority "Cap. 6.09 Schedule as substituted by Act 3 of 2017: the first Monday in August, Emancipation Day")
  (:fixed "Christmas Day" 12 25 :observed :ms-public-holidays-schedule :authority #.+ms-act+)
  (:fixed "Boxing Day" 12 26 :observed :ms-public-holidays-schedule :authority #.+ms-act+)
  (:fixed "Festival Day" 12 31 :from (2017 5 8) :observed :ms-public-holidays-schedule
   :authority "Cap. 6.09 Schedule as substituted by Act 3 of 2017 (in force 8 May 2017); Act 13 of 2024 Schedule (l)"))

(define-proclaimed-days "MS" montserrat-holidays-calendar "ms/proclaimed.sexp"
  :years ((2000 2012 :provisional) (2014 2015 :provisional) (2017 2019 :provisional)
          (2027 nil :provisional)))

;;; --- Sovereign's birthday and lunar estimates (KY, TC, GY) -----------------

(defun uk-birthday-monday-estimate (year)
  "The Monday after the second Saturday in June: the usual UK official
birthday plus two days. KY and TC keep the Monday after the UK date, which
the Governor confirms or moves each year; an ESTIMATE for years with no
notice found."
  (+ (nth-weekday-of-month year 6 6 2) 2))

(defun %full-moon-after (moment)
  "The first full moon (UT moment) after MOMENT: lunar minus solar
longitude reaches 180 degrees, by bisection over the half month after the
new moon at or before MOMENT."
  (flet ((elongation (tee) (mod (cl:- (lunar-longitude tee) (solar-longitude tee)) 360)))
    (let* ((nm (new-moon-before moment))
           (lo nm) (hi (cl:+ nm 20)))
      (loop repeat 40
            for mid = (/ (cl:+ lo hi) 2)
            do (if (< (elongation mid) 180) (setf lo mid) (setf hi mid)))
      (let ((fm lo))
        (if (< fm moment) (%full-moon-after (cl:+ nm 25)) fm)))))

(defun gy-phagwah-estimate (year)
  "Phagwah (Phalguna Purnima) for a year with no notice: the UT date of the
full moon after the last new moon before 15 March (the Sun's sidereal entry
into Meena). It gives every listed or notified date 2019-2027 (2019-03-21,
2021-03-28, 2023-03-07, 2024-03-25, 2025-03-14, 2027-03-22). An ESTIMATE."
  (let* ((nm (new-moon-before (float (date-rd (make-date year 3 15)) 0d0))))
    (date-from-rd (floor (%full-moon-after (cl:+ nm 1))))))

;;; --- Antigua and Barbuda -----------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +ag-act+
    "Public Holidays Act Cap. 354, Schedule (as replaced by Act 8 of 2005 and Act 23 of 2019)"))

(define-calendar antigua-and-barbuda-holidays-calendar
    (:register "AG" :constructor antigua-and-barbuda-holidays-calendar :coverage (2000))
  (:fixed "New Year's Day" 1 1 :to (2003 10 15) :observed :ag-cap-354-sunday
   :authority "Cap. 354 Schedule (1992 Revised Edition): Sunday -> the next Monday")
  (:fixed "New Year's Day" 1 1 :from (2003 10 16) :to (2005 9 14) :observed :ag-cap-354-weekend
   :authority "Act 10 of 2003 (16 Oct 2003): Saturday or Sunday -> the following Monday")
  (:fixed "New Year's Day" 1 1 :from (2005 9 15) :observed :ag-cap-354-sunday
   :authority "Act 8 of 2005 (15 Sep 2005) Schedule item 1; Act 23 of 2019 item 1: Sunday -> Monday")
  (:easter "Good Friday" -2 :authority "Common-law holiday (Cap. 354 Schedule note); Act 23 of 2019 item 5")
  (:easter "Easter Monday" 1 :authority #.+ag-act+)
  (:nth-weekday "Labour Day" 5 :monday 1 :authority "Cap. 354 Schedule: the first Monday in May")
  (:easter "Whit Monday" 50 :authority #.+ag-act+)
  (:nth-weekday "Caribbean Community (Caricom) Day" 7 :monday 1 :to 2000
   :authority "Cap. 354 Schedule (1992 Revised Edition): the first Monday of July")
  (:nth-weekday "Vere Cornwall Bird (Snr.) Day" 7 :monday 1 :from 2001 :to 2003
   :authority "Act 19 of 2000 s. 2(a) (28 Dec 2000); deleted by Act 1 of 2004 (4 Mar 2004)")
  (:nth-weekday "Carnival Monday" 8 :monday 1 :authority "Cap. 354 Schedule: the first Monday in August")
  (:computed "Carnival Tuesday" (lambda (y) (and (>= y 2001) (+ (nth-weekday-of-month y 8 1 1) 1)))
   :authority "Act 19 of 2000 s. 2(b) (28 Dec 2000): the Tuesday following the first Monday in August")
  (:fixed "Independence Day" 11 1 :to (2003 10 15) :authority "Cap. 354 Schedule (1992 Revised Edition)")
  (:fixed "Independence Day" 11 1 :from (2003 10 16) :observed :ag-cap-354-weekend
   :authority "Act 10 of 2003; Act 8 of 2005 item 2; Act 23 of 2019 item 2: Saturday or Sunday -> the following Monday")
  (:fixed "Sir Vere Cornwall Bird (Snr.) Day" 12 9 :from (2004 3 4) :to (2005 9 14)
   :authority "Act 1 of 2004 (4 Mar 2004)")
  (:fixed "National Heroes Day" 12 9 :from (2005 9 15) :to (2014 10 8) :authority "Act 8 of 2005 item 8")
  (:fixed "Sir Vere Cornwall Bird (Snr) Day" 12 9 :from (2014 10 9) :to 2019 :authority "Act 8 of 2014 item 8")
  (:fixed "Sir Vere Cornwall Bird Snr. Day" 12 9 :from 2020 :observed :ag-cap-354-weekend
   :authority "Act 23 of 2019 item 10: Saturday or Sunday -> the following Monday")
  (:fixed "Christmas Day" 12 25 :to 2019 :observed :ag-cap-354-sunday
   :authority "Common-law holiday (Cap. 354 Schedule note); Boxing Day item: Christmas on a Sunday -> the Monday and Tuesday")
  (:fixed "Christmas Day" 12 25 :from 2020 :observed :ag-cap-354-weekend
   :authority "Act 23 of 2019 item 3: Saturday or Sunday -> the following Monday and Tuesday")
  (:fixed "Boxing Day" 12 26 :observed :ag-cap-354-sunday
   :authority "Cap. 354 Schedule; Act 23 of 2019 item 4: Sunday -> the following Monday and Tuesday"))

(define-proclaimed-days "AG" antigua-and-barbuda-holidays-calendar "ag/proclaimed.sexp"
  :years ((2000 2024 :primary) (2027 nil :provisional)))

;;; --- Bermuda -------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +bm-act+ "Public Holidays Act 1947 (Bermuda) s. 3 and Schedule (consolidated to 2023 : 6)"))

(define-calendar bermuda-holidays-calendar
    (:register "BM" :constructor bermuda-holidays-calendar :coverage (2000))
  (:fixed "New Year's Day" 1 1 :observed :bm-1947-s-5 :authority #.+bm-act+)
  (:easter "Good Friday" -2 :authority #.+bm-act+)
  (:fixed "Bermuda Day" 5 24 :to 2017 :observed :bm-1947-bermuda-day
   :authority "Schedule before 2017 : 42: 24th May; Saturday or Sunday -> the next Monday")
  (:nth-weekday "Bermuda Day" 5 :friday -1 :from 2018 :to 2020
   :authority "Public Holidays Amendment Act 2017 (2017 : 42): the last Friday in May")
  (:computed "Bermuda Day" (lambda (y) (and (>= y 2021) (- (nth-weekday-of-month y 5 1 -1) 3)))
   :authority "Public Holidays Amendment Act 2020 (2020 : 6) s. 3(a), from 1 Jan 2021: the Friday before the last Monday in May")
  (:computed "Queen's Birthday" (lambda (y) (and (<= y 2008) (+ (nth-weekday-of-month y 6 6 2) 2)))
   :authority "Schedule as amended by 1999 : 44: the Monday following the second Saturday in June; deleted by 2008 : 24 (1 Jul 2008)")
  (:nth-weekday "National Heroes Day" 10 :monday 2 :from 2008 :to 2008
   :authority "Public Holidays Amendment Act 2008 (2008 : 24, 1 Jul 2008): the second Monday in October")
  (:nth-weekday "National Heroes Day" 6 :monday 3 :from 2009
   :authority "Public Holidays Amendment (No. 2) Act 2009 (2009 : 21, 3 Jun 2009): the third Monday in June")
  (:computed "Emancipation Day" (lambda (y) (- (nth-weekday-of-month y 8 1 1) 4))
   :authority "Schedule (1999 : 44): the Thursday before the first Monday in August")
  (:computed "Somers Day" (lambda (y) (and (<= y 2019) (- (nth-weekday-of-month y 8 1 1) 3)))
   :authority "Schedule: the Friday before the first Monday in August")
  (:computed "Mary Prince Day" (lambda (y) (and (>= y 2020) (- (nth-weekday-of-month y 8 1 1) 3)))
   :authority "Public Holidays Amendment Act 2020 (2020 : 6) s. 3(b), assent 10 Mar 2020")
  (:nth-weekday "Labour Day" 9 :monday 1 :authority "Schedule: the first Monday in September")
  (:fixed "Remembrance Day" 11 11 :observed :bm-1947-s-5 :authority #.+bm-act+)
  (:fixed "Christmas Day" 12 25 :observed :bm-1947-s-5 :authority #.+bm-act+)
  (:fixed "Boxing Day" 12 26 :observed :bm-1947-s-5 :authority #.+bm-act+))

(define-proclaimed-days "BM" bermuda-holidays-calendar "bm/proclaimed.sexp"
  :years ((2000 2015 :secondary) (2016 nil :primary)))

;;; --- Jamaica -------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +jm-act+
    "The Holidays (Public General) Act, Schedule (L.N. 182/1967, 329/1968, 19/1998; MOJ consolidation)"))

(define-calendar jamaica-holidays-calendar
    (:register "JM" :constructor jamaica-holidays-calendar :coverage (2000))
  (:fixed "New Year's Day" 1 1 :observed :jm-cap-148-schedule-sunday :authority "Schedule item 1")
  (:easter "Ash Wednesday" -46 :authority "Schedule item 2")
  (:easter "Good Friday" -2
   :authority "Government lists (JIS 2017, Bank of Jamaica 2021-2027); not in the Schedule text, legal basis not found")
  (:easter "Easter Monday" 1 :authority "Schedule item 3")
  (:fixed "National Labour Day" 5 23 :observed :jm-cap-148-schedule-item-4 :authority "Schedule item 4")
  (:fixed "Emancipation Day" 8 1 :observed :jm-cap-148-schedule-sunday :authority "Schedule item 5(a) (L.N. 19/1998)")
  (:fixed "Independence Day" 8 6 :observed :jm-cap-148-schedule-sunday :authority "Schedule item 5(b) (L.N. 19/1998)")
  (:nth-weekday "National Heroes' Day" 10 :monday 3 :authority "Schedule item 6 (L.N. 329/1968)")
  (:fixed "Christmas Day" 12 25 :observed :jm-cap-148-schedule-sunday
   :authority "Government lists; Schedule item 7: when Christmas Day falls on a Sunday, the 26th and 27th")
  (:fixed "Boxing Day" 12 26
   :authority "Schedule item 7: the day after Christmas Day; on a Saturday or Sunday no substitute (JIS 2015, 2020; s. 7 orders 2010, 2021)"))

(define-proclaimed-days "JM" jamaica-holidays-calendar "jm/proclaimed.sexp"
  :years ((2032 2032 :provisional) (2038 2038 :provisional) (2000 nil :primary)))

;;; --- Cayman Islands -------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +ky-act+ "Public Holidays Act (2007 Revision), s. 2 and Schedule"))

(define-calendar cayman-islands-holidays-calendar
    (:register "KY" :constructor cayman-islands-holidays-calendar :coverage (2007))
  (:fixed "New Year's Day" 1 1 :observed :ky-schedule-para-1 :authority "Schedule para 1")
  (:nth-weekday "National Heroes Day" 1 :monday 4 :authority "Schedule para 12")
  (:easter "Ash Wednesday" -46 :authority "Schedule para 2")
  (:easter "Good Friday" -2 :authority "Schedule para 3")
  (:easter "Easter Monday" 1 :authority "Schedule para 4")
  (:nth-weekday "Emancipation Day" 5 :monday 1 :from 2024
   :authority "Public Holidays Order, 2024 (SL 4 of 2024) para 4A")
  (:nth-weekday "Discovery Day" 5 :monday 3 :authority "Schedule para 5")
  (:computed "Queen's Birthday" (appointed-dates "ky/proclaimed.sexp" "Queen's Birthday")
   :authority "Schedule para 6: the Monday following the Saturday appointed in the UK as the official birthday; date confirmed each year (data/ky/proclaimed.sexp)")
  (:computed "King's Birthday" (appointed-dates "ky/proclaimed.sexp" "King's Birthday")
   :authority "Schedule para 6 (data/ky/proclaimed.sexp)")
  (:computed "Sovereign's Birthday (estimated)"
   (lambda (y) (and (not (appointed-year-p "ky/proclaimed.sexp" "Queen's Birthday" y))
                    (not (appointed-year-p "ky/proclaimed.sexp" "King's Birthday" y))
                    (uk-birthday-monday-estimate y)))
   :authority "Schedule para 6; ESTIMATE (UK-BIRTHDAY-MONDAY-ESTIMATE), only in a year with no confirmed date")
  (:nth-weekday "Constitution Day" 7 :monday 1 :authority "Schedule para 7")
  (:computed "Remembrance Day" (lambda (y) (+ (nth-weekday-of-month y 11 7 2) 1))
   :authority "Schedule para 8: the Monday after Remembrance Sunday (the second Sunday in November)")
  (:fixed "Christmas Day" 12 25 :observed :ky-schedule-para-10 :authority "Schedule paras 9-10")
  (:fixed "Boxing Day" 12 26 :observed :ky-schedule-para-10 :authority "Schedule para 10"))

(define-proclaimed-days "KY" cayman-islands-holidays-calendar "ky/proclaimed.sexp"
  :years ((2007 2012 :provisional) (2024 2024 :provisional) (2027 nil :provisional)))

;;; --- Turks and Caicos Islands -----------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +tc-act+ "Public Holidays Act Cap. 21.02 s. 2(1) and Schedule"))

(define-calendar turks-and-caicos-islands-holidays-calendar
    (:register "TC" :constructor turks-and-caicos-islands-holidays-calendar :coverage (2000))
  (:fixed "New Year's Day" 1 1 :observed :tc-cap-21-02-s-2 :authority #.+tc-act+)
  (:nth-weekday "Commonwealth Day" 3 :monday 2 :authority "Schedule para 2")
  (:easter "Good Friday" -2 :authority #.+tc-act+)
  (:easter "Easter Monday" 1 :authority #.+tc-act+)
  (:nth-weekday "National Heroes Day" 5 :monday -1 :to 2019 :authority "Schedule para 5")
  (:nth-weekday "JAGS McCartney Day" 5 :monday -1 :from 2020
   :authority "Public Holidays (Amendment) Ordinance 2020 (Ord. 5 of 2020, 28 Feb 2020)")
  (:computed "Queen's Birthday" (appointed-dates "tc/proclaimed.sexp" "Queen's Birthday")
   :authority "Schedule para 6: the first Monday following the official birthday; moved by notice under s. 3 (data/tc/proclaimed.sexp)")
  (:computed "King's Birthday" (appointed-dates "tc/proclaimed.sexp" "King's Birthday")
   :authority "Schedule para 6 (data/tc/proclaimed.sexp)")
  (:computed "Sovereign's Birthday (estimated)"
   (lambda (y) (and (not (appointed-year-p "tc/proclaimed.sexp" "Queen's Birthday" y))
                    (not (appointed-year-p "tc/proclaimed.sexp" "King's Birthday" y))
                    (uk-birthday-monday-estimate y)))
   :authority "Schedule para 6; ESTIMATE (UK-BIRTHDAY-MONDAY-ESTIMATE), only in a year with no list or notice found")
  (:nth-weekday "Emancipation Day" 8 :monday 1 :to 2000 :authority "Schedule para 7 (1998 Revised Edition)")
  (:fixed "Emancipation Day" 8 1 :from 2001 :observed :tc-cap-21-02-s-2
   :authority "Schedule para 7 as amended by Ord. 2 of 2001 (16 Mar 2001)")
  (:nth-weekday "Constitution Day" 8 :monday -1 :from 2026
   :authority "Public Holidays (Amendment) Act 2025 (Act 16 of 2025, 24 Dec 2025)")
  (:computed "National Youth Day" (lambda (y) (and (>= y 2014) (nth-weekday-of-month y 9 5 -1)))
   :authority "Schedule para 8 inserted by Ord. 2 of 2014 (7 Feb 2014): the last Friday in September")
  (:nth-weekday "Columbus Day" 10 :monday 2 :to 2013 :authority "Schedule para 8 (1998 and 2009 Revised Editions)")
  (:fixed "International Human Rights Day" 10 24 :to 2013 :observed :tc-cap-21-02-s-2
   :authority "Schedule para 9 (1998 and 2009 Revised Editions); repealed by Ord. 2 of 2014")
  (:nth-weekday "National Heritage Day" 10 :monday 2 :from 2014 :authority "Schedule para 9 (Ord. 2 of 2014)")
  (:nth-weekday "National Day of Thanksgiving" 11 :friday 4 :from 2014 :to 2019
   :authority "Schedule para 10 inserted by Ord. 2 of 2014: the fourth Friday in November")
  (:computed "National Day of Prayer and Thanksgiving"
   (lambda (y) (and (<= 2020 y 2025) (nth-weekday-of-month y 11 5 -1)))
   :authority "Schedule para 10 as substituted by Ord. 5 of 2020; deleted by Act 16 of 2025")
  (:fixed "Christmas Day" 12 25 :observed :tc-cap-21-02-s-2 :authority #.+tc-act+)
  (:fixed "Boxing Day" 12 26 :observed :tc-cap-21-02-s-2 :authority #.+tc-act+))

(define-proclaimed-days "TC" turks-and-caicos-islands-holidays-calendar "tc/proclaimed.sexp"
  :years ((2000 2015 :provisional) (2017 2017 :provisional) (2019 2021 :provisional)
          (2023 2024 :provisional) (2026 nil :provisional)))

;;; --- Guyana ------------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +gy-act+ "Public Holidays Act Cap. 19:07 s. 3(1) (L.R.O. 1/2012)")
  (defparameter +gy-s6+
    "Public Holidays Act Cap. 19:07 s. 6: appointed every year by the Minister's notice (notices 2023-2026 on moha.gov.gy); a Sunday substitute only when the notice says so"))

(define-calendar guyana-holidays-calendar
    (:register "GY" :constructor guyana-holidays-calendar :coverage (2000))
  (:fixed "New Year's Day" 1 1 :observed :gy-cap-19-07-s-3-1
   :authority "Cap. 19:07 s. 3(1): the first week-day of January (2022 notice: Monday 2 January 2023)")
  (:fixed "Republic Day" 2 23
   :authority "Cap. 19:07 s. 3(1): Republic Day, the day appointed by Gazette notice (23 February in every list and notice)")
  (:computed "Phagwah" (appointed-dates "gy/proclaimed.sexp" "Phagwah") :observed :gy-cap-19-07-s-3-1
   :authority "Cap. 19:07 s. 3(1), s. 3(2): date notified each year (data/gy/proclaimed.sexp)")
  (:computed "Phagwah (estimated)" (unless-appointed "gy/proclaimed.sexp" "Phagwah" #'gy-phagwah-estimate)
   :observed :gy-cap-19-07-s-3-1
   :authority "Cap. 19:07 s. 3(1); ESTIMATE (GY-PHAGWAH-ESTIMATE), only in a year with no notice or list found")
  (:easter "Good Friday" -2 :authority #.+gy-act+)
  (:easter "Easter Monday" 1 :authority #.+gy-act+)
  (:fixed "Labour Day" 5 1 :observed :gy-cap-19-07-s-3-1 :authority #.+gy-act+)
  (:fixed "Arrival Day" 5 5 :authority #.+gy-s6+)
  (:fixed "Independence Day" 5 26 :authority #.+gy-s6+)
  (:computed "Eid-ul-Adha" (appointed-dates "gy/proclaimed.sexp" "Eid-ul-Adha") :observed :gy-cap-19-07-s-3-1
   :authority "Cap. 19:07 s. 3(1), s. 3(2): Eid-Ul-Azha, date notified each year (data/gy/proclaimed.sexp)")
  (:computed "Eid-ul-Adha (estimated)" (unless-appointed "gy/proclaimed.sexp" "Eid-ul-Adha" #'eid-al-adha)
   :observed :gy-cap-19-07-s-3-1
   :authority "Cap. 19:07 s. 3(1); ESTIMATE, the tabular 10 Dhu al-Hijjah, only in a year with no notice or list found")
  (:nth-weekday "CARICOM Day" 7 :monday 1 :authority #.+gy-s6+)
  (:fixed "Emancipation Day" 8 1 :authority #.+gy-s6+)
  (:computed "Youman Nabi" (appointed-dates "gy/proclaimed.sexp" "Youman Nabi") :observed :gy-cap-19-07-s-3-1
   :authority "Cap. 19:07 s. 3(1), s. 3(2): date notified each year (data/gy/proclaimed.sexp)")
  (:computed "Youman Nabi (estimated)" (unless-appointed "gy/proclaimed.sexp" "Youman Nabi" #'mawlid-date)
   :observed :gy-cap-19-07-s-3-1
   :authority "Cap. 19:07 s. 3(1); ESTIMATE, the tabular 12 Rabi al-awwal, only in a year with no notice or list found")
  (:computed "Deepavali" (appointed-dates "gy/proclaimed.sexp" "Deepavali") :observed :gy-cap-19-07-s-3-1
   :authority "Cap. 19:07 s. 3(1), s. 3(2): date notified each year (data/gy/proclaimed.sexp)")
  (:computed "Deepavali (estimated)" (unless-appointed "gy/proclaimed.sexp" "Deepavali" #'my-deepavali-estimate)
   :observed :gy-cap-19-07-s-3-1
   :authority "Cap. 19:07 s. 3(1); ESTIMATE (MY-DEEPAVALI-ESTIMATE), only in a year with no notice or list found")
  (:fixed "Christmas Day" 12 25 :observed :gy-cap-19-07-s-3-1 :authority #.+gy-act+)
  (:fixed "Boxing Day" 12 26 :observed :gy-cap-19-07-s-3-1 :authority #.+gy-act+))

(define-proclaimed-days "GY" guyana-holidays-calendar "gy/proclaimed.sexp"
  :years ((2000 2018 :provisional) (2020 2020 :provisional) (2022 2022 :provisional)
          (2028 nil :provisional)))

;;; --- Dominica -----------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +dm-act+ "Public Holidays Act Chap. 19:10, Schedule (12 of 1990; L.R.O. 1/1991)"))

(define-calendar dominica-holidays-calendar
    (:register "DM" :constructor dominica-holidays-calendar :coverage (2000))
  (:fixed "New Year's Day" 1 1 :observed :dm-chap-19-10-s-9 :authority #.+dm-act+)
  (:easter "Carnival Monday" -48 :authority "Chap. 19:10 Schedule: the two days immediately preceding Ash Wednesday")
  (:easter "Carnival Tuesday" -47 :authority "Chap. 19:10 Schedule: the two days immediately preceding Ash Wednesday")
  (:easter "Good Friday" -2 :authority #.+dm-act+)
  (:easter "Easter Monday" 1 :authority #.+dm-act+)
  (:fixed "Labour Day" 5 1 :observed :dm-chap-19-10-s-9 :authority "Chap. 19:10 Schedule: Labour Day (1st May)")
  (:easter "Whit Monday" 50 :authority #.+dm-act+)
  (:nth-weekday "Emancipation Day" 8 :monday 1 :authority "Chap. 19:10 Schedule: the first Monday of August")
  (:fixed "Independence Day" 11 3 :observed :dm-chap-19-10-s-9 :authority #.+dm-act+)
  (:fixed "National Day of Community Service" 11 4 :observed :dm-chap-19-10-s-9
   :authority "Chap. 19:10 Schedule: Community Day (4th November)")
  (:fixed "Christmas Day" 12 25 :observed :dm-chap-19-10-s-9 :authority #.+dm-act+)
  (:fixed "Boxing Day" 12 26 :observed :dm-chap-19-10-s-9 :authority #.+dm-act+))

(define-proclaimed-days "DM" dominica-holidays-calendar "dm/proclaimed.sexp"
  :years ((2000 nil :primary)))

;;; --- Saint Lucia --------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +lc-act+ "Bank Holidays Act Cap. 17.01, Schedule; s. 8: kept as public holidays at the public offices"))

(define-calendar saint-lucia-holidays-calendar
    (:register "LC" :constructor saint-lucia-holidays-calendar :coverage (2000))
  (:fixed "New Year's Day" 1 1 :observed :lc-cap-17-01-schedule :authority #.+lc-act+)
  (:fixed "New Year's Holiday" 1 2 :observed :lc-cap-17-01-schedule :authority #.+lc-act+)
  (:fixed "Independence Day" 2 22 :observed :lc-cap-17-01-schedule :authority #.+lc-act+)
  (:easter "Good Friday" -2 :authority #.+lc-act+)
  (:easter "Easter Monday" 1 :authority #.+lc-act+)
  (:fixed "Labour Day" 5 1 :observed :lc-cap-17-01-schedule :authority #.+lc-act+)
  (:easter "Whit Monday" 50 :authority #.+lc-act+)
  (:easter "Corpus Christi" 60 :authority #.+lc-act+)
  (:fixed "Emancipation Day" 8 1 :observed :lc-cap-17-01-schedule :authority #.+lc-act+)
  (:nth-weekday "Thanksgiving Day" 10 :monday 1
   :authority "Cap. 17.01 Schedule names Thanksgiving Day with no date; the first Monday in October from the ECCB 2023 and Chamber of Commerce 2015 lists (secondary)")
  (:fixed "National Day" 12 13 :observed :lc-cap-17-01-schedule :authority #.+lc-act+)
  (:fixed "Christmas Day" 12 25 :observed :lc-cap-17-01-schedule :authority #.+lc-act+)
  (:fixed "Boxing Day" 12 26 :observed :lc-cap-17-01-schedule :authority #.+lc-act+))

(define-proclaimed-days "LC" saint-lucia-holidays-calendar "lc/proclaimed.sexp"
  :years ((2000 nil :secondary)))

;;; --- Anguilla -----------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +ai-regs+ "Public Holidays Regulations R.R.A. P130-1 reg. 1(1) (as at 15 Dec 2010)"))

(define-calendar anguilla-holidays-calendar
    (:register "AI" :constructor anguilla-holidays-calendar :coverage (2011))
  (:fixed "New Year's Day" 1 1 :observed :ai-weekend-monday :authority "R.R.A. P130-1 reg. 1(1)(a)")
  (:fixed "James Ronald Webster Day" 3 2 :observed :ai-weekend-monday
   :authority "reg. 1(1)(b), inserted by R.A. 5/2010 (1 Mar 2010)")
  (:easter "Good Friday" -2 :authority "reg. 1(1)(c)")
  (:easter "Easter Sunday" 0 :authority "reg. 1(1)(c)")
  (:easter "Easter Monday" 1 :authority "reg. 1(1)(c)")
  (:fixed "Labour Day" 5 1 :observed :ai-weekend-monday :authority "reg. 1(1)(c)")
  (:easter "Whit Monday" 50 :authority "reg. 1(1)(d)")
  (:fixed "Anguilla Day" 5 30 :observed :ai-weekend-monday
   :authority "reg. 1(1)(d): 31 May when 30 May is Whit Monday; a weekend day goes to the Monday, or the Tuesday when that Monday is Whit Monday")
  (:computed "Celebration of the Birthday of the Sovereign"
   (appointed-dates "ai/proclaimed.sexp" "Celebration of the Birthday of the Sovereign")
   :authority "reg. 1(1)(e): the day appointed for the official birthday (Executive Council; data/ai/proclaimed.sexp)")
  (:computed "Celebration of the Birthday of the Sovereign (estimated)"
   (unless-appointed "ai/proclaimed.sexp" "Celebration of the Birthday of the Sovereign" #'uk-birthday-monday-estimate)
   :authority "reg. 1(1)(e); ESTIMATE (UK-BIRTHDAY-MONDAY-ESTIMATE), only in a year with no list")
  (:nth-weekday "August Monday" 8 :monday 1 :authority "reg. 1(1)(f): the first Monday in August")
  (:computed "August Thursday" (lambda (y) (+ (nth-weekday-of-month y 8 1 1) 3))
   :authority "reg. 1(1)(f): the first Thursday after the first Monday in August")
  (:computed "Constitution Day" (lambda (y) (+ (nth-weekday-of-month y 8 1 1) 4))
   :authority "reg. 1(1)(f): the first Friday after the first Monday in August")
  (:fixed "National Heroes and Heroines Day" 12 19 :observed :ai-previous-friday
   :authority "reg. 1(1)(f) (Separation Day; the lists use the new name, its instrument not found): on a weekend the previous Friday")
  (:fixed "Christmas Day" 12 25 :observed :ai-weekend-monday :authority "reg. 1(1)(g)")
  (:fixed "Boxing Day" 12 26 :observed :ai-boxing-day :authority "reg. 1(1)(g): on a Saturday the next Monday"))

(define-proclaimed-days "AI" anguilla-holidays-calendar "ai/proclaimed.sexp"
  :years ((2027 nil :provisional)))

;;; --- Belize -------------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +bz-act+ "Holidays Act Cap. 289, First Schedule; s. 3(2)")
  (defparameter +bz-2021+
    "Minister's Order gazetted 30 Dec 2020, confirmed by House motion 8 Jan 2021 (Press Office PR, Jan 2021; the Order's number was not found)"))

(define-calendar belize-holidays-calendar
    (:register "BZ" :constructor belize-holidays-calendar :coverage (2020))
  (:fixed "New Year's Day" 1 1 :observed :bz-sunday-monday :authority #.+bz-act+)
  (:fixed "George Price Day" 1 15 :from 2021 :observed :bz-sunday-monday :authority #.+bz-2021+)
  (:fixed "National Heroes and Benefactors Day" 3 9 :observed :bz-mondayised
   :authority "Cap. 289 First Schedule item 2; s. 3(3)-(4)(a)")
  (:easter "Good Friday" -2 :authority #.+bz-act+)
  (:easter "Holy Saturday" -1 :authority "First Schedule item 4: the day after Good Friday")
  (:easter "Easter Monday" 1 :authority #.+bz-act+)
  (:fixed "Labour Day" 5 1 :observed :bz-sunday-monday :authority #.+bz-act+)
  (:fixed "Sovereign's Day" 5 24 :to 2021 :observed :bz-mondayised
   :authority "First Schedule item 7; s. 3(3)-(4)(b); dropped from 2022 (Cabinet; Press Office PR#552, 17 Nov 2021)")
  (:fixed "Emancipation Day" 8 1 :from 2021 :observed :bz-sunday-monday :authority #.+bz-2021+)
  (:fixed "St. George's Caye Day" 9 10 :observed :bz-sunday-monday :authority #.+bz-act+)
  (:fixed "Independence Day" 9 21 :observed :bz-sunday-monday :authority #.+bz-act+)
  (:fixed "Pan American Day" 10 12 :to 2020 :observed :bz-mondayised
   :authority "First Schedule item 10; s. 3(3)-(4)(c); not kept in 2021 (Minister's Order, Dec 2020)")
  (:fixed "Indigenous Peoples' Resistance Day" 10 12 :from 2022 :observed :bz-mondayised
   :authority "Cabinet rename (Press Office PR#552, 17 Nov 2021); s. 3(3)-(4)(c)")
  (:fixed "Garifuna Settlement Day" 11 19 :observed :bz-sunday-monday :authority #.+bz-act+)
  (:fixed "Christmas Day" 12 25 :observed :bz-sunday-monday :authority #.+bz-act+)
  (:fixed "Boxing Day" 12 26 :observed :bz-sunday-monday :authority #.+bz-act+))

(define-proclaimed-days "BZ" belize-holidays-calendar "bz/proclaimed.sexp"
  :years ((2020 2027 :primary) (2028 nil :provisional)))

;;; --- Saint Vincent and the Grenadines ------------------------------------------------

(defun vc-carnival-monday-estimate (year)
  "The first Monday on or after 4 July: the date of every Carnival Monday
listed 2019-2027 except the two moved years (2020, 2021). An ESTIMATE."
  (let ((d (make-date year 7 4)))
    (+ d (mod (- 1 (date-day-of-week d)) 7))))

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +vc-act+
    "Public Holidays Act Cap. 274 (Revised Edition 2009; the text was not seen), as the Office of the Prime Minister lists it 2019-2027"))

(define-calendar saint-vincent-and-the-grenadines-holidays-calendar
    (:register "VC" :constructor saint-vincent-and-the-grenadines-holidays-calendar :coverage (2019))
  (:fixed "New Year's Day" 1 1 :observed :vc-cap-274-sunday :authority #.+vc-act+)
  (:fixed "National Heroes' Day" 3 14 :observed :vc-cap-274-sunday :authority #.+vc-act+)
  (:easter "Good Friday" -2 :authority #.+vc-act+)
  (:easter "Easter Monday" 1 :authority #.+vc-act+)
  (:fixed "National Workers' Day" 5 1 :observed :vc-cap-274-sunday :authority #.+vc-act+)
  (:fixed "Spiritual Baptist Liberation Day" 5 21 :from 2025 :observed :vc-cap-274-sunday
   :authority "Public Holidays (Amendment) Act, 2024 (Act No. 14 of 2024; Gazette No. 49 of 2024)")
  (:easter "Whit Monday" 50 :authority #.+vc-act+)
  (:computed "Carnival Monday" (appointed-dates "vc/proclaimed.sexp" "Carnival Monday")
   :authority "Fixed each year by the Government list or S.R.&O. proclamation (data/vc/proclaimed.sexp)")
  (:computed "Carnival Tuesday" (appointed-dates "vc/proclaimed.sexp" "Carnival Tuesday")
   :authority "Fixed each year with Carnival Monday (data/vc/proclaimed.sexp)")
  (:computed "Carnival Monday (estimated)"
   (unless-appointed "vc/proclaimed.sexp" "Carnival Monday" #'vc-carnival-monday-estimate)
   :authority "ESTIMATE (VC-CARNIVAL-MONDAY-ESTIMATE), only in a year with no list")
  (:computed "Carnival Tuesday (estimated)"
   (unless-appointed "vc/proclaimed.sexp" "Carnival Tuesday"
                     (lambda (y) (+ (vc-carnival-monday-estimate y) 1)))
   :authority "ESTIMATE: the day after the estimated Carnival Monday")
  (:fixed "Emancipation Day" 8 1 :observed :vc-cap-274-sunday :authority #.+vc-act+)
  (:fixed "Independence Day" 10 27 :observed :vc-cap-274-sunday :authority #.+vc-act+)
  (:fixed "Christmas Day" 12 25 :observed :vc-cap-274-sunday :authority #.+vc-act+)
  (:fixed "Boxing Day" 12 26 :observed :vc-cap-274-sunday :authority #.+vc-act+))

(define-proclaimed-days "VC" saint-vincent-and-the-grenadines-holidays-calendar "vc/proclaimed.sexp"
  :years ((2019 2027 :secondary) (2028 nil :provisional)))

;;; --- British Virgin Islands ----------------------------------------------------------

(defun vg-birthday-friday-estimate (year)
  "The Friday before the usual UK official birthday (the second Saturday in
June): the proclaimed day 2019-2022 and 2025-2027. An ESTIMATE."
  (- (uk-birthday-monday-estimate year) 3))

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +vg-act+
    "Public Holidays Act Cap. 199, Schedule (text not retrieved; the days as the Cabinet lists and s. 5 proclamations 2015-2027 give them)"))

(define-calendar british-virgin-islands-holidays-calendar
    (:register "VG" :constructor british-virgin-islands-holidays-calendar :coverage (2015))
  (:fixed "New Year's Day" 1 1 :observed :vg-cap-199-s-5 :authority #.+vg-act+)
  (:fixed "The Anniversary of the Birth of Hamilton Lavity Stoutt" 3 7
   :authority "Cap. 199 Schedule; moved to a Monday by most years' proclamation (data/vg/proclaimed.sexp)")
  (:nth-weekday "Commonwealth Day" 3 :monday 2 :to 2020 :authority "Cabinet lists 2015-2020")
  (:easter "Good Friday" -2 :authority #.+vg-act+)
  (:easter "Easter Monday" 1 :authority #.+vg-act+)
  (:easter "Whit Monday" 50 :authority #.+vg-act+)
  (:computed "Sovereign's Birthday" (appointed-dates "vg/proclaimed.sexp" "Sovereign's Birthday")
   :authority "Cap. 199 s. 5: appointed each year by proclamation (data/vg/proclaimed.sexp)")
  (:computed "Sovereign's Birthday (estimated)"
   (unless-appointed "vg/proclaimed.sexp" "Sovereign's Birthday" #'vg-birthday-friday-estimate)
   :authority "Cap. 199 s. 5; ESTIMATE (VG-BIRTHDAY-FRIDAY-ESTIMATE), only in a year with no proclamation")
  (:fixed "Territory Day" 7 1 :to 2020 :authority "Cap. 199 Schedule para 4 (moved by proclamation in most years)")
  (:nth-weekday "Virgin Islands Day" 7 :monday 1 :from 2021
   :authority "Cap. 199 Schedule para 4 as substituted by Act 40 of 2021 s. 4(a) (gazetted 2 Dec 2021; the revised 2021 list kept it already)")
  (:nth-weekday "Emancipation Monday" 8 :monday 1 :authority "Cap. 199 Schedule para 10 (Act 40 of 2021 s. 4(d))")
  (:computed "Emancipation Tuesday" (lambda (y) (+ (nth-weekday-of-month y 8 1 1) 1))
   :authority "Cap. 199 Schedule para 11 (Act 40 of 2021 s. 4(e))")
  (:computed "Emancipation Wednesday" (lambda (y) (+ (nth-weekday-of-month y 8 1 1) 2))
   :authority "Cap. 199 Schedule para 12 (Act 40 of 2021 s. 4(f))")
  (:fixed "St. Ursula's Day" 10 21 :to 2020 :authority "Cap. 199 Schedule para 5 (moved by proclamation in most years)")
  (:nth-weekday "Heroes and Foreparents Day" 10 :monday 3 :from 2021
   :authority "Cap. 199 Schedule para 5 as substituted by Act 40 of 2021 s. 4(b)")
  (:nth-weekday "Commemoration of the 1949 Great March" 11 :monday 4 :from 2021
   :authority "Cap. 199 Schedule para 7 as substituted by Act 40 of 2021 s. 4(c)")
  (:fixed "Christmas Day" 12 25 :observed :vg-cap-199-s-5 :authority #.+vg-act+)
  (:fixed "Boxing Day" 12 26 :observed :vg-cap-199-s-5 :authority #.+vg-act+))

(define-proclaimed-days "VG" british-virgin-islands-holidays-calendar "vg/proclaimed.sexp"
  :years ((2015 2027 :secondary) (2028 nil :provisional)))
