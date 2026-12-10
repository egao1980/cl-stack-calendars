(in-package #:cl-stack-calendars)

;;;; Pacific and Indian Ocean territories and states (#166): statute days as
;;;; rules, the yearly notices as data/<cc>/proclaimed.sexp, gold from the
;;;; official lists (tests/pacific-holiday-gold-test.lisp). docs/NEW-COUNTRY.md.

;;; --- Cocos (Keeling) Islands ---------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +cc-sch+
    "Public and Bank Holidays Act 1972 (WA)(CKI) s. 5, Second Schedule as substituted by the Cocos (Keeling) Islands Applied Laws Ordinance 1992 Sch. 1 Part 29 item 4 (same items 2000-2026), https://www.legislation.gov.au/F2006B01318/latest/text")
  (defparameter +cc-appointed+
    "Public and Bank Holidays Act 1972 (WA)(CKI) Second Schedule (Applied Laws Ordinance 1992 Sch. 1 Part 29); the day the Administrator's notice for the year fixes (data/cc/proclaimed.sexp)"))

(define-calendar cocos-keeling-islands-holidays-calendar
    (:register "CC" :constructor cocos-keeling-islands-holidays-calendar :coverage (2007))
  ;; Coverage from the first notice found (2007). Items 1, 2, 3, 4, 7, 8, 9,
  ;; 11 move off the weekend to the Monday (item 13), Boxing Day per items
  ;; 14-15; the notices print only the Monday.
  (:fixed "New Year's Day" 1 1 :observed :iot-second-schedule-item-13 :authority #.+cc-sch+)
  (:fixed "Australia Day" 1 26 :observed :iot-second-schedule-item-13 :authority #.+cc-sch+)
  (:computed "Hari Raya Puasa" (appointed-dates "cc/proclaimed.sexp" "Hari Raya Puasa")
   :observed :iot-second-schedule-item-13 :authority #.+cc-appointed+)
  (:computed "Hari Raya Puasa (estimated)"
   (unless-appointed "cc/proclaimed.sexp" "Hari Raya Puasa" #'eid-al-fitr)
   :observed :iot-second-schedule-item-13
   :authority "Second Schedule item 3; ESTIMATE (tabular 1 Shawwal), only in a year with no notice found")
  (:computed "Act of Self-Determination Day"
   (appointed-dates "cc/proclaimed.sexp" "Act of Self-Determination Day")
   :observed :iot-second-schedule-item-13 :authority #.+cc-appointed+)
  (:computed "Act of Self-Determination Day (estimated)"
   (unless-appointed "cc/proclaimed.sexp" "Act of Self-Determination Day"
                     (lambda (y) (make-date y 4 6)))
   :observed :iot-second-schedule-item-13
   :authority "Second Schedule item 4 '(6 April) (to be appointed annually by proclamation)'; ESTIMATE (6 April), only in a year with no notice found")
  (:easter "Good Friday" -2 :authority #.+cc-sch+)
  (:easter "Easter Monday" 1 :authority #.+cc-sch+)
  (:fixed "Anzac Day" 4 25 :observed :iot-second-schedule-item-13 :authority #.+cc-sch+)
  (:computed "Hari Raya Haji" (appointed-dates "cc/proclaimed.sexp" "Hari Raya Haji")
   :observed :iot-second-schedule-item-13 :authority #.+cc-appointed+)
  (:computed "Hari Raya Haji (estimated)"
   (unless-appointed "cc/proclaimed.sexp" "Hari Raya Haji" #'eid-al-adha)
   :observed :iot-second-schedule-item-13
   :authority "Second Schedule item 8; ESTIMATE (tabular 10 Dhu al-Hijjah), only in a year with no notice found")
  (:computed "Hari Maulad Nabi" (appointed-dates "cc/proclaimed.sexp" "Hari Maulad Nabi")
   :observed :iot-second-schedule-item-13 :authority #.+cc-appointed+)
  (:computed "Hari Maulad Nabi (estimated)"
   (unless-appointed "cc/proclaimed.sexp" "Hari Maulad Nabi" #'mawlid-date)
   :observed :iot-second-schedule-item-13
   :authority "Second Schedule item 9; ESTIMATE (tabular 12 Rabi al-awwal), only in a year with no notice found")
  ;; Item 10: not proclaimed 2007-2019 (the notices under s. 8 list Islamic
  ;; New Year instead); proclaimed from 2020.
  (:computed "Sovereign's Birthday" (appointed-dates "cc/proclaimed.sexp" "Sovereign's Birthday")
   :from 2020 :authority #.+cc-appointed+)
  (:computed "Sovereign's Birthday (estimated)"
   (unless-appointed "cc/proclaimed.sexp" "Sovereign's Birthday" (lambda (y) (make-date y 6 6)))
   :from 2020
   :authority "Second Schedule item 10 '(6 June) (to be appointed annually by proclamation)'; ESTIMATE (6 June), only in a year with no notice found")
  (:computed "Islamic New Year" (appointed-dates "cc/proclaimed.sexp" "Islamic New Year")
   :from 2007 :to 2019
   :authority "Public and Bank Holidays Act 1972 (WA)(CKI) ss. 7-8: proclaimed each year 2007-2019, not a schedule item (data/cc/proclaimed.sexp)")
  (:computed "Islamic New Year (estimated)"
   (unless-appointed "cc/proclaimed.sexp" "Islamic New Year" #'islamic-new-year-date)
   :from 2007 :to 2019
   :authority "ss. 7-8 notices 2007-2019; ESTIMATE (tabular 1 Muharram), only in a year with no notice found")
  (:fixed "Christmas Day" 12 25 :observed :iot-second-schedule-item-13 :authority #.+cc-sch+)
  (:fixed "Boxing Day" 12 26 :observed :iot-second-schedule-items-14-15 :authority #.+cc-sch+))

(define-proclaimed-days "CC" cocos-keeling-islands-holidays-calendar "cc/proclaimed.sexp"
  :years ((2007 nil :provisional)))

;;; --- Christmas Island ----------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +cx-sch+
    "Public and Bank Holidays Act 1972 (WA)(CI) s. 5, Second Schedule as substituted by the Christmas Island Applied Laws Ordinance 1992 Sch. 1 Part 29 item 4 (same items 2000-2026), https://www.legislation.gov.au/F2006B00507/latest/text")
  (defparameter +cx-appointed+
    "Public and Bank Holidays Act 1972 (WA)(CI) Second Schedule (Applied Laws Ordinance 1992 Sch. 1 Part 29); the day the Administrator's notice for the year fixes (data/cx/proclaimed.sexp)"))

(defun cx-chinese-new-year-estimate (year)
  "ESTIMATE of Chinese New Year's Day for Christmas Island: the library's
lunisolar new year (Beijing), only in a year with no notice found."
  (chinese-new-year-date year :location +beijing+))

(defun cx-labour-day-estimate (year)
  "ESTIMATE of Christmas Island Labour Day: the third Monday of March (the
notices 2007-2027 give the third or fourth)."
  (let ((d (make-date year 3 1)))
    (+ d (mod (- 1 (date-day-of-week d)) 7) 14)))

(define-calendar christmas-island-holidays-calendar
    (:register "CX" :constructor christmas-island-holidays-calendar :coverage (2007))
  ;; Coverage from the first notice found (2007). Items 1, 3, 5, 6, 8, 9, 11
  ;; move off the weekend to the Monday (item 13); Chinese New Year Day 2 and
  ;; Boxing Day per items 14-15. Australia Day, Good Friday and Territory Day
  ;; have no substitute. No Easter Monday or Sovereign's Birthday.
  (:fixed "New Year's Day" 1 1 :observed :iot-second-schedule-item-13 :authority #.+cx-sch+)
  (:fixed "Australia Day" 1 26 :authority #.+cx-sch+)
  (:computed "Chinese New Year (Day 1)" (appointed-dates "cx/proclaimed.sexp" "Chinese New Year (Day 1)")
   :observed :iot-second-schedule-item-13 :authority #.+cx-appointed+)
  (:computed "Chinese New Year (Day 1) (estimated)"
   (unless-appointed "cx/proclaimed.sexp" "Chinese New Year (Day 1)" #'cx-chinese-new-year-estimate)
   :observed :iot-second-schedule-item-13
   :authority "Second Schedule item 3; ESTIMATE (lunisolar new year computed by the library), only in a year with no notice found")
  (:computed "Chinese New Year (Day 2)" (appointed-dates "cx/proclaimed.sexp" "Chinese New Year (Day 2)")
   :observed :iot-second-schedule-items-14-15 :authority #.+cx-appointed+)
  (:computed "Chinese New Year (Day 2) (estimated)"
   (unless-appointed "cx/proclaimed.sexp" "Chinese New Year (Day 2)"
                     (lambda (y) (+ (cx-chinese-new-year-estimate y) 1)))
   :observed :iot-second-schedule-items-14-15
   :authority "Second Schedule item 4; ESTIMATE (the day after the computed lunisolar new year), only in a year with no notice found")
  (:computed "Hari Raya Puasa" (appointed-dates "cx/proclaimed.sexp" "Hari Raya Puasa")
   :observed :iot-second-schedule-item-13 :authority #.+cx-appointed+)
  (:computed "Hari Raya Puasa (estimated)"
   (unless-appointed "cx/proclaimed.sexp" "Hari Raya Puasa" #'eid-al-fitr)
   :observed :iot-second-schedule-item-13
   :authority "Second Schedule item 5; ESTIMATE (tabular 1 Shawwal), only in a year with no notice found")
  (:computed "Labour Day" (appointed-dates "cx/proclaimed.sexp" "Labour Day")
   :observed :iot-second-schedule-item-13 :authority #.+cx-appointed+)
  (:computed "Labour Day (estimated)"
   (unless-appointed "cx/proclaimed.sexp" "Labour Day" #'cx-labour-day-estimate)
   :observed :iot-second-schedule-item-13
   :authority "Second Schedule item 6 (appointed yearly); ESTIMATE (third Monday of March), only in a year with no notice found")
  (:easter "Good Friday" -2 :authority #.+cx-sch+)
  (:fixed "Anzac Day" 4 25 :observed :iot-second-schedule-item-13 :authority #.+cx-sch+)
  (:computed "Hari Raya Haji" (appointed-dates "cx/proclaimed.sexp" "Hari Raya Haji")
   :observed :iot-second-schedule-item-13 :authority #.+cx-appointed+)
  (:computed "Hari Raya Haji (estimated)"
   (unless-appointed "cx/proclaimed.sexp" "Hari Raya Haji" #'eid-al-adha)
   :observed :iot-second-schedule-item-13
   :authority "Second Schedule item 9; ESTIMATE (tabular 10 Dhu al-Hijjah), only in a year with no notice found")
  (:nth-weekday "Territory Day" 10 :monday 1 :authority #.+cx-sch+)
  (:fixed "Christmas Day" 12 25 :observed :iot-second-schedule-item-13 :authority #.+cx-sch+)
  (:fixed "Boxing Day" 12 26 :observed :iot-second-schedule-items-14-15 :authority #.+cx-sch+))

(define-proclaimed-days "CX" christmas-island-holidays-calendar "cx/proclaimed.sexp"
  :years ((2007 nil :provisional)))

;;; --- Guam ----------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +gu-1000+
    "1 GCA § 1000(a) as repealed and reenacted by P.L. 26-157:5 (2002-12-15), https://col.guamcourts.gov/sites/default/files/01gc010.pdf")
  (defparameter +gu-1000-b+
    "1 GCA § 1000(a); § 1000(b) as amended by P.L. 27-153:2 (2004-12-30): on a Saturday or Sunday the government of Guam follows the Federal government's practice (before: P.L. 26-157, neither the preceding Friday nor the following Monday is a holiday)"))

(define-calendar guam-holidays-calendar
    (:register "GU" :constructor guam-holidays-calendar :coverage (2003))
  ;; Government of Guam holidays, 1 GCA § 1000, from the first full year of
  ;; P.L. 26-157 (the pre-2002 list and weekend rule were not read). Federal
  ;; holidays not in § 1000 (Washington's Birthday, Columbus Day, Juneteenth)
  ;; are out of scope.
  (:fixed "New Year's Day" 1 1 :observed :us-federal-in-lieu :observed-from (2004 12 30)
   :authority #.+gu-1000-b+)
  (:nth-weekday "Martin Luther King, Jr. Day" 1 :monday 3 :from 2009
   :authority "1 GCA § 1000(a)(2), added by P.L. 29-066:1 (2008-04-25; text not read, Compiler's source note)")
  (:nth-weekday "Guam History and CHamoru Heritage Day" 3 :monday 1 :from 2015
   :authority "1 GCA § 1000(a)(3), added by P.L. 32-145:1 (2014-04-28); spelling P.L. 38-030")
  (:nth-weekday "Memorial Day" 5 :monday -1 :authority #.+gu-1000+)
  (:fixed "Independence Day" 7 4 :observed :us-federal-in-lieu :observed-from (2004 12 30)
   :authority #.+gu-1000-b+)
  (:fixed "Liberation Day" 7 21 :observed :us-federal-in-lieu :observed-from (2004 12 30)
   :authority #.+gu-1000-b+)
  (:nth-weekday "Labor Day" 9 :monday 1 :authority #.+gu-1000+)
  (:fixed "All Souls' Day" 11 2 :observed :us-federal-in-lieu :observed-from (2004 12 30)
   :authority #.+gu-1000-b+)
  (:fixed "Veterans' Day" 11 11 :observed :us-federal-in-lieu :observed-from (2004 12 30)
   :authority #.+gu-1000-b+)
  (:nth-weekday "Thanksgiving" 11 :thursday 4 :authority #.+gu-1000+)
  (:fixed "Our Lady of Camarin Day" 12 8 :observed :us-federal-in-lieu :observed-from (2004 12 30)
   :authority #.+gu-1000-b+)
  (:fixed "Christmas" 12 25 :observed :us-federal-in-lieu :observed-from (2004 12 30)
   :authority #.+gu-1000-b+))

(defun guam-holidays-calendar (&key year)
  "Government of Guam holidays (\"GU\"): 1 GCA § 1000. YEAR is accepted for the registry and ignored: no yearly data."
  (declare (ignore year))
  (make-instance 'guam-holidays-calendar))
