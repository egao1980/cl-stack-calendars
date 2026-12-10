(in-package #:cl-stack-calendars)

;;;; Brunei and Bahrain (#166): the yearly government circulars as
;;;; data/<cc>/proclaimed.sexp, the in-lieu practice as rule modules, gold from
;;;; the circular lists (tests/pacific-holiday-gold-test.lisp). Coverage only for
;;;; the years with circulars; other years stay on the corpus.

;;; --- Brunei ------------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +bn-sk+
    "PMO circular on public holidays (Surat Keliling Jabatan Perdana Menteri: 11/2005, 8/2009, 8/2017, 11/2018, 6/2019, 10/2021, 4/2022, 4/2023), declared 'pada menjunjung titah' (no Act cited), http://web.archive.org/web/20250428091155/https://www.jpm.gov.bn/Circulars%20PDF%20Library/jpmsk04-2023.pdf")
  (defparameter +bn-appointed+
    "PMO circular on public holidays, the date the circular fixes (data/bn/proclaimed.sexp, each with its circular); in lieu per the circulars"))

(define-calendar brunei-holidays-calendar
    (:register "BN" :constructor brunei-holidays-calendar
     ;; Friday and Sunday: the circulars move Friday and Sunday holidays and
     ;; leave Saturday ones (2010-2024; 2006 has only Sunday cases).
     :weekend-days '(5 7)
     :coverage ((2006 . 2006) (2010 . 2010) (2018 . 2020) (2022 . 2024)))
  (:fixed "Awal Tahun Masihi" 1 1 :observed :bn-pmo-circular-in-lieu :authority #.+bn-sk+)
  (:computed "Tahun Baru Cina" (appointed-dates "bn/proclaimed.sexp" "Tahun Baru Cina")
   :observed :bn-pmo-circular-in-lieu :authority #.+bn-appointed+)
  (:fixed "Hari Kebangsaan" 2 23 :observed :bn-pmo-circular-in-lieu :authority #.+bn-sk+)
  (:computed "Isra' dan Mi'raj" (appointed-dates "bn/proclaimed.sexp" "Isra' dan Mi'raj")
   :observed :bn-pmo-circular-in-lieu :authority #.+bn-appointed+)
  (:computed "Awal Ramadhan" (appointed-dates "bn/proclaimed.sexp" "Awal Ramadhan")
   :observed :bn-pmo-circular-in-lieu :authority #.+bn-appointed+)
  (:computed "Nuzul Al-Qur'an" (appointed-dates "bn/proclaimed.sexp" "Nuzul Al-Qur'an")
   :observed :bn-pmo-circular-in-lieu :authority #.+bn-appointed+)
  (:computed "Hari Raya Aidil Fitri" (appointed-dates "bn/proclaimed.sexp" "Hari Raya Aidil Fitri")
   :observed :bn-pmo-circular-in-lieu :authority #.+bn-appointed+)
  (:fixed "Hari Ulang Tahun Angkatan Bersenjata Diraja Brunei" 5 31 :observed :bn-pmo-circular-in-lieu
   :authority #.+bn-sk+)
  (:fixed "Hari Keputeraan KDYMM Sultan" 7 15 :observed :bn-pmo-circular-in-lieu :authority #.+bn-sk+)
  (:computed "Hari Raya Aidil Adha" (appointed-dates "bn/proclaimed.sexp" "Hari Raya Aidil Adha")
   :observed :bn-pmo-circular-in-lieu :authority #.+bn-appointed+)
  (:computed "Awal Tahun Hijriah" (appointed-dates "bn/proclaimed.sexp" "Awal Tahun Hijriah")
   :observed :bn-pmo-circular-in-lieu :authority #.+bn-appointed+)
  (:computed "Maulud Nabi" (appointed-dates "bn/proclaimed.sexp" "Maulud Nabi")
   :observed :bn-pmo-circular-in-lieu :authority #.+bn-appointed+)
  (:fixed "Hari Krismas" 12 25 :observed :bn-pmo-circular-in-lieu :authority #.+bn-sk+))

(define-proclaimed-days "BN" brunei-holidays-calendar "bn/proclaimed.sexp"
  ;; Later Islamic-date adjustment circulars and one-off days were not read.
  :years ((2006 2006 :primary) (2010 2010 :primary) (2018 2020 :primary) (2022 2024 :primary)))

;;; --- Bahrain -----------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +bh-circ+
    "Prime Minister's holiday circulars (pmo.gov.bh news items; the decree fixing the official holidays was not found)")
  (defparameter +bh-appointed+
    "Prime Minister's circular, the date it fixes (data/bh/proclaimed.sexp); compensation per the circulars"))

(defun bh-islamic-estimate (month day &optional (count 1))
  "A function of the year: COUNT days from tabular Islamic MONTH/DAY. An
ESTIMATE for a year with no circular found."
  (lambda (year)
    (let ((d (islamic-date-in-gregorian-year year month day)))
      (when d (loop for i below count collect (+ d i))))))

(define-calendar bahrain-holidays-calendar
    (:register "BH" :constructor bahrain-holidays-calendar :coverage (2022 . 2026))
  ;; Government sector. Weekend Friday-Saturday (weekends.lisp, from 2006-09-01).
  (:fixed "New Year's Day" 1 1 :observed :bh-pm-circular-compensation
   :authority "Prime Minister's New Year circulars 2022-2026, e.g. https://www.pmo.gov.bh/en/article/hrh-the-crown-prince-and-prime-minister-issues-new-year-holiday-circular-2026")
  (:fixed "Labour Day" 5 1 :observed :bh-pm-circular-compensation
   :authority "Labour Day: no circular seen (secondary, the corpus and the circulars' practice)")
  (:computed "Eid al-Fitr (estimated)" (bh-islamic-estimate 10 1 3) :observed :bh-pm-circular-compensation
   :authority "Prime Minister's Eid al-Fitr circulars (Eid day and the two days after); ESTIMATE (tabular 1-3 Shawwal), the dates were not found")
  (:computed "Arafah Day" (appointed-dates "bh/proclaimed.sexp" "Arafah Day")
   :observed :bh-pm-circular-compensation :authority #.+bh-appointed+)
  (:computed "Arafah Day (estimated)" (unless-appointed "bh/proclaimed.sexp" "Arafah Day" (bh-islamic-estimate 12 9))
   :observed :bh-pm-circular-compensation
   :authority "Prime Minister's Eid al-Adha circulars; ESTIMATE (tabular 9 Dhu al-Hijjah), only in a year with no circular found")
  (:computed "Eid al-Adha" (appointed-dates "bh/proclaimed.sexp" "Eid al-Adha")
   :observed :bh-pm-circular-compensation :authority #.+bh-appointed+)
  (:computed "Eid al-Adha (estimated)" (unless-appointed "bh/proclaimed.sexp" "Eid al-Adha" (bh-islamic-estimate 12 10 3))
   :observed :bh-pm-circular-compensation
   :authority "Prime Minister's Eid al-Adha circulars; ESTIMATE (tabular 10-12 Dhu al-Hijjah), only in a year with no circular found")
  (:computed "Hijri New Year" (appointed-dates "bh/proclaimed.sexp" "Hijri New Year")
   :observed :bh-pm-circular-compensation :authority #.+bh-appointed+)
  (:computed "Hijri New Year (estimated)" (unless-appointed "bh/proclaimed.sexp" "Hijri New Year" (bh-islamic-estimate 1 1))
   :observed :bh-pm-circular-compensation
   :authority "Prime Minister's Hijri New Year circulars; ESTIMATE (tabular 1 Muharram), only in a year with no circular found")
  (:computed "Ashura" (appointed-dates "bh/proclaimed.sexp" "Ashura")
   :observed :bh-pm-circular-compensation :authority #.+bh-appointed+)
  (:computed "Ashura (estimated)" (unless-appointed "bh/proclaimed.sexp" "Ashura" (bh-islamic-estimate 1 9 2))
   :observed :bh-pm-circular-compensation
   :authority "Prime Minister's Ashura circulars (two days); ESTIMATE (tabular 9-10 Muharram), only in a year with no circular found")
  (:computed "Prophet's Birthday (estimated)" (bh-islamic-estimate 3 12) :observed :bh-pm-circular-compensation
   :authority "Prophet's Birthday circular (not read); ESTIMATE (tabular 12 Rabi al-awwal)")
  (:fixed "National Day" 12 16 :observed :bh-pm-circular-compensation
   :authority "National Day 16-17 December: no circular seen (secondary, the corpus)")
  (:fixed "National Day (second day)" 12 17 :observed :bh-pm-circular-compensation
   :authority "National Day 16-17 December: no circular seen (secondary, the corpus)"))

(define-proclaimed-days "BH" bahrain-holidays-calendar "bh/proclaimed.sexp"
  ;; Circulars known only through the PMO news items; several days estimated.
  :years ((2022 2026 :secondary)))

;;; --- Timor-Leste -------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +tl-law+
    "Lei n.º 10/2005 (in force 2005-08-11) art. 2(1), public and private sectors (art. 1); no substitute for a weekend holiday, https://www.mj.gov.tl/jornal/lawsTL/RDTL-Law/RDTL-Laws/Law-2005-10.pdf")
  (defparameter +tl-law-2016+
    "Lei n.º 10/2005 art. 2(1) as amended by Lei n.º 3/2016 art. 1 (in force 2016-05-26), https://www.mj.gov.tl/jornal/public/docs/2016/serie_1/SERIE_I_NO_20.pdf")
  (defparameter +tl-law-2023+
    "Lei n.º 10/2005 art. 2(1)(h) as amended by Lei n.º 10/2023 (in force 2023-04-06; 3 November a commemorative date before, art. 5(1)(c)), https://www.mj.gov.tl/jornal/public/docs/2023/serie_1/SERIE_I_NO_13_A.pdf")
  (defparameter +tl-law-variable+
    "Lei n.º 10/2005 art. 2(2); art. 2(3) has the labour minister's January despacho fix the date (Easter computus used, the despachos were not collected), https://www.mj.gov.tl/jornal/lawsTL/RDTL-Law/RDTL-Laws/Law-2005-10.pdf"))

(define-calendar timor-leste-holidays-calendar
    (:register "TL" :constructor timor-leste-holidays-calendar :coverage (2006))
  ;; From 2006, the first full year of Lei 10/2005 (the UNTAET Executive Order
  ;; 2000/1 list before it was not retrieved). Commemorative dates (art. 5:
  ;; 1 June, 4 July from 2023, 20 August, 10 December, Ash Wednesday, Holy
  ;; Thursday, Ascension) are not holidays. No weekend substitute. The four
  ;; variable days are fixed by a January despacho (art. 2(3)); none collected,
  ;; so the Eids are tabular estimates every year.
  (:fixed "New Year's Day" 1 1 :authority #.+tl-law+)
  (:fixed "Veterans' Day" 3 3 :from 2017 :authority #.+tl-law-2016+)
  (:easter "Good Friday" -2 :authority #.+tl-law-variable+)
  (:fixed "Labour Day" 5 1 :authority #.+tl-law+)
  (:fixed "Independence Restoration Day" 5 20 :authority #.+tl-law+)
  (:easter "Corpus Christi" 60 :authority #.+tl-law-variable+)
  (:fixed "Popular Consultation Day" 8 30 :authority #.+tl-law+)
  (:fixed "All Saints' Day" 11 1 :authority #.+tl-law+)
  (:fixed "All Souls' Day" 11 2 :authority #.+tl-law+)
  (:fixed "National Women's Day" 11 3 :from 2023 :authority #.+tl-law-2023+)
  (:fixed "National Youth Day" 11 12 :authority #.+tl-law+)
  (:fixed "Proclamation of Independence Day" 11 28 :authority #.+tl-law+)
  (:fixed "National Heroes' Day" 12 7 :to 2015 :authority #.+tl-law+)
  (:fixed "Memorial Day" 12 7 :from 2016 :authority #.+tl-law-2016+)
  (:fixed "Immaculate Conception" 12 8 :authority #.+tl-law+)
  (:fixed "Christmas Day" 12 25 :authority #.+tl-law+)
  (:fixed "National Heroes' Day" 12 31 :from 2016 :authority #.+tl-law-2016+)
  (:computed "Idul Fitri (estimated)" #'eid-al-fitr
   :authority "Lei n.º 10/2005 art. 2(2)(b), date by the January despacho (art. 2(3)); ESTIMATE (tabular 1 Shawwal), no despacho collected")
  (:computed "Idul Adha (estimated)" #'eid-al-adha
   :authority "Lei n.º 10/2005 art. 2(2)(d), date by the January despacho (art. 2(3)); ESTIMATE (tabular 10 Dhu al-Hijjah), no despacho collected"))

(define-proclaimed-days "TL" timor-leste-holidays-calendar "tl/proclaimed.sexp"
  ;; Both Eids are estimates every year until the despachos are collected.
  :years ((2006 nil :provisional)))
;;; --- Macao -------------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +mo-oe-60-2000+
    "Ordem Executiva n.º 60/2000 art. 1.º (BO n.º 40/2000, 2000-10-03; in force 2001-01-01), https://bo.dsaj.gov.mo/bo/i/2000/40/ordem60.asp")
  (defparameter +mo-ra-4-1999+
    "Regulamento Administrativo n.º 4/1999 art. 1.º, the holidays of 2000 (BO n.º 1/1999, 1999-12-20), https://bo.dsaj.gov.mo/bo/i/1999/01/regadm04.asp"))

(defparameter +macao+
  (location 22.1987d0 113.5439d0 :zone 8 :name "Macao (UTC+8)")
  "Macao civil time, UTC+8: the lunar dates and the solar terms of OE 60/2000.")

(defun mo-lunar (month day &optional (offset 0))
  "The Chinese lunar MONTH/DAY of a year plus OFFSET days, at Macao time."
  (lambda (year) (+ (chinese-lunar-date year month day :location +macao+) offset)))

(define-calendar macao-holidays-calendar
    (:register "MO" :constructor macao-holidays-calendar :coverage (2000))
  ;; The 20 feriados of the RAEM: RA 4/1999 for 2000 (it lists the dates), OE
  ;; 60/2000 from 2001 (the same 20 days). Neither moves a holiday that falls on
  ;; a weekend or on another holiday: no substitute. Left out: the
  ;; civil-service compensatory rest days (ETAPM art. 79.º n.º 4, from the 2020
  ;; list) and the Chief Executive's tolerâncias de ponto.
  (:fixed "New Year's Day (Fraternidade Universal)" 1 1 :authority (#.+mo-oe-60-2000+ #.+mo-ra-4-1999+))
  (:computed "Lunar New Year's Day" (mo-lunar 1 1) :authority (#.+mo-oe-60-2000+ #.+mo-ra-4-1999+))
  (:computed "The second day of the Lunar New Year" (mo-lunar 1 1 1) :authority (#.+mo-oe-60-2000+ #.+mo-ra-4-1999+))
  (:computed "The third day of the Lunar New Year" (mo-lunar 1 1 2) :authority (#.+mo-oe-60-2000+ #.+mo-ra-4-1999+))
  (:computed "Cheng Ming Festival" (lambda (y) (qingming-date y :location +macao+))
   :authority (#.+mo-oe-60-2000+ #.+mo-ra-4-1999+))
  (:easter "Good Friday (Morte de Cristo)" -2 :authority (#.+mo-oe-60-2000+ #.+mo-ra-4-1999+))
  (:easter "The Day before Easter" -1 :authority (#.+mo-oe-60-2000+ #.+mo-ra-4-1999+))
  (:fixed "Labour Day" 5 1 :authority (#.+mo-oe-60-2000+ #.+mo-ra-4-1999+))
  (:computed "The Buddha's Birthday" (mo-lunar 4 8) :authority (#.+mo-oe-60-2000+ #.+mo-ra-4-1999+))
  (:computed "Tung Ng Festival (Dragon Boat)" (mo-lunar 5 5) :authority (#.+mo-oe-60-2000+ #.+mo-ra-4-1999+))
  (:computed "The Day following Chong Chao (Mid-Autumn) Festival" (mo-lunar 8 15 1)
   :authority (#.+mo-oe-60-2000+ #.+mo-ra-4-1999+))
  (:fixed "National Day of the People's Republic of China" 10 1 :authority (#.+mo-oe-60-2000+ #.+mo-ra-4-1999+))
  (:fixed "The Day following National Day" 10 2 :authority (#.+mo-oe-60-2000+ #.+mo-ra-4-1999+))
  (:computed "Chong Yeung Festival" (mo-lunar 9 9) :authority (#.+mo-oe-60-2000+ #.+mo-ra-4-1999+))
  (:fixed "All Souls' Day" 11 2 :authority (#.+mo-oe-60-2000+ #.+mo-ra-4-1999+))
  (:fixed "Feast of the Immaculate Conception" 12 8 :authority (#.+mo-oe-60-2000+ #.+mo-ra-4-1999+))
  (:fixed "Macao S.A.R. Establishment Day" 12 20 :authority (#.+mo-oe-60-2000+ #.+mo-ra-4-1999+))
  (:computed "Winter Solstice" (lambda (y) (solar-longitude-date 270d0 y :location +macao+))
   :authority (#.+mo-oe-60-2000+ #.+mo-ra-4-1999+))
  (:fixed "Christmas Eve" 12 24 :authority (#.+mo-oe-60-2000+ #.+mo-ra-4-1999+))
  (:fixed "Christmas Day" 12 25 :authority (#.+mo-oe-60-2000+ #.+mo-ra-4-1999+)))

(define-proclaimed-days "MO" macao-holidays-calendar "mo/proclaimed.sexp"
  ;; Every day is fixed or computed by OE 60/2000 (RA 4/1999 for 2000); the
  ;; official lists 2000 and 2017-2027 agree with the rules.
  :years ((2000 nil :primary)))

;;; --- Maldives ----------------------------------------------------------------------

(define-calendar maldives-holidays-calendar
    (:register "MV" :constructor maldives-holidays-calendar :coverage (2016 . 2026))
  ;; No holiday statute retrieved (mvlaw.gov.mv not readable). Every day is a
  ;; row of data/mv/proclaimed.sexp, from the Maldives Monetary Authority's
  ;; lists 2016-2026, which MMA says are in line with the public holidays.
  ;; No substitute days: weekend holidays stay put, the President declares
  ;; extra days (rows). Weekend Fri-Sat from *COUNTRY-WEEKEND-ERAS*. Left out:
  ;; the bank-only closure on the last working day of the year.
  )

(define-proclaimed-days "MV" maldives-holidays-calendar "mv/proclaimed.sexp"
  :years ((2016 2026 :primary)))
;;; --- Bhutan ------------------------------------------------------------------------

(define-calendar bhutan-holidays-calendar
    (:register "BT" :constructor bhutan-holidays-calendar
     :coverage ((2016 . 2017) (2025 . 2026)))
  ;; No statute found: the Ministry of Home (and Cultural) Affairs issues a
  ;; Government Holidays list each year, the lunar days (Losar, Zhabdrung
  ;; Kuchoe, Buddhist days, Dassain) by date. Every day is a row of
  ;; data/bt/proclaimed.sexp; only the years with a full list are covered. No
  ;; weekend substitute in the lists. Thimphu-only days (Drubchoe, Tshechu)
  ;; and the other Dzongkhags' tshechus are left out.
  )

(define-proclaimed-days "BT" bhutan-holidays-calendar "bt/proclaimed.sexp"
  :years ((2016 2017 :primary) (2025 2026 :primary)))
