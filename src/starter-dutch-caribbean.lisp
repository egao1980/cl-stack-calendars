(in-package #:cl-stack-calendars)

;;;; The Dutch Caribbean and Suriname (#166): statute days as rules, yearly
;;;; schedules as data/<cc>/proclaimed.sexp, gold from the official lists
;;;; (tests/dutch-caribbean-holiday-gold-test.lisp). docs/NEW-COUNTRY.md.

(defun nl-kb-queens-day (year)
  "Koninginnedag: 30 April, a Sunday the Saturday before (KB 24 april 1980,
nr. 11, 'behoudens uitzonderingen in verband met zondagen', as the
Netherlands keeps it)."
  (let ((d (make-date year 4 30)))
    (if (= (date-day-of-week d) 7) (- d 1) d)))

(defun nl-kb-kings-day (year)
  "Koningsdag: 27 April, a Sunday the Saturday before (KB 30 januari 2013,
nr. 13.000173, Stcrt. 2013, 4075)."
  (let ((d (make-date year 4 27)))
    (if (= (date-day-of-week d) 7) (- d 1) d)))

;;; --- Sint Maarten --------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +sx-ar-23+
    "Landsverordening Arbeidsregeling 2000 (P.B. 2000, no. 67, as amended by P.B. 2008, no. 50) art. 23(1), in force in Sint Maarten (https://lokaleregelgeving.overheid.nl/CVDR10375)"))

(defun sx-carnival-day-estimate (year)
  "ESTIMATE of Sint Maarten Carnival Day: 30 April; 2 May when 30 April is a
Sunday (the schedules 2014-2024: 2017, 2023)."
  (let ((d (make-date year 4 30)))
    (if (= (date-day-of-week d) 7) (+ d 2) d)))

