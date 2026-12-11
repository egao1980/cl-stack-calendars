(in-package #:cl-stack-calendars/tests)

;;;; #166, Africa batch: each calendar against the official lists
;;;; (data/tests/<cc>-holiday-gold.sexp) and statute spot dates at each era
;;;; boundary. DEFINE-CARIBBEAN-GOLD-TESTS and %SPOT come from
;;;; caribbean-holiday-gold-test.lisp, %CORPUS-ANSWERS-P from
;;;; pacific-holiday-gold-test.lisp.

;;; --- Mauritius ---------------------------------------------------------------------

(define-caribbean-gold-tests "MU" mauritius-holidays-calendar)

(deftest mu-statute-spot-dates
  (%spot "MU" '((2026 2 1 t "Abolition of Slavery and Thaipoosam Cavadee on a Sunday")
                (2026 2 2 nil "no Sunday rule before 2026-08-13")
                (2026 11 9 t "s. 3(3): Divali Sunday 8 November -> Monday")
                (2027 9 6 t "s. 3(3): Ganesh Chaturthi Sunday 5 September -> Monday")
                (2027 1 2 t "New Year (second day) on a Saturday stays, no Monday")
                (2027 1 4 nil "no Saturday rule")
                (2016 8 15 t "s. 3(3) 2016: Assumption")
                (2016 11 1 nil "All Saints alternates from 2016")
                (2017 11 1 t "All Saints in odd years")
                (2015 11 1 t "All Saints every year to 2015")
                (2026 9 15 t "GN 611 of 2026 moved Ganesh Chaturthi")
                (2026 9 16 nil "the date GN 611 replaced")
                (2019 7 29 t "Proclamation No. 27 of 2019 (s. 7)")))
  (ok (eq :primary (mu-confidence 2020)))
  (let ((row (find "Eid-Ul-Fitr" (proclaimed-rows "mu/proclaimed.sexp" 2024)
                   :key #'proclaimed-row-name :test #'string=)))
    (ok row "the 2024 notice has Eid-Ul-Fitr")
    (ok (eq :provisional (proclaimed-row-confidence row))
        "the notice's Eid date is provisional"))
  (ok (%corpus-answers-p "MU" 2014 11 1) "before 2015 the corpus answers")
  (ok (%corpus-answers-p "MU" 2028 11 1) "after 2027 the corpus answers"))

;;; --- Namibia -----------------------------------------------------------------------

(define-caribbean-gold-tests "NA" namibia-holidays-calendar)

(deftest na-statute-spot-dates
  ;; No official yearly list was found; Act 26 of 1990 and the proclamations.
  (%spot "NA" '((2017 1 2 t "s. 1(2): New Year's Day Sunday -> Monday also")
                (2017 1 1 t "the Sunday stays")
                (2022 12 27 nil "Christmas Sunday: Monday 26 is Family Day, no further day")
                (2021 12 27 t "s. 1(2): Family Day Sunday -> Monday")
                (2025 5 5 t "s. 1(2): Cassinga Day Sunday -> Monday")
                (2023 12 11 t "s. 1(2): 10 December Sunday -> Monday")
                (2025 5 28 t "Genocide Remembrance Day from 2025 (Proc. 19/2024)")
                (2024 5 28 nil "not before 2025")
                (2028 5 29 nil "a s. 1(3) day: no s. 1(2) Monday (open question)")
                (2028 5 26 nil "Ascension on Africa Day: no extra day")
                (2024 2 25 t "Proclamation No. 7 of 2024: burial of Dr Geingob")
                (2024 2 26 nil "no Monday for a proclaimed Sunday")
                (2024 11 27 t "Proclamation No. 29 of 2024: general election")
                (2000 1 3 t "Proclamation No. 36 of 1999: Y2K")
                (2025 4 20 nil "Easter Sunday is not scheduled")))
  (ok (eq :primary (na-confidence 2010)))
  (let ((e (first (explain-holiday (find-calendar "NA") (make-date 2017 1 2)))))
    (ok (find-if (lambda (a) (search "s. 1(2)" a)) (holiday-explanation-authorities e))
        "the Monday cites s. 1(2)"))
  (ok (signals (holiday-p (find-calendar "NA") (make-date 1999 3 21)) (quote calendar-out-of-range))
      "before 2000 nothing answers (the corpus starts in 2000 too)"))

;;; --- Saint Helena ------------------------------------------------------------------

(define-caribbean-gold-tests "SH" saint-helena-holidays-calendar)

(deftest sh-statute-spot-dates
  (%spot "SH" '((2021 12 28 t "s. 2(2): Christmas Saturday -> Tuesday")
                (2021 12 25 nil "the lists print only the Tuesday")
                (2022 12 27 t "s. 2(2): Christmas Sunday -> Tuesday")
                (2022 5 20 t "s. 2(3) proclamation: the Friday before")
                (2022 5 21 nil "St Helena Day Saturday replaced")
                (2026 12 28 t "s. 2(3) proclamation: Boxing Day Saturday -> Monday")
                (2023 11 17 t "s. 5(2) direction: King's Birthday 2023")
                (2023 6 19 nil "no June King's Birthday found")
                (2033 11 18 t "Friday following Remembrance Day (11 November a Friday)")
                (2025 1 1 nil "New Year: government holiday only")
                (2025 6 9 nil "Whit Monday: government holiday only")))
  (ok (eq :secondary (sh-confidence 2023)) "no list for 2023")
  (ok (sh-provisional-year-p 2028) "s. 2(3) proclamations not known after 2027")
  (ok (%corpus-answers-p "SH" 2018 5 21) "2016-2019 stay on the corpus")
  (ok (%corpus-answers-p "SH" 2014 5 21) "before 2015 the corpus answers"))

;;; --- Gabon -------------------------------------------------------------------------

(define-caribbean-gold-tests "GA" gabon-holidays-calendar)

(deftest ga-statute-spot-dates
  (%spot "GA" '((2022 12 25 t "Noël on a Sunday (communiqué)")
                (2022 12 26 nil "no substitute (art. 2, art. 4)")
                (2021 8 17 t "17 August, the second day (Décret 715/1992)")
                (2022 7 9 t "Aïd el-Kébir communiqué")
                (2023 4 17 nil "17 April: férié, chômé et récupérable, left out")
                (2024 11 16 t "referendum day communiqué")
                (2024 11 15 nil "eve: récupérable, left out")
                (2025 9 27 t "legislative and local elections communiqué")
                (2023 5 18 t "Ascension (communiqué)")
                (2016 5 5 nil "no Ascension in the 2016 ministry list")))
  (ok (eq :primary (ga-confidence 2022)))
  (ok (eq :provisional (ga-confidence 2023)) "no Aïd el-Fitr communiqué found")
  (ok (ga-provisional-year-p 2027))
  (ok (%corpus-answers-p "GA" 2015 8 16) "before 2016 the corpus answers"))

