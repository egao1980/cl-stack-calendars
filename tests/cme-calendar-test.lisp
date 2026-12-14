(in-package #:cl-stack-calendars/tests)

;;;; CME Group (#48): product groups, no-settlement Globex holidays, and every
;;;; day of CME's own 2009-2022 Globex holiday schedules
;;;; (data/tests/exchanges/CME-notices.sexp, extracted from the schedules;
;;;; each row cites its Wayback copy).

(defparameter *cme-group-exchanges*
  '((:equity "XCME" nil) (:interest-rate "XCME" :interest-rate) (:fx "XCME" :fx)
    (:energy "XNYM" nil) (:metals "XCEC" nil) (:grains "XCBT" nil))
  "Schedule group → (MIC PRODUCT-GROUP) whose model the row is checked on.")

(defun load-cme-notices ()
  (read-data-form (data-path "tests/exchanges/CME-notices.sexp")))

(defun %cme-row-exchange (row)
  (destructuring-bind (mic group) (cdr (assoc (getf row :group) *cme-group-exchanges*))
    (find-exchange mic :product-group group)))

(defun %cme-row-problem (row)
  "NIL when the model agrees with schedule ROW, else a short description.
A :HALT row checks the missing settlement and the trade date the schedule
gives: the next trade date for a Globex holiday halt, the day itself for an
abbreviated session traded for that day but not settled (Good Friday 2021
equities, an :UNSETTLED row; #147)."
  (let* ((ex (%cme-row-exchange row))
         (date (apply #'make-date (getf row :date)))
         (segs (exchange-sessions-for-date ex date))
         (status (getf row :status))
         (close (and segs (%hm (exchange-session-spec-close (car (last segs))))))
         (open (and segs (%hm (exchange-session-spec-open (first segs)))))
         (settles (exchange-settlement-day-p ex date))
         (trade-date (exchange-trade-date ex date))
         (row-trade-date (getf row :trade-date)))
    (flet ((want (test what) (unless test (return-from %cme-row-problem what))))
      (case status
        (:closed (want (null segs) "trades"))
        (t
         (want segs "closed")
         (when (getf row :time) (want (equal close (getf row :time)) (format nil "close ~a" close)))
         (when (getf row :open) (want (equal open (getf row :open)) (format nil "open ~a" open)))
         (if (eq status :halt)
             (progn (want (not settles) "settles")
               (when row-trade-date
                 (want (equal (%date-key trade-date) row-trade-date)
                       (format nil "trade date ~a" (%date-key trade-date)))))
             (want settles "no settlement"))))
      nil)))

(deftest cme-schedules-day-by-day
  "Every row of CME's Globex holiday schedules 2009-2022 (status, close, open,
settlement and trade date per product group)."
  (let* ((rows (load-cme-notices))
         (bad (loop for row in rows
                    for problem = (%cme-row-problem row)
                    when problem collect (list row problem))))
    (ok (> (length rows) 2000) "schedule rows loaded")
    (loop for (row problem) in bad
          repeat 15
          do (ok nil (format nil "~a ~(~a~) ~(~a~) ~a: ~a" (getf row :date) (getf row :group)
                             (getf row :status) (getf row :time) problem)))
    (ok (null bad) (format nil "~d of ~d schedule rows differ" (length bad) (length rows)))))

(deftest cme-product-groups
  "Product groups of the CME family MICs (EXCHANGE-PRODUCT-GROUPS, :PRODUCT-GROUP)."
  (ok (equal (exchange-product-groups "XCME") '(:equity :interest-rate :fx)))
  (ok (equal (exchange-product-groups "XCBT") '(:grains :interest-rate :equity)))
  (ok (equal (exchange-product-groups "XNYM") '(:energy)))
  (ok (null (exchange-product-groups "XNYS")) "a MIC with one schedule has no groups")
  (ok (eq (exchange-hours-product-group (find-exchange "XCBT")) :grains))
  (ok (eq (exchange-hours-product-group (find-exchange "XCME" :product-group :fx)) :fx))
  (ok (string= (exchange-hours-calendar-name (find-exchange "XCBT" :product-group :interest-rate))
               "CME-INTEREST-RATE"))
  (ok (signals (find-exchange "XNYM" :product-group :equity) 'exchange-product-group-not-found))
  (ok (eq (exchange-hours-product-group
           (handler-bind ((exchange-product-group-not-found
                            (lambda (c) (declare (ignore c)) (invoke-restart 'use-value nil))))
             (find-exchange "XNYM" :product-group :equity)))
          :energy)
      "USE-VALUE NIL falls back to the headline group")
  ;; The same EXCHANGE answers for another group through :PRODUCT-GROUP.
  (let ((ex (find-exchange "XCBT"))
        (mlk (make-date 2024 1 15)))
    (ng (exchange-trading-day-p ex mlk) "grains closed on MLK Day")
    (ok (exchange-trading-day-p ex mlk :product-group :interest-rate))
    (ok (equal (%hm (exchange-early-close ex mlk :product-group :interest-rate)) '(12 0)))))

(deftest cme-no-settlement-holidays
  "Globex trades on a no-settlement holiday, halts early, and its trades are
for the next trade date; full closures have no session."
  (let ((xcme (find-exchange "XCME"))
        (mlk (make-date 2024 1 15)))
    (ok (exchange-trading-day-p xcme mlk))
    (ok (exchange-no-settlement-p xcme mlk))
    (ng (exchange-settlement-day-p xcme mlk))
    (ok (= (exchange-trade-date xcme mlk) (make-date 2024 1 16)))
    (ok (= (exchange-trade-date xcme (make-date 2024 1 16)) (make-date 2024 1 16)))
    (ok (null (exchange-trade-date xcme (make-date 2024 1 13))) "Saturday: no trading")
    (ok (equal (%hm (exchange-early-close xcme mlk)) '(12 0)))
    (ng (exchange-trading-day-p xcme (make-date 2024 12 25)) "Christmas closed")
    (ng (exchange-trading-day-p xcme (make-date 2024 3 29)) "Good Friday 2024 closed")
    ;; Good Friday with the employment report: equity trades without a
    ;; settlement, interest-rate products settle (CME Clearing 2021 advisory).
    (ok (exchange-trading-day-p xcme (make-date 2021 4 2)))
    (ng (exchange-settlement-day-p xcme (make-date 2021 4 2)))
    (ok (exchange-settlement-day-p xcme (make-date 2021 4 2) :product-group :interest-rate))
    (ok (equal (%hm (exchange-early-close xcme (make-date 2021 4 2) :product-group :fx)) '(10 15))))
  ;; Energy halts at 13:30 on the 2022 holidays; FX trades to its 16:00 close.
  (ok (equal (%hm (exchange-early-close (find-exchange "XNYM") (make-date 2022 7 4))) '(13 30)))
  (ok (null (exchange-early-close (find-exchange "XCME") (make-date 2022 7 4) :product-group :fx)))
  (ng (exchange-settlement-day-p (find-exchange "XCME") (make-date 2022 7 4) :product-group :fx))
  ;; Grains: closed on Thanksgiving, the Friday opens 08:30 with no night session.
  (ok (equal (%session-hms "XCBT" (make-date 2022 11 25)) '(((8 30) (12 5)))))
  (ok (equal (%session-hms "XCBT" (make-date 2024 11 29)) '(((8 30) (12 5)))))
  ;; Columbus Day trades and settles; a MIC without no-settlement days settles
  ;; on every trading day.
  (ok (exchange-settlement-day-p (find-exchange "XCME") (make-date 2024 10 14)))
  (ok (exchange-settlement-day-p (find-exchange "XNYS") (make-date 2024 7 3)))
  (ok (= (exchange-trade-date (find-exchange "XNYS") (make-date 2024 7 3)) (make-date 2024 7 3)))
  ;; MIC-taking functions accept :PRODUCT-GROUP too.
  (ok (= (duration-seconds (exchange-session-duration "XCBT" (make-date 2024 6 4)
                                                      :product-group :interest-rate))
         (* 23 3600))))

(defparameter *cme-unsettled-days*
  '(((2021 4 2) "2021-good-friday-advisory.pdf")
    ((2023 4 7) "2023-good-friday-advisory.pdf")
    ((2025 1 9) "day-of-mourning-january-9-2024.pdf")
    ((2026 4 3) "2026-good-friday-clearing-advisory.pdf"))
  "CME equity sessions traded for their own trade date but not settled (#147),
with the file name of the CME document each :UNSETTLED row cites.")

(defun %cme-unsettled-rows ()
  "Every :UNSETTLED row of data/exchanges/calendars/CME.sexp as (GROUP . ROW),
GROUP NIL for a row outside :GROUPS."
  (let ((rows '()))
    (dolist (notice (getf (read-data-form (data-path "exchanges/calendars/CME.sexp")) :notices)
                    (nreverse rows))
      (dolist (row (getf notice :unsettled))
        (push (cons nil row) rows))
      (dolist (section (getf notice :groups))
        (dolist (row (getf (rest section) :unsettled))
          (push (cons (first section) row) rows))))))

(deftest cme-unsettled-sessions
  "An abbreviated session traded for its own trade date but not settled
(Good Friday equities 2021, 2023, 2026; the 9 January 2025 day of mourning):
no settlement, and EXCHANGE-TRADE-DATE is the day itself (#147)."
  (let ((xcme (find-exchange "XCME")))
    (loop for ((y m d)) in *cme-unsettled-days*
          for date = (make-date y m d)
          do (ok (exchange-trading-day-p xcme date) (format nil "~a trades" date))
             (ok (exchange-no-settlement-p xcme date) (format nil "~a no settlement" date))
             (ng (exchange-settlement-day-p xcme date) (format nil "~a not a settlement day" date))
             (multiple-value-bind (unsettled note) (exchange-unsettled-p xcme date)
               (ok unsettled (format nil "~a unsettled" date))
               (ok (stringp note) (format nil "~a unsettled note" date)))
             (ok (eql (exchange-trade-date xcme date) date)
                 (format nil "~a is its own trade date" date)))
    ;; The same days settle for interest-rate products.
    (let ((gf (make-date 2026 4 3)))
      (ok (exchange-settlement-day-p xcme gf :product-group :interest-rate))
      (ng (exchange-unsettled-p xcme gf :product-group :interest-rate))
      (ok (= (exchange-trade-date xcme gf :product-group :interest-rate) gf)))
    ;; A Globex holiday halt is not unsettled: its trades are for the next day.
    (let ((mlk (make-date 2024 1 15)))
      (ng (exchange-unsettled-p xcme mlk))
      (ok (= (exchange-trade-date xcme mlk) (make-date 2024 1 16))))
    ;; Closed Good Friday: no session, no trade date.
    (ng (exchange-unsettled-p xcme (make-date 2024 3 29)))
    (ok (null (exchange-trade-date xcme (make-date 2024 3 29))))
    ;; The abbreviated sessions keep their notice hours.
    (ok (equal (%hm (exchange-early-close xcme (make-date 2023 4 7))) '(8 15)))
    (ok (equal (%hm (exchange-early-close xcme (make-date 2025 1 9))) '(8 30))))
  ;; A MIC without such days.
  (ng (exchange-unsettled-p (find-exchange "XNYS") (make-date 2024 7 3)))
  ;; The calendar-level predicate.
  (multiple-value-bind (unsettled note)
      (exchange-calendar-unsettled-p (find-calendar "CME-EQUITY") (make-date 2021 4 2))
    (ok unsettled)
    (ok (stringp note)))
  (ng (exchange-calendar-unsettled-p (find-calendar "CME-INTEREST-RATE") (make-date 2021 4 2)))
  (ng (exchange-calendar-unsettled-p (find-calendar "CME-EQUITY") (make-date 2024 1 15))))

(deftest cme-unsettled-rows-cite-advisories
  "Each :UNSETTLED row of CME.sexp is an equity row with an :AUTHORITY that
cites the CME document (Wayback URL) saying the day trades for its own trade
date without a settlement; those days have no :NO-SETTLEMENT row left."
  (let ((rows (%cme-unsettled-rows)))
    (ok (equal (sort (mapcar (lambda (entry) (second entry)) rows) #'string<
                     :key (lambda (ymd) (format nil "~{~4,'0d~2,'0d~2,'0d~}" ymd)))
               (mapcar #'first *cme-unsettled-days*))
        "one :UNSETTLED row per day")
    (loop for (group . row) in rows
          for (ymd file) = (assoc (first row) *cme-unsettled-days* :test #'equal)
          for authority = (getf (cddr row) :authority)
          do (ok (eq group :equity) (format nil "~a in the equity section" (first row)))
             (ok (stringp (second row)) (format nil "~a note" (first row)))
             (ok (and (stringp authority)
                      (search "https://web.archive.org/web/" authority)
                      file
                      (search "cmegroup.com/" authority)
                      (search file authority))
                 (format nil "~a :authority cites ~a" (first row) file))))
  (dolist (notice (getf (read-data-form (data-path "exchanges/calendars/CME.sexp")) :notices))
    (dolist (section (cons (cons nil notice) (getf notice :groups)))
      (dolist (row (getf (rest section) :no-settlement))
        (ng (assoc (first row) *cme-unsettled-days* :test #'equal)
            (format nil "~a still a :NO-SETTLEMENT row" (first row)))))))
