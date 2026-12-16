(in-package #:cl-stack-calendars/tests)

;;;; Every shared cache under concurrent use (#158): 8 threads started
;;;; together, mixed reads and first-time fills. Answers equal one thread's
;;;; and no thread signals. Portable: bordeaux-threads, no #+sbcl.

(defparameter *hammer-threads* 8)

(defun %hammer (function &key (threads *hammer-threads*))
  "Call (FUNCALL FUNCTION i) on THREADS threads started together.
→ (values results errors): results in index order; errors as strings."
  (let* ((go (stack-atomic:make-atomic-flag))
         (results (make-array threads :initial-element nil))
         (errors (make-array threads :initial-element nil))
         (workers
           (loop for i below threads
                 collect (let ((i i))
                           (bt2:make-thread
                            (lambda ()
                              (loop until (stack-atomic:atomic-flag-value go)
                                    do (bt2:thread-yield))
                              (handler-case (setf (aref results i) (funcall function i))
                                (error (e)
                                  (setf (aref errors i) (princ-to-string e)))))
                            :name (format nil "hammer ~d" i))))))
    (stack-atomic:atomic-flag-test-and-set go)
    (mapc #'bt2:join-thread workers)
    (values (coerce results 'list) (remove nil (coerce errors 'list)))))

(defun %rds (observances)
  (mapcar (lambda (o) (list (date-rd (holiday-observance-date o))
                            (holiday-observance-name o)))
          observances))

(defparameter *thread-years*
  '(("CN" (2000 2005) (2003 2008) (2006 2011) (2009 2014))
    ("BN" (2018 2018) (2018 2019) (2019 2020) (2020 2020))
    ("KW" (2015 2019) (2017 2021) (2019 2023) (2021 2026)))
  "Code → four overlapping year ranges inside its data: a thread fills some
years and reads others'.")

(defun %thread-listing (calendar code i)
  (destructuring-bind (from to)
      (nth (mod i 4) (cdr (assoc code *thread-years* :test #'string=)))
    (%rds (holidays-between calendar (make-date from 1 1) (make-date to 12 31)))))

(deftest concurrent-calendar-engine-caches
  "Rule calendar year models (CN), proclaimed days (BN), decree blocks (KW):
from a cold cache, every thread gets the single-threaded answer."
  (dolist (code '("CN" "BN" "KW"))
    (let ((expected (loop for i below 4
                          collect (%thread-listing (find-calendar code) code i))))
      (clear-data-caches)
      (let ((cal (find-calendar code)))
        (clear-calendar-cache cal)
        (multiple-value-bind (results errors)
            (%hammer (lambda (i) (%thread-listing cal code i)))
          (ok (null errors) (format nil "~a: ~{~a~^; ~}" code errors))
          (ok (every (lambda (r i) (equal r (nth (mod i 4) expected)))
                     results (loop for i below *hammer-threads* collect i))
              code))))))

(deftest concurrent-country-calendar-cache
  "Concurrent first loads of country calendars (corpus, normative, attested):
the first calendar stored wins, so every thread gets the same object."
  (let* ((codes '("DE" "FR" "GT" "ER" "JP" "BR" "ZA" "AU"))
         (expected (mapcar (lambda (code)
                             (%rds (holidays-between (country-calendar code)
                                                     (make-date 2024 1 1)
                                                     (make-date 2024 12 31))))
                           codes)))
    (clear-data-caches)
    (multiple-value-bind (results errors)
        (%hammer (lambda (i)
                   ;; each thread walks the codes from its own start
                   (let ((order (append (nthcdr (mod i 8) codes)
                                        (subseq codes 0 (mod i 8)))))
                     (mapcar (lambda (code) (cons code (country-calendar code))) order))))
      (ok (null errors) (format nil "~{~a~^; ~}" errors))
      (loop for code in codes
            for want in expected
            for cals = (mapcar (lambda (r) (cdr (assoc code r :test #'string=))) results)
            do (ok (every (lambda (c) (eq c (first cals))) cals)
                   (format nil "~a: one calendar object" code))
               (ok (equal want (%rds (holidays-between (first cals)
                                                      (make-date 2024 1 1)
                                                      (make-date 2024 12 31))))
                   (format nil "~a: same holidays" code))))))

(defun %same-printed (a b)
  "Loaded data compared by its printed form: a reload makes new DATE objects."
  (let ((*print-readably* nil))
    (string= (prin1-to-string a) (prin1-to-string b))))

(deftest concurrent-data-file-caches
  "Exchange hours, proclaimed days and attested facts, loaded cold by
several threads at once."
  (let ((mics (list-exchanges))
        (xnys (exchange-hours-name (find-exchange "XNYS")))
        (bn (proclaimed-days "bn/proclaimed.sexp"))
        (er (country-attested-facts "ER")))
    (clear-data-caches)
    (multiple-value-bind (results errors)
        (%hammer (lambda (i)
                   (if (evenp i)
                       (list (list-exchanges)
                             (exchange-hours-name (find-exchange "XNYS"))
                             (proclaimed-days "bn/proclaimed.sexp")
                             (country-attested-facts "ER"))
                       (list (progn (find-exchange "XLON") (list-exchanges))
                             (exchange-hours-name (find-exchange "XNYS"))
                             (country-attested-facts "ER")
                             (proclaimed-days "bn/proclaimed.sexp")))))
      (ok (null errors) (format nil "~{~a~^; ~}" errors))
      (ok (every (lambda (r) (equal (first r) mics)) results) "every MIC listed")
      (ok (every (lambda (r) (equal (second r) xnys)) results) "XNYS")
      (ok (every (lambda (r i)
                   (multiple-value-bind (days facts)
                       (if (evenp i) (values (third r) (fourth r)) (values (fourth r) (third r)))
                     (and (%same-printed days bn) (%same-printed facts er))))
                 results (loop for i below *hammer-threads* collect i))
          "proclaimed days and attested facts"))))

(deftest concurrent-registry-and-aliases
  "Threads register, build, alias, look up and unregister names at once;
nothing is lost and lookups of other names never fail."
  (let* ((jp (find-calendar "JP"))
         (before (length (list-registered-calendars)))
         (per-thread 20)
         (name (lambda (i j) (format nil "T158-~d-~d" i j))))
    (multiple-value-bind (results errors)
        (%hammer (lambda (i)
                   (loop for j below per-thread
                         for n = (funcall name i j)
                         do (if (evenp j)
                                (register-calendar n jp)
                                (register-calendar-constructor n (lambda () jp)))
                            (when (< j 5)
                              (register-calendar-alias (format nil "~a-ALIAS" n) n
                                                       :renamed '(2026 12 16)
                                                       :note "#158 concurrency test"))
                         collect (and (eq jp (find-calendar n))
                                      (eq jp (find-calendar "JP"))
                                      (find-calendar "KR" :errorp nil)
                                      (or (>= j 5)
                                          (eq jp (find-calendar (format nil "~a-ALIAS" n))))
                                      t))))
      (ok (null errors) (format nil "~{~a~^; ~}" errors))
      (ok (every (lambda (r) (and (= per-thread (length r)) (every #'identity r))) results)
          "every lookup during the storm answered")
      (let ((names (list-registered-calendars)))
        (ok (= (+ before (* per-thread *hammer-threads*)) (length names))
            "no registration lost")))
    (multiple-value-bind (results errors)
        (%hammer (lambda (i)
                   (loop for j below per-thread
                         always (unregister-calendar (funcall name i j)))))
      (ok (null errors) (format nil "~{~a~^; ~}" errors))
      (ok (every #'identity results) "every name was there to remove")
      (ok (= before (length (list-registered-calendars))) "no removal lost"))))

(deftest concurrent-data-generation
  "CLEAR-DATA-CACHES from several threads at once loses no generation bump,
and calendars read meanwhile keep their answers."
  (let* ((cal (find-calendar "CN"))
         (want (%rds (holidays-between cal (make-date 2024 1 1) (make-date 2024 12 31))))
         (bumps 25))
    (multiple-value-bind (results errors)
        (%hammer (lambda (i)
                   (if (< i 4)
                       (dotimes (k bumps t) (clear-data-caches))
                       (loop repeat 3
                             always (equal want (%rds (holidays-between
                                                       cal (make-date 2024 1 1)
                                                       (make-date 2024 12 31)))))))
                 :threads 8)
      (ok (null errors) (format nil "~{~a~^; ~}" errors))
      (ok (every #'identity results) "readers kept their answers"))
    (let ((g0 (cl-stack-calendars::%data-generation)))
      (%hammer (lambda (i) (declare (ignore i)) (dotimes (k bumps) (clear-data-caches))))
      (ok (= (+ g0 (* bumps *hammer-threads*)) (cl-stack-calendars::%data-generation))
          "every bump counted"))))