;;; --- Botswana ----------------------------------------------------------------------

(define-caribbean-gold-tests "BW" botswana-holidays-calendar)

(deftest bw-statute-spot-dates
  (%spot "BW" '((2023 1 3 t "proviso (ii): 2 January on a Monday -> Tuesday")
                (2022 1 3 t "proviso (i): 2 January Sunday -> Monday")
                (2017 10 2 t "provisos (i), (iii): Botswana Day Saturday, 1 October Sunday -> Monday")
                (2017 10 3 nil "no third day")
                (2018 10 2 t "proviso (ii): 1 October on a Monday -> Tuesday")
                (2022 12 27 t "proviso (ii): Boxing Day on a Monday -> Tuesday")
                (2021 12 27 t "proviso (i): Boxing Day Sunday -> Monday")
                (2020 12 28 nil "no Saturday rule (gov.bw 2020)")
                (2024 10 31 t "s. 3 declaration: general election")
                (2025 9 29 t "G.N. No. 564 of 2025")))
  (ok (eq :primary (bw-confidence 2020)))
  (ok (eq :secondary (bw-confidence 2024)) "amendments after 2006 unknown")
  (ok (%corpus-answers-p "BW" 2005 9 30) "before 2007 the corpus answers"))

;;; --- Mauritania --------------------------------------------------------------------

