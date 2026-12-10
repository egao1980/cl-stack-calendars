(in-package #:cl-stack-calendars/tests)

;;;; #150: the logic engine answers every calendar; *CALENDAR-ENGINE* :LEGACY
;;;; was removed in 0.56.0 and signals; EXPLAIN-HOLIDAY.

(defun explain-of (code y m d)
  (explain-holiday (find-calendar code) (make-date y m d)))

(defun cites-p (explanation text)
  (find-if (lambda (a) (search text a)) (holiday-explanation-authorities explanation)))

;;; --- EXPLAIN-HOLIDAY ---------------------------------------------------------

(deftest explain-ru-1994-may-3
  ;; 1 May 1994 (Sunday) → the next working day; 2 May is a holiday itself.
  (let ((es (explain-of "RU" 1994 5 3)))
    (ok (= 1 (length es)))
    (let ((e (first es)))
      (ok (eq :substitute (holiday-explanation-status e)))
      (ok (equal "Праздник Весны и Труда" (holiday-explanation-name e)))
      (ok (cites-p e "ТК РФ ст. 112") "the statute")
      (ok (cites-p e "№ 351") "the 1994 decree (ПП № 351), from the rule's data")
      (ok (member :ru-tk-112-transfer (holiday-explanation-modules e)))
      (ok (typep (holiday-explanation-proof e) 'logic-protocol:proof))
      (ok (< (logic-protocol:proof-height
              (holiday-explanation-proof
               (first (explain-holiday (find-calendar "RU") (make-date 1994 5 3) :depth 3))))
             (logic-protocol:proof-height (holiday-explanation-proof e)))
          ":depth cuts the proof"))))

(deftest explain-uk-substitute
  ;; Christmas Sat 25 Dec 2021 → Mon 27, Boxing Day Sun 26 → Tue 28.
  (let ((e (first (explain-of "GBLO" 2021 12 28))))
    (ok (eq :substitute (holiday-explanation-status e)))
    (ok (cites-p e "Banking and Financial Dealings Act 1971"))))

(deftest explain-kr-daeche-gonghyuil
  ;; 어린이날 and 부처님오신날 on Mon 5 May 2025 → 대체공휴일 Tue 6 May.
  (let ((e (first (explain-of "KR" 2025 5 6))))
    (ok (eq :substitute (holiday-explanation-status e)))
    (ok (equal "대체공휴일" (holiday-explanation-name e)))
    (ok (cites-p e "제3조"))))

(deftest explain-plain-days
  (let ((e (first (explain-of "USFED" 2024 3 5))))
    (ok (eq :business-day (holiday-explanation-status e)))
    (ok (equal '("no rule applies") (holiday-explanation-authorities e))))
  (ok (eq :weekend (holiday-explanation-status (first (explain-of "USFED" 2024 3 9)))))
  (let ((e (first (explain-of "USFED" 2024 7 4))))
    (ok (eq :holiday (holiday-explanation-status e)))
    (ok (holiday-explanation-authorities e))))

(deftest explain-decree-working-day
  ;; Sat 27 Apr 2024 is a working day by the 2024 decree.
  (let ((e (first (explain-holiday (russian-holidays-calendar :year 2024) (make-date 2024 4 27)))))
    (ok (eq :working-day (holiday-explanation-status e)))
    (ok (holiday-explanation-authorities e) "the decree row's authority")))

;;; --- *CALENDAR-ENGINE* -------------------------------------------------------

(defmacro with-engine ((engine) &body body)
  `(let ((*calendar-engine* ,engine)) ,@body))

(deftest engine-corrections
  ;; Holidays Act 1951 (Act 369) s. 3; Bursa Malaysia 2006/2007 list (#159).
  (ok (holiday-p (find-calendar "MY-KUL") (make-date 2007 1 2)) "MY-KUL 2007-01-02")
  ;; 5 U.S.C. § 6103(b)(1): the Friday before, also when it is a holiday (#160).
  (ng (holiday-p (make-instance 'probe-order-nearest) (make-date 2021 12 23))))

(deftest engine-unknown-value
  (ok (signals (with-engine (:bogus) (holiday-p (find-calendar "USFED") (make-date 2024 1 1)))
               'type-error)))

(deftest engine-legacy-removed
  ;; 0.56.0 removed the old engine; :LEGACY says so and names 0.55.x.
  (let ((c (find-calendar "USFED")) (d (make-date 2024 7 4)))
    (ok (signals (with-engine (:legacy) (holiday-p c d)) 'calendar-engine-removed))
    (ok (search "0.55" (handler-case (with-engine (:legacy) (holiday-p c d))
                         (calendar-engine-removed (e) (princ-to-string e))))
        "the message names the last release with it")
    (ok (equal (multiple-value-list (holiday-p c d))
               (handler-bind ((calendar-engine-removed #'continue))
                 (with-engine (:legacy) (multiple-value-list (holiday-p c d)))))
        "CONTINUE answers with the logic engine")
    (dolist (k (list (country-calendar "GT") (find-calendar "NYSE")
                     (make-data-calendar :name "t") (find-calendar "DE-BY")))
      (ok (signals (with-engine (:legacy) (business-day-p k d)) 'calendar-engine-removed)
          (calendar-name k)))))

;;; HOLIDAYS-BETWEEN of a rule calendar reads the year tables (0.54.1); it
;;; must list what HOLIDAY-P gives day by day, names included.
(deftest holidays-between-matches-holiday-p
  (progn
    (dolist (code '("USFED" "JP" "RU" "TH" "KR" "MY-KUL"))
      (let* ((c (find-calendar code))
             (a (make-date 2006 11 15)) (b (make-date 2008 2 10))
             (walk (loop for rd from (date-rd a) to (date-rd b)
                         for d = (date-from-rd rd)
                         for (hp name) = (multiple-value-list (holiday-p c d))
                         when hp collect (list rd name))))
        (ok (equal (mapcar (lambda (o) (list (date-rd (holiday-observance-date o))
                                             (holiday-observance-name o)))
                           (holidays-between c a b))
                   walk)
            code)))
    (ok (null (holidays-between (find-calendar "JP") (make-date 2020 5 6) (make-date 2020 5 5)))
        "start after end")))

(deftest year-models-cached-per-calendar
  (let ((c (make-instance 'probe-order-nearest)) (d (make-date 2024 7 1)))
    (holiday-p c d)
    (ok (nth-value 1 (gethash :logic-year-models (cl-stack-calendars::%current-calendar-cache c))))))

;;; --- concurrent readers (caches are written on first use) --------------------

(defun %holiday-listing (calendar)
  (mapcar (lambda (o) (list (date-rd (holiday-observance-date o)) (holiday-observance-name o)))
          (holidays-between calendar (make-date 2000 1 1) (make-date 2012 12 31))))

(deftest concurrent-readers-cold-cache
  ;; Several threads on one calendar with a cold cache must see the same
  ;; answers as one thread. Year models sit behind atomic references
  ;; (atomic-protocol); the per-calendar table is synchronized on SBCL only
  ;; (#158), so this runs on SBCL.
  #+sbcl
  (progn
    (dolist (c (list (find-calendar "JP") (find-calendar "KR") (find-calendar "DE-BY")
                     (country-calendar "GT") (find-calendar "NYSE")))
      (cond ((typep c 'composite-calendar)
             (mapc #'clear-calendar-cache (composite-calendar-calendars c))) ; new stamp: cold
            ((typep c 'cl-stack-calendars::exchange-holiday-calendar)
             (clear-calendar-cache c)
             (clear-calendar-cache (cl-stack-calendars::exchange-calendar-rules c)))
            (t (clear-calendar-cache c)))
      (let* ((n 6)
             (results (make-array n :initial-element nil))
             (threads (loop for i below n
                            collect (let ((i i))
                                      (sb-thread:make-thread
                                       (lambda ()
                                         (setf (aref results i) (%holiday-listing c))))))))
        (mapc #'sb-thread:join-thread threads)
        (let ((one (%holiday-listing c)))
          (ok (and (plusp (length one)) (every (lambda (r) (equal r one)) results))
              (calendar-name c))))))
  #-sbcl
  (skip "concurrent readers: SBCL only until #158"))
