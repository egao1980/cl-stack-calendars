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

;;; --- Yugoslavia (YUCS) --------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +yucs-6-73+
    "Zakon o praznicima SFRJ (Sl. list SFRJ 6/73, in force 1973-02-16) čl. 1-3 — https://portalfo2.pravosudje.ba/vstvfo-api/vijest/download/157981")
  (defparameter +yucs-29-97+
    "Zakon o državnim praznicima SRJ (Sl. list SRJ 29/97, in force 1997-07-05; 63/2002, in force 2002-11-26) čl. 1-3 — http://demo.paragraf.rs/demo/combined/Old/t/t2002_11/t11_0065.htm")
  (defparameter +yucs-27-56+
    "Zakon o proglašenju Četvrtog jula - Dana borca (Sl. list FNRJ 27/56, from 1956-06-27) — https://www.slvesnik.com.mk/Issues/924F4DA003F54AA6909AE9B7D0EEA725.pdf"))

(define-calendar yugoslavia-holidays-calendar
    (:register "YUCS" :constructor yugoslavia-holidays-calendar :coverage (1973 . 2003))
  ;; Yugoslavia (SFRJ to 1992, SRJ 1992-2003), 1973-2003. Federal days only;
  ;; republic days are out of scope. Continued by CSXX from 2003-02-04 (the
  ;; 1997 law stayed in force); no automatic chaining. 1945-1972 not covered:
  ;; the 1945-1972 texts (18/55, 42/59, 20/65) were not read. 1-2 January
  ;; 1973 predate 6/73's in-force date (rest on 18/55, not read). Working
  ;; memorial days left out: 9 May (6/73 čl. 3, 29/97 čl. 3). Weekend not
  ;; confirmed (*COUNTRY-WEEKEND-ERAS*): every year is :SECONDARY.
  (:fixed "Nova godina / Нова година (New Year's Day)" 1 1 :from 1973 :to (1997 7 4)
   :observed :yu-sfrj-6-73-art-2 :authority #.+yucs-6-73+)
  (:fixed "Nova godina / Нова година (New Year's Day, second day)" 1 2 :from 1973 :to (1997 7 4)
   :observed :yu-sfrj-6-73-art-2 :authority #.+yucs-6-73+)
  (:fixed "Nova godina / Нова година (New Year's Day)" 1 1 :from (1997 7 5)
   :observed :yu-srj-29-97-art-2 :authority #.+yucs-29-97+)
  (:fixed "Nova godina / Нова година (New Year's Day, second day)" 1 2 :from (1997 7 5)
   :observed :yu-srj-29-97-art-2 :authority #.+yucs-29-97+)
  (:fixed "Dan Savezne Republike Jugoslavije / Дан Савезне Републике Југославије (FRY Day)" 4 27
   :from (1997 7 5) :observed :yu-srj-29-97-art-2 :authority #.+yucs-29-97+)
  (:fixed "Prvi maj - Praznik rada / Први мај - Празник рада (Labour Day)" 5 1 :from 1973 :to (1997 7 4)
   :observed :yu-sfrj-6-73-art-2 :authority #.+yucs-6-73+)
  (:fixed "Prvi maj - Praznik rada / Први мај - Празник рада (Labour Day, second day)" 5 2 :from 1973 :to (1997 7 4)
   :observed :yu-sfrj-6-73-art-2 :authority #.+yucs-6-73+)
  (:fixed "Praznik rada / Празник рада (Labour Day)" 5 1 :from (1997 7 5)
   :observed :yu-srj-29-97-art-2 :authority #.+yucs-29-97+)
  (:fixed "Praznik rada / Празник рада (Labour Day, second day)" 5 2 :from (1997 7 5)
   :observed :yu-srj-29-97-art-2 :authority #.+yucs-29-97+)
  ;; 6/73 čl. 2 gives a substitute only for the two-day holidays.
  (:fixed "Četvrti jul - Dan borca / Четврти јул - Дан борца (Fighters' Day)" 7 4 :from 1973 :to (1997 7 4)
   :authority #.(format nil "~a; ~a; dropped by 29/97" +yucs-27-56+ +yucs-6-73+))
  (:fixed "Dan Republike / Дан Републике (Republic Day)" 11 29 :from 1973 :to (1997 7 4)
   :observed :yu-sfrj-6-73-art-2 :authority #.+yucs-6-73+)
  (:fixed "Dan Republike / Дан Републике (Republic Day, second day)" 11 30 :from 1973 :to (1997 7 4)
   :observed :yu-sfrj-6-73-art-2 :authority #.+yucs-6-73+)
  ;; 1997-2001: the 1997 original text was not seen (kept by the research);
  ;; 63/2002 removed the days from 2002-11-26.
  (:fixed "Dan Republike / Дан Републике (Republic Day)" 11 29 :from (1997 7 5) :to 2001
   :observed :yu-srj-29-97-art-2 :authority #.(format nil "~a (removed by 63/2002)" +yucs-29-97+))
  (:fixed "Dan Republike / Дан Републике (Republic Day, second day)" 11 30 :from (1997 7 5) :to 2001
   :observed :yu-srj-29-97-art-2 :authority #.(format nil "~a (removed by 63/2002)" +yucs-29-97+)))

(defun yugoslavia-holidays-calendar ()
  "YUCS holidays: the statute rules."
  (make-instance 'yugoslavia-holidays-calendar))

(defun yucs-confidence (year)
  "YUCS confidence: :SECONDARY for every covered year (the working week is
not confirmed), else NIL."
  (and (<= 1973 year 2003) :secondary))

(defun yucs-provisional-year-p (year)
  (declare (ignore year))
  nil)

;;; --- Serbia and Montenegro (CSXX) --------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +csxx-43-2001+
    "Zakon o državnim i drugim praznicima u Republici Srbiji (Sl. glasnik RS 43/2001) čl. 1-3 — http://demo.paragraf.rs/demo/combined/Old/t/t2007_11/t11_0071.htm"))

(define-calendar serbia-and-montenegro-holidays-calendar
    (:register "CSXX" :constructor serbia-and-montenegro-holidays-calendar :coverage (2003 . 2006))
  ;; State Union of Serbia and Montenegro (Državna zajednica Srbija i Crna
  ;; Gora), 2003-02-04 to 2006-06-03: the union law (SRJ 29/97, 63/2002)
  ;; plus Serbia's law (RS 43/2001). Montenegro's own days (13 July; 13-14
  ;; July from 2004) and its non-observance of 27 April are out of scope; so
  ;; is UNMIK Kosovo. Continued by RS (legal successor, 2006-06-05) and ME;
  ;; no automatic chaining. 2003 before 4 February is YUCS (same law); 2006
  ;; after 3 June is RS (same laws until 101/2007). Working days left out:
  ;; 9 May (union), 27 January and 28 June (RS 43/2001 čl. 5); the religious
  ;; days of čl. 4 are per employee. Weekend not confirmed: :SECONDARY.
  (:fixed "Nova godina / Нова година (New Year's Day)" 1 1
   :observed :yu-srj-29-97-art-2 :authority #.+yucs-29-97+)
  (:fixed "Nova godina / Нова година (New Year's Day, second day)" 1 2
   :observed :yu-srj-29-97-art-2 :authority #.+yucs-29-97+)
  (:fixed "Božić / Божић (Orthodox Christmas)" 1 7 :authority #.(format nil "~a čl. 2 t. 1 (no substitute)" +csxx-43-2001+))
  (:fixed "Sretenje - Dan državnosti Srbije / Сретење - Дан државности Србије (Statehood Day of Serbia)" 2 15
   :observed :rs-43-2001-art-3 :authority #.(format nil "~a čl. 1, čl. 3 st. 4" +csxx-43-2001+))
  (:easter "Veliki petak / Велики петак (Orthodox Good Friday)" -2 :orthodox t
   :authority #.(format nil "~a čl. 2 t. 2 (no substitute)" +csxx-43-2001+))
  (:easter "Velika subota / Велика субота (Orthodox Holy Saturday)" -1 :orthodox t
   :authority #.(format nil "~a čl. 2 t. 2" +csxx-43-2001+))
  (:easter "Vaskrs / Васкрс (Orthodox Easter Sunday)" 0 :orthodox t
   :authority #.(format nil "~a čl. 2 t. 2" +csxx-43-2001+))
  (:easter "Drugi dan Vaskrsa / Други дан Васкрса (Orthodox Easter Monday)" 1 :orthodox t
   :authority #.(format nil "~a čl. 2 t. 2" +csxx-43-2001+))
  (:fixed "Dan Savezne Republike Jugoslavije / Дан Савезне Републике Југославије (FRY Day; not kept in Montenegro)" 4 27
   :observed :yu-srj-29-97-art-2 :authority #.+yucs-29-97+)
  (:fixed "Praznik rada / Празник рада (Labour Day)" 5 1
   :observed :yu-srj-29-97-art-2 :authority #.+yucs-29-97+)
  (:fixed "Praznik rada / Празник рада (Labour Day, second day)" 5 2
   :observed :yu-srj-29-97-art-2 :authority #.+yucs-29-97+))

(defun serbia-and-montenegro-holidays-calendar ()
  "CSXX holidays: the statute rules (union and Serbia)."
  (make-instance 'serbia-and-montenegro-holidays-calendar))

(defun csxx-confidence (year)
  "CSXX confidence: :SECONDARY for every covered year (the working week is
not confirmed; Montenegro left out), else NIL."
  (and (<= 2003 year 2006) :secondary))

(defun csxx-provisional-year-p (year)
  (declare (ignore year))
  nil)

;;; --- Netherlands Antilles (ANHH) ---------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +anhh-1954+
    "Landsbesluit P.B. 1954 no. 92 art. 1 (met de Zondag gelijkgestelde dagen, in force 1954-10-01) — https://archive.org/stream/KB-DIG-PB-1954-001575003/MMKB10_001575003_pdf_djvu.txt")
  (defparameter +anhh-2000+
    "Arbeidsregeling 2000 (P.B. 2000 no. 67, in force 2000-08-01 per a secondary source) art. 23 lid 1 — https://lokaleregelgeving.overheid.nl/CVDR10375/1")
  (defparameter +anhh-labour-1958+
    "Landsbesluit h.a.m. 3 April 1958 (P.B. number not found), reported in Amigoe di Curaçao 1958-04-11 — https://resolver.kb.nl/resolve?urn=KBDDD02:000211341:mpeg21:a0041:ocr")
  (defparameter +anhh-1977-33+
    "Landsbesluit 1 februari 1977 (P.B. 1977 no. 33) art. 2: Whit Monday dropped from 1978 (newspaper reports) — https://resolver.kb.nl/resolve?urn=ddd:010639081:mpeg21:a0085:ocr")
  (defparameter +anhh-kingdom-1956+
    "Koninkrijksdag 15 December: 1956 government decision (Amigoe di Curaçao 1956-12-11; act not found); replaced by island days, landsbesluit December 1984 — https://resolver.kb.nl/resolve?urn=ddd:010988354:mpeg21:a0013:ocr")
  (defparameter +anhh-2008-50+
    "Landsverordening 3 juni 2008 (P.B. 2008 no. 50, in force 2008-07-05), Arbeidsregeling 2000 art. 23 lid 1 sub j — https://lokaleregelgeving.overheid.nl/CVDR10375/1?&show-wti=true"))

(defun anhh-queens-day (year)
  "30 April, the official birthday, unless a Sunday: then a government
decision set the day (decree rows, or no date where none was found)."
  (let ((d (make-date year 4 30)))
    (and (/= 7 (date-day-of-week d)) d)))

(define-calendar netherlands-antilles-holidays-calendar
    (:register "ANHH" :constructor netherlands-antilles-holidays-calendar :coverage (1955 . 2010))
  ;; Netherlands Antilles (Nederlandse Antillen), 1955 to 2010-10-09.
  ;; Continued by CW and SX (countries) and BQ (Caribbean Netherlands) from
  ;; 2010-10-10, and by AW from 1986; no automatic chaining. Private-sector
  ;; days (Arbeidsregeling 1952 + P.B. 1954 no. 92; Arbeidsregeling 2000
  ;; art. 23). Island days (Curaçao 2 July from 1984, Bonaire 6 September,
  ;; Sint Maarten 11 November, Sint Eustatius 16 November, Saba first Friday
  ;; of December, Aruba 18 March 1985) and Carnival Monday (the day after
  ;; each island's parade, 1977-2010) differ per island: left out. No
  ;; substitute day except Labour Day (:an-pb-1954-92-art-1-2, from 1977).
  (:fixed "Nieuwjaarsdag (New Year's Day)" 1 1 :authority #.(format nil "~a; ~a sub a" +anhh-1954+ +anhh-2000+))
  (:easter "Goede Vrijdag (Good Friday)" -2 :authority #.(format nil "~a; ~a sub c" +anhh-1954+ +anhh-2000+))
  (:easter "Eerste Paasdag (Easter Sunday)" 0 :from 2001 :authority #.(format nil "~a sub d" +anhh-2000+))
  (:easter "Tweede Paasdag (Easter Monday)" 1 :authority #.(format nil "~a; ~a sub d" +anhh-1954+ +anhh-2000+))
  (:computed "Koninginnedag (Queen's Day)" #'anhh-queens-day
   :authority #.(format nil "~a; ~a sub h (30 April on a Sunday: decree rows)" +anhh-1954+ +anhh-2000+))
  (:fixed "Dag van de Arbeid (Labour Day)" 5 1 :from 1958
   :observed :an-pb-1954-92-art-1-2 :observed-from 1977
   :authority #.(format nil "~a; ~a sub i, lid 2" +anhh-labour-1958+ +anhh-2000+))
  (:easter "Hemelvaartsdag (Ascension Day)" 39 :authority #.(format nil "~a; ~a sub e" +anhh-1954+ +anhh-2000+))
  (:easter "Pinksterzondag (Whit Sunday)" 49 :from 2001 :authority #.(format nil "~a sub f" +anhh-2000+))
  (:easter "Tweede Pinksterdag (Whit Monday)" 50 :to 1977 :authority #.(format nil "~a; ~a" +anhh-1954+ +anhh-1977-33+))
  (:fixed "Koninkrijksdag (Kingdom Day)" 12 15 :from 1956 :to 1983 :authority #.+anhh-kingdom-1956+)
  (:fixed "Koninkrijksdag / Dia di Reino (Kingdom Day)" 12 15 :from 2008 :authority #.+anhh-2008-50+)
  (:fixed "Eerste Kerstdag (Christmas Day)" 12 25 :authority #.(format nil "~a; ~a sub g" +anhh-1954+ +anhh-2000+))
  (:fixed "Tweede Kerstdag (Boxing Day)" 12 26 :authority #.(format nil "~a; ~a sub g" +anhh-1954+ +anhh-2000+)))

(defparameter +anhh-years+
  ;; 1955-1984: Kingdom Day's act not found, Labour Day's (1958) seen only in
  ;; a newspaper, Labour Day on a Sunday before 1977 unknown (1960). 1984:
  ;; 15 December dropped on Curaçao only. 1989, 1995: decree rows secondary.
  ;; 2006: Queen's Day (30 April on a Sunday) not found.
  '((1955 1984 :secondary) (1985 1988 :primary) (1989 1989 :secondary)
    (1990 1994 :primary) (1995 1995 :secondary) (1996 2005 :primary)
    (2006 2006 :secondary) (2007 2010 :primary)))

(defun netherlands-antilles-holidays-calendar (&key year)
  "ANHH holidays: the statute rules and the decree rows of
data/anhh/proclaimed.sexp (every year's, or only YEAR's)."
  (make-proclaimed-calendar 'netherlands-antilles-holidays-calendar
                            "anhh/proclaimed.sexp" :year year))

(defun anhh-confidence (year)
  (and (<= 1955 year 2010)
       (proclaimed-confidence "anhh/proclaimed.sexp" year +anhh-years+)))

(defun anhh-provisional-year-p (year)
  (declare (ignore year))
  nil)

;;; --- Democratic Republic of Viet-Nam (VDVN) ----------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +vdvn-22c-1946+
    "Sắc lệnh số 22c NV/CC ngày 18/02/1946, Bảng kê những ngày nghỉ Tết, Kỷ niệm lịch sử và Lễ tôn giáo (public offices close) — https://vanban.chinhphu.vn/default.aspx?pageid=27160&docid=5820 ; table: https://datafiles.chinhphu.vn/cpp/files/vbpq/2006/07/5843_sl22ctn.rtf")
  (defparameter +vdvn-028-1959+
    "Nghị định số 028-TTg (in force 1959-02-12; text not read), as restated by Thông tư 05-LĐ/TT ngày 06/05/1971 Mục II.1 — https://caselaw.vn/van-ban-phap-luat/275426-thong-tu-so-05-ld-tt-ngay-06-05-1971-huong-dan-ve-che-do-nghi-ngoi-cua-cong-nhan-vien-chuc-van-ban-het-hieu-luc"))

(defun vdvn-lunar (month day)
  "A COMPUTE function: the dates of lunar MONTH/DAY (Vietnamese lunar
calendar, +VIETNAM-LUNISOLAR-ZONE+) that fall in the Gregorian year asked;
a 12th-month day can fall twice in one year (lunar years Y-1 and Y)."
  (lambda (year)
    (loop for ly in (list (1- year) year)
          for d = (chinese-lunar-date ly month day :zone +vietnam-lunisolar-zone+)
          when (and d (= year (date-year d))) collect d)))

(defun vdvn-tet-1946 (year)
  "22c NV/CC: Tết four days, the day before Tết and lunar 1/1-1/3."
  (let ((tet (chinese-new-year-date year :zone +vietnam-lunisolar-zone+)))
    (loop for i from -1 to 2 collect (+ tet i))))

(defun vdvn-tet-1959 (year)
  "028-TTg: Tết lunar 1/1 and 1/2. The half day on the last day of the lunar
year is not a holiday here (no half-day mechanism)."
  (let ((tet (chinese-new-year-date year :zone +vietnam-lunisolar-zone+)))
    (list tet (+ tet 1))))

(define-calendar viet-nam-democratic-republic-holidays-calendar
    (:register "VDVN" :constructor viet-nam-democratic-republic-holidays-calendar
     :coverage ((1946 . 1946) (1959 . 1976)))
  ;; Democratic Republic of Viet-Nam (Việt Nam Dân chủ Cộng hòa), 1946 and
  ;; 1959-1976; 1947-1958 not covered (changes after 1946 not searched).
  ;; Continued by VN from 1976-07-02 (same 028-TTg list); no automatic
  ;; chaining. Lunar dates at +VIETNAM-LUNISOLAR-ZONE+ (UTC+8 to 1967, UTC+7
  ;; from 1968, the DRVN change). 1946: the 22c list (18 days); the days
  ;; before 18 February 1946 (1 January, Tết 1-4 February, 10 January) predate
  ;; it. Hai Bà Trưng (2nd lunar month, day missing in the table) left out.
  ;; From 12 February 1959: the 028-TTg list (7.5 days; the Tết half day left
  ;; out). No substitute day (TT 14-TT/LB 1959; TT 05-LĐ/TT 1971 Mục II.2).
  (:fixed "Tết Dương lịch (New Year's Day)" 1 1
   :authority #.(format nil "~a; ~a" +vdvn-22c-1946+ +vdvn-028-1959+))
  (:computed "Tết Nguyên đán (Lunar New Year)" #'vdvn-tet-1946 :to (1959 2 11) :authority #.+vdvn-22c-1946+)
  (:computed "Tết Nguyên đán (Lunar New Year)" #'vdvn-tet-1959 :from 1960 :authority #.+vdvn-028-1959+)
  (:computed "Giỗ Tổ Hùng Vương (Hùng Kings)" (vdvn-lunar 3 10) :to (1959 2 11) :authority #.+vdvn-22c-1946+)
  (:computed "Lễ Đức Phật Thích Ca giáng sinh (Buddha's Birthday)" (vdvn-lunar 4 8)
   :authority #.(format nil "~a; ~a" +vdvn-22c-1946+ +vdvn-028-1959+))
  (:fixed "Lễ Lao động (Labour Day)" 5 1
   :authority #.(format nil "~a; Sắc lệnh số 56 ngày 29/04/1946; ~a" +vdvn-22c-1946+ +vdvn-028-1959+))
  (:computed "Trung nguyên (Ullambana)" (vdvn-lunar 7 15) :to (1959 2 11) :authority #.+vdvn-22c-1946+)
  ;; The table gives 22/7 lunar; Lê Lợi's anniversary is often given as 22/8
  ;; (scan not seen).
  (:computed "Lê Thái Tổ" (vdvn-lunar 7 22) :to (1959 2 11) :authority #.+vdvn-22c-1946+)
  (:computed "Trần Hưng Đạo" (vdvn-lunar 8 20) :to (1959 2 11) :authority #.+vdvn-22c-1946+)
  (:fixed "Việt Nam độc lập / Ngày Quốc khánh (Independence Day)" 9 2
   :authority #.(format nil "~a; ~a" +vdvn-22c-1946+ +vdvn-028-1959+))
  (:computed "Quang Trung" (vdvn-lunar 9 29) :to (1959 2 11) :authority #.+vdvn-22c-1946+)
  (:computed "Lễ Đức Phật thành đạo (Buddha's Enlightenment)" (vdvn-lunar 12 8) :to (1959 2 11) :authority #.+vdvn-22c-1946+)
  (:easter "Lễ Phục sinh, ngày thứ hai (Easter Monday)" 1 :to (1959 2 11) :authority #.+vdvn-22c-1946+)
  (:fixed "Lễ các Thánh (All Saints' Day)" 11 1 :to (1959 2 11) :authority #.+vdvn-22c-1946+)
  (:fixed "Thiên Chúa giáng sinh (Christmas Day)" 12 25
   :authority #.(format nil "~a; ~a" +vdvn-22c-1946+ +vdvn-028-1959+)))

(defun viet-nam-democratic-republic-holidays-calendar ()
  "VDVN holidays: the statute rules."
  (make-instance 'viet-nam-democratic-republic-holidays-calendar))

(defun vdvn-confidence (year)
  "VDVN confidence: 1946 and 1959-1970 :SECONDARY (1946: the decree dates
from 18 February, the week before 1955 not verified; 1959-1970: 028-TTg
not read, its list known from the 1971 circular), 1971-1976 :PRIMARY."
  (cond ((or (= year 1946) (<= 1959 year 1970)) :secondary)
        ((<= 1971 year 1976) :primary)))

(defun vdvn-provisional-year-p (year)
  (declare (ignore year))
  nil)

;;; --- Byelorussian SSR (BYAA) -------------------------------------------------
;;; The BSSR followed USSR law on holidays: no republic-level day off before
;;; 1991 was found. BYAA is the USSR calendar's rules inside the BSSR's years.
;;; An alias would answer for every year, so this is a thin subclass with its
;;; own coverage and week. Coverage starts in 1948: the USSR calendar keeps
;;; 1 January before 1948 and lacks 9 May 1945-1947 (Ukazy of 8.5.1945 and
;;; 23.12.1947), so 1945-1947 are left out until #282 is fixed.

(defclass byelorussian-ssr-holidays-calendar (ussr-holidays-calendar) ()
  (:default-initargs
   :name "BYELORUSSIAN-SSR-HOLIDAYS-CALENDAR"
   :coverage '(1948 . 1991)
   :weekend-days (country-weekend-days "BYAA"))
  (:documentation "Byelorussian SSR (Беларуская ССР / Белорусская ССР), 1948-1991:
the USSR calendar's holidays (union Ukazy), the BSSR week. Continued by BY
from 1991-09-19 (Law No. 1085-XII renamed the republic); no automatic
chaining. Open: the KZoT BSSR 1972 holiday article; 1990-1991 republic acts
(Christmas 7 January / 25 December, 27 July)."))

(defun byelorussian-ssr-holidays-calendar ()
  "BYAA holidays: the USSR rules inside the BSSR's coverage."
  (make-instance 'byelorussian-ssr-holidays-calendar))

(register-calendar-constructor "BYAA" 'byelorussian-ssr-holidays-calendar)

(defun byaa-confidence (year)
  "BYAA confidence: :SECONDARY for every covered year (no republic act read;
the week rests on union acts not fetched), else NIL."
  (and (<= 1948 year 1991) :secondary))

(defun byaa-provisional-year-p (year)
  (declare (ignore year))
  nil)

;;; --- Old alpha-2 codes -------------------------------------------------------
;;; The four-letter code is canonical. The old alpha-2 code is an alias only
;;; where it is not a current code: DD (GDR), YU (Yugoslavia), AN
;;; (Netherlands Antilles), VD (DR Viet-Nam). CS named both Czechoslovakia and
;;; Serbia and Montenegro, so it is never an alias.

(register-calendar-alias "DD" "DDDE" :renamed '(1990 10 3)
                         :note "German Democratic Republic, ended 3 October 1990 (accession to DE); ISO 3166-1 DD withdrawn")

(register-calendar-alias "YU" "YUCS" :renamed '(2003 2 4)
                         :note "Yugoslavia (SFRJ, then SRJ), became Serbia and Montenegro (CSXX) on 4 February 2003; ISO 3166-1 YU withdrawn")

(register-calendar-alias "AN" "ANHH" :renamed '(2010 10 10)
                         :note "Netherlands Antilles, dissolved 10 October 2010 (CW, SX, BQ); ISO 3166-1 AN withdrawn")

(register-calendar-alias "VD" "VDVN" :renamed '(1976 7 2)
                         :note "Democratic Republic of Viet-Nam, unified as VN on 2 July 1976; ISO 3166-1 VD withdrawn")