(define-caribbean-gold-tests "MR" mauritania-holidays-calendar)

(deftest mr-statute-spot-dates
  ;; No official list; Loi 92.018 and the decrees announced by AMI.
  (%spot "MR" '((2024 4 11 t "decree: compensated day after Aïd el-Fitr")
                (2024 6 17 t "Aïd el-Adha 1445 as the decree implies")
                (2024 6 16 nil "the tabular date; the decree wins")
                (2024 11 29 t "decree: Friday after Fête nationale")
                (2026 1 2 t "decree: Friday after New Year")
                (2025 5 25 t "Africa Day on a Sunday")
                (2025 5 26 nil "no substitute in the law")))
  (ok (eq :provisional (mr-confidence 2010)) "Islamic days estimated")
  (ok (eq :provisional (mr-confidence 2025)) "1 Muharram and Mawlid estimated"))

;;; --- Equatorial Guinea -------------------------------------------------------------

(define-caribbean-gold-tests "GQ" equatorial-guinea-holidays-calendar)

(deftest gq-statute-spot-dates
  (%spot "GQ" '((2024 12 9 t "art. 4: Inmaculada Concepción Sunday -> the next working day")
                (2024 8 5 nil "Saturday 3 August: Saturday not read as inhábil")
                (2015 3 8 t "Día de la Mujer (2015 calendar)")
                (2014 3 8 nil "before the first calendar seen")
                (2024 5 30 t "Corpus Christi, Easter + 60")))
  (ok (eq :primary (gq-confidence 2007)))
  (ok (eq :secondary (gq-confidence 2020)) "Orden Ministerial days from press reprints")
  (ok (%corpus-answers-p "GQ" 2006 6 5) "before 2007 the corpus answers"))

;;; --- São Tomé and Príncipe ---------------------------------------------------------

(define-caribbean-gold-tests "ST" sao-tome-and-principe-holidays-calendar)

(deftest st-statute-spot-dates
  (%spot "ST" '((2020 7 13 t "art. 185.º n.º 2: Sunday 12 July -> Monday (STP-Press 2020-07-09)")
                (2020 7 12 nil "the Sunday transita")
                (2021 12 24 t "art. 185.º n.º 2: Saturday 25 December -> Friday")
                (2021 12 25 nil "the Saturday is antecipado")
                (2019 2 3 t "before 2019-07-10: no weekend rule")
                (2019 2 4 nil "no Monday before the Code")
                (2026 2 18 t "Quarta-Feira de Cinzas, Lei of 29 Dec 2025 art. 2.º")
                (2026 8 15 nil "Príncipe day: regional")
                (2025 1 4 nil "Dia do Rei Amador on a Saturday -> Friday 3 January")
                (2025 1 3 t "art. 185.º n.º 2")))
  (ok (eq :primary (st-confidence 2022)))
  (ok (eq :secondary (st-confidence 2026)) "the 2025 law's text was not found")
  (ok (%corpus-answers-p "ST" 2018 7 12) "before 2019 the corpus answers"))

;;; --- Burundi -----------------------------------------------------------------------

(define-caribbean-gold-tests "BI" burundi-holidays-calendar)

(deftest bi-statute-spot-dates
  (%spot "BI" '((2021 6 8 t "Décret 100/150 art. 1(6), in force 7 June 2021")
                (2022 5 1 t "Labour Day on a Sunday")
                (2022 5 2 nil "art. 4 is conditional: no automatic Monday")
                (2023 10 21 t "Ndadaye commemoration")))
  (ok (eq :provisional (bi-confidence 2023)) "Eids estimated")
  (ok (%corpus-answers-p "BI" 2020 6 8) "before 2021 the corpus answers"))

