(in-package #:cl-stack-calendars)

;;;; Small European states and territories (egao1980/cl-stack-calendars#166).
;;;; docs/NEW-COUNTRY.md: statute days as rules citing the act, observance as
;;;; the statute's own rule module (src/logic/rules.lisp), yearly orders,
;;;; decrees and one-off acts from data/<cc>/proclaimed.sexp. Research: one
;;;; primary-source file per code; docs/AUTHORITIES.md has the sources, the
;;;; scope and what stays open.

;;; --- Gibraltar ---------------------------------------------------------------

(defun gi-sovereign-birthday-estimate (year)
  "The Monday after the second Saturday of June (the usual official birthday
of the Sovereign); the Orders appoint the day, sometimes a week later."
  (+ (nth-weekday-of-month year 6 6 2) 2))

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +gi-orders+
    "Bank and Public Holidays Order of the year (Banking and Financial Dealings Act 1973-20 s. 2(2)-(3)); data/gi/proclaimed.sexp cites each Order"))

(define-calendar gibraltar-holidays-calendar
    (:register "GI" :constructor gibraltar-holidays-calendar :coverage (2000))
  (:fixed "New Year's Day" 1 1 :observed :gi-bfda-s-2-orders :authority #.+gi-orders+)
  (:nth-weekday "Commonwealth Day" 3 :monday 2 :to 2020
   :authority "Bank and Public Holidays Orders 2000-2020: the second Monday in March")
  (:computed "Winter Midterm Bank Holiday" (appointed-dates "gi/proclaimed.sexp" "Winter Midterm Bank Holiday")
   :from 2022
   :authority "Bank and Public Holidays (Amendment) Order LN. 2022/006 (renames Commonwealth Day); a February Monday appointed by each Order (data/gi/proclaimed.sexp)")
  (:easter "Good Friday" -2 :authority #.+gi-orders+)
  (:easter "Easter Monday" 1 :authority "Banking and Financial Dealings Act 1973-20 Schedule; the yearly Orders")
  (:fixed "Workers' Memorial Day" 4 28 :from 2012 :observed :gi-bfda-s-2-orders
   :authority "Bank and Public Holidays (Amendment) Order LN. 2012/002; the yearly Orders")
  (:fixed "May Day" 5 1 :to 2006 :observed :gi-bfda-s-2-orders :authority #.+gi-orders+)
  (:nth-weekday "May Day" 5 :monday 1 :from 2007 :to 2011
   :authority "Bank and Public Holidays Orders 2007-2011: the first Monday in May")
  (:fixed "May Day" 5 1 :from 2012 :observed :gi-bfda-s-2-orders
   :authority "Bank and Public Holidays (Amendment) Order LN. 2012/002 (1 May from 2012); the yearly Orders")
  (:nth-weekday "Spring Bank Holiday" 5 :monday -1
   :authority "Banking and Financial Dealings Act 1973-20 Schedule (a day appointed by the Government); the yearly Orders: the last Monday in May")
  (:computed "Queen's Birthday" (appointed-dates "gi/proclaimed.sexp" "Queen's Birthday") :to 2022
   :authority "Employment (Annual and Public Holidays) Order para 2(1)(a); the Monday each Order appoints (data/gi/proclaimed.sexp)")
  (:computed "Queen's Birthday (estimated)"
   (unless-appointed "gi/proclaimed.sexp" "Queen's Birthday" #'gi-sovereign-birthday-estimate) :to 2022
   :authority "Employment (Annual and Public Holidays) Order para 2(1)(a); ESTIMATE (GI-SOVEREIGN-BIRTHDAY-ESTIMATE), only in a year with no Order found")
  (:computed "King's Birthday" (appointed-dates "gi/proclaimed.sexp" "King's Birthday") :from 2023
   :authority "Employment (Annual and Public Holidays) Order para 2(1)(a); the Monday each Order appoints (data/gi/proclaimed.sexp)")
  (:computed "King's Birthday (estimated)"
   (unless-appointed "gi/proclaimed.sexp" "King's Birthday" #'gi-sovereign-birthday-estimate) :from 2023
   :authority "Employment (Annual and Public Holidays) Order para 2(1)(a); ESTIMATE (GI-SOVEREIGN-BIRTHDAY-ESTIMATE), only in a year with no Order found")
  (:nth-weekday "Late Summer Bank Holiday" 8 :monday -1
   :authority "Banking and Financial Dealings Act 1973-20 Schedule: the last Monday in August")
  (:fixed "Gibraltar National Day" 9 10 :observed :gi-bfda-s-2-orders :authority #.+gi-orders+)
  (:fixed "Christmas Day" 12 25 :observed :gi-bfda-s-2-orders :authority #.+gi-orders+)
  (:fixed "Boxing Day" 12 26 :observed :gi-bfda-s-2-orders
   :authority "Banking and Financial Dealings Act 1973-20 Schedule; the yearly Orders"))

(define-proclaimed-days "GI" gibraltar-holidays-calendar "gi/proclaimed.sexp"
  :years ((2002 2002 :provisional) (2000 2026 :primary) (2027 nil :provisional)))

;;; --- Jersey ------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +je-1952+
    "Public Holidays and Bank Holidays (Jersey) Act 1952 (R&O.3038), Schedule (as amended to R&O.123/2004)")
  (defparameter +je-2010+
    "Public Holidays and Bank Holidays (Jersey) Act 2010 (R&O.96/2010), Schedule Part 1"))

(define-calendar jersey-holidays-calendar
    (:register "JE" :constructor jersey-holidays-calendar :coverage (2000))
  (:fixed "New Year's Day" 1 1 :to (2004 10 11) :observed :je-1952-sunday-moves :authority #.+je-1952+)
  (:fixed "New Year's Day" 1 1 :from (2004 10 12) :to (2010 9 28) :observed :je-2004-new-year
   :authority "1952 Act Schedule as amended by R&O.123/2004 (in force 12 Oct 2004)")
  (:fixed "New Year's Day" 1 1 :from (2010 9 29) :observed :je-2010-schedule-1
   :authority "2010 Act (R&O.96/2010) Schedule Part 1 para 3")
  (:easter "Good Friday" -2 :authority "Customary general holiday (1952 Act notes; 2010 Act Schedule Part 1 para 4(1))")
  (:easter "Easter Monday" 1 :authority "1952 Act Schedule; 2010 Act Schedule Part 1 para 4(2)")
  (:nth-weekday "Early May Bank Holiday" 5 :monday 1
   :authority "1952 Act Schedule (R&O.6795, 1980); 2010 Act Schedule Part 1 para 5(1)")
  (:fixed "Liberation Day" 5 9 :observed :je-liberation-day
   :authority "1952 Act Schedule: the ninth day of May, if a week day; 2010 Act Schedule Part 1 para 5(2): if it is a weekday or Saturday")
  (:nth-weekday "Spring Bank Holiday" 5 :monday -1
   :authority "1952 Act Schedule: the last Monday in May; 2010 Act Schedule Part 1 para 5(3)")
  (:nth-weekday "Summer Bank Holiday" 8 :monday -1
   :authority "1952 Act Schedule: the last Monday in August; 2010 Act Schedule Part 1 para 6")
  (:fixed "Christmas Day" 12 25 :to (2004 10 11) :observed :je-1952-christmas
   :authority "Customary general holiday; 1952 Act Schedule: the twenty-seventh day of December if Christmas Day falls on a Sunday")
  (:fixed "Christmas Day" 12 25 :from (2004 10 12) :to (2010 9 28) :observed :je-2004-christmas
   :authority "Customary general holiday; 1952 Act Schedule as amended by R&O.123/2004: 28th December if Christmas Day falls on a Saturday")
  (:fixed "Christmas Day" 12 25 :from (2010 9 29) :observed :je-2010-christmas
   :authority "Customary general holiday; 2010 Act Schedule Part 1 para 7(1), (4)-(5)")
  (:fixed "Boxing Day" 12 26 :to (2010 9 28) :observed :je-1952-sunday-moves :authority #.+je-1952+)
  (:fixed "Boxing Day" 12 26 :from (2010 9 29) :observed :je-2010-schedule-1
   :authority "2010 Act (R&O.96/2010) Schedule Part 1 para 7(2)-(3)"))

(define-proclaimed-days "JE" jersey-holidays-calendar "je/proclaimed.sexp"
  :years ((2000 2009 :secondary) (2010 nil :primary)))

;;; --- Guernsey ----------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +gg-1994+
    "Public Holidays Ordinance, 1994 (No. XIV of 1994) s. 1 (text before 2009 not read)")
  (defparameter +gg-2009+
    "Public Holidays Ordinance, 1994 s. 1 as substituted by the Public Holidays Ordinance, 2009 (No. VI of 2010)"))

(define-calendar guernsey-holidays-calendar
    (:register "GG" :constructor guernsey-holidays-calendar :coverage (2000))
  (:fixed "New Year's Day" 1 1 :to (2009 12 14) :observed :gg-1994-sunday :authority #.+gg-1994+)
  (:fixed "New Year's Day" 1 1 :from (2009 12 15) :observed :gg-2009-s-1
   :authority #.(concatenate 'string +gg-2009+ " (a)-(c)"))
  (:easter "Good Friday" -2 :authority "Customary law holiday (States of Guernsey, gov.gg)")
  (:easter "Easter Monday" 1 :authority #.(concatenate 'string +gg-2009+ " (d)"))
  (:nth-weekday "May Day Bank Holiday" 5 :monday 1 :authority #.(concatenate 'string +gg-2009+ " (e)"))
  (:fixed "Liberation Day" 5 9 :authority #.(concatenate 'string +gg-2009+ " (f): the 9th May, Liberation Day (no substitute)"))
  (:nth-weekday "Spring Bank Holiday" 5 :monday -1 :authority #.(concatenate 'string +gg-2009+ " (g)"))
  (:nth-weekday "Summer Bank Holiday" 8 :monday -1 :authority #.(concatenate 'string +gg-2009+ " (h)"))
  (:fixed "Christmas Day" 12 25 :to (2009 12 14) :observed :gg-1994-sunday
   :authority "Customary law holiday; Sunday substitute as under the 1994 Ordinance (inferred)")
  (:fixed "Christmas Day" 12 25 :from (2009 12 15) :observed :gg-2009-christmas
   :authority #.(concatenate 'string "Customary law holiday; " +gg-2009+ " (j)-(k)"))
  (:fixed "Boxing Day" 12 26 :to (2009 12 14) :observed :gg-1994-sunday :authority #.+gg-1994+)
  (:fixed "Boxing Day" 12 26 :from (2009 12 15) :observed :gg-2009-s-1
   :authority #.(concatenate 'string +gg-2009+ " (i)-(k)")))

(define-proclaimed-days "GG" guernsey-holidays-calendar "gg/proclaimed.sexp"
  :years ((2000 2009 :secondary) (2010 nil :primary)))

;;; --- Monaco ------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +mc-loi-798+
    "Loi n° 798 du 18 février 1966 portant fixation des jours fériés légaux, art. 1er"))

(define-calendar monaco-holidays-calendar
    (:register "MC" :constructor monaco-holidays-calendar :coverage (2000))
  (:fixed "Jour de l'An" 1 1 :observed :mc-loi-798-art-1-al-2 :authority #.+mc-loi-798+)
  (:fixed "Sainte Dévote" 1 27
   :authority "Loi n° 798 art. 1er (not in al. 2: a Sunday stays, circulars 2002, 2008, 2013, 2019)")
  (:easter "Lundi de Pâques" 1 :authority #.+mc-loi-798+)
  (:fixed "Fête du Travail" 5 1 :observed :mc-loi-798-art-1-al-2 :authority #.+mc-loi-798+)
  (:easter "Ascension" 39 :authority #.+mc-loi-798+)
  (:easter "Lundi de Pentecôte" 50 :authority #.+mc-loi-798+)
  (:easter "Fête-Dieu" 60 :authority "Loi n° 798 art. 1er; the Thursday after Trinity Sunday in every circular")
  (:fixed "Assomption" 8 15 :observed :mc-loi-798-art-1-al-2 :authority #.+mc-loi-798+)
  (:fixed "Toussaint" 11 1 :observed :mc-loi-798-art-1-al-2 :authority #.+mc-loi-798+)
  (:fixed "Fête du Prince Souverain" 11 19 :observed :mc-loi-798-art-1-al-2
   :authority "Loi n° 798 art. 1er: la fête du Prince régnant; 19 November in every Direction du Travail circular 1998-2026")
  (:fixed "Immaculée Conception" 12 8
   :authority "Loi n° 798 art. 1er (not in al. 2; the 2019 and 2024 circulars kept a Sunday 8 December on the Monday, data/mc/proclaimed.sexp)")
  (:fixed "Noël" 12 25 :observed :mc-loi-798-art-1-al-2 :authority #.+mc-loi-798+))

(define-proclaimed-days "MC" monaco-holidays-calendar "mc/proclaimed.sexp"
  :years ((2030 2030 :provisional) (2000 nil :primary)))

;;; --- Canary Islands ----------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +ic-rd-2001-1983+
    "RD 2001/1983 art. 45.1 (red. RD 1346/1989); ET art. 37.2; the Canary Islands decree of the year (data/ic/proclaimed.sexp)"))

(define-calendar canary-islands-holidays-calendar
    (:register "IC" :constructor canary-islands-holidays-calendar :coverage (2000))
  (:fixed "Año Nuevo" 1 1 :observed :ic-et-37-2-decree :authority #.+ic-rd-2001-1983+)
  (:fixed "Epifanía del Señor" 1 6 :observed :ic-et-37-2-decree :authority #.+ic-rd-2001-1983+)
  (:easter "Jueves Santo" -3 :observed :ic-et-37-2-decree :authority #.+ic-rd-2001-1983+)
  (:easter "Viernes Santo" -2 :observed :ic-et-37-2-decree :authority #.+ic-rd-2001-1983+)
  (:fixed "Fiesta del Trabajo" 5 1 :observed :ic-et-37-2-decree :authority #.+ic-rd-2001-1983+)
  (:fixed "Día de Canarias" 5 30 :observed :ic-et-37-2-decree
   :authority "ET art. 37.2 (a region's own holiday); the Canary Islands decree of every year 2000-2027")
  (:fixed "Asunción de la Virgen" 8 15 :observed :ic-et-37-2-decree :authority #.+ic-rd-2001-1983+)
  (:fixed "Fiesta Nacional de España" 10 12 :observed :ic-et-37-2-decree :authority #.+ic-rd-2001-1983+)
  (:fixed "Todos los Santos" 11 1 :observed :ic-et-37-2-decree :authority #.+ic-rd-2001-1983+)
  (:fixed "Día de la Constitución Española" 12 6 :observed :ic-et-37-2-decree :authority #.+ic-rd-2001-1983+)
  (:fixed "Inmaculada Concepción" 12 8 :observed :ic-et-37-2-decree :authority #.+ic-rd-2001-1983+)
  (:fixed "Natividad del Señor" 12 25 :observed :ic-et-37-2-decree :authority #.+ic-rd-2001-1983+))

(define-proclaimed-days "IC" canary-islands-holidays-calendar "ic/proclaimed.sexp"
  :years ((2000 2027 :primary) (2028 nil :provisional)))

;;; --- Iceland -----------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +is-88-1971+
    "Lög nr. 88/1971 um 40 stunda vinnuviku, 6. gr. (frídagar)")
  (defparameter +is-church+
    "Lög nr. 88/1971, 6. gr.: helgidagar þjóðkirkjunnar, listed in lög nr. 32/1997, 2. gr."))

(defun is-first-day-of-summer (year)
  "Sumardagurinn fyrsti: the first Thursday after 18 April (19-25 April)."
  (let ((d (make-date year 4 19)))
    (+ d (mod (- 4 (date-day-of-week d)) 7))))

(define-calendar iceland-holidays-calendar
    (:register "IS" :constructor iceland-holidays-calendar :coverage (2000))
  ;; 6. gr. makes aðfangadagur jóla and gamlársdagur frídagar only from 13:00:
  ;; part days, left out. No substitute days.
  (:fixed "Nýársdagur" 1 1 :authority #.+is-church+)
  (:easter "Skírdagur" -3 :authority #.+is-church+)
  (:easter "Föstudagurinn langi" -2 :authority #.+is-church+)
  (:easter "Páskadagur" 0 :authority #.+is-church+)
  (:easter "Annar dagur páska" 1 :authority #.+is-church+)
  (:computed "Sumardagurinn fyrsti" #'is-first-day-of-summer
   :authority "Lög nr. 88/1971, 6. gr.; the date: Almanak Háskóla Íslands, rím (fyrsti fimmtudagur eftir 18. apríl, þ. e. 19.-25. apríl)")
  (:fixed "Hátíðisdagur verkamanna" 5 1 :authority #.+is-88-1971+)
  (:easter "Uppstigningardagur" 39 :authority #.+is-church+)
  (:easter "Hvítasunnudagur" 49 :authority #.+is-church+)
  (:easter "Annar dagur hvítasunnu" 50 :authority #.+is-church+)
  (:fixed "Þjóðhátíðardagurinn" 6 17 :authority #.+is-88-1971+)
  (:nth-weekday "Frídagur verslunarmanna" 8 :monday 1
   :authority "Lög nr. 88/1971, 6. gr. 2. mgr. (lög nr. 94/1982: fyrsti mánudagur í ágúst, frá 1983)")
  (:fixed "Jóladagur" 12 25 :authority #.+is-church+)
  (:fixed "Annar dagur jóla" 12 26 :authority #.+is-church+))

(defun iceland-holidays-calendar (&key year)
  "Public holidays of Iceland (\"IS\"): Act 88/1971 6. gr., whole days only. YEAR is accepted for the registry and ignored: no yearly data."
  (declare (ignore year))
  (make-instance 'iceland-holidays-calendar))

;;; --- Liechtenstein -----------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +li-arg-18+
    "Arbeitsgesetz (LGBl. 1967 Nr. 6, LR 822.10) Art. 18 Abs. 2 (gesetzliche Feiertage, den Sonntagen gleichgestellt; Abs. 2 unchanged since LGBl. 1986 Nr. 85)"))

(define-calendar liechtenstein-holidays-calendar
    (:register "LI" :constructor liechtenstein-holidays-calendar :coverage (2000))
  ;; The 13 days of Art. 18 Abs. 2, no substitutes. Karfreitag, Berchtoldstag,
  ;; Fasnachtsdienstag, Hl. Abend, Silvester and the Feiertagsbrücken are
  ;; days off for state staff only (LLV calendar), out of scope.
  (:fixed "Neujahr" 1 1 :authority #.+li-arg-18+)
  (:fixed "Hl. Drei Könige" 1 6 :authority #.+li-arg-18+)
  (:easter "Ostermontag" 1 :authority #.+li-arg-18+)
  (:fixed "1. Mai" 5 1 :authority #.+li-arg-18+)
  (:easter "Christi Himmelfahrt" 39 :authority #.+li-arg-18+)
  (:easter "Pfingstmontag" 50 :authority #.+li-arg-18+)
  (:easter "Fronleichnam" 60 :authority #.+li-arg-18+)
  (:fixed "Maria Himmelfahrt (Staatsfeiertag)" 8 15
   :authority "Arbeitsgesetz Art. 18 Abs. 2 (Maria Himmelfahrt); Fristen- und Feiertagsgesetz (LGBl. 2021 Nr. 38) Art. 1 lit. n: Staatsfeiertag")
  (:fixed "Maria Geburt" 9 8 :authority #.+li-arg-18+)
  (:fixed "Allerheiligen" 11 1 :authority #.+li-arg-18+)
  (:fixed "Maria Empfängnis" 12 8 :authority #.+li-arg-18+)
  (:fixed "Weihnacht" 12 25 :authority #.+li-arg-18+)
  (:fixed "St. Stephanstag" 12 26 :authority #.+li-arg-18+))

(defun liechtenstein-holidays-calendar (&key year)
  "Statutory holidays of Liechtenstein (\"LI\"): Arbeitsgesetz Art. 18 Abs. 2. YEAR is accepted for the registry and ignored: no yearly data."
  (declare (ignore year))
  (make-instance 'liechtenstein-holidays-calendar))

;;; --- Åland -------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +ax-church+
    "Kyrkolagen 1054/1993 4 kap. 3 § (to 30 Jun 2023); kyrkolagen 652/2023 1 kap. 6 § with kyrkoordningen 657/2023 1 kap. 4 § (from 1 Jul 2023); Finnish acts, labour law is state competence in Åland (självstyrelselagen 1144/1991 27 § 21 p.)")
  (defparameter +ax-leave+
    "Semesterlagen 162/2005 4 § 3 p. (not a vardag), as the FI calendar"))

(define-calendar aland-holidays-calendar
    (:register "AX" :constructor aland-holidays-calendar :coverage (2000))
  ;; The FI set (finland-holidays-calendar), Swedish names. 9 June
  ;; (självstyrelsedagen, ÅFS 1976:26: Åland and municipal offices only) and
  ;; 30 March (flag day, ÅFS 1992:41) are out of scope. No substitutes.
  (:fixed "Nyårsdagen" 1 1 :authority #.+ax-church+)
  (:fixed "Trettondedag jul" 1 6 :authority #.+ax-church+)
  (:easter "Långfredagen" -2 :authority #.+ax-church+)
  (:easter "Påskafton" -1 :authority #.+ax-leave+)
  (:easter "Påskdagen" 0 :authority #.+ax-church+)
  (:easter "Annandag påsk" 1 :authority #.+ax-church+)
  (:fixed "Första maj" 5 1 :authority #.+ax-leave+)
  (:easter "Kristi himmelsfärdsdag" 39 :authority #.+ax-church+)
  (:easter "Pingstdagen" 49 :authority #.+ax-church+)
  (:computed "Midsommarafton" (lambda (y) (- (%saturday-in-range y 6 20 6 26) 1))
   :authority "Semesterlagen 162/2005 4 § 3 p. (the Friday before midsommardagen)")
  (:computed "Midsommardagen" (lambda (y) (%saturday-in-range y 6 20 6 26))
   :authority #.(concatenate 'string +ax-church+ "; the Saturday after 19 June"))
  (:computed "Alla helgons dag" (lambda (y) (%saturday-in-range y 10 31 11 6))
   :authority #.(concatenate 'string +ax-church+ "; the Saturday after 30 October"))
  (:fixed "Självständighetsdagen" 12 6 :authority "Lag 388/1937 1-2 §")
  (:fixed "Julafton" 12 24 :authority #.+ax-leave+)
  (:fixed "Juldagen" 12 25 :authority #.+ax-church+)
  (:fixed "Annandag jul" 12 26 :authority #.+ax-church+))

(defun aland-holidays-calendar (&key year)
  "Public holidays of Åland (\"AX\"): the Finnish set, Swedish names. YEAR is accepted for the registry and ignored: no yearly data."
  (declare (ignore year))
  (make-instance 'aland-holidays-calendar))

;;; --- North Macedonia ---------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +mk-zakon-2+
    "Закон за празниците на Република Македонија (Сл. весник 21/98, 18/07), чл. 2"))

(define-calendar north-macedonia-holidays-calendar
    (:register "MK" :constructor north-macedonia-holidays-calendar :coverage (2010))
  ;; чл. 2 days for all citizens; the чл. 4 days of each community or
  ;; confession are out of scope. Coverage from the first programme found.
  (:fixed "Нова година" 1 1 :observed :mk-zakon-cl-3 :authority #.+mk-zakon-2+)
  (:fixed "Божик" 1 7 :observed :mk-zakon-cl-3 :authority #.+mk-zakon-2+)
  (:easter "Велигден, вториот ден" 1 :orthodox t :authority #.+mk-zakon-2+)
  (:fixed "Ден на трудот" 5 1 :observed :mk-zakon-cl-3 :authority #.+mk-zakon-2+)
  (:computed "Рамазан Бајрам" (appointed-dates "mk/proclaimed.sexp" "Рамазан Бајрам")
   :observed :mk-zakon-cl-3
   :authority "Закон за празниците чл. 2; the day each Програма на неработни денови names (data/mk/proclaimed.sexp)")
  (:computed "Рамазан Бајрам (estimated)"
   (unless-appointed "mk/proclaimed.sexp" "Рамазан Бајрам" #'eid-al-fitr)
   :observed :mk-zakon-cl-3
   :authority "Закон за празниците чл. 2; ESTIMATE (tabular 1 Shawwal), only in a year with no programme found")
  (:fixed "Св. Кирил и Методиј" 5 24 :observed :mk-zakon-cl-3 :authority #.+mk-zakon-2+)
  (:fixed "Ден на Републиката" 8 2 :observed :mk-zakon-cl-3 :authority #.+mk-zakon-2+)
  (:fixed "Ден на независноста" 9 8 :observed :mk-zakon-cl-3 :authority #.+mk-zakon-2+)
  (:fixed "Ден на народното востание" 10 11 :observed :mk-zakon-cl-3 :authority #.+mk-zakon-2+)
  (:fixed "Ден на македонската револуционерна борба" 10 23 :observed :mk-zakon-cl-3
   :authority #.+mk-zakon-2+)
  (:fixed "Св. Климент Охридски" 12 8 :observed :mk-zakon-cl-3 :authority #.+mk-zakon-2+))

(define-proclaimed-days "MK" north-macedonia-holidays-calendar "mk/proclaimed.sexp"
  :years ((2010 2025 :primary) (2026 nil :provisional)))

;;; --- Montenegro --------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +me-zakon+
    "Zakon o državnim i drugim praznicima (Sl. list RCG 27/07; Sl. list CG 36/13, 145/21, 3/23, 30/23), čl. 1-2"))

(define-calendar montenegro-holidays-calendar
    (:register "ME" :constructor montenegro-holidays-calendar :coverage (2008))
  ;; Each holiday is two days (čl. 2), both rules. Religious days of the
  ;; Zakon o svetkovanju vjerskih praznika are leave for believers only, out of
  ;; scope. Coverage from 2008: the 2007 law's in-force date is secondary.
  (:fixed "Nova godina" 1 1 :observed :me-zakon-cl-3 :authority #.+me-zakon+)
  (:fixed "Nova godina (drugi dan)" 1 2 :observed :me-zakon-cl-3 :authority #.+me-zakon+)
  (:fixed "Praznik rada" 5 1 :observed :me-zakon-cl-3 :authority #.+me-zakon+)
  (:fixed "Praznik rada (drugi dan)" 5 2 :observed :me-zakon-cl-3 :authority #.+me-zakon+)
  (:fixed "Dan nezavisnosti" 5 21 :observed :me-zakon-cl-3 :authority #.+me-zakon+)
  (:fixed "Dan nezavisnosti (drugi dan)" 5 22 :observed :me-zakon-cl-3 :authority #.+me-zakon+)
  (:fixed "Dan državnosti" 7 13 :observed :me-zakon-cl-3 :authority #.+me-zakon+)
  (:fixed "Dan državnosti (drugi dan)" 7 14 :observed :me-zakon-cl-3 :authority #.+me-zakon+)
  (:fixed "Njegošev dan" 11 13 :from 2022 :to 2022
   :authority "Zakon o državnim i drugim praznicima as amended by Sl. list CG 145/21: one day, no substitute (Ministry notice 07.11.2022, https://www.gov.me/clanak/saopstenje-za-javnost-povodom-predstojeceg-drzavnog-praznika-njegosev-dan)")
  (:fixed "Njegošev dan" 11 13 :from 2023 :observed :me-zakon-cl-3
   :authority "Zakon o državnim i drugim praznicima as amended by Sl. list CG 3/23 and 30/23: two days (Ministry notice 31.10.2023, https://www.gov.me/clanak/saopstenje-za-javnost-povodom-predstojeceg-drzavnog-praznika-13-novembar-njegosev-dan-crnogorski-praznik-kulture)")
  (:fixed "Njegošev dan (drugi dan)" 11 14 :from 2023 :observed :me-zakon-cl-3
   :authority "Sl. list CG 3/23 and 30/23 (Ministry notice 31.10.2023)"))

(defun montenegro-holidays-calendar (&key year)
  "State holidays of Montenegro (\"ME\"): two days each, čl. 2-3. YEAR is accepted for the registry and ignored: no yearly data."
  (declare (ignore year))
  (make-instance 'montenegro-holidays-calendar))
