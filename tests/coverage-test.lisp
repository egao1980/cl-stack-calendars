(in-package #:cl-stack-calendars/tests)

;;;; Corpus coverage: out-of-range queries and stubs signal (#32).

(deftest corpus-out-of-range-signals
  ;; FR: a corpus code ("DE" defers to its starter since #24).
  (let ((fr (country-calendar "FR")))
    (ok (equal '(2000 . 2040) (calendar-coverage fr)))
    (ok (holiday-p fr (make-date 2024 7 14)))
    (ok (signals (holiday-p fr (make-date 1999 12 25)) 'calendar-out-of-range))
    (ok (signals (holiday-p fr (make-date 2041 7 14)) 'calendar-out-of-range))
    (ok (signals (business-days-between fr (make-date 2040 12 1) (make-date 2041 2 1))
          'calendar-out-of-range))))

(deftest corpus-out-of-range-restarts
  (let ((fr (country-calendar "FR")))
    (ok (null (handler-bind ((calendar-out-of-range #'continue))
                (holiday-p fr (make-date 2041 7 14)))))
    (ok (eq :assumed (handler-bind ((calendar-out-of-range
                                      (lambda (c) (use-value :assumed c))))
                       (holiday-p fr (make-date 2041 7 14)))))
    (handler-case (holiday-p fr (make-date 1999 12 25))
      (calendar-out-of-range (c)
        (ok (eq fr (calendar-out-of-range-calendar c)))
        (ok (equal '(2000 . 2040) (calendar-out-of-range-coverage c)))))))

(deftest corpus-non-strict-keeps-silent-nil
  (let ((fr (country-calendar "FR" :strict nil)))
    (ng (holiday-p fr (make-date 2041 7 14)))
    (ok (holiday-p fr (make-date 2024 7 14)))))

(deftest corpus-stub-signals
  (let ((ps (country-calendar "PS")))
    (ok (country-calendar-stub-p ps))
    (ok (eq :none (calendar-coverage ps)))
    (ok (signals (holiday-p ps (make-date 2024 1 1)) 'calendar-out-of-range))
    (ng (country-calendar-stub-p (country-calendar "DE")))
    (ng (find-calendar "PS" :errorp nil) "no inferred starter for a stub")))

(deftest corpus-inferred-starter-stays-in-its-window
  (let ((ad (make-corpus-inferred-calendar "AD")))
    (ok (equal '(2000 . 2040) (calendar-coverage ad)))
    (ok (holidays-between ad (make-date 2024 1 1) (make-date 2024 12 31)))
    (ok (signals (holiday-p ad (make-date 1950 1 1)) 'calendar-out-of-range))
    (ok (signals (holiday-p ad (make-date 2090 1 1)) 'calendar-out-of-range))
    (ok (every (lambda (r) (search "Corpus-derived, not normative"
                                   (princ-to-string
                                    (cl-stack-calendars::holiday-rule-authority r))))
               (calendar-rules ad)))))

(deftest normative-starters-are-unbounded
  (ok (null (calendar-coverage (find-calendar "USFED"))))
  (ok (null (calendar-coverage (find-calendar "JP")))))

(deftest business-day-p-checks-coverage-on-weekends
  "#283: BUSINESS-DAY-P signals CALENDAR-OUT-OF-RANGE on every uncovered day,
weekend days included, as HOLIDAY-P does; CONTINUE leaves the weekend test."
  (flet ((signals-p (cal y m d)
           (signals (business-day-p cal (make-date y m d)) 'calendar-out-of-range)))
    (ok (signals-p (find-calendar "VDVN") 1945 9 2) "VDVN rule calendar, Sunday")
    (ok (signals-p (find-calendar "CSHH") 1946 10 27) "CSHH rule calendar, Sunday")
    (ok (signals-p (find-calendar "VDVN") 1945 12 3) "VDVN rule calendar, Monday")
    (ok (signals-p (country-calendar "WS") 2007 6 2) "WS normative, empty corpus, Saturday")
    (ok (signals-p (country-calendar "FR") 2041 7 13) "FR corpus calendar, Saturday")
    (ok (signals-p (make-corpus-inferred-calendar "AD") 1950 1 1) "AD inferred starter, Sunday")
    (ok (signals-p (find-calendar "XICE") 1995 1 1) "XICE exchange, base outside coverage, Sunday")
    (ok (signals-p (make-composite-calendar
                    (list (find-calendar "VDVN") (find-calendar "USFED"))
                    :weekend-days '(7))
                   1945 9 2)
        "composite with a weekend override, Sunday"))
  (flet ((continued (y m d)
           (handler-bind ((calendar-out-of-range #'continue))
             (business-day-p (find-calendar "VDVN") (make-date y m d)))))
    (ng (continued 1945 9 2) "CONTINUE: Sunday stays a weekend day")
    (ok (continued 1945 12 3) "CONTINUE: Monday is a business day"))
  (ng (business-day-p (country-calendar "FR" :strict nil) (make-date 2041 7 13))
      ":strict nil: no signal"))
