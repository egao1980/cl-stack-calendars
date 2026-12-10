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
