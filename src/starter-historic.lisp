(in-package #:cl-stack-calendars)

;;;; Former states (#166): calendars registered under their ISO 3166-3
;;;; four-letter codes, covering only the years the sources support. Each
;;;; docstring names the current calendar that continues it; lookups do not
;;;; chain. Only days of rest are holidays: memorial and significant days that
;;;; were working days are left out (docs/AUTHORITIES.md, "Former states").
;;;; Weekend eras come from *COUNTRY-WEEKEND-ERAS*. The USSR calendar
;;;; (starter-russian.lisp) predates this file.

;;; --- Czechoslovakia (CSHH) --------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +cshh-248-1946+
    "Zákon č. 248/1946 Sb., o úpravě svátkového práva, s. 1-3 (in force 1947-01-01) — https://static.slov-lex.sk/static/SK/ZZ/1946/248/19470101.html")
  (defparameter +cshh-78-1948+
    "Zákon č. 78/1948 Sb. (in force 1948-04-28), amending 248/1946 s. 1 and s. 3(3) — https://static.slov-lex.sk/static/SK/ZZ/1946/248/19480428.html")
  (defparameter +cshh-93-1951+
    "Zákon č. 93/1951 Sb., o státním svátku, o dnech pracovního klidu a o památných a významných dnech (SK: o štátnom sviatku, o dňoch pracovného pokoja …), in force 1952-01-01 — https://static.slov-lex.sk/static/SK/ZZ/1951/93/19520101.html")
  (defparameter +cshh-167-1990+
    "Zákon č. 167/1990 Sb. (in force 1990-05-10), amending 93/1951 — https://static.slov-lex.sk/static/SK/ZZ/1951/93/19900510.html"))

