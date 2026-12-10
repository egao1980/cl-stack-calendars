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
