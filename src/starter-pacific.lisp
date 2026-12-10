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

;;; --- French Polynesia ----------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +pf-lp-3223-1+
    "Code du travail de la Polynésie française art. Lp. 3223-1 (loi du pays n° 2011-15 du 4 mai 2011, in force 2011-08-01), https://lexpol.cloud.pf/document.php?document=534175"))

(define-calendar french-polynesia-holidays-calendar
    (:register "PF" :constructor french-polynesia-holidays-calendar :coverage (2011))
  ;; The general regime of the labour code; no weekend rule. Bridge days by
  ;; arrêté CM (Lp. 3223-2) were not collected. The list before the 2011 code
  ;; was not read, so earlier years stay on the corpus.
  (:fixed "Jour de l'An" 1 1 :authority #.+pf-lp-3223-1+)
  (:fixed "Arrivée de l'Évangile" 3 5 :authority #.+pf-lp-3223-1+)
  (:easter "Vendredi saint" -2 :authority #.+pf-lp-3223-1+)
  (:easter "Lundi de Pâques" 1 :authority #.+pf-lp-3223-1+)
  (:fixed "Fête du travail" 5 1 :authority "Code du travail PF art. Lp. 3223-1, Lp. 3223-4")
  (:fixed "Fête de la Victoire 1945" 5 8 :authority #.+pf-lp-3223-1+)
  (:easter "Ascension" 39 :authority #.+pf-lp-3223-1+)
  (:easter "Lundi de Pentecôte" 50 :authority #.+pf-lp-3223-1+)
  (:fixed "Fête de l'Autonomie interne" 6 29 :to (2025 6 19)
   :authority "Code du travail PF art. Lp. 3223-1, item 8; repealed by loi du pays n° 2025-12 du 20 juin 2025 (JOPF 2025-144), https://lexpol.cloud.pf/LexpolAfficheTexte.php?texte=1021956")
  (:fixed "Fête nationale" 7 14 :authority #.+pf-lp-3223-1+)
  (:fixed "Assomption" 8 15 :authority #.+pf-lp-3223-1+)
  (:fixed "Toussaint" 11 1 :authority #.+pf-lp-3223-1+)
  (:fixed "Armistice" 11 11 :authority #.+pf-lp-3223-1+)
  (:fixed "Matari'i - fête de l'Abondance" 11 20 :from (2025 6 20)
   :authority "Code du travail PF art. Lp. 3223-1, item 13 inserted by loi du pays n° 2025-12 du 20 juin 2025 (JOPF 2025-144), https://lexpol.cloud.pf/LexpolAfficheTexte.php?texte=1021956")
  (:fixed "Noël" 12 25 :authority #.+pf-lp-3223-1+))

(define-proclaimed-days "PF" french-polynesia-holidays-calendar "pf/proclaimed.sexp"
  ;; 2011: the first seven months fell under the pre-code text (not read).
  :years ((2011 2011 :secondary) (2012 nil :primary)))

;;; --- Tonga -----------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +to-s-2+
    "Public Holidays Act (Cap. 8.11, 2020 Rev.) s. 2(a), http://web.archive.org/web/20240531232255/https://ago.gov.to/cms/images/LEGISLATION/PRINCIPAL/1919/1919-0008/PublicHolidaysAct_3.pdf")
  (defparameter +to-s-2-moved+
    "Public Holidays Act (Cap. 8.11) s. 2(a); s. 2 proviso (Act 10 of 2010): Tuesday or Wednesday -> the Monday before, Thursday to Sunday -> the next Monday"))

(define-calendar tonga-holidays-calendar
    (:register "TO" :constructor tonga-holidays-calendar :coverage (2013))
  ;; From 2013: the royal birthdays before Tupou VI rest on secondary sources
  ;; only. Christmas, Boxing Day, New Year, Good Friday, Easter Monday and
  ;; Anzac Day are not moved; the royal birthdays only off a Sunday (Act 5 of
  ;; 2013). Cabinet days (s. 2(b)) are rows.
  (:fixed "New Year's Day" 1 1 :authority #.+to-s-2+)
  (:easter "Good Friday" -2 :authority #.+to-s-2+)
  (:easter "Easter Monday" 1 :authority #.+to-s-2+)
  (:fixed "Anzac Day" 4 25 :authority #.+to-s-2+)
  (:fixed "Emancipation Day" 6 4 :observed :to-cap-8-11-s-2-proviso :authority #.+to-s-2-moved+)
  (:fixed "Official Birthday of His Majesty King Tupou VI" 7 4 :observed :to-cap-8-11-s-2-further-proviso
   :authority "Public Holidays Act s. 2(a), Birthday of the reigning Sovereign: 4 July by Cabinet Decision of 6 July 2012 (2020 Rev. endnote 2); further proviso, Act 5 of 2013")
  (:fixed "Birthday of the Crown Prince" 9 17 :observed :to-cap-8-11-s-2-further-proviso
   :authority "Public Holidays Act s. 2(a), Birthday of the Heir to the Crown (Crown Prince Tupoutoʻa-ʻUlukalala, 17 September: PMO lists 2021, 2026); further proviso, Act 5 of 2013")
  (:fixed "Constitution Day" 11 4 :observed :to-cap-8-11-s-2-proviso :authority #.+to-s-2-moved+)
  (:fixed "King Tupou I Day" 12 4 :observed :to-cap-8-11-s-2-proviso :authority #.+to-s-2-moved+)
  (:fixed "Christmas Day" 12 25 :authority #.+to-s-2+)
  (:fixed "Boxing Day" 12 26 :authority #.+to-s-2+))

(define-proclaimed-days "TO" tonga-holidays-calendar "to/proclaimed.sexp"
  ;; Cabinet one-off days (s. 2(b)) were not collected for every year.
  :years ((2018 2018 :primary) (2020 2021 :primary) (2023 2023 :primary)
          (2026 2026 :primary) (2013 nil :secondary)))

;;; --- Cook Islands ----------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +ck-pha+
    "Public Holidays Act 1999 (Cook Islands) s. 2, First Schedule; s. 3(2), http://web.archive.org/web/20250129183702/http://www.paclii.org/ck/legis/num_act/pha1999163/"))

(define-calendar cook-islands-holidays-calendar
    (:register "CK" :constructor cook-islands-holidays-calendar :coverage (2000))
  ;; Every Sunday is in the First Schedule, but not for employment from 1 July
  ;; 2013; Sundays are weekend days here and not listed. Island Gospel Days
  ;; (s. 4, one island each) are out of scope.
  (:fixed "New Year's Day" 1 1 :observed :ck-pha-1999-s-3-2 :authority #.+ck-pha+)
  (:fixed "The Day Following New Year's Day" 1 2 :observed :ck-pha-1999-s-3-2 :authority #.+ck-pha+)
  (:easter "Good Friday" -2 :authority "Public Holidays Act 1999 s. 2: the date Good Friday is observed in New Zealand")
  (:easter "Easter Monday" 1 :authority "Public Holidays Act 1999 s. 2: the date Easter Monday is observed in New Zealand")
  (:fixed "ANZAC Day" 4 25 :authority "Public Holidays Act 1999 First Schedule; excluded from s. 3(2)")
  (:nth-weekday "Queen's Birthday" 6 :monday 1 :to 2022
   :authority "Public Holidays Act 1999 s. 2: the day the Sovereign's birthday is observed in New Zealand (first Monday in June)")
  (:nth-weekday "King's Birthday" 6 :monday 1 :from 2023
   :authority "Public Holidays Act 1999 s. 2: the day the Sovereign's birthday is observed in New Zealand (first Monday in June)")
  (:nth-weekday "Ra o te Ui Ariki" 7 :friday 1 :from 2012
   :authority "Public Holidays Act 1999 s. 2 as amended by 2013 No. 4 (in force 2013-06-11): the first Friday of July; 2012 (6 July) under an earlier amendment not found (Internal Affairs fact sheet 2014)")
  (:fixed "Constitution Day" 8 4 :observed :ck-pha-1999-s-3-2 :authority #.+ck-pha+)
  (:fixed "Cook Islands Gospel Day" 10 26 :observed :ck-pha-1999-s-3-2 :authority #.+ck-pha+)
  (:fixed "Christmas Day" 12 25 :observed :ck-pha-1999-s-3-2 :authority #.+ck-pha+)
  (:fixed "Boxing Day" 12 26 :observed :ck-pha-1999-s-3-2 :authority #.+ck-pha+))

(define-proclaimed-days "CK" cook-islands-holidays-calendar "ck/proclaimed.sexp"
  ;; Ra o te Ui Ariki: the first amendment (2011 or 2012) was not found.
  :years ((2011 2012 :secondary) (2000 nil :primary)))

;;; --- Norfolk Island --------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +nf-s-9+
    "Employment Act 1988 (NI) s. 9 as substituted by the Norfolk Island Continued Laws Amendment (Public Holidays) Ordinance 2016 (F2016L01949, applies from 2017), https://www.legislation.gov.au/C2015Q00125/2022-09-20/text"))

(defun nf-sovereigns-birthday (year)
  "Employment Act 1988 (NI) s. 9(h): the first Monday after the second
Saturday in June, or the next Monday when that Monday is the Bounty Day
Monday (8 June on a Saturday: s. 9(g) gives Monday 10 June)."
  (let* ((jun1 (make-date year 6 1))
         (sat2 (+ jun1 (mod (- 6 (date-day-of-week jun1)) 7) 7))
         (mon (+ sat2 2)))
    (if (= (date-day-of-week (make-date year 6 8)) 6)
        (+ mon (if (= mon (+ (make-date year 6 8) 2)) 7 0))
        mon)))

(define-calendar norfolk-island-holidays-calendar
    (:register "NF" :constructor norfolk-island-holidays-calendar :coverage (2017))
  ;; From 2017, the first year of the fixed s. 9 (Sovereign's Birthday and
  ;; Show Day were declared yearly before; the declarations were not found).
  (:fixed "New Year's Day" 1 1 :observed :nf-ea-s-9-weekend-monday :authority #.+nf-s-9+)
  (:fixed "Australia Day" 1 26 :observed :nf-ea-s-9-b :authority #.+nf-s-9+)
  (:fixed "Foundation Day" 3 6 :observed :nf-ea-s-9-sunday-monday :authority #.+nf-s-9+)
  (:easter "Good Friday" -2 :authority #.+nf-s-9+)
  (:easter "Easter Monday" 1 :authority #.+nf-s-9+)
  (:fixed "Anzac Day" 4 25 :authority #.+nf-s-9+)
  (:fixed "Bounty Day" 6 8 :observed :nf-ea-s-9-weekend-monday :authority #.+nf-s-9+)
  (:computed "Sovereign's Birthday" #'nf-sovereigns-birthday :authority #.+nf-s-9+)
  (:nth-weekday "Show Day" 10 :monday 2
   :authority "Norfolk Island Employment (Show Day) Declaration 2017 (F2017L00192); Employment Act 1988 (NI) s. 9(i)")
  (:nth-weekday "Thanksgiving Day" 11 :wednesday -1 :authority #.+nf-s-9+)
  (:fixed "Christmas Day" 12 25 :observed :nf-ea-s-9-k-l :authority #.+nf-s-9+)
  (:fixed "Boxing Day" 12 26 :observed :nf-ea-s-9-k-l :authority #.+nf-s-9+))

(define-proclaimed-days "NF" norfolk-island-holidays-calendar "nf/proclaimed.sexp"
  :years ((2017 nil :primary)))

;;; --- American Samoa --------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +as-1-0501+
    "A.S.C.A. § 1.0501, https://asbar.org/code-annotated/1-0501-public-holidays/")
  (defparameter +as-federal+
    "A.S.C.A. § 1.0501; § 7.1205(b): the day of observance conforms to that for federal employees (5 U.S.C. § 6103(b), EO 11582), https://asbar.org/?p=10559"))

(define-calendar american-samoa-holidays-calendar
    (:register "AS" :constructor american-samoa-holidays-calendar :coverage (2000))
  ;; The § 1.0501 days. Federal-only days (MLK Day, Columbus Day, Juneteenth)
  ;; are not in § 1.0501 and are out of scope. Flag Day, Manu'a Islands
  ;; Cession Day and Good Friday have no weekend rule (not federal days).
  (:fixed "New Year's Day" 1 1 :observed :us-federal-in-lieu :authority #.+as-federal+)
  (:nth-weekday "Washington's Birthday" 2 :monday 3
   :authority "A.S.C.A. § 1.0501 ('22 February'); § 7.1205(b): the federal day, the third Monday in February (5 U.S.C. § 6103(a))")
  (:easter "Good Friday" -2 :authority #.+as-1-0501+)
  (:fixed "American Samoa Flag Day" 4 17 :authority #.+as-1-0501+)
  (:nth-weekday "Memorial Day" 5 :monday -1
   :authority "A.S.C.A. § 1.0501 ('30 May'); § 7.1205(b): the federal day, the last Monday in May")
  (:fixed "Independence Day" 7 4 :observed :us-federal-in-lieu :authority #.+as-federal+)
  (:fixed "Manu'a Islands Cession Day" 7 16 :authority "A.S.C.A. § 1.0501, added by PL 18-21 § 1 (1983)")
  (:nth-weekday "Labor Day" 9 :monday 1 :authority #.+as-1-0501+)
  (:fixed "Veterans Day" 11 11 :observed :us-federal-in-lieu :authority #.+as-federal+)
  (:nth-weekday "Thanksgiving" 11 :thursday 4 :authority #.+as-1-0501+)
  (:fixed "Christmas" 12 25 :observed :us-federal-in-lieu :authority #.+as-federal+))

(define-proclaimed-days "AS" american-samoa-holidays-calendar "as/proclaimed.sexp"
  ;; The Governor's yearly announcements were not collected.
  :years ((2000 nil :primary)))

;;; --- Fiji ------------------------------------------------------------------------

(define-calendar fiji-holidays-calendar
    (:register "FJ" :constructor fiji-holidays-calendar
     :coverage ((2016 . 2017) (2023 . 2027)))
  ;; No standing list: the Minister declares each year's days by Gazette
  ;; (Employment Relations Act 2007 ss 64-65), observed days written in. Every
  ;; day is a row of data/fj/proclaimed.sexp; only the years with a list found
  ;; are covered, the others stay on the corpus.
  )

(define-proclaimed-days "FJ" fiji-holidays-calendar "fj/proclaimed.sexp"
  :years ((2016 2017 :primary) (2023 2027 :primary)))

;;; --- Samoa -----------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +ws-pha+
    "Public Holidays Act 2008 (No. 3, in force 2008-01-01) s. 2 'public holiday', consolidated to 31 Dec 2022, http://web.archive.org/web/20241230020041/https://paclii.org/ws/legis/consol_act_2022/pha2008163.pdf"))

(defun ws-monday-after-second-sunday (month)
  "PHA 2008 s. 2 (h), (j), (k): the Monday after the second Sunday in MONTH."
  (lambda (year) (+ (nth-weekday-of-month year month 7 2) 1)))

(define-calendar samoa-holidays-calendar
    (:register "WS" :constructor samoa-holidays-calendar :coverage (2008))
  ;; From 2008 (the Shops Ordinance 1961 list before it was not retrieved).
  ;; Only Sunday holidays move (paras (l), (m)). Election days (para (n),
  ;; from 2009-10-27) and Head of State days (para (o), s. 7) are rows. No
  ;; date line here: 30 December 2011 did not exist in Samoa, the calendar
  ;; still answers for it (docs/AUTHORITIES.md).
  (:fixed "New Year's Day" 1 1 :observed :ws-pha-2008-s-2-l-m :authority #.+ws-pha+)
  (:fixed "Day after New Year's Day" 1 2 :observed :ws-pha-2008-s-2-l :authority #.+ws-pha+)
  (:easter "Good Friday" -2 :authority #.+ws-pha+)
  (:easter "Saturday after Good Friday" -1 :authority #.+ws-pha+)
  (:easter "Easter Monday" 1 :authority #.+ws-pha+)
  (:computed "Mothers' Day" (ws-monday-after-second-sunday 5) :authority #.+ws-pha+)
  (:fixed "Independence Day" 6 1 :observed :ws-pha-2008-s-2-l
   :authority "Public Holidays Act 2008 s. 2 (i) (the name; the date 1 June from the MCIL lists, e.g. https://www.mcil.gov.ws/wp-content/uploads/2017/08/RevisedPublicHolidayListnewest.pdf); para (l) applied as MCIL does")
  (:computed "Fathers' Day" (ws-monday-after-second-sunday 8) :authority #.+ws-pha+)
  (:computed "White Monday (Lotu a Tamaiti)" (ws-monday-after-second-sunday 10) :authority #.+ws-pha+)
  (:fixed "Christmas Day" 12 25 :observed :ws-pha-2008-s-2-l-m :authority #.+ws-pha+)
  (:fixed "Boxing Day" 12 26 :observed :ws-pha-2008-s-2-l :authority #.+ws-pha+))

(define-proclaimed-days "WS" samoa-holidays-calendar "ws/proclaimed.sexp"
  ;; MCIL lists 2017-2019, 2025-2027. Election years 2011, 2016, 2021: polling
  ;; days not sourced. Head of State days (s. 7) not collected.
  :years ((2011 2011 :provisional) (2016 2016 :provisional) (2021 2021 :provisional)
          (2017 2019 :primary) (2025 2027 :primary) (2008 nil :secondary)))

;;; --- Marshall Islands ------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +mh-pha+
    "Public Holidays Act 1988 (1 MIRC Ch. 9, P.L. 1988-16, in force 1988-10-24, as amended to P.L. 1995-134) § 902, Schedule, https://rmiparliament.org/cms/images/LEGISLATION/PRINCIPAL/1988/1988-0016/1988-0016_2.pdf"))

(define-calendar marshall-islands-holidays-calendar
    (:register "MH" :constructor marshall-islands-holidays-calendar :coverage (2000))
  ;; The Schedule's days in all public offices, from 2000 (dates unchanged
  ;; since P.L. 1995-134; P.L. 2003-99 and 2005-35 renamed 1 March only).
  ;; General Election Day (3rd Monday of November of the election year,
  ;; P.L. 2015-38) is left out: no source for the election years. § 905
  ;; special days: no notices found. Fridays never need § 902.
  (:fixed "New Year's Day" 1 1 :observed :mh-mirc-ch-9-s-902 :authority #.+mh-pha+)
  (:fixed "Nuclear Victims Remembrance Day" 3 1 :observed :mh-mirc-ch-9-s-902
   :authority "Public Holidays Act 1988 Schedule; § 908 (P.L. 2003-99: 'Memorial Day and Nuclear Survivors Remembrance Day'); name per P.L. 2005-35; the earlier name not confirmed, the date unchanged, https://rmiparliament.org/cms/images/LEGISLATION/PRINCIPAL/1988/1988-0016/1988-0016_2.pdf")
  (:easter "Good Friday" -2 :authority #.+mh-pha+)
  (:fixed "Constitution Day" 5 1 :observed :mh-mirc-ch-9-s-902 :authority #.+mh-pha+)
  (:nth-weekday "Fisherman's Day" 7 :friday 1 :authority #.+mh-pha+)
  (:nth-weekday "Dri-jerbal Day" 9 :friday 1 :authority #.+mh-pha+)
  (:nth-weekday "Manit Day" 9 :friday -1 :authority #.+mh-pha+)
  (:fixed "President's Day" 11 17 :observed :mh-mirc-ch-9-s-902 :authority #.+mh-pha+)
  (:nth-weekday "Gospel Day" 12 :friday 1
   :authority "Public Holidays Act 1988 Schedule; § 907 (P.L. 1993-71), https://rmiparliament.org/cms/images/LEGISLATION/PRINCIPAL/1988/1988-0016/1988-0016_2.pdf")
  (:fixed "Christmas Day" 12 25 :observed :mh-mirc-ch-9-s-902 :authority #.+mh-pha+))

(define-proclaimed-days "MH" marshall-islands-holidays-calendar "mh/proclaimed.sexp"
  ;; From 2015 an election year adds General Election Day (P.L. 2015-38);
  ;; the election years are not sourced, so those years are provisional.
  :years ((2000 2014 :primary) (2015 nil :provisional)))
;;; --- Tuvalu ----------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +tv-pha+
    "Public Holidays Act (Cap. 4.50, 2022 Rev.; Cap. 22.10, 2008 Rev.) s. 2(1), Schedule, https://www.tuvalu-legislation.tv/cms/images/LEGISLATION/PRINCIPAL/1937/1937-0005/1937-0005_2.pdf")
  (defparameter +tv-pha-2008+
    "Public Holidays Act (Cap. 22.10, 2008 Rev.) s. 2(1), Schedule as amended by Act 4 of 2001, https://www.tuvalu-legislation.tv/cms/images/LEGISLATION/PRINCIPAL/1937/1937-0005/1937-0005_1.pdf"))

(defun tv-gospel-day (year)
  "Public Holidays Act Schedule, Te Aso o te Tala Lei: the Monday following
the second Sunday in May."
  (+ (nth-weekday-of-month year 5 7 2) 1))

(define-calendar tuvalu-holidays-calendar
    (:register "TV" :constructor tuvalu-holidays-calendar :coverage (2002))
  ;; From 2002: the Schedule as amended by Act 4 of 2001 (Heir to the Throne's
  ;; birthday removed; Act and commencement not read). Every day stays and a
  ;; Saturday or Sunday adds the Monday (s. 2(1)); 2 October and 26 December
  ;; per s. 2(3). National Children's Day ("1st Monday after White Sunday",
  ;; Act 9 of 2018) is left out: no source fixes White Sunday in Tuvalu.
  ;; Minister's notices (s. 2(1) "unless otherwise ordered", s. 2(2), s. 6)
  ;; were not collected.
  (:fixed "New Year's Day" 1 1 :observed :tv-pha-s-2-1 :authority #.+tv-pha+)
  (:easter "Good Friday" -2 :authority "Public Holidays Act Schedule: 'As appointed' (Western Easter assumed; no notice collected)")
  (:easter "Easter Monday" 1 :authority "Public Holidays Act Schedule: 'As appointed' (Western Easter assumed; no notice collected)")
  (:nth-weekday "Commonwealth Day" 3 :monday 2 :to (2020 12 23) :observed :tv-pha-s-2-1
   :authority "Public Holidays Act (Cap. 22.10) Schedule: 2nd Monday in March or as appointed; removed by the Public Holidays (Amendment) Act 2020 (No. 13 of 2020) s. 2, in force 2020-12-24, https://www.tuvalu-legislation.tv/cms/images/LEGISLATION/AMENDING/2020/2020-0013/2020-0013.pdf")
  (:computed "Gospel Day (Te Aso o te Tala Lei)" #'tv-gospel-day :authority #.+tv-pha+)
  (:nth-weekday "Anniversary of the Birthday of the Sovereign" 6 :saturday 2 :observed :tv-pha-s-2-1
   :authority "Public Holidays Act Schedule: 2nd Saturday in June or as appointed; s. 2(1) adds the Monday next following")
  (:nth-weekday "National Children's Day" 8 :monday 1 :to (2018 11 27) :authority #.+tv-pha-2008+)
  (:nth-weekday "National Youth Day" 8 :monday 1 :from (2018 11 28)
   :authority "Public Holidays (Amendment) Act 2018 (No. 9 of 2018) s. 2(a), in force 2018-11-28: National Children's Day (1st Monday in August) renamed, https://www.tuvalu-legislation.tv/cms/images/LEGISLATION/AMENDING/2018/2018-0009/2018-0009.pdf")
  (:fixed "Tuvalu Day" 10 1 :observed :tv-pha-s-2-1 :authority #.+tv-pha+)
  (:fixed "Tuvalu Day (second day)" 10 2 :observed :tv-pha-s-2-3
   :authority "Public Holidays Act Schedule ('1st October and 2nd October'); s. 2(1), s. 2(3)")
  (:fixed "Christmas Day" 12 25 :observed :tv-pha-s-2-1 :authority #.+tv-pha+)
  (:fixed "Boxing Day" 12 26 :observed :tv-pha-s-2-3
   :authority "Public Holidays Act Schedule; s. 2(1), s. 2(3)"))

(define-proclaimed-days "TV" tuvalu-holidays-calendar "tv/proclaimed.sexp"
  ;; 2002-2007: Act 4 of 2001 commencement not read. From 2019 National
  ;; Children's Day (White Sunday anchor) is missing. No notices collected.
  :years ((2002 2007 :secondary) (2008 2018 :primary) (2019 nil :provisional)))

;;; --- Kiribati --------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +ki-pha-1992+
    "Public Holidays Ordinance (Cap. 81) Schedule as substituted by the Public Holidays (Amendment) Act 1992 (No. 11 of 1992) s. 2, in force 1993-01-01, http://web.archive.org/web/2025/http://www.paclii.org/ki/legis/num_act/pha1992243/")
  (defparameter +ki-pha-2002+
    "Public Holidays Ordinance (Cap. 81) Schedule as substituted by the Public Holidays (Amendment) Act 2002 (No. 4 of 2002) s. 2, assented 2002-06-22 (commencement printed '2002'), http://web.archive.org/web/2025/http://www.paclii.org/ki/legis/num_act/pha2002243/")
  (defparameter +ki-pha-1992-2002+
    "Public Holidays Ordinance (Cap. 81) Schedule as substituted by Act 11 of 1992 and by Act 4 of 2002, http://web.archive.org/web/2025/http://www.paclii.org/ki/legis/num_act/pha2002243/"))

(define-calendar kiribati-holidays-calendar
    (:register "KI" :constructor kiribati-holidays-calendar :coverage (2000))
  ;; From 2000: the Schedule of Act 11 of 1992, then the Schedule of Act 4 of
  ;; 2002 from its assent (2002-06-22; the commencement day is not printed).
  ;; Since Act 14 of 2005 (new s. 9) the Minister may change the Schedule by
  ;; Gazette notice; none were found, so the 2002 Schedule stands. Every day
  ;; stays and a Saturday or Sunday adds the Monday (s. 2(1)); 26 December per
  ;; s. 2(3). Minister's orders (s. 2(1) "unless otherwise ordered", s. 6) were
  ;; not collected.
  (:fixed "New Year's Day" 1 1 :observed :ki-pho-cap-81-s-2-1 :authority #.+ki-pha-1992-2002+)
  (:fixed "International Women's Day" 3 8 :from (2002 6 22) :observed :ki-pho-cap-81-s-2-1
   :authority #.+ki-pha-2002+)
  (:easter "Good Friday" -2
   :authority "Public Holidays Ordinance (Cap. 81) Schedule (Act 11 of 1992; Act 4 of 2002: 'as from time to time determined by world Christians'), http://web.archive.org/web/2025/http://www.paclii.org/ki/legis/num_act/pha2002243/")
  (:easter "Day after Good Friday" -1 :to (2002 6 21)
   :authority #.+ki-pha-1992+)
  (:easter "Easter Monday" 1
   :authority "Public Holidays Ordinance (Cap. 81) Schedule (Act 11 of 1992; Act 4 of 2002: 'as from time to time determined by world Christians'), http://web.archive.org/web/2025/http://www.paclii.org/ki/legis/num_act/pha2002243/")
  (:fixed "National Health Day" 4 19 :from (2002 6 22) :observed :ki-pho-cap-81-s-2-1
   :authority #.+ki-pha-2002+)
  (:fixed "9 May holiday" 5 9 :to (2002 6 21) :observed :ki-pho-cap-81-s-2-1
   :authority "Public Holidays Ordinance (Cap. 81) Schedule as substituted by Act 11 of 1992 s. 2: '9th day of May' (no name given); not in the 2002 Schedule, http://web.archive.org/web/2025/http://www.paclii.org/ki/legis/num_act/pha1992243/")
  (:fixed "Gospel Day" 7 11 :from (2002 6 22) :observed :ki-pho-cap-81-s-2-1
   :authority #.+ki-pha-2002+)
  (:fixed "National Day - Independence Anniversary" 7 12 :observed :ki-pho-cap-81-s-2-1
   :authority "Public Holidays Ordinance (Cap. 81) Schedule: '12th day of July' (Act 11 of 1992), named by Act 4 of 2002, http://web.archive.org/web/2025/http://www.paclii.org/ki/legis/num_act/pha2002243/")
  (:fixed "National Day (in honour of Unimwane)" 7 15 :from (2002 6 22) :observed :ki-pho-cap-81-s-2-1
   :authority #.+ki-pha-2002+)
  (:fixed "National Day (in honour of Unaine)" 7 16 :from (2002 6 22) :observed :ki-pho-cap-81-s-2-1
   :authority #.+ki-pha-2002+)
  (:nth-weekday "First Monday in August" 8 :monday 1 :to (2002 6 21)
   :authority "Public Holidays Ordinance (Cap. 81) Schedule as substituted by Act 11 of 1992 s. 2: 'The first Monday in August' (no name given), http://web.archive.org/web/2025/http://www.paclii.org/ki/legis/num_act/pha1992243/")
  (:fixed "Youth Day" 8 5 :from (2002 6 22) :observed :ki-pho-cap-81-s-2-1
   :authority #.+ki-pha-2002+)
  (:fixed "Human Rights and Peace Day" 12 9 :from (2002 6 22) :observed :ki-pho-cap-81-s-2-1
   :authority #.+ki-pha-2002+)
  (:fixed "Human Rights Day" 12 10 :to (2002 6 21) :observed :ki-pho-cap-81-s-2-1
   :authority "Public Holidays Ordinance (Cap. 81) Schedule as substituted by Act 11 of 1992 s. 2: '10th day of December' (no name given; the name from the 2002 Schedule's 'Human Rights and Peace Day'), http://web.archive.org/web/2025/http://www.paclii.org/ki/legis/num_act/pha1992243/")
  (:fixed "Christmas Day" 12 25 :observed :ki-pho-cap-81-s-2-1 :authority #.+ki-pha-1992-2002+)
  (:fixed "Boxing Day" 12 26 :observed :ki-pho-cap-81-s-2-3
   :authority "Public Holidays Ordinance (Cap. 81) Schedule ('26th day of December', Act 11 of 1992; 'Boxing Day', Act 4 of 2002); s. 2(1), s. 2(3), http://web.archive.org/web/2024/http://www.paclii.org/ki/legis/consol_act/pho216/"))

(define-proclaimed-days "KI" kiribati-holidays-calendar "ki/proclaimed.sexp"
  ;; 2002: Act 4 of 2002 taken from its assent (2002-06-22); the commencement
  ;; day is not printed. From 2006: s. 9 Gazette notices (Act 14 of 2005) may
  ;; have changed the Schedule; none found. No s. 6 orders collected.
  :years ((2000 2001 :primary) (2002 2002 :secondary) (2003 2005 :primary)
          (2006 nil :secondary)))
;;; --- Micronesia (Federated States of) --------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +fm-601+
    "1 F.S.M.C. § 601 (PL 7-20 § 1, approved 1991-10-22; FSM Code 1997 and 2014), http://fsmlaw.org/fsm/code/title01/t1ch6_2014.html")
  (defparameter +fm-601-1997+
    "1 F.S.M.C. § 601 as amended by PL 7-20 § 1 (approved 1991-10-22), FSM Code 1997 text, http://www.fsmlaw.org/fsm/code/title01/t01ch06.htm; PL 7-20: http://www.fsmlaw.org/fsm/code/PDF/CODE%201/PL%207-20.pdf"))

(define-calendar micronesia-holidays-calendar
    (:register "FM" :constructor micronesia-holidays-calendar :coverage (1992))
  ;; National holidays, 1 F.S.M.C. § 601, from the first full year of PL 7-20
  ;; (UN Day added; the earlier § 601 text, PL 4-86, was not read). § 602
  ;; (PL 1-28, PL 4-86, unchanged since) moves every § 601 day off the
  ;; weekend. § 603: national employees observe no other days. The four
  ;; states' own days (Chuuk, Kosrae, Pohnpei, Yap) are out of scope.
  (:fixed "New Year's Day" 1 1 :observed :fm-fsmc-1-s-602 :authority #.+fm-601+)
  (:fixed "Micronesian Culture and Tradition Day" 3 31 :from (2010 3 17) :observed :fm-fsmc-1-s-602
   :authority "1 F.S.M.C. § 601(7), added by PL 16-27 § 1 (approved 2010-03-17), http://www.fsmlaw.org/fsm/code/PDF/CODE%201/PL%2016-27.pdf")
  (:fixed "Federated States of Micronesia Day" 5 10 :observed :fm-fsmc-1-s-602 :authority #.+fm-601+)
  (:fixed "United Nations Day" 10 24 :observed :fm-fsmc-1-s-602 :authority #.+fm-601-1997+)
  (:fixed "Independence Day" 11 3 :observed :fm-fsmc-1-s-602 :authority #.+fm-601+)
  (:fixed "FSM Veterans of Foreign Wars Day" 11 11 :from (2004 6 23) :to (2020 11 23) :observed :fm-fsmc-1-s-602
   :authority "1 F.S.M.C. § 601(4), added by PL 13-38 § 1 (approved 2004-06-23), http://www.fsmlaw.org/fsm/code/PDF/CODE%201/PL%2013-38.pdf")
  (:fixed "Veterans Day" 11 11 :from (2020 11 24) :observed :fm-fsmc-1-s-602
   :authority "1 F.S.M.C. § 601(4) as renamed by PL 21-209 § 1 (approved 2020-11-24), http://www.fsmlaw.org/fsm/code/PDF/CODE%201/PL%2021-209.pdf")
  (:fixed "Presidents Day" 11 23 :from (2020 11 24) :observed :fm-fsmc-1-s-602
   :authority "1 F.S.M.C. § 601(8), added by PL 21-209 § 1 (approved 2020-11-24; the first one 2021-11-23), http://www.fsmlaw.org/fsm/code/PDF/CODE%201/PL%2021-209.pdf")
  (:fixed "Christmas Day" 12 25 :observed :fm-fsmc-1-s-602 :authority #.+fm-601+))

(define-proclaimed-days "FM" micronesia-holidays-calendar "fm/proclaimed.sexp"
  ;; § 601-602 fix every day; presidential proclamations of one-off days
  ;; were not collected.
  :years ((1992 nil :primary)))
;;; --- Solomon Islands -------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +sb-pha+
    "Public Holidays Act (Cap. 151, Laws of Solomon Islands 1996 Edition) s. 2(1), Schedule, http://www.paclii.org/sb/legis/consol_act/pha163/"))

(defun sb-sovereign-birthday-estimate (year)
  "ESTIMATE for the Schedule's Sovereign's Birthday: the third Saturday in
June, the day of the one notice found (LN 68 of 2016: Saturday 17 June 2017)."
  (nth-weekday-of-month year 6 6 3))

(define-calendar solomon-islands-holidays-calendar
    (:register "SB" :constructor solomon-islands-holidays-calendar :coverage (2000))
  ;; The Schedule in all public offices (s. 2(1)), from 2000: the 1996 Edition
  ;; is the last consolidation found; s. 7 orders after it are not known (the
  ;; 2017 notice still lists every Schedule day). Only Sunday holidays move
  ;; (s. 2(1) proviso); 26 December on a Monday adds the Tuesday (s. 2(2)).
  ;; s. 6 special days and the Friday the 2017 notice adds are rows of
  ;; data/sb/proclaimed.sexp. Provincial days (s. 6) are out of scope.
  (:fixed "New Year's Day" 1 1 :observed :sb-pha-cap-151-s-2-1 :authority #.+sb-pha+)
  (:easter "Good Friday" -2 :authority #.+sb-pha+)
  (:easter "Holy Saturday" -1 :authority "Public Holidays Act (Cap. 151, 1996 Ed.) Schedule: 'The day after Good Friday', http://www.paclii.org/sb/legis/consol_act/pha163/")
  (:easter "Easter Monday" 1 :authority #.+sb-pha+)
  (:easter "Whit Monday" 50 :authority #.+sb-pha+)
  (:computed "Anniversary of the Birthday of the Sovereign"
   (appointed-dates "sb/proclaimed.sexp" "Anniversary of the Birthday of the Sovereign")
   :observed :sb-pha-cap-151-s-2-1
   :authority "Public Holidays Act (Cap. 151, 1996 Ed.) Schedule: 'The day appointed for the celebration of the Anniversary of the Birthday of the Sovereign'; the day appointed by notice (data/sb/proclaimed.sexp)")
  (:computed "Anniversary of the Birthday of the Sovereign (estimated)"
   (unless-appointed "sb/proclaimed.sexp" "Anniversary of the Birthday of the Sovereign"
                     #'sb-sovereign-birthday-estimate)
   :observed :sb-pha-cap-151-s-2-1
   :authority "Public Holidays Act (Cap. 151, 1996 Ed.) Schedule; ESTIMATE (SB-SOVEREIGN-BIRTHDAY-ESTIMATE, third Saturday in June as in LN 68 of 2016), only in a year with no notice found")
  (:fixed "Independence Day" 7 7 :observed :sb-pha-cap-151-s-2-1 :authority #.+sb-pha+)
  (:fixed "Christmas Day" 12 25 :observed :sb-pha-cap-151-s-2-1 :authority #.+sb-pha+)
  (:fixed "National Day of Thanksgiving" 12 26 :observed :sb-pha-cap-151-s-2-2
   :authority "Public Holidays Act (Cap. 151, 1996 Ed.) Schedule: 'The twenty-sixth day of December (National Day of Thanksgiving)'; s. 2(1), s. 2(2), http://www.paclii.org/sb/legis/consol_act/pha163/"))

(define-proclaimed-days "SB" solomon-islands-holidays-calendar "sb/proclaimed.sexp"
  ;; The Sovereign's Birthday notice was found for 2017 only (LN 68 of 2016);
  ;; other years estimate it. Special days not on PacLII (e.g. the 2019 and
  ;; 2024 general elections) were not found.
  :years ((2017 2017 :primary) (2000 nil :provisional)))
;;; --- Nauru -----------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +nr-psa+
    "Public Service Act 2016 (No. 11 of 2016, certified and in force 2016-01-29) s. 81(1), holidays in the public service, http://web.archive.org/web/20241227074925/http://www.paclii.org/nr/legis/num_act/psa2016152/")
  (defparameter +nr-psa-moved+
    "Public Service Act 2016 s. 81(1); s. 81(2)(a): on a Saturday or Sunday no holiday on the day, the following Monday instead (holidays in the public service)"))

(define-calendar nauru-holidays-calendar
    (:register "NR" :constructor nauru-holidays-calendar :coverage (2016))
  ;; Public service holidays (s. 81; no general public holidays act found),
  ;; from the Act's commencement on 2016-01-29: 1 January 2016 falls before
  ;; it (the 1998 Act's holiday text is missing from PacLII). Weekend days
  ;; move, they are not added (s. 81(2)). Minister's Gazette days (s. 81(1)(k))
  ;; and substitutions (s. 81(3)) were not collected.
  (:fixed "New Year's Day" 1 1 :from (2016 1 29) :observed :nr-psa-2016-s-81-2-a
   :authority #.+nr-psa-moved+)
  (:fixed "Independence Day" 1 31 :from (2016 1 29) :observed :nr-psa-2016-s-81-2-b
   :authority "Public Service Act 2016 s. 81(1)(b); s. 81(2)(b): on a Saturday or Sunday the following Monday and Tuesday instead (holidays in the public service)")
  (:fixed "Day after Independence Day" 2 1 :from (2016 1 29) :observed :nr-psa-2016-s-81-2-a
   :authority "Public Service Act 2016 s. 81(1)(c) ('1 February', no name); s. 81(2)(a) (holidays in the public service)")
  (:easter "Good Friday" -2 :from (2016 1 29) :authority #.+nr-psa+)
  (:easter "Easter Monday" 1 :from (2016 1 29) :authority #.+nr-psa+)
  (:easter "Easter Tuesday" 2 :from (2016 1 29)
   :authority "Public Service Act 2016 s. 81(1)(f): the Tuesday following Easter Monday (holidays in the public service)")
  (:fixed "Constitution Day" 5 17 :from (2016 1 29) :observed :nr-psa-2016-s-81-2-a
   :authority #.+nr-psa-moved+)
  (:fixed "Angam Day" 10 26 :from (2016 1 29) :observed :nr-psa-2016-s-81-2-a
   :authority #.+nr-psa-moved+)
  (:fixed "Christmas Day" 12 25 :from (2016 1 29) :observed :nr-psa-2016-s-81-2-c-d
   :authority "Public Service Act 2016 s. 81(1)(i); s. 81(2)(c), (d): on a Sunday the following Tuesday, on a Saturday the following Monday and Tuesday (holidays in the public service)")
  (:fixed "Boxing Day" 12 26 :from (2016 1 29) :observed :nr-psa-2016-s-81-2-a-d
   :authority "Public Service Act 2016 s. 81(1)(j); s. 81(2)(a), (d) (holidays in the public service)"))

(define-proclaimed-days "NR" nauru-holidays-calendar "nr/proclaimed.sexp"
  ;; 2016: 1 January predates the Act (no source read for it). Gazette
  ;; notices under s. 81(1)(k), (3) not collected.
  :years ((2016 2016 :secondary) (2017 nil :primary)))
;;; --- Palau -----------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +pw-pnca+
    "Palau National Code Annotated, Title 1, § 701 (RPPL 2-15 § 1, amended by RPPL 10-15 § 1), Supp. 12, http://www.paclii.org/pw/legis/consol_act/pncgpt1409.pdf; the same day in the pre-2017 text (Source RPPL 2-15 § 1 only), http://web.archive.org/web/20150828050016/http://www.paclii.org/pw/legis/consol_act/gpt1262/")
  (defparameter +pw-rppl-10-15+
    "RPPL No. 10-15 (Tenth OEK, Senate Bill No. 10-41, passed 2017-11-07; in force on the President's approval in 2017, day illegible in the copy) § 1, 1 PNCA § 701(h): the fourth Friday of November, Family Day, http://web.archive.org/web/2025/https://paclii.org/pw/legis/num_act/fdrn10152017172.pdf"))

(define-calendar palau-holidays-calendar
    (:register "PW" :constructor palau-holidays-calendar :coverage (2004))
  ;; 1 PNCA § 701 as written; § 702 adds the Friday before a Saturday day and
  ;; the Monday after a Sunday day (the day itself stays). From 2004: the
  ;; PacLII sessional list (2004-) has no holiday act before RPPL 10-15, and
  ;; the 2015 consolidation cites RPPL 2-15 § 1 only. Family Day is the fourth
  ;; Friday of November as the Act says, also when 1 November is a Friday (22
  ;; November 2024, six days before Thanksgiving). Days the President declares
  ;; (§ 701 chapeau) were not collected; § 702 does not apply to them.
  (:fixed "New Year's Day" 1 1 :observed :pw-pnca-1-s-702 :authority #.+pw-pnca+)
  (:fixed "Youth Day" 3 15 :observed :pw-pnca-1-s-702 :authority #.+pw-pnca+)
  (:fixed "Senior Citizens Day" 5 5 :observed :pw-pnca-1-s-702 :authority #.+pw-pnca+)
  (:fixed "Constitution Day" 7 9 :observed :pw-pnca-1-s-702 :authority #.+pw-pnca+)
  (:nth-weekday "Labor Day" 9 :monday 1 :authority #.+pw-pnca+)
  (:fixed "United Nations Day" 10 24 :observed :pw-pnca-1-s-702 :authority #.+pw-pnca+)
  (:nth-weekday "Thanksgiving Day" 11 :thursday 4 :authority #.+pw-pnca+)
  (:nth-weekday "Family Day" 11 :friday 4 :from (2017 11 7) :authority #.+pw-rppl-10-15+)
  (:fixed "Christmas Day" 12 25 :observed :pw-pnca-1-s-702 :authority #.+pw-pnca+))

(define-proclaimed-days "PW" palau-holidays-calendar "pw/proclaimed.sexp"
  ;; 2017: RPPL 10-15's approval day is illegible, so whether Family Day (24
  ;; November) was in force that year is open. Presidential declarations
  ;; (§ 701 chapeau) were not collected.
  :years ((2004 2016 :primary) (2017 2017 :secondary) (2018 nil :primary)))