(define-calendar sint-maarten-holidays-calendar
    (:register "SX" :constructor sint-maarten-holidays-calendar :coverage (2014))
  ;; Coverage from the first Department of Labour schedule found (2014); the
  ;; carnival dates before it are unknown. Only Labour Day and Emancipation
  ;; Day move (art. 23(2), (3a)); other weekend days stay.
  (:fixed "New Year's Day" 1 1 :authority #.+sx-ar-23+)
  (:easter "Good Friday" -2 :authority #.+sx-ar-23+)
  (:easter "Easter Sunday" 0 :authority #.+sx-ar-23+)
  (:easter "Easter Monday" 1 :authority #.+sx-ar-23+)
  (:computed "Queen's Day" #'nl-kb-queens-day :to 2013
   :authority "Arbeidsregeling 2000 art. 23(1)(h); KB 24 april 1980, nr. 11 (30 April, a Sunday the Saturday before)")
  (:computed "King's Day" #'nl-kb-kings-day :from 2014
   :authority "Arbeidsregeling 2000 art. 23(1)(h); KB 30 januari 2013 (27 April; 2014 schedule: Saturday 26 April)")
  (:computed "Carnival Day" (appointed-dates "sx/proclaimed.sexp" "Carnival Day")
   :authority "Arbeidsregeling 2000 art. 23(1)(b): the day before the carnival parade, as the Department of Labour schedule prints it (data/sx/proclaimed.sexp)")
  (:computed "Carnival Day (estimated)"
   (unless-appointed "sx/proclaimed.sexp" "Carnival Day" #'sx-carnival-day-estimate)
   :authority "Arbeidsregeling 2000 art. 23(1)(b); ESTIMATE (30 April, 2 May when 30 April is a Sunday), only in a year with no schedule found")
  (:fixed "Labour Day" 5 1 :observed :arbeidsregeling-2000-art-23-2
   :authority "Arbeidsregeling 2000 art. 23(1)(i), (2)")
  (:easter "Ascension Day" 39 :authority #.+sx-ar-23+)
  (:easter "Whit Sunday" 49 :authority #.+sx-ar-23+)
  (:fixed "Emancipation Day" 7 1 :from 2012 :observed :arbeidsregeling-2000-art-23-2
   :authority "Arbeidsregeling 2000 art. 23(1)(l), (3a), inserted by AB 2012, no. 19 (in force 2012-06-26), https://web.archive.org/web/20250615040244/https://www.sintmaartengov.org/Documents/Official%20Publications/AB%2019%20Lvo%20Dag%20van%20Bevrijding.pdf")
  (:nth-weekday "Constitution Day" 10 :monday 2 :from 2015
   :authority "Arbeidsregeling 2000 art. 23(1)(j), (3b), as replaced by AB 2015, no. 24 (in force 2015-10-03), https://web.archive.org/web/20250615035932/https://www.sintmaartengov.org/Documents/Official%20Publications/AB%2024%20Landsverordening%20Constitution%20Day.pdf")
  (:fixed "Sint Maarten Day" 11 11 :authority #.+sx-ar-23+)
  (:fixed "Kingdom Day" 12 15 :from 2008 :to 2014
   :authority "Arbeidsregeling 2000 art. 23(1)(j) (P.B. 2008, no. 50); replaced by Constitution Day by AB 2015, no. 24")
  (:fixed "Christmas Day" 12 25 :authority #.+sx-ar-23+)
  (:fixed "Boxing Day" 12 26 :authority #.+sx-ar-23+))

(define-proclaimed-days "SX" sint-maarten-holidays-calendar "sx/proclaimed.sexp"
  :years ((2014 2024 :primary) (2025 nil :provisional)))

;;; --- Bonaire, Sint Eustatius and Saba ------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +bq-aw-23+
    "Arbeidswet 2000 BES art. 23(1) (Stb. 2010, 590, in force 2010-10-10; before it the same days in the Antillean Arbeidsregeling 2000 art. 23), https://wetten.overheid.nl/BWBR0028202/"))

(define-calendar bonaire-sint-eustatius-saba-holidays-calendar
    (:register "BQ" :constructor bonaire-sint-eustatius-saba-holidays-calendar :coverage (2010))
  ;; The days of all three public bodies. Island days (carnival day, Dia di
  ;; Rincon, 1 July, 6 September, 16 November, Saba Day) and the civil-service
  ;; 15 December are out of scope. No weekend substitutes but Labour Day.
  (:fixed "Nieuwjaarsdag" 1 1 :authority #.+bq-aw-23+)
  (:easter "Goede Vrijdag" -2 :authority #.+bq-aw-23+)
  (:easter "Eerste Paasdag" 0 :authority #.+bq-aw-23+)
  (:easter "Tweede Paasdag" 1 :authority #.+bq-aw-23+)
  (:computed "Koninginnedag" #'nl-kb-queens-day :to 2013
   :authority "Arbeidswet 2000 BES art. 23(1)(h); KB 24 april 1980, nr. 11 (a Sunday: the Saturday before, as in the Netherlands; BES practice not confirmed)")
  (:computed "Koningsdag" #'nl-kb-kings-day :from 2014
   :authority "Arbeidswet 2000 BES art. 23(1)(h); KB 30 januari 2013 (a Sunday: 26 April, as in the Netherlands; BES practice not confirmed)")
  (:fixed "Dag van de Arbeid" 5 1 :observed :arbeidsregeling-2000-art-23-2
   :authority "Arbeidswet 2000 BES art. 23(1)(i), (2)")
  (:easter "Hemelvaartsdag" 39 :authority #.+bq-aw-23+)
  (:easter "Eerste Pinksterdag" 49 :authority #.+bq-aw-23+)
  (:fixed "Eerste Kerstdag" 12 25 :authority #.+bq-aw-23+)
  (:fixed "Tweede Kerstdag" 12 26 :authority #.+bq-aw-23+))

(define-proclaimed-days "BQ" bonaire-sint-eustatius-saba-holidays-calendar "bq/proclaimed.sexp"
  ;; King's Day on a Sunday: the Saturday is the Netherlands' practice.
  :years ((2014 2014 :secondary) (2025 2025 :secondary) (2031 2031 :secondary)
          (2036 2036 :secondary) (2010 nil :primary)))

;;; --- Suriname --------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +sr-bvd+
    "Besluit Vrije Dagen 1971 (G.B. 1971 no. 78) art. 1 as amended (S.B. 2007 no. 98, S.B. 2012 no. 21, S.B. 2021 no. 27), https://www.sris.sr/wp-content/uploads/2021/03/S.B.-2021-no.-27-houdende-nadere-wijziging-van-het-Besluit-Vrije-Dagen-1971.pdf")
  (defparameter +sr-2012+
    "Besluit Vrije Dagen 1971 art. 1 as amended by S.B. 2012 no. 21 (in force 2012-02-21), https://www.sris.sr/wp-content/uploads/2021/10/SB-2012-no-21-besluit-vrije-dagen.pdf"))

(define-calendar suriname-holidays-calendar
    (:register "SR" :constructor suriname-holidays-calendar :coverage (2007))
  ;; From 2007, the first full list read (S.B. 2007 no. 98). Days on a Sunday
  ;; are lost (no substitute clause). The yearly dates of Holi, Divali, the
  ;; Eids and Chinese New Year are set each year; the instrument was not
  ;; found, so those days are estimates in every year.
  (:fixed "Nieuwjaarsdag" 1 1 :authority #.+sr-bvd+)
  (:computed "Chinees Nieuwjaar (estimated)" (lambda (y) (chinese-new-year-date y :location +beijing+))
   :from (2021 2 23)
   :authority "Besluit Vrije Dagen 1971 as amended by S.B. 2021 no. 27 (in force 2021-02-23); ESTIMATE (the library's lunisolar new year), the yearly date was not found")
  (:fixed "Dag van Bevrijding en Vernieuwing" 2 25 :from (2012 2 21) :to (2021 2 22)
   :authority "S.B. 2012 no. 21 art. I.C(j); removed by S.B. 2021 no. 27 (in force 2021-02-23)")
  (:computed "Holi Phagwa (estimated)" #'gy-phagwah-estimate
   :authority "Besluit Vrije Dagen 1971 art. 1 (Holi-dag); ESTIMATE (Phalguna Purnima, GY-PHAGWAH-ESTIMATE), the yearly date was not found")
  (:easter "Goede Vrijdag" -2 :authority #.+sr-bvd+)
  (:easter "Tweede Paasdag" 1 :authority #.+sr-bvd+)
  (:fixed "Dag van de Arbeid" 5 1 :authority #.+sr-bvd+)
  (:fixed "Keti Koti" 7 1 :authority "Besluit Vrije Dagen 1971 art. 1 (Dag der Vrijheden; Keti Koti Dey by Resolutie 1993 no. 5644, in the decree from S.B. 2007 no. 98)")
  (:fixed "Dag der Inheemsen" 8 9 :from (2007 8 9)
   :authority "S.B. 2007 no. 98 art. I (in force 2007-08-09), https://www.sris.sr/wp-content/uploads/2021/10/SB-2007-no-98-besluit-vrije-dagen.pdf")
  (:fixed "Dag der Marrons" 10 10 :from (2012 2 21) :authority #.+sr-2012+)
  (:computed "Divali (estimated)" #'my-deepavali-estimate :from (2012 2 21)
   :authority "Besluit Vrije Dagen 1971 as amended by S.B. 2012 no. 21; ESTIMATE (MY-DEEPAVALI-ESTIMATE), the yearly date was not found")
  (:computed "Ied-ul-Fitr (estimated)" #'eid-al-fitr
   :authority "Besluit Vrije Dagen 1971 art. 1 (Id-ul-Fitr-dag); ESTIMATE (tabular 1 Shawwal), the yearly date was not found")
  (:computed "Ied-ul-Adha (estimated)" #'eid-al-adha :from (2012 2 21)
   :authority "Besluit Vrije Dagen 1971 as amended by S.B. 2012 no. 21; ESTIMATE (tabular 10 Dhu al-Hijjah), the yearly date was not found")
  (:fixed "Onafhankelijkheidsdag" 11 25 :authority #.+sr-bvd+)
  (:fixed "Eerste Kerstdag" 12 25 :authority #.+sr-bvd+)
  (:fixed "Tweede Kerstdag" 12 26 :authority #.+sr-bvd+))

(define-proclaimed-days "SR" suriname-holidays-calendar "sr/proclaimed.sexp"
  ;; Holi, Divali, the Eids and Chinese New Year are estimates every year.
  :years ((2007 nil :provisional)))

;;; --- Curaçao ---------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +cw-art-23+
    "Arbeidsregeling 2000 art. 23(1) (P.B. 2000, no. 67; version from 2008-07-05; Curaçao consolidation P.B. 2022, no. 123), https://web.archive.org/web/20240629135453/https://gobiernu.cw/wp-content/uploads/2022/12/123.-GT-Lb.Arebeidsregeling-2000-4.pdf"))

(define-calendar curacao-holidays-calendar
    (:register "CW" :constructor curacao-holidays-calendar :coverage (2008))
  ;; From 2008, the version of art. 23 read (Koninkrijksdag added by P.B. 2008,
  ;; no. 50). Statute and the Government's 2023 list disagree: the list has 10
  ;; October (no legal basis found) and leaves out 15 December. The list wins
  ;; for the country years (from 2010-10-10); both days are secondary.
  ;; 31 December (some hours only) is out.
  (:fixed "Nieuwjaarsdag" 1 1 :authority #.+cw-art-23+)
  (:easter "Karnaval (maandag)" -48
   :authority "Arbeidsregeling 2000 art. 23(1)(b): the day after the Grand Carnival parade (the Sunday before Ash Wednesday in practice; Government list 2023: 20 February); art. 23(3) lets the Minister set another date")
  (:easter "Goede Vrijdag" -2 :authority #.+cw-art-23+)
  (:easter "Eerste Paasdag" 0 :authority #.+cw-art-23+)
  (:easter "Tweede Paasdag" 1 :authority #.+cw-art-23+)
  (:computed "Koninginnedag" #'nl-kb-queens-day :to 2013
   :authority "Arbeidsregeling 2000 art. 23(1)(h); KB 24 april 1980 (30 April, a Sunday excepted: the Saturday before), https://wetten.overheid.nl/BWBR0031338/")
  (:computed "Koningsdag" #'nl-kb-kings-day :from 2014
   :authority "Arbeidsregeling 2000 art. 23(1)(h); KB 30 januari 2013 (27 April; on a Sunday the Saturday before: 26 April 2025, Curaçao Chronicle, secondary), https://wetten.overheid.nl/BWBR0032908/")
  (:fixed "Dag van de Arbeid" 5 1 :observed :arbeidsregeling-2000-art-23-2 :authority #.+cw-art-23+)
  (:easter "Hemelvaartsdag" 39 :authority #.+cw-art-23+)
  (:easter "Pinksterzondag" 49
   :authority "Arbeidsregeling 2000 art. 23(1)(f) (still in the 2022 consolidation; the Government's 2023 list omits it, a Sunday)")
  (:fixed "Dia di Himno i Bandera" 7 2 :authority "Arbeidsregeling 2000 art. 23(1)(k)")
  (:fixed "Dia di Pais Kòrsou" 10 10 :from (2010 10 10)
   :authority "Government list of official days off (Ministerie van Bestuur, Planning en Dienstverlening, 2023), https://web.archive.org/web/20240723012531/https://loketdigital.gobiernu.cw/contact/officiele-vrije-dagen-op-curacao-nationale-feestdagen; not in art. 23 (legal basis not found; SECONDARY)")
  (:fixed "Koninkrijksdag" 12 15 :from (2008 7 5) :to (2010 10 9)
   :authority "Arbeidsregeling 2000 art. 23(1)(j) (P.B. 2008, no. 50); still in the 2022 consolidation, but left out of the Government's 2023 list, which this follows from 2010-10-10 (SECONDARY)")
  (:fixed "Eerste Kerstdag" 12 25 :authority #.+cw-art-23+)
  (:fixed "Tweede Kerstdag" 12 26 :authority #.+cw-art-23+))

(define-proclaimed-days "CW" curacao-holidays-calendar "cw/proclaimed.sexp"
  ;; From 2010 the statute and the Government list disagree (10 October,
  ;; 15 December); the carnival date is practice.
  :years ((2008 2009 :primary) (2010 nil :secondary)))

;;; --- Aruba -----------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +aw-art-22+
    "Arbeidsverordening 2013 (AB 2013 no. 14) art. 22(1), in force 2013-04-01, https://web.archive.org/web/20250212184919/https://cuatro.sim-cdn.nl/arubaoverheid2858bd/uploads/ab2013no.14_0.pdf?cb=WDbZKYCl"))

(define-calendar aruba-holidays-calendar
    (:register "AW" :constructor aruba-holidays-calendar :coverage (2013))
  ;; From 2013: the Arbeidsverordening 2013 (from 1 April; the 1990 text it
  ;; replaced was not read, so January-March 2013 assume the same days). No
  ;; Easter Sunday or Whit Sunday in Aruba. No weekend rule but Labour Day.
  (:fixed "Aña Nobo" 1 1 :authority #.+aw-art-22+)
  (:fixed "Dia di Betico" 1 25
   :authority "Arbeidsverordening 2013 art. 22(1)(j) (date from the Government holiday page, https://web.archive.org/web/20230808172049/https://www.government.aw/information-public-services/hiring-people_47940/item/holidays_43823.html)")
  (:easter "Dialuna di Carnaval" -48
   :authority "Arbeidsverordening 2013 art. 22(1)(b): the day after the Grand Carnival parade (Government list: the Monday before Ash Wednesday)")
  (:fixed "Dia di Himno y Bandera" 3 18
   :authority "Arbeidsverordening 2013 art. 22(1)(i) (date from the Government holiday page; no substitute: 2023 list keeps Saturday 18 March)")
  (:easter "Bierna Santo" -2 :authority #.+aw-art-22+)
  (:easter "Di dos dia di Pasco di Resureccion" 1 :authority #.+aw-art-22+)
  (:computed "Aña di Reina" #'nl-kb-queens-day :to 2013
   :authority "Arbeidsverordening 2013 art. 22(1)(g); KB 24 april 1980, https://wetten.overheid.nl/BWBR0031338/")
  (:computed "Aña di Rey" #'nl-kb-kings-day :from 2014
   :authority "Arbeidsverordening 2013 art. 22(1)(g); KB 30 januari 2013; on a Sunday the Saturday before (DAO notice, 26 April 2025), https://www.gobierno.aw/en/the-department-of-labor-and-research-dao-informs-that-the-kings-day-celebration-is-officially-on")
  (:fixed "Dia di Obrero" 5 1 :observed :aw-av-2013-art-22-2 :authority #.+aw-art-22+)
  (:easter "Dia di Asuncion" 39 :authority #.+aw-art-22+)
  (:fixed "Pasco di Nacemento" 12 25 :authority #.+aw-art-22+)
  (:fixed "Di dos dia di Pasco di Nacemento" 12 26 :authority #.+aw-art-22+))

(define-proclaimed-days "AW" aruba-holidays-calendar "aw/proclaimed.sexp"
  ;; 2013: January-March under the 1990 text (not read). 2014: King's Day on
  ;; a Sunday, the Saturday before not confirmed.
  :years ((2013 2014 :secondary) (2015 nil :primary)))
