(in-package #:cl-stack-calendars)

;;;; Africa, smaller states (#166): statute days as rules, yearly notices,
;;;; proclamations and communiqués as data/<cc>/proclaimed.sexp, observance as
;;;; rule modules (src/logic/rules.lisp), gold from the official lists
;;;; (tests/africa-holiday-gold-test.lisp). Coverage only for the years the
;;;; sources support; other years stay on the corpus.

;;; --- Mauritius ---------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +mu-pha+
    "Public Holidays Act (Act 22 of 1968, RL cap. P50), First Schedule as replaced by Act 28 of 2015 (in force 2016-01-01), https://web.archive.org/web/20240805131941/http://mauritiusassembly.govmu.org/mauritiusassembly/wp-content/uploads/2023/03/act2815.pdf")
  (defparameter +mu-appointed+
    "Public Holidays Act, First Schedule; the date the PMO yearly notice fixes (data/mu/proclaimed.sexp)"))

(defun mu-alternate-day (parity month day)
  "A function of the year: MONTH/DAY in the years of PARITY (:even or :odd)."
  (lambda (year)
    (when (if (eq parity :even) (evenp year) (oddp year))
      (make-date year month day))))

(define-calendar mauritius-holidays-calendar
    (:register "MU" :constructor mauritius-holidays-calendar :coverage (2015 . 2027))
  ;; Sundays are public holidays (First Schedule item 1); Saturday is no
  ;; holiday. A Sunday holiday gives the following day only from 2026-08-13
  ;; (s. 3(3) as replaced by Act 13 of 2026 s. 46): first cases 9 November 2026
  ;; and 6 September 2027.
  (:fixed "New Year" 1 1 :observed :mu-pha-s-3-3 :observed-from (2026 8 13) :authority #.+mu-pha+)
  (:fixed "New Year (second day)" 1 2 :observed :mu-pha-s-3-3 :observed-from (2026 8 13) :authority #.+mu-pha+)
  (:fixed "Abolition of Slavery" 2 1 :observed :mu-pha-s-3-3 :observed-from (2026 8 13)
   :authority "Public Holidays Act, First Schedule item 3 (Act 28 of 2015); 2015 by the PMO notice (the instrument that put 1 February in the Schedule before 2016 was not found)")
  (:fixed "Independence and Republic Day" 3 12 :observed :mu-pha-s-3-3 :observed-from (2026 8 13) :authority #.+mu-pha+)
  (:fixed "Labour Day" 5 1 :observed :mu-pha-s-3-3 :observed-from (2026 8 13) :authority #.+mu-pha+)
  (:computed "Assumption of the Blessed Virgin Mary" (mu-alternate-day :even 8 15)
   :from 2016 :observed :mu-pha-s-3-3 :observed-from (2026 8 13)
   :authority "Public Holidays Act s. 3(2)-(3) and Second Schedule (Act 28 of 2015): Assumption or All Saints Day on an alternate basis, Assumption in 2016; even years per the PMO notices 2016-2027")
  (:fixed "All Saints Day" 11 1 :to 2015
   :authority "Public Holidays Act, Schedule (Revised Laws), every year until 2015")
  (:computed "All Saints Day (alternate year)" (mu-alternate-day :odd 11 1)
   :from 2017 :observed :mu-pha-s-3-3 :observed-from (2026 8 13)
   :authority "Public Holidays Act s. 3(2) and Second Schedule (Act 28 of 2015): odd years per the PMO notices 2017-2027")
  (:fixed "Arrival of Indentured Labourers" 11 2 :observed :mu-pha-s-3-3 :observed-from (2026 8 13)
   :authority "Public Holidays Act, First Schedule item 6 (Act 28 of 2015); 2015 by the PMO notice")
  (:fixed "Christmas" 12 25 :observed :mu-pha-s-3-3 :observed-from (2026 8 13) :authority #.+mu-pha+)
  (:computed "Thaipoosam Cavadee" (appointed-dates "mu/proclaimed.sexp" "Thaipoosam Cavadee")
   :observed :mu-pha-s-3-3 :observed-from (2026 8 13) :authority #.+mu-appointed+)
  (:computed "Maha Shivaratree" (appointed-dates "mu/proclaimed.sexp" "Maha Shivaratree")
   :observed :mu-pha-s-3-3 :observed-from (2026 8 13) :authority #.+mu-appointed+)
  (:computed "Chinese Spring Festival" (appointed-dates "mu/proclaimed.sexp" "Chinese Spring Festival")
   :observed :mu-pha-s-3-3 :observed-from (2026 8 13) :authority #.+mu-appointed+)
  (:computed "Ougadi" (appointed-dates "mu/proclaimed.sexp" "Ougadi")
   :observed :mu-pha-s-3-3 :observed-from (2026 8 13) :authority #.+mu-appointed+)
  (:computed "Eid-Ul-Fitr" (appointed-dates "mu/proclaimed.sexp" "Eid-Ul-Fitr")
   :observed :mu-pha-s-3-3 :observed-from (2026 8 13)
   :authority "Public Holidays Act, First Schedule item 10; the PMO notice's date, provisional ('subject to confirmation ... visibility of the moon'; confirmations not found)")
  (:computed "Ganesh Chaturthi" (appointed-dates "mu/proclaimed.sexp" "Ganesh Chaturthi")
   :observed :mu-pha-s-3-3 :observed-from (2026 8 13) :authority #.+mu-appointed+)
  (:computed "Divali" (appointed-dates "mu/proclaimed.sexp" "Divali")
   :observed :mu-pha-s-3-3 :observed-from (2026 8 13) :authority #.+mu-appointed+))

(define-proclaimed-days "MU" mauritius-holidays-calendar "mu/proclaimed.sexp"
  ;; Every year 2015-2027 has its PMO notice; the Eid rows are provisional.
  :years ((2015 2027 :primary)))

;;; --- Namibia -----------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +na-pha+
    "Public Holidays Act, 1990 (Act 26 of 1990), Schedule, http://web.archive.org/web/20251016005359/https://namiblii.org/akn/na/act/1990/26/eng@2004-12-17"))

(define-calendar namibia-holidays-calendar
    (:register "NA" :constructor namibia-holidays-calendar :coverage (2000))
  (:fixed "New Year's Day" 1 1 :observed :na-pha-1990-s-1-2 :authority #.+na-pha+)
  (:fixed "Independence Day" 3 21 :observed :na-pha-1990-s-1-2 :authority #.+na-pha+)
  (:easter "Good Friday" -2 :authority #.+na-pha+)
  (:easter "Easter Monday" 1 :authority #.+na-pha+)
  (:fixed "Workers' Day" 5 1 :observed :na-pha-1990-s-1-2 :authority #.+na-pha+)
  (:fixed "Cassinga Day" 5 4 :observed :na-pha-1990-s-1-2 :authority #.+na-pha+)
  (:easter "Ascension Day" 39 :authority #.+na-pha+)
  (:fixed "Africa Day" 5 25 :observed :na-pha-1990-s-1-2 :authority #.+na-pha+)
  ;; A s. 1(3) day, not in the Schedule: like the 2024 burial day (a Sunday,
  ;; no Monday) it is not given the s. 1(2) Monday (first test 2028).
  (:fixed "Genocide Remembrance Day" 5 28 :from 2025
   :authority "Proclamation No. 19 of 2024 (Government Gazette 8373, 28 May 2024) under s. 1(3): 28 May a public holiday with effect from 28 May 2025, https://www.lac.org.na/laws/2024/8373.pdf")
  (:fixed "Heroes' Day" 8 26 :observed :na-pha-1990-s-1-2 :authority #.+na-pha+)
  (:fixed "International Human Rights Day" 12 10 :to 2004 :observed :na-pha-1990-s-1-2 :authority #.+na-pha+)
  (:fixed "Day of the Namibian Women and International Human Rights Day" 12 10 :from 2005
   :observed :na-pha-1990-s-1-2
   :authority "Public Holidays Act 1990, Schedule as amended by Act 16 of 2004 s. 1 (Government Gazette 3348, 17 Dec 2004), https://www.lac.org.na/laws/2004/3348.pdf")
  (:fixed "Christmas Day" 12 25 :observed :na-pha-1990-s-1-2 :authority #.+na-pha+)
  (:fixed "Family Day" 12 26 :observed :na-pha-1990-s-1-2 :authority #.+na-pha+))

(define-proclaimed-days "NA" namibia-holidays-calendar "na/proclaimed.sexp"
  ;; The Act settles each year; s. 1(3) proclamations are rows (gazettes of
  ;; 2001-2013 and 2016-2018 were not fully searched).
  :years ((2000 nil :primary)))

;;; --- Saint Helena ------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +sh-ord+
    "Public Holidays Ordinance (Cap. 158), First Schedule, https://web.archive.org/web/20231129081100/https://www.sainthelena.gov.sh/wp-content/uploads/2013/01/Public-Holidays-Ordinance.pdf"))

(defun sh-kings-birthday (year)
  "The Friday following Remembrance Day (11 November) of YEAR."
  (loop for d = (+ (make-date year 11 11) 1) then (+ d 1)
        when (= 5 (date-day-of-week d)) return d))

(define-calendar saint-helena-holidays-calendar
    (:register "SH" :constructor saint-helena-holidays-calendar
     :coverage ((2015 . 2015) (2020 . nil)))
  ;; St Helena island. A Schedule day other than Christmas on a weekend moves
  ;; only by the Governor's proclamation (s. 2(3)): data rows.
  (:easter "Good Friday" -2 :authority #.+sh-ord+)
  (:easter "Easter Monday" 1 :authority #.+sh-ord+)
  (:computed "Queen's Official Birthday" (appointed-dates "sh/proclaimed.sexp" "Queen's Official Birthday")
   :to 2022
   :authority "Public Holidays Ordinance, First Schedule: the official birthday of Her Majesty the Queen; the day the yearly list fixes (data/sh/proclaimed.sexp)")
  (:computed "Birthday of His Majesty King Charles III" #'sh-kings-birthday :from 2024
   :authority "Public Holidays Ordinance, First Schedule as amended by the Public Holidays (Amendment) Ordinance 2024 s. 4: Friday following Remembrance Day; Remembrance Day read as 11 November (the 2025-2027 lists fit), https://www.sainthelena.gov.sh/app/uploads/gazette/ORD-2-Public-Holidays-Amendment-Ordinance-2024.pdf")
  (:fixed "St Helena Day" 5 21 :authority #.+sh-ord+)
  (:fixed "Christmas Day" 12 25 :observed :sh-cap-158-s-2-2 :authority #.+sh-ord+)
  (:fixed "Boxing Day" 12 26 :authority #.+sh-ord+))

(define-proclaimed-days "SH" saint-helena-holidays-calendar "sh/proclaimed.sexp"
  ;; 2023: no yearly list; after 2027 the s. 2(3) proclamations are not known.
  :years ((2015 2015 :primary) (2020 2022 :primary) (2023 2023 :secondary)
          (2024 2027 :primary) (2028 nil :provisional)))

;;; --- Gabon -------------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +ga-715+
    "Décret n°715/PR/MTEFPRH du 2 avril 1992, art. 1 (no substitute: art. 2, art. 4); Décret n°00727/PR/MTEFP du 29 juin 1998 (text not found) cited by every communiqué, https://journal-officiel.ga/8555-715-pr-mtefprh/")
  (defparameter +ga-appointed+
    "Décret 715/1992 art. 1; the date the Ministry of Labour communiqué fixes (data/ga/proclaimed.sexp)"))

(define-calendar gabon-holidays-calendar
    (:register "GA" :constructor gabon-holidays-calendar :coverage (2016))
  ;; 17 April (Journée nationale de la Femme) is 'férié, chômé et
  ;; récupérable', made up later: left out. 30 August (2024 decree) not
  ;; confirmed as a paid holiday: left out.
  (:fixed "Nouvel An" 1 1 :authority #.+ga-715+)
  (:easter "Pâques" 0 :authority #.+ga-715+)
  (:easter "Lundi de Pâques" 1 :authority #.+ga-715+)
  (:fixed "Fête du Travail" 5 1 :authority #.+ga-715+)
  (:easter "Ascension" 39 :from 2021
   :authority "Ministry of Labour communiqués 2021-2024 ('fériée, chômée et payée'); not in Décret 715/1992 nor the 2016 ministry list, the instrument was not found, e.g. https://gabonmediatime.com/ascension-jeudi-13-mai-feriee-chomee-et-payee/")
  (:easter "Pentecôte" 49 :authority #.+ga-715+)
  (:easter "Lundi de Pentecôte" 50 :authority #.+ga-715+)
  (:fixed "Assomption" 8 15 :authority #.+ga-715+)
  (:fixed "Fête de l'Indépendance" 8 16 :authority #.+ga-715+)
  (:fixed "Fête de l'Indépendance (deuxième jour)" 8 17 :authority #.+ga-715+)
  (:fixed "Toussaint" 11 1 :authority #.+ga-715+)
  (:fixed "Noël" 12 25 :authority #.+ga-715+)
  (:computed "Aïd el-Fitr" (appointed-dates "ga/proclaimed.sexp" "Aïd el-Fitr") :authority #.+ga-appointed+)
  (:computed "Aïd el-Fitr (estimated)" (unless-appointed "ga/proclaimed.sexp" "Aïd el-Fitr" #'eid-al-fitr)
   :authority "Décret 715/1992 art. 1; ESTIMATE (tabular 1 Shawwal), only in a year with no communiqué found")
  (:computed "Aïd el-Kébir" (appointed-dates "ga/proclaimed.sexp" "Aïd el-Kébir") :authority #.+ga-appointed+)
  (:computed "Aïd el-Kébir (estimated)" (unless-appointed "ga/proclaimed.sexp" "Aïd el-Kébir" #'eid-al-adha)
   :authority "Décret 715/1992 art. 1; ESTIMATE (tabular 10 Dhu al-Hijjah), only in a year with no communiqué found"))

(define-proclaimed-days "GA" gabon-holidays-calendar "ga/proclaimed.sexp"
  ;; Years with both Eid communiqués found are primary; the others lean on
  ;; tabular estimates.
  :years ((2016 2016 :primary) (2017 2020 :provisional) (2021 2022 :primary)
          (2023 2023 :provisional) (2024 2024 :primary) (2025 nil :provisional)))

;;; --- Botswana ----------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +bw-pha+
    "Public Holidays Act (Cap. 03:07), Schedule, consolidation in force 2006-09-15 (amendments after 2006 not found), https://web.archive.org/web/20231103081712/http://www.ilo.org/dyn/travail/docs/1766/Public%20Holidays%20Act.pdf"))

(define-calendar botswana-holidays-calendar
    (:register "BW" :constructor botswana-holidays-calendar :coverage (2007))
  ;; Mining industry: only Christmas Day, Good Friday and Botswana Day (s. 2(2)),
  ;; not modelled.
  (:fixed "New Year's Day" 1 1 :observed :bw-cap-03-07-s-2-1-i :authority #.+bw-pha+)
  (:fixed "New Year Holiday" 1 2 :observed :bw-cap-03-07-s-2-1-ii :authority #.+bw-pha+)
  (:easter "Good Friday" -2 :authority #.+bw-pha+)
  (:easter "Holy Saturday" -1 :authority #.+bw-pha+)
  (:easter "Easter Monday" 1 :authority #.+bw-pha+)
  (:fixed "Labour Day" 5 1 :observed :bw-cap-03-07-s-2-1-i :authority #.+bw-pha+)
  (:easter "Ascension Day" 39 :authority #.+bw-pha+)
  (:fixed "Sir Seretse Khama Day" 7 1 :observed :bw-cap-03-07-s-2-1-i :authority #.+bw-pha+)
  (:nth-weekday "President's Day" 7 :monday 3 :authority #.+bw-pha+)
  (:computed "President's Day Holiday" (lambda (y) (+ (nth-weekday-of-month y 7 1 3) 1))
   :authority #.+bw-pha+)
  (:fixed "Botswana Day" 9 30 :observed :bw-cap-03-07-s-2-1-iii :authority #.+bw-pha+)
  (:fixed "Botswana Day Holiday" 10 1 :observed :bw-cap-03-07-s-2-1-ii :authority #.+bw-pha+)
  (:fixed "Christmas Day" 12 25 :observed :bw-cap-03-07-s-2-1-i :authority #.+bw-pha+)
  (:fixed "Boxing Day" 12 26 :observed :bw-cap-03-07-s-2-1-ii :authority #.+bw-pha+))

(define-proclaimed-days "BW" botswana-holidays-calendar "bw/proclaimed.sexp"
  ;; Post-2006 amendments unknown: secondary except the gov.bw 2020 list.
  :years ((2020 2020 :primary) (2007 nil :secondary)))
