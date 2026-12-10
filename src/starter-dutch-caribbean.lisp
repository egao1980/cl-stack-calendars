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
