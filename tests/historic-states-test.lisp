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
                                      ("DDDE" german-democratic-republic-holidays-calendar (1952 . 1990)))
        do (let ((cal (find-calendar code)))
             (ok (typep cal type) code)
             (ok (eq :normative (calendar-provenance cal)))
             (ok (equal coverage (calendar-coverage cal)) (format nil "~a coverage" code))))
  (ok (null (calendar-alias-target "CS")) "CS is no alias")
  (ok (equal "DDDE" (calendar-alias-target "DD")) "DD names the GDR"))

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
  (%hist-uncovered "CSHH" 1946 10 28)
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
                                 (list "DDDE" #'german-democratic-republic-holidays-calendar))
        do (let* ((cal (find-calendar code))
                  (cov (calendar-coverage cal))
                  (bad (loop for year from (car cov) to (cdr cov)
                             for diff = (%year-disagreements cal (funcall ctor :year year) year)
                             when diff collect (cons year diff))))
             (ok (null bad) (format nil "~a registered vs :year: ~s" code (subseq bad 0 (min 3 (length bad))))))))
