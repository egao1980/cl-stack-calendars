(in-package #:cl-stack-calendars/tests)

;;;; Former states (#166, src/starter-historic.lisp): registered under their
;;;; ISO 3166-3 codes only (no country index entry, as USSR). Almost no
;;;; contemporaneous official calendar was found, so most years have statute
;;;; spot tests at each era boundary and a check of every decree row; gold
;;;; only where the research recorded an official list with dates.

(defun %hist-spot (code expectations)
  "EXPECTATIONS: ((Y M D KIND WHY) …), KIND :holiday, :free (not a holiday,
not a business day: a weekend day), :work (a business day) or :not (not a
holiday)."
  (let ((cal (find-calendar code)))
    (loop for (y m d kind why) in expectations
          for date = (make-date y m d)
          do (ok (ecase kind
                   (:holiday (and (holiday-p cal date) t))
                   (:not (not (holiday-p cal date)))
                   (:work (business-day-p cal date))
                   (:free (and (not (holiday-p cal date)) (not (business-day-p cal date)))))
                 (format nil "~a ~4,'0d-~2,'0d-~2,'0d ~(~a~): ~a" code y m d kind why)))))

(defun %hist-uncovered (code y m d)
  "Y-M-D is outside CODE's coverage: HOLIDAY-P, BUSINESS-DAY-P and
HOLIDAYS-BETWEEN signal CALENDAR-OUT-OF-RANGE with the coverage, CONTINUE
answers NIL."
  (let* ((cal (find-calendar code))
         (date (make-date y m d))
         (c (%uncovered-signals-p cal y m d)))
    (ok c (format nil "~a ~d signals calendar-out-of-range" code y))
    (when c
      (ok (equal (calendar-coverage cal) (calendar-out-of-range-coverage c))))
    (ok (signals (business-day-p cal date) 'calendar-out-of-range))
    (ok (signals (holidays-between cal date (+ date 3)) 'calendar-out-of-range))
    (ok (null (handler-bind ((calendar-out-of-range #'continue))
                (holiday-p cal date))))))

(defun %hist-rows-hold (code path constructor)
  "Every row of PATH holds in the registered calendar and in the :YEAR one:
:holidays rows are holidays, :working rows business days, :suppressed rows
no holidays."
  (let ((bad '()))
    (dolist (row (proclaimed-rows path))
      (let* ((date (proclaimed-row-date row))
             (year (date-year date)))
        (dolist (cal (list (find-calendar code) (funcall constructor :year year)))
          (unless (ecase (proclaimed-row-kind row)
                    (:holidays (holiday-p cal date))
                    (:working (business-day-p cal date))
                    (:suppressed (not (holiday-p cal date))))
            (push (list (proclaimed-row-kind row) (cl-stack-calendars::date-iso-string date)) bad)))))
    (ok (null bad) (format nil "~a: every decree row holds (~d wrong: ~s)"
                           code (length bad) (subseq bad 0 (min 5 (length bad)))))))

(defun %hist-gold (code constructor)
  (let ((gold (%caribbean-gold (format nil "~(~a~)-holiday-gold.sexp" code))))
    (if (null gold)
        (skip (format nil "~a: no official list with dates" code))
        (progn
          (ok (string= code (getf gold :country)))
          (ok (every (lambda (s) (getf s :uri)) (getf gold :sources)))
          (%report-holiday-gold code (%holiday-gold-mismatches gold (constantly (find-calendar code))))
          (%report-holiday-gold (format nil "~a :year" code)
                                (%holiday-gold-mismatches gold (lambda (y) (funcall constructor :year y))))))))

(deftest historic-registration
  "Each former state answers under its four-letter code, with normative
provenance and its own coverage; CS (Czechoslovakia and Serbia and
Montenegro) is no alias."
  (loop for (code type coverage) in '(("CSHH" czechoslovakia-holidays-calendar (1947 . 1992))
                                      ("DDDE" german-democratic-republic-holidays-calendar (1952 . 1990))
                                      ("YUCS" yugoslavia-holidays-calendar (1973 . 2003))
                                      ("CSXX" serbia-and-montenegro-holidays-calendar (2003 . 2006))
                                      ("ANHH" netherlands-antilles-holidays-calendar (1955 . 2010))
                                      ("VDVN" viet-nam-democratic-republic-holidays-calendar ((1946 . 1946) (1959 . 1976)))
                                      ("BYAA" byelorussian-ssr-holidays-calendar (1945 . 1991)))
        do (let ((cal (find-calendar code)))
             (ok (typep cal type) code)
             (ok (eq :normative (calendar-provenance cal)))
             (ok (equal coverage (calendar-coverage cal)) (format nil "~a coverage" code))))
  (ok (null (calendar-alias-target "CS")) "CS is no alias")
  (ok (equal "DDDE" (calendar-alias-target "DD")) "DD names the GDR")
  (ok (equal "YUCS" (calendar-alias-target "YU")) "YU names Yugoslavia")
  (ok (equal "ANHH" (calendar-alias-target "AN")) "AN names the Netherlands Antilles")
  (ok (equal "VDVN" (calendar-alias-target "VD")) "VD names the DR Viet-Nam"))

;;; --- Czechoslovakia ------------------------------------------------------------

(deftest cshh-statute-spot-dates
  (%hist-spot "CSHH"
              '((1947 1 1 :holiday "248/1946 s. 1: the first covered day")
                (1947 1 6 :work "Epiphany: s. 3(3), a working day on a weekday")
                (1947 4 7 :work "Easter Monday 1947: not in the original 248/1946")
                (1947 6 5 :holiday "Corpus Christi 1947: s. 1 day of rest")
                (1948 5 27 :work "Corpus Christi 1948: suspended by 78/1948")
                (1948 5 17 :holiday "Whit Monday from 78/1948")
                (1949 4 18 :holiday "Easter Monday from 1949 (78/1948)")
                (1951 11 1 :holiday "All Saints' Day, last year of 248/1946")
                (1952 11 1 :work "All Saints' Day: not in 93/1951")
                (1951 5 9 :work "9 May a working day before 1952 (tisk 587)")
                (1952 5 9 :holiday "93/1951 s. 1: state holiday")
                (1952 7 5 :not "Cyril and Methodius: a memorial (working) day 1952-1989")
                (1953 2 25 :work "Victorious February: a significant working day")
                (1956 10 6 :work "six-day week: Saturday a working day")
                (1966 10 8 :work "1966-1968: Saturdays per organisation, modelled as working")
                (1968 9 28 :work "the last Saturday before the five-day week (63/1968 point 35)")
                (1968 10 5 :free "five-day week from 1968-09-29")
                (1974 10 28 :holiday "Nationalisation Day, last year as a day of rest")
                (1975 10 28 :work "28 October a working day from 56/1975")
                (1988 10 28 :holiday "141/1988: state holiday from 1988-09-21")
                (1989 12 24 :free "Christmas Eve 1989: a Sunday; a day of rest only from 1990")
                (1990 5 9 :holiday "167/1990: Liberation Day kept")
                (1990 7 5 :holiday "167/1990: Cyril and Methodius a state holiday")
                (1990 12 24 :holiday "167/1990: Christmas Eve a day of rest")
                (1991 5 9 :holiday "9 May 1991 before 218/1991 (in force 1991-05-31)")
                (1992 5 8 :holiday "218/1991: 8 May")
                (1992 5 11 :work "an ordinary Monday")
                (1992 12 31 :work "the last covered day")
                (1969 8 29 :work "29 August (Slovak state holiday 1969-1974) is Slovakia only")
                ;; Decree rows.
                (1962 4 30 :holiday "vyhl. 2/1962: bridge day off")
                (1962 4 29 :work "vyhl. 2/1962: Sunday made a working day")
                (1963 5 11 :holiday "vyhl. 95/1962: Saturday off")
                (1970 10 28 :not "vyhl. 24/1970: 28 October moved")
                (1970 10 30 :holiday "vyhl. 24/1970: to Friday 30 October")
                (1971 10 29 :holiday "vyhl. 106/1970: 28 October moved to Friday 29 October")
                (1972 8 28 :work "vyhl. 133/1971 (Slovakia only): left out")
                (1985 5 4 :work "vyhl. 84/1985: Saturday made a working day")
                (1990 12 29 :work "vyhl. 84/1985: the last decree row")))
  (ok (eq :primary (cshh-confidence 1947)))
  (ok (eq :secondary (cshh-confidence 1955)) "Úřední list moves not searched")
  (ok (eq :primary (cshh-confidence 1962)))
  (ok (eq :secondary (cshh-confidence 1967)) "free Saturdays per organisation")
  (ok (eq :primary (cshh-confidence 1992)))
  (%hist-uncovered "CSHH" 1946 10 27)
  (%hist-uncovered "CSHH" 1993 1 1))

(deftest cshh-decree-rows-hold
  (%hist-rows-hold "CSHH" "cshh/proclaimed.sexp" #'czechoslovakia-holidays-calendar))

(deftest cshh-earliest-year
  "1947: the engine (Easter, weekday facts, the Sunday-only era) that far back."
  (let ((cal (find-calendar "CSHH")))
    (ok (equal '("1947-01-01" "1947-05-01" "1947-06-05" "1947-07-05" "1947-07-06"
                 "1947-08-15" "1947-10-28" "1947-11-01" "1947-12-25" "1947-12-26")
               (mapcar (lambda (h) (cl-stack-calendars::date-iso-string (holiday-observance-date h)))
                       (holidays-between cal (make-date 1947 1 1) (make-date 1947 12 31)))))
    (ok (business-day-p cal (make-date 1947 1 4)) "Saturday a working day")
    (ok (not (business-day-p cal (make-date 1947 1 5))) "Sunday")
    (ok (equal '(7) (weekend-days-on cal (make-date 1947 6 1))))))

;;; --- German Democratic Republic -------------------------------------------------

(deftest ddde-statute-spot-dates
  (%hist-spot "DDDE"
              '((1952 1 1 :holiday "Neujahr, the first covered day")
                (1952 11 19 :holiday "Bußtag (1952 VO Nr. 9), the Wednesday before 23 November")
                (1952 10 31 :not "Reformationstag: regional, left out")
                (1955 5 9 :work "the day after Tag der Befreiung")
                (1955 5 8 :holiday "Tag der Befreiung (Gesetz 1950)")
                (1966 4 2 :work "six-day week: the last Saturday before 9 April 1966")
                (1966 4 9 :free "VO 22.12.1965: the first uniform free Saturday")
                (1966 4 16 :work "every second Saturday worked")
                (1966 4 23 :free "every second Saturday free")
                (1966 11 16 :holiday "Bußtag 1966, the last one")
                (1967 3 27 :holiday "Ostermontag 1967, before 28.8.1967")
                (1967 5 8 :holiday "8 May 1967 before the Gesetz of 26.5.1967 (bpb: to 1966; :secondary)")
                (1967 8 19 :work "the last worked Saturday of the alternate scheme")
                (1967 8 26 :free "a free Saturday of the alternate scheme")
                (1967 9 2 :free "continuous five-day week from 28.8.1967")
                (1967 11 22 :not "Bußtag 1967 after 28.8.1967: a working day")
                (1968 4 15 :work "Ostermontag an ordinary working day from 1968")
                (1968 4 20 :work "VO 1967 §7(1)(b): Saturday after Easter week")
                (1968 6 8 :work "VO 1967 §7(1)(c): Saturday of Whit week")
                (1968 5 8 :work "Tag der Befreiung worked (VO 1967 §7(2)(a))")
                (1977 6 4 :work "Whit-week Saturday 1977, the last applied")
                (1978 4 1 :free "1978: the Easter-week Saturday rule not applied (unknown)")
                (1985 5 8 :holiday "Beschluß 15.1.1985: 40th anniversary")
                (1989 10 7 :holiday "Tag der Republik 1989 on a Saturday")
                (1989 10 9 :work "no substitute day (VO 1967 §7(1)(d))")
                (1988 10 7 :holiday "Tag der Republik")
                (1990 4 16 :holiday "Ostermontag restored (VO 8.3.1990)")
                (1990 5 24 :holiday "Himmelfahrt restored (VO 16.5.1990)")
                (1990 6 14 :work "Fronleichnam 1990: regional, left out")
                (1990 10 1 :work "1 October 1990, a GDR working day")))
  (ok (eq :secondary (ddde-confidence 1952)) "1952 VO in-force date not read")
  (ok (eq :primary (ddde-confidence 1960)))
  (ok (eq :secondary (ddde-confidence 1967)))
  (ok (eq :secondary (ddde-confidence 1978)))
  (ok (eq :secondary (ddde-confidence 1985)) "the 8 May 1985 row")
  (ok (eq :primary (ddde-confidence 1990)))
  (%hist-uncovered "DDDE" 1951 5 8)
  (%hist-uncovered "DDDE" 1991 1 1))

(deftest ddde-decree-rows-hold
  (%hist-rows-hold "DDDE" "ddde/proclaimed.sexp" #'german-democratic-republic-holidays-calendar))

(deftest ddde-statute-working-saturdays
  "VO 22.12.1965 and VO 3.5.1967 §7(1)(b), (c): 36 alternate Saturdays and
20 Easter / Whit Saturdays, each a Saturday with its act."
  (let ((all (gdr-statute-working-saturdays)))
    (ok (= 56 (length all)))
    (ok (every (lambda (w) (= 6 (date-day-of-week (calendar-working-day-date w)))) all))
    (ok (every #'cl-stack-calendars::calendar-working-day-authority all))
    (ok (= 2 (length (gdr-statute-working-saturdays 1975))))))

(deftest ddde-gold
  (%hist-gold "DDDE" #'german-democratic-republic-holidays-calendar))

(deftest ddde-earliest-year
  (let ((cal (find-calendar "DDDE")))
    (ok (equal '("1952-01-01" "1952-04-11" "1952-04-13" "1952-04-14" "1952-05-01" "1952-05-08"
                 "1952-05-22" "1952-06-01" "1952-06-02" "1952-10-07" "1952-11-19" "1952-12-25" "1952-12-26")
               (mapcar (lambda (h) (cl-stack-calendars::date-iso-string (holiday-observance-date h)))
                       (holidays-between cal (make-date 1952 1 1) (make-date 1952 12 31)))))
    (ok (business-day-p cal (make-date 1952 1 5)) "Saturday a working day")))

(deftest historic-registered-carries-every-year
  "The registered calendar and the :YEAR calendar agree on every covered day
(the shared sweep in registry-data-years-test.lisp starts in 1990)."
  (loop for (code ctor) in (list (list "CSHH" #'czechoslovakia-holidays-calendar)
                                 (list "DDDE" #'german-democratic-republic-holidays-calendar)
                                 (list "ANHH" #'netherlands-antilles-holidays-calendar))
        do (let* ((cal (find-calendar code))
                  (cov (calendar-coverage cal))
                  (bad (loop for year from (car cov) to (cdr cov)
                             for diff = (%year-disagreements cal (funcall ctor :year year) year)
                             when diff collect (cons year diff))))
             (ok (null bad) (format nil "~a registered vs :year: ~s" code (subseq bad 0 (min 3 (length bad))))))))

;;; --- Yugoslavia ----------------------------------------------------------------

(deftest yucs-statute-spot-dates
  "Sl. list SFRJ 6/73 and SRJ 29/97 (63/2002): days, eras and the Sunday
rules. No official list was found: statute spot tests only."
  (%hist-spot "YUCS"
              '((1973 1 1 :holiday "New Year 1973 (6/73 list; 18/55 not read)")
                (1977 1 2 :holiday "New Year second day on a Sunday")
                (1977 1 3 :holiday "6/73 čl. 2: first working day after the two days")
                (1977 5 3 :holiday "6/73 čl. 2: 1 May on a Sunday")
                (1978 1 3 :holiday "6/73 čl. 2: 1 January on a Sunday, 2 January Monday, so 3 January")
                (1979 5 9 :not "9 May a working day (6/73 čl. 3)")
                (1982 7 4 :holiday "4 July on a Sunday")
                (1982 7 5 :work "4 July: no substitute under 6/73")
                (1984 11 29 :holiday "Republic Day")
                (1984 11 30 :holiday "Republic Day second day")
                (1986 1 4 :work "Saturday a working day (Sunday-only week, secondary)")
                (1997 7 4 :holiday "last Fighters' Day (29/97 in force 1997-07-05)")
                (1998 7 4 :not "Fighters' Day dropped")
                (1997 4 27 :not "FRY Day first kept in 1998")
                (1998 4 27 :holiday "FRY Day (29/97)")
                (2000 1 3 :holiday "29/97 čl. 2: 2 January on a Sunday")
                (2001 11 29 :holiday "Republic Day 2001")
                (2002 11 29 :not "Republic Day removed by 63/2002 (in force 2002-11-26)")
                (2003 1 2 :holiday "New Year 2003, last covered year")))
  (ok (eq :secondary (yucs-confidence 1980)) "weekend not confirmed: secondary")
  (ok (null (yucs-confidence 1972)))
  (%hist-uncovered "YUCS" 1972 5 1)
  (%hist-uncovered "YUCS" 2004 1 1))

(deftest yucs-earliest-year
  (let ((cal (find-calendar "YUCS")))
    (ok (equal '("1973-01-01" "1973-01-02" "1973-05-01" "1973-05-02" "1973-07-04" "1973-11-29" "1973-11-30")
               (mapcar (lambda (h) (cl-stack-calendars::date-iso-string (holiday-observance-date h)))
                       (holidays-between cal (make-date 1973 1 1) (make-date 1973 12 31)))))))

;;; --- Serbia and Montenegro -----------------------------------------------------

(deftest csxx-statute-spot-dates
  "Union law SRJ 29/97 (63/2002) and Serbia's 43/2001. 3 May 2004 is the
Serbian government notice of 2004-04-19 (srbija.gov.rs), given by the rule."
  (%hist-spot "CSXX"
              '((2003 1 7 :holiday "Orthodox Christmas (RS 43/2001 čl. 2)")
                (2003 2 15 :holiday "Sretenje on a Saturday")
                (2003 2 17 :work "Sretenje on a Saturday: no substitute")
                (2003 4 28 :holiday "Orthodox Easter Monday")
                (2003 4 29 :holiday "27 April on Easter Sunday: first working day after (29/97 čl. 2; practice not confirmed)")
                (2004 2 16 :holiday "Sretenje on a Sunday: the next day (43/2001 čl. 3 st. 4)")
                (2004 4 9 :holiday "Orthodox Good Friday")
                (2004 4 12 :holiday "Orthodox Easter Monday")
                (2004 5 3 :holiday "2 May on a Sunday: notice 2004-04-19")
                (2004 5 9 :not "Victory Day a working day")
                (2005 1 3 :holiday "2 January on a Sunday")
                (2005 6 28 :not "Vidovdan a working day")
                (2006 1 3 :holiday "1 January on a Sunday: 2 January taken, so 3 January (practice not confirmed)")
                (2006 1 27 :not "Saint Sava a working day")))
  (ok (eq :secondary (csxx-confidence 2004)))
  (%hist-uncovered "CSXX" 2002 1 1)
  (%hist-uncovered "CSXX" 2007 1 1))

(deftest csxx-earliest-year
  (let ((cal (find-calendar "CSXX")))
    (ok (equal '("2003-01-01" "2003-01-02" "2003-01-07" "2003-02-15" "2003-04-25" "2003-04-26"
                 "2003-04-27" "2003-04-28" "2003-04-29" "2003-05-01" "2003-05-02")
               (mapcar (lambda (h) (cl-stack-calendars::date-iso-string (holiday-observance-date h)))
                       (holidays-between cal (make-date 2003 1 1) (make-date 2003 12 31)))))))

;;; --- Netherlands Antilles ------------------------------------------------------

(deftest anhh-statute-spot-dates
  "P.B. 1954 no. 92 and its amendments, Arbeidsregeling 2000 art. 23, and
the decree rows. The 1994 ministerial notice (a partial list, Amigoe
1994-04-29) is checked here: its two dates are not a whole year's gold."
  (%hist-spot "ANHH"
              '((1955 5 30 :holiday "Whit Monday (P.B. 1954 no. 92)")
                (1955 5 1 :not "Labour Day only from 1958")
                (1956 12 15 :holiday "Kingdom Day from 1956")
                (1957 12 16 :work "Kingdom Day on a Sunday 1957: no business substitute")
                (1958 5 1 :holiday "first Labour Day")
                (1958 5 3 :work "Saturday a working day")
                (1960 5 2 :work "Labour Day on a Sunday before 1977: no rule (secondary)")
                (1977 5 2 :holiday "1 May on a Sunday: RVD notice 1977-04-15, art. 1 lid 2")
                (1977 5 30 :holiday "last Whit Monday (P.B. 1977 no. 33)")
                (1978 5 15 :not "Whit Monday dropped from 1978")
                (1978 5 2 :holiday "1 May was Queen's Day: Labour Day on 2 May")
                (1983 5 2 :holiday "1 May on a Sunday")
                (1983 12 15 :holiday "last Kingdom Day of the first era")
                (1985 12 16 :work "15 December replaced by island days")
                (1988 5 2 :holiday "1 May on a Sunday (Curaçao notice)")
                (1989 4 29 :holiday "Queen's Day on Saturday 29 April (row)")
                (1989 5 1 :holiday "Labour Day stayed Monday 1 May")
                (1994 4 30 :holiday "1994 notice: Queen's Day on a Saturday")
                (1994 5 2 :holiday "1994 notice: Labour Day on Monday 2 May")
                (1994 5 1 :free "Sunday")
                (2006 4 30 :free "30 April on a Sunday: Queen's Day not found")
                (2008 12 15 :holiday "Kingdom Day again (P.B. 2008 no. 50)")
                (2010 3 1 :work "Carnival Monday left out (per island)")))
  (ok (eq :secondary (anhh-confidence 1960)))
  (ok (eq :primary (anhh-confidence 1990)))
  (ok (eq :secondary (anhh-confidence 2006)))
  (%hist-uncovered "ANHH" 1954 12 29)
  (%hist-uncovered "ANHH" 2011 1 1))

(deftest anhh-decree-rows-hold
  (%hist-rows-hold "ANHH" "anhh/proclaimed.sexp" #'netherlands-antilles-holidays-calendar))

(deftest anhh-earliest-year
  (let ((cal (find-calendar "ANHH")))
    (ok (equal '("1955-01-01" "1955-04-08" "1955-04-11" "1955-04-30" "1955-05-19" "1955-05-30"
                 "1955-12-25" "1955-12-26" "1955-12-29")
               (mapcar (lambda (h) (cl-stack-calendars::date-iso-string (holiday-observance-date h)))
                       (holidays-between cal (make-date 1955 1 1) (make-date 1955 12 31)))))))

;;; --- Democratic Republic of Viet-Nam -------------------------------------------

(deftest vdvn-statute-spot-dates
  "Sắc lệnh 22c NV/CC (1946) and Nghị định 028-TTg (from 1959-02-12, via
TT 05-LĐ/TT 1971). Lunar dates at +VIETNAM-LUNISOLAR-ZONE+."
  (%hist-spot "VDVN"
              '((1946 2 1 :holiday "22c: the day before Tết")
                (1946 2 4 :holiday "22c: Tết third day")
                (1946 4 22 :holiday "22c: Easter Monday")
                (1946 11 1 :holiday "22c: All Saints")
                (1946 12 30 :holiday "22c: Buddha's Enlightenment, lunar 8/12")
                (1946 1 5 :work "Saturday a working day")
                (1959 2 10 :holiday "Tết 1959 before 028-TTg: 22c's four days")
                (1959 4 18 :not "Hùng Kings dropped by 028-TTg")
                (1959 11 1 :not "All Saints dropped")
                (1960 1 27 :not "the Tết half day is not a holiday")
                (1960 1 28 :holiday "028-TTg: Tết lunar 1/1")
                (1960 1 29 :holiday "028-TTg: Tết lunar 1/2")
                (1960 1 30 :work "Tết lunar 1/3 a working day from 1960")
                (1968 1 29 :holiday "Tết 1968 at UTC+7 (one day before the UTC+8 date)")
                (1972 5 1 :holiday "Labour Day")
                (1973 9 2 :holiday "National Day on a Sunday")
                (1973 9 3 :work "no substitute (TT 05-LĐ/TT 1971 Mục II.2)")
                (1976 12 25 :holiday "Christmas, last covered year")))
  (ok (eq :secondary (vdvn-confidence 1946)))
  (ok (eq :primary (vdvn-confidence 1975)))
  (%hist-uncovered "VDVN" 1945 9 2)
  (%hist-uncovered "VDVN" 1945 12 3)
  (%hist-uncovered "VDVN" 1950 9 2)
  (%hist-uncovered "VDVN" 1977 1 1))

(deftest vdvn-earliest-year
  (let ((cal (find-calendar "VDVN")))
    (ok (equal '("1946-01-01" "1946-01-10" "1946-02-01" "1946-02-02" "1946-02-03" "1946-02-04"
                 "1946-04-11" "1946-04-22" "1946-05-01" "1946-05-08" "1946-08-11" "1946-08-18"
                 "1946-09-02" "1946-09-15" "1946-10-23" "1946-11-01" "1946-12-25" "1946-12-30")
               (mapcar (lambda (h) (cl-stack-calendars::date-iso-string (holiday-observance-date h)))
                       (holidays-between cal (make-date 1946 1 1) (make-date 1946 12 31)))))))

;;; --- Byelorussian SSR ----------------------------------------------------------

(deftest byaa-follows-ussr
  "BYAA answers the USSR rules inside 1945-1991, with the BSSR week."
  (let ((byaa (find-calendar "BYAA"))
        (ussr (find-calendar "USSR")))
    (ok (typep byaa 'ussr-holidays-calendar))
    (loop for year in '(1945 1946 1948 1965 1966 1977 1980 1991)
          do (ok (equal (mapcar (lambda (h) (cl-stack-calendars::date-iso-string (holiday-observance-date h)))
                                (holidays-between byaa (make-date year 1 1) (make-date year 12 31)))
                        (mapcar (lambda (h) (cl-stack-calendars::date-iso-string (holiday-observance-date h)))
                                (holidays-between ussr (make-date year 1 1) (make-date year 12 31))))
                 (format nil "BYAA ~d = USSR" year))))
  (%hist-spot "BYAA"
              '((1946 1 1 :work "1 January a working day before 1948 (#282)")
                (1946 5 9 :holiday "9 May non-working 1945-1947 (Ukaz 08.05.1945)")
                (1948 1 1 :holiday "New Year non-working from 1948 (Ukaz 23.12.1947)")
                (1950 5 9 :not "9 May a working day 1948-1964")
                (1950 1 7 :work "six-day week: Saturday worked (secondary)")
                (1966 5 9 :holiday "9 May again non-working (Ukaz 26.04.1965)")
                (1975 1 4 :free "five-day week from 1967 (secondary)")
                (1991 3 8 :holiday "8 March")))
  (ok (eq :secondary (byaa-confidence 1980)))
  (%hist-uncovered "BYAA" 1944 12 31)
  (%hist-uncovered "BYAA" 1992 1 1))