;;; --- Guinea-Bissau -----------------------------------------------------------------

(define-caribbean-gold-tests "GW" guinea-bissau-holidays-calendar)

(deftest gw-statute-spot-dates
  (%spot "GW" '((2025 6 7 t "Tabaski, feriado nacional on the Saturday")
                (2025 6 6 nil "Friday: dispensa de serviço only")
                (2026 3 20 t "Korité communiqué")
                (2023 1 23 t "Código art. 141.º (Decreto 1/2023 drops it: conflict)")
                (2023 11 14 nil "no source for 14 November")
                (2025 4 18 nil "Good Friday is optional (art. 143.º)")
                (2024 9 24 t "Independence Day")))
  (ok (eq :secondary (gw-confidence 2025)))
  (ok (gw-provisional-year-p 2027))
  (ok (%corpus-answers-p "GW" 2021 1 23) "before 2022 the corpus answers"))

;;; --- Comoros -----------------------------------------------------------------------

(define-caribbean-gold-tests "KM" comoros-holidays-calendar)

(deftest km-statute-spot-dates
  (%spot "KM" '((2026 2 17 t "Réconciliation nationale, Décret 25-147 art. 1(2)")
                (2026 7 7 t "lendemain de l'Indépendance")
                (2026 1 2 t "Décret 25-154: bridge Friday")
                (2026 3 18 nil "Cheikh Al Maarouf dropped by Décret 25-147")
                (2028 11 13 nil "12 November on a Sunday: no substitute")))
  (ok (eq :provisional (km-confidence 2026)) "Islamic days estimated")
  (ok (%corpus-answers-p "KM" 2025 3 18) "before 2026 the corpus answers"))

;;; --- Eritrea -----------------------------------------------------------------------

(defun %er-citations (date)
  (loop for e in (explain-holiday (country-calendar "ER") date)
        append (holiday-explanation-authorities e)))

