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

;;; --- Mauritania --------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +mr-loi+
    "Loi n° 92.018 du 7 décembre 1992 fixant les fêtes légales, art. 1-2 (no substitute; other days by decree, art. 3), http://web.archive.org/web/20260117194120/https://fonctionpublique.gov.mr/sites/default/files/2023-11/LOI%2092.018%20DU%207%20D%C3%89CEMBRE%201992%20FIXANTLES%20F%C3%8ATES%20L%C3%89GALES%20EN%20MAURITANIE.pdf"))

(define-calendar mauritania-holidays-calendar
    (:register "MR" :constructor mauritania-holidays-calendar :coverage (2000))
  ;; Weekend: weekends.lisp has no MR era, so Saturday-Sunday throughout. The
  ;; Friday-Saturday weekend to 2014-09-30 rests on press reports only (no
  ;; decree found) and is not modelled.
  (:fixed "Jour de l'an" 1 1 :authority #.+mr-loi+)
  (:fixed "Fête du Travail" 5 1 :authority #.+mr-loi+)
  (:fixed "Journée de la libération de l'Afrique" 5 25 :authority #.+mr-loi+)
  (:fixed "Fête nationale" 11 28 :authority #.+mr-loi+)
  (:computed "Aïd el-Fitr" (appointed-dates "mr/proclaimed.sexp" "Aïd el-Fitr")
   :authority "Loi 92.018 art. 1 (El Fitre); the date the 2024-2026 decrees imply (data/mr/proclaimed.sexp)")
  (:computed "Aïd el-Fitr (estimated)" (unless-appointed "mr/proclaimed.sexp" "Aïd el-Fitr" #'eid-al-fitr)
   :authority "Loi 92.018 art. 1 (El Fitre, one day); ESTIMATE (tabular 1 Shawwal), the moon-sighting committee's date not found")
  (:computed "Aïd el-Adha" (appointed-dates "mr/proclaimed.sexp" "Aïd el-Adha")
   :authority "Loi 92.018 art. 1 (El Adha); the date the 2024-2026 decrees imply (data/mr/proclaimed.sexp)")
  (:computed "Aïd el-Adha (estimated)" (unless-appointed "mr/proclaimed.sexp" "Aïd el-Adha" #'eid-al-adha)
   :authority "Loi 92.018 art. 1 (El Adha, one day); ESTIMATE (tabular 10 Dhu al-Hijjah)")
  (:computed "Nouvel An de l'Hégire (estimated)" #'islamic-new-year-date
   :authority "Loi 92.018 art. 1 ('Mouharram', read as 1 Muharram); ESTIMATE (tabular)")
  (:computed "El Mawlid (estimated)" #'mawlid-date
   :authority "Loi 92.018 art. 1 (El Mawlid, read as 12 Rabi' al-awwal); ESTIMATE (tabular)"))

(define-proclaimed-days "MR" mauritania-holidays-calendar "mr/proclaimed.sexp"
  ;; Every year leans on tabular Islamic dates (1 Muharram and Mawlid at least).
  :years ((2000 nil :provisional)))

;;; --- Equatorial Guinea -------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +gq-decreto+
    "Decreto Núm. 9/2007, de 5 de febrero, por el que se fijan los días feriados, art. 2, https://web.archive.org/web/20250518185011/https://boe.gob.gq/files/Decreto%20de%20Fijaci%C3%B3n%20de%20los%20D%C3%ADas%20Feriados%20en%20Guinea%20Ecuatorial.pdf")
  (defparameter +gq-calendario+
    "Calendario laboral 2015 and 2024 (press reprints, guineainfomarket.com; the Orden Ministerial under art. 5 was not found, nor the first year): SECONDARY, https://web.archive.org/web/20250504175804/https://www.guineainfomarket.com/business/2024/03/29/calendario-laboral-de-guinea-ecuatorial-2024/"))

(define-calendar equatorial-guinea-holidays-calendar
    (:register "GQ" :constructor equatorial-guinea-holidays-calendar :coverage (2007))
  ;; Art. 4 for the decree's own days, a Sunday read as the día inhábil
  ;; (Saturday not settled). 2000-2006 (Decreto 34/1989, not found) stay on
  ;; the corpus.
  (:fixed "Año Nuevo" 1 1 :observed :gq-decreto-9-2007-art-4 :authority #.+gq-decreto+)
  (:fixed "Día Internacional de la Mujer" 3 8 :from 2015 :authority #.+gq-calendario+)
  (:easter "Jueves Santo" -3 :from 2015 :authority #.+gq-calendario+)
  (:easter "Viernes Santo" -2 :authority #.+gq-decreto+)
  (:fixed "Día Internacional del Trabajo" 5 1 :observed :gq-decreto-9-2007-art-4 :authority #.+gq-decreto+)
  (:fixed "Día de la Liberación Africana" 5 25 :from 2015 :authority #.+gq-calendario+)
  (:easter "Corpus Christi" 60 :authority #.+gq-decreto+)
  (:fixed "Natalicio del Presidente de la República" 6 5 :observed :gq-decreto-9-2007-art-4 :authority #.+gq-decreto+)
  (:fixed "Golpe de Libertad (Día de las Fuerzas Armadas)" 8 3 :observed :gq-decreto-9-2007-art-4 :authority #.+gq-decreto+)
  (:fixed "Día de la Ley Fundamental (Constitución)" 8 15 :observed :gq-decreto-9-2007-art-4 :authority #.+gq-decreto+)
  (:fixed "Día de la Independencia Nacional" 10 12 :observed :gq-decreto-9-2007-art-4 :authority #.+gq-decreto+)
  (:fixed "Inmaculada Concepción" 12 8 :observed :gq-decreto-9-2007-art-4 :authority #.+gq-decreto+)
  (:fixed "Navidad" 12 25 :observed :gq-decreto-9-2007-art-4 :authority #.+gq-decreto+))

(define-proclaimed-days "GQ" equatorial-guinea-holidays-calendar "gq/proclaimed.sexp"
  ;; Days added by Orden Ministerial (art. 5) are known only from two press
  ;; reprints; their first year is unknown.
  :years ((2007 2007 :primary) (2008 nil :secondary)))

;;; --- São Tomé and Príncipe ---------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +st-ct+
    "Código do Trabalho (Lei n.º 6/2019, DR I Série n.º 22 de 11 abr 2019, in force 2019-07-10) art. 185.º n.º 1, https://bwcimplementation.org/sites/default/files/resource/ST_Labour%20Code_PT.pdf")
  (defparameter +st-lei-2025+
    "Lei sobre feriados fixos, feriados móveis e datas marcantes (DR n.º 56, 29 Dec 2025; text not found), as listed by the Government tourism portal: SECONDARY, https://turismo.gov.st/en/guide-pratique/informations-utiles/holidays"))

(define-calendar sao-tome-and-principe-holidays-calendar
    (:register "ST" :constructor sao-tome-and-principe-holidays-calendar :coverage (2019))
  ;; The pre-2019 holiday act was not found: 2019 before 10 July is the same
  ;; list without the weekend rule (secondary). Príncipe days (17 January,
  ;; 29 April, 15 August) are regional (Lei 6/2019 art. 2.º) and left out.
  (:fixed "Dia do Ano Novo" 1 1 :observed :st-ct-2019-art-185-2 :observed-from (2019 7 10) :authority #.+st-ct+)
  (:fixed "Dia do Rei Amador" 1 4 :observed :st-ct-2019-art-185-2 :observed-from (2019 7 10) :authority #.+st-ct+)
  (:fixed "Dia dos Mártires da Liberdade" 2 3 :observed :st-ct-2019-art-185-2 :observed-from (2019 7 10) :authority #.+st-ct+)
  (:easter "Quarta-Feira de Cinzas, Dia da Família São-Tomense" -46 :from 2026
   :authority "Lei de 29 Dec 2025 (DR n.º 56) art. 2.º as quoted by STP-Press, https://www.stp-press.st/2026/02/17/sao-tome-e-principe-vive-o-1o-feriado-nacional-da-quarta-feira-de-cinzas-o-dia-de-bocado/")
  (:fixed "Dia Internacional dos Trabalhadores" 5 1 :observed :st-ct-2019-art-185-2 :observed-from (2019 7 10) :authority #.+st-ct+)
  (:fixed "Dia Mundial da Criança" 6 1 :from 2026 :observed :st-ct-2019-art-185-2 :authority #.+st-lei-2025+)
  (:fixed "Dia da Independência Nacional" 7 12 :observed :st-ct-2019-art-185-2 :observed-from (2019 7 10) :authority #.+st-ct+)
  (:fixed "Dia das Forças Armadas" 9 6 :observed :st-ct-2019-art-185-2 :observed-from (2019 7 10) :authority #.+st-ct+)
  (:fixed "Dia das Nacionalizações das Roças" 9 30 :observed :st-ct-2019-art-185-2 :observed-from (2019 7 10) :authority #.+st-ct+)
  (:fixed "Dia dos Fiéis Defuntos" 11 2 :from 2026 :observed :st-ct-2019-art-185-2 :authority #.+st-lei-2025+)
  (:fixed "Dia da Assinatura do Acordo de Argel" 11 26 :from 2026 :observed :st-ct-2019-art-185-2 :authority #.+st-lei-2025+)
  (:fixed "Dia de São Tomé e do Governo de Transição" 12 21 :observed :st-ct-2019-art-185-2 :observed-from (2019 7 10) :authority #.+st-ct+)
  (:fixed "Dia do Natal ou da Família" 12 25 :observed :st-ct-2019-art-185-2 :observed-from (2019 7 10) :authority #.+st-ct+))

(define-proclaimed-days "ST" sao-tome-and-principe-holidays-calendar "st/proclaimed.sexp"
  ;; 2026 on: the new law's text was not found.
  :years ((2019 2019 :secondary) (2020 2025 :primary) (2026 nil :secondary)))

;;; --- Burundi -----------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +bi-decret+
    "Décret n°100/150 du 7 juin 2021 (in force 2021-06-07), art. 1; art. 4 moves a Sunday holiday only 'lorsqu'il paraîtra inopportun' (no automatic substitute), https://web.archive.org/web/20240514031141/https://www.presidence.gov.bi/wp-content/uploads/2021/06/Liste-et-regime-des-jours-feries.pdf"))

(define-calendar burundi-holidays-calendar
    (:register "BI" :constructor burundi-holidays-calendar :coverage (2021))
  ;; 2021 before 7 June falls under the 2006 decree (not read): the same days
  ;; without 8 June are assumed (secondary).
  (:fixed "Premier Jour du nouvel an" 1 1 :authority #.+bi-decret+)
  (:fixed "Fête de l'Unité et de la Réconciliation Nationales" 2 5 :authority #.+bi-decret+)
  (:fixed "Commémoration de l'Assassinat du Président Cyprien Ntaryamira" 4 6 :authority #.+bi-decret+)
  (:easter "Ascension" 39 :authority #.+bi-decret+)
  (:fixed "Fête Internationale du Travail" 5 1 :authority #.+bi-decret+)
  (:fixed "Journée Nationale du Patriotisme" 6 8 :from 2021 :authority #.+bi-decret+)
  (:fixed "Anniversaire de l'Indépendance" 7 1 :authority #.+bi-decret+)
  (:fixed "Assomption" 8 15 :authority #.+bi-decret+)
  (:fixed "Commémoration de l'Assassinat du Héros National, le Prince Louis Rwagasore" 10 13 :authority #.+bi-decret+)
  (:fixed "Commémoration de l'Assassinat du Président Melchior Ndadaye" 10 21 :authority #.+bi-decret+)
  (:fixed "Toussaint" 11 1 :authority #.+bi-decret+)
  (:fixed "Noël" 12 25 :authority #.+bi-decret+)
  (:computed "Aïd el-Fitr (estimated)" #'eid-al-fitr
   :authority "Décret 100/150 art. 1(13) (l'Aid-El-Fithr); ESTIMATE (tabular 1 Shawwal), no announcing body found")
  (:computed "Aïd el-Adha (estimated)" #'eid-al-adha
   :authority "Décret 100/150 art. 1(14) (l'Aid-El-Hadj); ESTIMATE (tabular 10 Dhu al-Hijjah)"))

(define-proclaimed-days "BI" burundi-holidays-calendar "bi/proclaimed.sexp"
  ;; Both Eids are estimates every year; art. 4 moves need a decision.
  :years ((2021 nil :provisional)))

;;; --- Guinea-Bissau -----------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +gw-ct+
    "Código do Trabalho (Lei n.º 7/2022, BO n.º 29 supl., 19 jul 2022) art. 141.º n.º 2 (no substitute: n.º 3 needs special legislation), https://archive.org/details/742984686-co-digo-de-trabalho-lei-no-7-2022")
  (defparameter +gw-ct-1-2023+
    "Código do Trabalho (Lei n.º 7/2022) art. 141.º n.º 2; Decreto n.º 1/2023 (known from press only) drops the day for 2023-2026 and practice followed it; the Code (a law) is followed here, SECONDARY from 2023, https://archive.org/details/742984686-co-digo-de-trabalho-lei-no-7-2022"))

(define-calendar guinea-bissau-holidays-calendar
    (:register "GW" :constructor guinea-bissau-holidays-calendar :coverage (2022))
  ;; Optional days (Carnival, Good Friday: art. 143.º) and the civil-service
  ;; 'dispensa de serviço' days are out of scope; 14 November has no source.
  (:fixed "Ano Novo" 1 1 :authority #.+gw-ct+)
  (:fixed "Dia dos Heróis Nacionais" 1 20 :authority #.+gw-ct+)
  (:fixed "Dia do Início da Luta Armada de Libertação Nacional" 1 23 :authority #.+gw-ct-1-2023+)
  (:fixed "Dia Internacional da Mulher" 3 8 :authority #.+gw-ct-1-2023+)
  (:easter "Domingo de Páscoa" 0 :authority #.+gw-ct+)
  (:fixed "Dia Internacional dos Trabalhadores" 5 1 :authority #.+gw-ct+)
  (:fixed "Dia dos Mártires de Pindjiguiti" 8 3 :authority #.+gw-ct-1-2023+)
  (:fixed "Dia da Independência Nacional" 9 24 :authority #.+gw-ct+)
  (:fixed "Natal" 12 25 :authority #.+gw-ct+)
  (:computed "Korité" (appointed-dates "gw/proclaimed.sexp" "Korité")
   :authority "Código do Trabalho art. 141.º n.º 2 j); the date the government communiqué fixes (data/gw/proclaimed.sexp)")
  (:computed "Korité (estimated)" (unless-appointed "gw/proclaimed.sexp" "Korité" #'eid-al-fitr)
   :authority "Código do Trabalho art. 141.º n.º 2 j); ESTIMATE (tabular 1 Shawwal), only in a year with no communiqué found")
  (:computed "Tabaski" (appointed-dates "gw/proclaimed.sexp" "Tabaski")
   :authority "Código do Trabalho art. 141.º n.º 2 j); the date the government communiqué fixes (data/gw/proclaimed.sexp)")
  (:computed "Tabaski (estimated)" (unless-appointed "gw/proclaimed.sexp" "Tabaski" #'eid-al-adha)
   :authority "Código do Trabalho art. 141.º n.º 2 j); ESTIMATE (tabular 10 Dhu al-Hijjah), only in a year with no communiqué found"))

(define-proclaimed-days "GW" guinea-bissau-holidays-calendar "gw/proclaimed.sexp"
  ;; 2022: Jan-Jul under Decreto 1/2002 (not found); 2023 on: Decreto 1/2023
  ;; conflicts with the Code. Eids estimated where no communiqué was found.
  :years ((2022 2024 :provisional) (2025 2025 :secondary) (2026 nil :provisional)))

;;; --- Comoros -----------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +km-decret+
    "Décret N°25-147/PR du 19 décembre 2025 fixant la liste des jours fériés, chômés et payés, art. 1 (in force 2025-12-19; no substitute: art. 3 bridge days only by specific decree), https://munganyo.km/decrees/526?type=decret"))

(defun km-eid-al-fitr-days (year)
  "Décret 25-147 art. 1(1): the three days after 29 Ramadan, ESTIMATED as
tabular 1-3 Shawwal (30 Ramadan in a 30-day month is not modelled)."
  (let ((d (eid-al-fitr year)))
    (when d (list d (+ d 1) (+ d 2)))))

(defun km-eid-al-adha-days (year)
  "Décret 25-147 art. 1(1): the day of Eid al-Adha and the next, ESTIMATED as
tabular 10-11 Dhu al-Hijjah."
  (let ((d (eid-al-adha year)))
    (when d (list d (+ d 1)))))

(define-calendar comoros-holidays-calendar
    (:register "KM" :constructor comoros-holidays-calendar :coverage (2026))
  ;; 2000-2025 (Décrets 99-168/CE, 03-066/PR, 06-192/PR, texts not found) stay
  ;; on the corpus. Islamic days by moon sighting: tabular estimates.
  (:fixed "Jour de l'An" 1 1 :authority #.+km-decret+)
  (:fixed "Jour de la Réconciliation nationale" 2 17 :authority #.+km-decret+)
  (:fixed "Fête internationale du Travail" 5 1 :authority #.+km-decret+)
  (:fixed "Fête de l'Indépendance" 7 6 :authority #.+km-decret+)
  (:fixed "Lendemain de la Fête de l'Indépendance" 7 7 :authority #.+km-decret+)
  (:fixed "Jour de l'Admission des Comores aux Nations Unies" 11 12 :authority #.+km-decret+)
  (:computed "Premier jour de l'An musulman (estimated)" #'islamic-new-year-date
   :authority "Décret 25-147/PR art. 1(1); ESTIMATE (tabular 1 Muharram), no announcing body found")
  (:computed "Naissance du Prophète Muhammad (estimated)" #'mawlid-date
   :authority "Décret 25-147/PR art. 1(1); ESTIMATE (tabular 12 Rabi' al-awwal)")
  (:computed "Idé El Fitr (estimated)" #'km-eid-al-fitr-days
   :authority "Décret 25-147/PR art. 1(1) (les trois jours suivant le 29 du mois de Ramadan); ESTIMATE (tabular 1-3 Shawwal)")
  (:computed "Idé El Kabir (estimated)" #'km-eid-al-adha-days
   :authority "Décret 25-147/PR art. 1(1) (le jour et le lendemain de l'Idé El Kabir); ESTIMATE (tabular 10-11 Dhu al-Hijjah)"))

(define-proclaimed-days "KM" comoros-holidays-calendar "km/proclaimed.sexp"
  :years ((2026 nil :provisional)))

;;; --- Eritrea -----------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +er-list+
    "No holiday statute or official list found (Labour Proclamation 118/2001 art. 55 pays 'public holidays recognized by law', moves none): SECONDARY")
  (defun %er-auth (attested)
    "+ER-LIST+ plus what attests the day (read time)."
    (concatenate 'string +er-list+ "; " attested)))

(define-calendar eritrea-holidays-calendar
    (:register "ER" :constructor eritrea-holidays-calendar :coverage (2010))
  ;; No substitute (Proclamation 118/2001 art. 55(1), (3)). Ge'ez-calendar days
  ;; as for ET (datetime-protocol): Ge'ez New Year and Meskel a day later in
  ;; 2003, 2007, ... 2039; Timket on 20 January in Gregorian leap years (MoI:
  ;; 20 January 2012, 2020, 2024).
  (:fixed "New Year's Day" 1 1
   :authority #.(%er-auth "MoI column, https://shabait.com/2017/01/01/happy-new-year/"))
  (:fixed "Ge'ez Christmas (Lidet)" 1 7
   :authority #.(%er-auth "MoI report, https://shabait.com/2018/01/08/geez-christmas-celebrated-nationwide/"))
  (:computed "Epiphany (Timket)"
             (lambda (y) (datetime-protocol:ethiopic-dates-in-gregorian-year y 5 11))
   :authority #.(%er-auth "11 Tir; MoI report of 20 January 2024, https://shabait.com/2024/01/20/timket-celebrated-nationwide/"))
  (:fixed "Fenkil Day" 2 10
   :authority #.(%er-auth "the corpus list; MoI reports a regional commemoration only"))
  (:fixed "International Women's Day" 3 8
   :authority #.(%er-auth "MoI report, https://shabait.com/2019/03/08/international-womens-day-colorfully-celebrated-nationwide/"))
  (:easter "Good Friday (Siklet)" -2 :orthodox t
   :authority #.(%er-auth "the corpus list; no MoI report found"))
  (:easter "Easter (Fasika)" 0 :orthodox t
   :authority #.(%er-auth "MoI report of 12 April 2026, https://shabait.com/2026/04/12/easter-holiday-celebrated-nationwide-2/"))
  (:fixed "Workers' Day" 5 1
   :authority #.(%er-auth "the corpus list; no MoI report found"))
  (:fixed "Independence Day" 5 24
   :authority #.(%er-auth "MoI report, https://shabait.com/2016/05/24/eritreas-silver-jubilee-independence-anniversary-celebrated-with-deep-enthusiasm/"))
  (:fixed "Martyrs' Day" 6 20
   :authority #.(%er-auth "MoI report, https://shabait.com/2014/06/20/martyrs-day-commemorated-with-patriotic-zeal-at-home-and-abroad/"))
  (:fixed "Revolution Day" 9 1
   :authority #.(%er-auth "MoI report, https://shabait.com/2016/09/02/55th-anniversary-of-the-armed-struggle-for-independence-commemorated-nationwide/"))
  (:computed "Ge'ez New Year (Kudus Yohannes)"
             (lambda (y) (datetime-protocol:ethiopic-new-year-date y))
   :authority #.(%er-auth "1 Meskerem; MoI report, https://shabait.com/2026/09/11/public-celebration-in-connection-with-kudus-yohannes-holiday/"))
  (:computed "Meskel"
             (lambda (y) (datetime-protocol:ethiopic-dates-in-gregorian-year y 1 17))
   :authority #.(%er-auth "17 Meskerem; MoI report, https://shabait.com/2018/09/27/meskel-holiday-celebrated-nationwide/"))
  (:fixed "Christmas Day" 12 25
   :authority #.(%er-auth "status unconfirmed: only a MoI column names it among the December holidays, https://shabait.com/2019/12/28/eritreas-christmas-twin-holidays/"))
  (:computed "Eid al-Fitr" (appointed-dates "er/proclaimed.sexp" "Eid al-Fitr")
   :authority #.(%er-auth "the day the MoI report gives (data/er/proclaimed.sexp)"))
  (:computed "Eid al-Fitr (estimated)" (unless-appointed "er/proclaimed.sexp" "Eid al-Fitr" #'eid-al-fitr)
   :authority #.(%er-auth "ESTIMATE (tabular 1 Shawwal), in a year with no MoI report found"))
  (:computed "Eid al-Adha" (appointed-dates "er/proclaimed.sexp" "Eid al-Adha")
   :authority #.(%er-auth "the day the MoI report gives (data/er/proclaimed.sexp)"))
  (:computed "Eid al-Adha (estimated)" (unless-appointed "er/proclaimed.sexp" "Eid al-Adha" #'eid-al-adha)
   :authority #.(%er-auth "ESTIMATE (tabular 10 Dhu al-Hijjah), in a year with no MoI report found"))
  (:computed "Mawlid" (appointed-dates "er/proclaimed.sexp" "Mawlid")
   :authority #.(%er-auth "the day the MoI report gives (data/er/proclaimed.sexp)"))
  (:computed "Mawlid (estimated)" (unless-appointed "er/proclaimed.sexp" "Mawlid" #'mawlid-date)
   :authority #.(%er-auth "ESTIMATE (tabular 12 Rabi' al-awwal), in a year with no MoI report found")))

(define-proclaimed-days "ER" eritrea-holidays-calendar "er/proclaimed.sexp"
  ;; Blocks say :secondary where all three Islamic dates are reported.
  :years ((2010 nil :provisional)))

;;; --- The Gambia --------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +gm-op+
    "Declared each year by Office of the President press release under s. 76(1) of the 1997 Constitution (no Public Holidays Act found), e.g. https://op.gov.gm/media-advisory-public-holidays"))

(defun gm-two-days (estimate)
  "ESTIMATE's day, and the next from 2022 (the 19 July 2021 advisory: both Eids
two-day public holidays henceforth)."
  (lambda (year)
    (let ((d (funcall estimate year)))
      (cond ((null d) nil)
            ((>= year 2022) (list d (+ d 1)))
            (t d)))))

(defun gm-ashura (year)
  "Tabular 10 Muharram in YEAR (an ESTIMATE)."
  (islamic-date-in-gregorian-year year 1 10))

(defun gm-mawlid-holiday (year)
  "The day after tabular 12 Rabi' al-awwal: the declared day follows the night
of the Mawlid (2021, 2025, 2026 releases). An ESTIMATE."
  (let ((d (mawlid-date year))) (when d (+ d 1))))

(define-calendar gambia-holidays-calendar
    (:register "GM" :constructor gambia-holidays-calendar :coverage (2020 . 2026))
  ;; The 2021 advisory's weekend-Monday policy is applied by declaration, not
  ;; always (2025, 2026): no automatic substitute, the declared Mondays are
  ;; rows. 22 July (not in the 2021 list) and Laylat al-Qadr (never declared)
  ;; are left out.
  (:fixed "New Year's Day" 1 1 :authority #.+gm-op+)
  (:fixed "Independence Day" 2 18 :authority #.+gm-op+)
  (:easter "Good Friday" -2 :authority #.+gm-op+)
  (:easter "Easter Monday" 1 :authority #.+gm-op+)
  (:fixed "Workers' Day" 5 1 :authority #.+gm-op+)
  (:fixed "Africa Day" 5 25 :authority #.+gm-op+)
  (:fixed "Assumption Day (Sang Marie)" 8 15 :authority #.+gm-op+)
  (:fixed "Christmas Day" 12 25 :authority #.+gm-op+)
  (:fixed "Boxing Day" 12 26 :from 2021
   :authority "In the 19 July 2021 advisory and the 2023-2025 releases (2020 not known), https://op.gov.gm/media-advisory-public-holidays")
  (:computed "Koriteh" (appointed-dates "gm/proclaimed.sexp" "Koriteh")
   :authority "The declared days (data/gm/proclaimed.sexp)")
  (:computed "Koriteh (estimated)" (unless-appointed "gm/proclaimed.sexp" "Koriteh" (gm-two-days #'eid-al-fitr))
   :authority "ESTIMATE (tabular 1 Shawwal; two days from 2022 per the 2021 advisory), in a year with no release found")
  (:computed "Tobaski" (appointed-dates "gm/proclaimed.sexp" "Tobaski")
   :authority "The declared days (data/gm/proclaimed.sexp)")
  (:computed "Tobaski (estimated)" (unless-appointed "gm/proclaimed.sexp" "Tobaski" (gm-two-days #'eid-al-adha))
   :authority "ESTIMATE (tabular 10 Dhu al-Hijjah; two days from 2022), in a year with no release found")
  (:computed "Yawm al-Ashura" (appointed-dates "gm/proclaimed.sexp" "Yawm al-Ashura")
   :authority "The declared day (data/gm/proclaimed.sexp)")
  (:computed "Yawm al-Ashura (estimated)" (unless-appointed "gm/proclaimed.sexp" "Yawm al-Ashura" #'gm-ashura)
   :authority "ESTIMATE (tabular 10 Muharram), in a year with no release found")
  (:computed "Mawlid al-Nabi (Gamo)" (appointed-dates "gm/proclaimed.sexp" "Mawlid al-Nabi (Gamo)")
   :authority "The declared day (data/gm/proclaimed.sexp)")
  (:computed "Mawlid al-Nabi (Gamo) (estimated)" (unless-appointed "gm/proclaimed.sexp" "Mawlid al-Nabi (Gamo)" #'gm-mawlid-holiday)
   :authority "ESTIMATE (the day after tabular 12 Rabi' al-awwal), in a year with no release found"))

(define-proclaimed-days "GM" gambia-holidays-calendar "gm/proclaimed.sexp"
  :years ((2020 2026 :provisional)))

;;; --- Eswatini ----------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +sz-act+
    "Public Holidays Act, 1938 (Act 71 of 1938) Schedule, as consolidated to 1 December 1998 (later notices not found: SECONDARY), http://web.archive.org/web/20250916041649/https://eswatinilii.org/akn/sz/act/1938/71/eng@1998-12-01"))

(define-calendar eswatini-holidays-calendar
    (:register "SZ" :constructor eswatini-holidays-calendar :coverage (2000))
  ;; Umhlanga and Incwala are set by announcement each year (the Schedule's
  ;; dates are stale) and are left out; Commonwealth Day (in the 1998
  ;; Schedule, not observed) is left out.
  (:fixed "New Year's Day" 1 1 :observed :sz-pha-1938-s-2-a :authority #.+sz-act+)
  (:easter "Good Friday" -2 :authority #.+sz-act+)
  (:easter "Easter Monday" 1 :authority #.+sz-act+)
  (:fixed "King's Birthday" 4 19 :observed :sz-pha-1938-s-2-a :authority #.+sz-act+)
  (:fixed "National Flag Day" 4 25 :observed :sz-pha-1938-s-2-a :authority #.+sz-act+)
  (:fixed "Workers' Day" 5 1 :observed :sz-pha-1938-s-2-a
   :authority "Not in the 1998 consolidated Schedule; the amending notice was not found; kept as the corpus has it: SECONDARY")
  (:easter "Ascension Day" 39 :authority #.+sz-act+)
  (:fixed "Public Holiday (King Sobhuza II's Birthday)" 7 22 :observed :sz-pha-1938-s-2-a :authority #.+sz-act+)
  (:fixed "Somhlolo Day (Independence Day)" 9 6 :observed :sz-pha-1938-s-2-a :authority #.+sz-act+)
  (:fixed "Christmas Day" 12 25 :observed :sz-pha-1938-s-2-a :authority #.+sz-act+)
  (:fixed "Boxing Day" 12 26 :observed :sz-pha-1938-s-2-b :authority #.+sz-act+))

(define-proclaimed-days "SZ" eswatini-holidays-calendar "sz/proclaimed.sexp"
  ;; Schedule amendments after 1998 unknown; Umhlanga and Incwala missing.
  :years ((2000 nil :secondary)))