(define-calendar czechoslovakia-holidays-calendar
    (:register "CSHH" :constructor czechoslovakia-holidays-calendar :coverage (1947 . 1992))
  ;; Czechoslovakia (ČSR 1945-1960, ČSSR 1960-1990, ČSFR 1990-1992), 1947-1992.
  ;; Continued by CZ and SK from 1993-01-01 (93/1951 stayed in force in CZ to
  ;; 2000-08-09, in SK to 1993-12-31); no automatic chaining.
  ;; 1947-1951 (248/1946): the s. 3(3) days were working days on a weekday
  ;; (Epiphany, 7 March, Good Friday, Ascension, Peter and Paul, Immaculate
  ;; Conception, St Wenceslas; from 1948 Corpus Christi and Assumption) and are
  ;; left out. 1952-1992 (93/1951): days of rest only. No substitute day in
  ;; any era (Labour Code 65/1965 s. 118(1)); moves are decree rows
  ;; (data/cshh/proclaimed.sexp, 1962-1990).
  (:fixed "Nový rok (New Year's Day)" 1 1 :from 1947 :to 1951 :authority #.+cshh-248-1946+)
  (:easter "Pondělí velikonoční (Easter Monday)" 1 :from 1949 :to 1951 :authority #.+cshh-78-1948+)
  (:fixed "Svátek práce (Labour Day)" 5 1 :from 1947 :to 1951
   :authority #.(format nil "~a; s. 2 memorial day with Sunday rules" +cshh-248-1946+))
  (:easter "Pondělí svatodušní (Whit Monday)" 50 :from 1948 :to 1951 :authority #.+cshh-78-1948+)
  (:easter "Božího Těla (Corpus Christi)" 60 :from 1947 :to 1947
   :authority #.(format nil "~a; suspended (a working day) from 1948 by 78/1948" +cshh-248-1946+))
  (:fixed "Sv. Cyrila a Metoděje (Saints Cyril and Methodius)" 7 5 :from 1947 :to 1951 :authority #.+cshh-248-1946+)
  (:fixed "Mistra Jana Husi (Jan Hus Day)" 7 6 :from 1947 :to 1951 :authority #.+cshh-248-1946+)
  (:fixed "Nanebevzetí Panny Marie (Assumption)" 8 15 :from 1947 :to 1947
   :authority #.(format nil "~a; suspended (a working day) from 1948 by 78/1948" +cshh-248-1946+))
  (:fixed "28. říjen, státní svátek (Independence Day)" 10 28 :from 1947 :to 1951
   :authority #.(format nil "~a; s. 2 (Act 555/1919 Sb.)" +cshh-248-1946+))
  (:fixed "Všech Svatých (All Saints' Day)" 11 1 :from 1947 :to 1951 :authority #.+cshh-248-1946+)
  (:fixed "Hod Boží vánoční (Christmas Day)" 12 25 :from 1947 :to 1951 :authority #.+cshh-248-1946+)
  (:fixed "Druhý svátek vánoční (St Stephen's Day)" 12 26 :from 1947 :to 1951 :authority #.+cshh-248-1946+)
  ;; 1952-1992: 93/1951 Sb.
  (:fixed "Nový rok (New Year's Day)" 1 1 :from 1952 :authority #.(format nil "~a s. 2(2)(a)" +cshh-93-1951+))
  (:easter "Pondělí velikonoční (Easter Monday)" 1 :from 1952 :authority #.(format nil "~a s. 2(2)(b)" +cshh-93-1951+))
  (:fixed "Svátek práce (Labour Day)" 5 1 :from 1952 :authority #.(format nil "~a s. 2(2)(c)" +cshh-93-1951+))
  (:fixed "Den osvobození (Liberation Day)" 5 9 :from 1952 :to 1991
   :authority #.(format nil "~a s. 1; replaced by 8 May from 1991-05-31 (218/1991 Sb.)" +cshh-93-1951+))
  (:fixed "Den osvobození od fašismu (Liberation Day)" 5 8 :from 1992
   :authority "93/1951 Sb. s. 1 as amended by 218/1991 Sb. (in force 1991-05-31) — https://static.slov-lex.sk/static/SK/ZZ/1951/93/19910531.html")
  (:fixed "Den slovanských věrozvěstů Cyrila a Metoděje (Saints Cyril and Methodius)" 7 5 :from 1990
   :authority #.(format nil "~a: state holiday" +cshh-167-1990+))
  (:fixed "Den znárodnění (Nationalisation Day)" 10 28 :from 1952 :to 1974
   :authority #.(format nil "~a s. 2(2)(d); a significant (working) day from 1975-06-23 (56/1975 Sb.)" +cshh-93-1951+))
  (:fixed "Den vzniku samostatného československého státu (Founding of the Czechoslovak state)" 10 28 :from 1988
   :authority "93/1951 Sb. s. 1 as amended by 141/1988 Sb. (in force 1988-09-21) — https://static.slov-lex.sk/static/SK/ZZ/1988/141/19880921.html")
  (:fixed "Štědrý den (Christmas Eve)" 12 24 :from 1990
   :authority #.(format nil "~a s. 2(2)(d): day of rest" +cshh-167-1990+))
  (:fixed "25. prosinec (Christmas Day)" 12 25 :from 1952 :authority #.(format nil "~a s. 2(2)" +cshh-93-1951+))
  (:fixed "26. prosinec (St Stephen's Day)" 12 26 :from 1952 :authority #.(format nil "~a s. 2(2)" +cshh-93-1951+)))

(define-proclaimed-days "CSHH" czechoslovakia-holidays-calendar "cshh/proclaimed.sexp"
  ;; 1949-1961: the government could move days by resolution (248/1946
  ;; s. 3(5) from 154/1949; 93/1951 s. 2(4); 45/1956 s. 11), published in the
  ;; Úřední list, not searched. 1966-1969: free Saturdays phased in per
  ;; organisation (62/1966, 63/1968), modelled as Sunday only to 1968-09-28.
  :years ((1947 1948 :primary) (1949 1961 :secondary) (1962 1965 :primary)
          (1966 1969 :secondary) (1970 1992 :primary)))

;;; --- German Democratic Republic (DDDE) --------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +ddde-1950+
    "Gesetz über die Einführung der Feiertage \"Tag der Befreiung\" und \"Tag der Republik\" vom 21.4.1950 §1 (GBl. 1950 Nr. 46 S. 355), in force 23.4.1950 — https://www.gvoon.de/art/dokumente/1950/gesetzblatt-gbl-ddr-1950/pdf/gesetzblatt-gbl-ddr-1950-seite_0355.pdf")
  (defparameter +ddde-1952+
    "VO über die Wahrung der Rechte der Werktätigen … vom 20.5.1952 §5(2) (GBl. 1952 Nr. 64 S. 378) — https://www.gvoon.de/art/dokumente/1952/gesetzblatt-gbl-ddr-1952/pdf/gesetzblatt-gbl-ddr-1952-seite_0378.pdf")
  (defparameter +ddde-1967+
    "VO über die durchgängige 5-Tage-Arbeitswoche … vom 3.5.1967 §7(1)(a) (GBl. II 1967 Nr. 38 S. 239), in force 28.8.1967; AGB 1977 §168(2) (GBl. I 1977 S. 210) — https://www.gvoon.de/art/dokumente/1967/gesetzblatt-gbl-ddr-teil-2-1967/pdf/gesetzblatt-gbl-ddr-teil-2-1967-seite_239.pdf")
  (defparameter +ddde-1967-dropped+
    "dropped by VO vom 3.5.1967 §7(2)(b) from 28.8.1967 (GBl. II 1967 S. 239)")
  (defparameter +ddde-1990-agb+
    "AGB §168(2) n.F., Gesetz vom 22.6.1990 Anlage Nr. 101 (GBl. I 1990 Nr. 35 S. 378), in force 1.7.1990 — https://www.gvoon.de/art/dokumente/1990/gesetzblatt-gbl-ddr-teil-1-1990/pdf/gesetzblatt-gbl-ddr-teil-1-1990-seite_0378.pdf"))

(defun ddde-busstag (year)
  "Buß- und Bettag: the Wednesday before 23 November (16-22 November). The
1952 VO names the day; the weekday rule is the church's, not in the acts read."
  (let ((d (make-date year 11 22)))
    (- d (mod (- (date-day-of-week d) 3) 7))))

(define-calendar german-democratic-republic-holidays-calendar
    (:register "DDDE" :constructor german-democratic-republic-holidays-calendar
     :coverage (1952 . 1990))
  ;; German Democratic Republic, 1952 to 2 October 1990 (coverage is by year:
  ;; no rule gives a day after 2 October 1990). Continued by DE from
  ;; 1990-10-03 (the VO of 16.5.1990 went on as federal law in the accession
  ;; territory); no automatic chaining. Statutory holidays (gesetzliche
  ;; Feiertage) only; regional Reformationstag / Fronleichnam (1952-1967) and
  ;; the Jewish New Year for members of a Jewish community are left out. No
  ;; substitute day (VO 1967 §7(1)(d)). Saturdays worked by statute are
  ;; GDR-STATUTE-WORKING-SATURDAYS; the one-off 8 May 1985 is a row.
  (:fixed "Neujahr (New Year's Day)" 1 1 :from 1952 :to 1990
   :authority #.(format nil "~a; ~a; ~a" +ddde-1952+ +ddde-1967+ +ddde-1990-agb+))
  (:easter "Karfreitag (Good Friday)" -2 :from 1952 :to 1990
   :authority #.(format nil "~a; ~a" +ddde-1952+ +ddde-1967+))
  (:easter "Ostersonntag (Easter Sunday)" 0 :from 1952 :to 1990
   :authority #.(format nil "~a (1. Osterfeiertag); ~a" +ddde-1952+ +ddde-1967+))
  (:easter "Ostermontag (Easter Monday)" 1 :from 1952 :to 1967
   :authority #.(format nil "~a (2. Osterfeiertag); ~a" +ddde-1952+ +ddde-1967-dropped+))
  (:easter "Ostermontag (Easter Monday)" 1 :from 1990 :to 1990
   :authority "VO über die Erweiterung der gesetzlichen Feiertage vom 8.3.1990 §1 (GBl. I 1990 Nr. 18 S. 161), in force 19.3.1990 — https://www.gvoon.de/art/dokumente/1990/gesetzblatt-gbl-ddr-teil-1-1990/pdf/gesetzblatt-gbl-ddr-teil-1-1990-seite_0161.pdf")
  (:fixed "1. Mai (Labour Day)" 5 1 :from 1952 :to 1990
   :authority #.(format nil "~a Nr. 1; ~a" +ddde-1952+ +ddde-1967+))
  (:fixed "Tag der Befreiung (Liberation Day)" 5 8 :from 1952 :to 1967
   :authority #.(format nil "~a; removed by Gesetz vom 26.5.1967 §3 (GBl. I 1967 S. 89); 8 May 1967 preceded the change" +ddde-1950+))
  (:easter "Christi Himmelfahrt (Ascension Day)" 39 :from 1952 :to 1967
   :authority #.(format nil "~a; ~a" +ddde-1952+ +ddde-1967-dropped+))
  (:easter "Christi Himmelfahrt (Ascension Day)" 39 :from 1990 :to 1990
   :authority "VO über die Einführung gesetzlicher Feiertage vom 16.5.1990 §1 (GBl. I 1990 Nr. 27 S. 248), in force 22.5.1990 — https://www.gvoon.de/art/dokumente/1990/gesetzblatt-gbl-ddr-teil-1-1990/pdf/gesetzblatt-gbl-ddr-teil-1-1990-seite_0248.pdf")
  (:easter "Pfingstsonntag (Whit Sunday)" 49 :from 1952 :to 1990
   :authority #.(format nil "~a (1. Pfingstfeiertag); ~a" +ddde-1952+ +ddde-1967+))
  (:easter "Pfingstmontag (Whit Monday)" 50 :from 1952 :to 1990
   :authority #.(format nil "~a (2. Pfingstfeiertag); ~a" +ddde-1952+ +ddde-1967+))
  (:fixed "Tag der Republik (Republic Day)" 10 7 :from 1952 :to 1989
   :authority #.(format nil "~a; ~a; not in AGB §168(2) n.F. from 1.7.1990" +ddde-1950+ +ddde-1967+))
  (:computed "Buß- und Bettag (Repentance Day)" #'ddde-busstag :from 1952 :to 1966
   :authority #.(format nil "~a Nr. 9 (Bußtag; date: the Wednesday before 23 November); ~a" +ddde-1952+ +ddde-1967-dropped+))
  (:fixed "1. Weihnachtsfeiertag (Christmas Day)" 12 25 :from 1952 :to 1989
   :authority #.(format nil "~a; ~a" +ddde-1952+ +ddde-1967+))
  (:fixed "2. Weihnachtsfeiertag (St Stephen's Day)" 12 26 :from 1952 :to 1989
   :authority #.(format nil "~a; ~a" +ddde-1952+ +ddde-1967+)))

(defparameter +ddde-alternate-saturday+
  "VO über die \"5-Tage-Arbeitswoche für jede zweite Woche\" vom 22.12.1965 §1(1) (GBl. II 1965 Nr. 134 S. 897): every second Saturday free, the first 9 April 1966; the Saturdays between are worked (the last 19 August 1967) — https://www.gvoon.de/art/dokumente/1965/gesetzblatt-gbl-ddr-teil-2-1965/pdf/gesetzblatt-gbl-ddr-teil-2-1965-seite_898.pdf")

(defparameter +ddde-easter-whit-saturday+
  "VO vom 3.5.1967 §7(1)(b), (c) (GBl. II 1967 S. 239): the Saturday after the week of Easter and the Saturday of the week of Whit Monday are full working days (1968-1977; formally repealed by Bkm. vom 31.5.1979, its practice in 1978-1979 unknown) — https://www.gvoon.de/art/dokumente/1967/gesetzblatt-gbl-ddr-teil-2-1967/pdf/gesetzblatt-gbl-ddr-teil-2-1967-seite_239.pdf")

(defun gdr-statute-working-saturdays (&optional year)
  "The Saturdays the GDR statutes make working days, as CALENDAR-WORKING-DAYs
(every year's, or only YEAR's): the Saturdays between the free ones of
1966-04-09 + 14n, 1966-04-16 to 1967-08-19 (VO 22.12.1965 §1(1)), and the Saturday after
Easter week and of Whit week 1968-1977 (VO 3.5.1967 §7(1)(b), (c)). Computed
from the statutes, which state the pattern; no yearly list exists."
  (let ((out '()))
    (loop for d = (make-date 1966 4 16) then (+ d 14)
          while (<= d (make-date 1967 8 26))
          do (push (make-calendar-working-day :date d :authority +ddde-alternate-saturday+) out))
    (loop for y from 1968 to 1977
          for easter = (easter-western y)
          do (push (make-calendar-working-day :date (+ easter 6) :authority +ddde-easter-whit-saturday+) out)
             (push (make-calendar-working-day :date (+ easter 55) :authority +ddde-easter-whit-saturday+) out))
    (sort (if year
              (remove-if-not (lambda (w) (= year (date-year (calendar-working-day-date w)))) out)
              out)
          #'< :key #'calendar-working-day-date)))

(defun german-democratic-republic-holidays-calendar (&key year)
  "DDDE holidays: the statute rules, the statute working Saturdays
(GDR-STATUTE-WORKING-SATURDAYS) and the proclaimed days of
data/ddde/proclaimed.sexp (every year's, or only YEAR's)."
  (let ((cal (make-proclaimed-calendar 'german-democratic-republic-holidays-calendar
                                       "ddde/proclaimed.sexp" :year year)))
    (setf (calendar-working-days cal)
          (append (calendar-working-days cal) (gdr-statute-working-saturdays year)))
    cal))

(defparameter +ddde-years+
  ;; 1952: the VO's in-force date was not read (likely 27.5.1952); January to
  ;; May rest on the Länder laws, not read. 1967: 8 May kept by the statute,
  ;; bpb says 1950-1966 only. 1978-1979: Easter / Whit Saturdays unknown.
  '((1952 1952 :secondary) (1953 1966 :primary) (1967 1967 :secondary)
    (1968 1977 :primary) (1978 1979 :secondary) (1980 1990 :primary)))

(defun ddde-confidence (year)
  (proclaimed-confidence "ddde/proclaimed.sexp" year +ddde-years+))

(defun ddde-provisional-year-p (year)
  (proclaimed-provisional-year-p "ddde/proclaimed.sexp" year +ddde-years+))

;;; --- Old alpha-2 codes -------------------------------------------------------
;;; The four-letter code is canonical. The old alpha-2 code is an alias only
;;; where it is not a current code: DD (GDR). CS named both Czechoslovakia and
;;; Serbia and Montenegro, so it is never an alias.

(register-calendar-alias "DD" "DDDE" :renamed '(1990 10 3)
                         :note "German Democratic Republic, ended 3 October 1990 (accession to DE); ISO 3166-1 DD withdrawn")