(deftest er-attested-facts
  ;; #249: no rules, no estimates; each attested fact cites its report.
  (let ((cal (country-calendar "ER"))
        (facts (country-attested-facts "ER")))
    (ok (typep cal 'attested-country-calendar))
    (ok (eq :attested (calendar-provenance (find-calendar "ER"))))
    (ok (not (member "ER" (normative-calendar-codes) :test #'string=)) "not normative")
    (ok (not (assoc "ER" cl-stack-calendars::*country-calendar-normative* :test #'string=)))
    (ok (null (find-symbol "ER-CONFIDENCE" '#:cl-stack-calendars)) "no confidence function")
    (ok (= 33 (length facts)) (format nil "~d facts" (length facts)))
    (dolist (f facts)
      (let* ((d (attested-fact-date f))
             (es (explain-holiday cal d)))
        (ok (holiday-p cal d) (format nil "~a ~a" (suite-date-iso d) (attested-fact-name f)))
        (ok (find-if (lambda (e)
                       (and (eq :listed (holiday-explanation-status e))
                            (equal (attested-fact-name f) (holiday-explanation-name e))
                            (search (attested-fact-uri f) (first (holiday-explanation-authorities e)))))
                     es)
            (format nil "~a explains with its report" (suite-date-iso d)))))))

(deftest er-corpus-days-answer-as-corpus
  (let ((cal (country-calendar "ER")))
    (dolist (ymd '((2024 2 10) (2024 5 1) (2024 12 25) (2024 9 12) (2025 9 4) (2009 9 11)))
      (let ((d (apply #'make-date ymd)))
        (ok (holiday-p cal d) (format nil "~a corpus day" (suite-date-iso d)))
        (ok (every (lambda (a) (search "date-holidays corpus, not normative" a)) (%er-citations d))
            (format nil "~a explains as corpus" (suite-date-iso d)))))
    (ok (signals (holiday-p cal (make-date 1999 1 1)) 'calendar-out-of-range))))

(deftest er-contradicted-corpus-rows
  ;; The report wins for its year; the corpus row stays in other years.
  (let ((cal (country-calendar "ER")))
    (dolist (case '(((2011 8 30) (2011 8 31) (2016 7 6) "Eid al-Fitr")
                    ((2015 9 23) (2015 9 24) (2016 9 11) "Eid al-Adha")
                    ((2024 1 19) (2024 1 20) (2025 1 19) "Timket")))
      (destructuring-bind (corpus attested other label) case
        (let ((c (apply #'make-date corpus)) (a (apply #'make-date attested))
              (o (apply #'make-date other)))
          (ng (holiday-p cal c) (format nil "~a corpus ~a suppressed" label (suite-date-iso c)))
          (ok (holiday-p cal a) (format nil "~a report ~a" label (suite-date-iso a)))
          (ok (holiday-p cal o) (format nil "~a corpus ~a kept" label (suite-date-iso o)))
          (let ((e (first (explain-holiday cal c))))
            (ok (eq :suppressed (holiday-explanation-status e)))
            (ok (find-if (lambda (s) (search "attested, not normative" s))
                         (holiday-explanation-authorities e))
                "cites the fact that overrules it")
            (ok (member :listed-days (holiday-explanation-modules e)))))))))

(deftest er-no-rule-or-estimate
  ;; Every ER row 2010-2040 is a corpus row or an attested fact.
  (let ((cal (country-calendar "ER")))
    (loop for y from 2010 to 2040
          for kinds = (remove-duplicates
                       (mapcar #'cl-stack-calendars/logic::list-row-kind
                               (cl-stack-calendars/logic::list-year-rows cal y)))
          do (ok (subsetp kinds '(:corpus :attested)) (format nil "~d kinds ~s" y kinds)))
    (dolist (o (holidays-between cal (make-date 2024 1 1) (make-date 2024 12 31)))
      (dolist (e (explain-holiday cal (holiday-observance-date o)))
        (ok (eq :listed (holiday-explanation-status e)))
        (ok (every (lambda (a) (or (search "date-holidays corpus, not normative" a)
                                   (search "attested, not normative" a)))
                   (holiday-explanation-authorities e)))))))

;;; --- The Gambia --------------------------------------------------------------------

(define-caribbean-gold-tests "GM" gambia-holidays-calendar)

(deftest gm-spot-dates
  ;; Office of the President releases.
  (%spot "GM" '((2021 8 16 t "Assumption on a Sunday: Monday declared")
                (2022 7 11 t "Tobaski: only Monday 11 July declared")
                (2022 7 12 nil "no second Tobaski day in 2022")
                (2024 2 19 t "Independence Day on a Sunday: Monday declared")
                (2025 3 31 t "Koriteh: Monday 31 March declared")
                (2025 3 30 nil "the Sunday was not declared")
                (2025 7 22 nil "22 July no longer a holiday")
                (2026 8 26 t "Maulid: the day after 12 Rabi' al-awwal")
                (2023 12 26 t "Boxing Day")))
  (ok (eq :primary (gm-confidence 2025)))
  (ok (eq :provisional (gm-confidence 2023)) "estimated Islamic days")
  (ok (%corpus-answers-p "GM" 2019 7 22) "before 2020 the corpus answers")
  (ok (%corpus-answers-p "GM" 2027 2 18) "after 2026 the corpus answers"))

;;; --- Eswatini ----------------------------------------------------------------------

(define-caribbean-gold-tests "SZ" eswatini-holidays-calendar)

(deftest sz-statute-spot-dates
  (%spot "SZ" '((2022 12 27 t "s. 2(b): Boxing Day on a Monday gives Tuesday")
                (2021 12 27 t "s. 2(a): Boxing Day on a Sunday gives Monday")
                (2021 4 19 t "King's Birthday")
                (2020 4 20 t "s. 2(a): King's Birthday on a Sunday")
                (2024 12 28 nil "no fixed Incwala")
                (2024 9 2 nil "no fixed Umhlanga")
                (2024 6 10 nil "no Commonwealth Day")))
  (ok (eq :secondary (sz-confidence 2024))))
