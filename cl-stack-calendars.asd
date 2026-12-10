(defsystem "cl-stack-calendars"
  :version "0.55.0"
  :description "Holiday and trading calendars for cl-stack (business days, sessions, versioned as-of)"
  :author "Nikolai Matiushev"
  :license "MIT"
  :depends-on ((:version "datetime-protocol" "0.5.0") (:version "datetime-protocol/calendars" "0.5.0") "cl-stack-pathlib"
               ;; The logic engine (#150 phase 4): observance as Datalog rules.
               (:version "logic-protocol" "0.8.0")
               (:version "logic-backend-datalog" "0.8.0")
               (:version "atomic-protocol" "0.1.1"))

  :serial t
  :pathname "src"
  :components ((:file "package")
               (:file "logic/package")
               (:file "conditions")
               (:file "data")
               (:file "protocol")
               (:file "weekends")
               (:file "rules")
               (:file "transfer")
               (:file "gazette")
               (:file "rule-calendar")
               (:file "proclaimed")
               (:file "data-calendar")
               (:file "composite-calendar")
               (:file "versioned-calendar")
               (:file "trading-session")
               (:file "registry")
               (:file "starter-calendars")
               (:file "starter-russian")
               (:file "starter-japan")
               (:file "starter-china")
               (:file "starter-india")
               (:file "starter-eu")
               (:file "starter-asia")
               (:file "starter-thailand")
               (:file "starter-south-asia")
               (:file "starter-americas")
               (:file "starter-africa")
               (:file "starter-mena")
               (:file "starter-small")
               (:file "starter-middle-east")
               (:file "starter-yearly-lists")
               (:file "starter-europe")
               (:file "coverage")
               (:file "country-calendar")
               (:file "corpus-inference")
               (:file "starter-territories")
               (:file "starter-subnational")
               (:file "aliases")
               (:file "exchange-date-functions")
               (:file "exchange-calendar")
               (:file "exchange-hours")
               (:file "logic/rules")
               (:file "logic/facts")
               (:file "logic/engine")
               (:file "logic/explain")
               (:file "logic/lists"))
  :in-order-to ((test-op (test-op "cl-stack-calendars/tests"))))

(defsystem "cl-stack-calendars/tests"
  :depends-on ("cl-stack-calendars" "cl-stack-tzdata" "rove")
  :pathname "tests"
  :serial t
  :components ((:file "package")
               (:file "business-day-test")
               (:file "russian-calendar-test")
               (:file "russian-production-gold-test")
               (:file "americas-holiday-gold-test")
               (:file "asia-holiday-gold-test")
               (:file "mena-holiday-gold-test")
               (:file "yearly-lists-holiday-gold-test")
               (:file "europe-holiday-gold-test")
               (:file "normative-calendar-test")
               (:file "country-calendar-test")
               (:file "holiday-types-test")
               (:file "holiday-names-test")
               (:file "holiday-suite-test")
               (:file "observance-order-test")
               (:file "hijri-occurrence-test")
               (:file "composite-semantics-test")
               (:file "versioned-calendar-test")
               (:file "weekend-eras-test")
               (:file "year-map-cache-test")
               (:file "coverage-test")
               (:file "robustness-test")
               (:file "external-gold-test")
               (:file "registry-data-years-test")
               (:file "corpus-derived-test")
               (:file "calc-gold-test")
               (:file "lunisolar-festival-test")
               (:file "trading-session-test")
               (:file "exchange-hours-test")
               (:file "xnys-gold-test")
               (:file "exchange-gold-test")
               (:file "exchange-calendar-test")
               (:file "exchange-engine-test")
               (:file "cme-calendar-test")
               (:file "data-root-test")
               (:file "engine-switch-test")
               (:file "list-kinds-test"))
  :perform (test-op (o c)
                    (unless (symbol-call :rove :run c)
                      (error "tests failed for ~A" (component-name c)))))

;;; The primary suite again with *CALENDAR-ENGINE* :LEGACY (the old year
;;; maps, kept for one release as a rollback).
(defsystem "cl-stack-calendars/legacy-tests"
  :description "cl-stack-calendars/tests under *CALENDAR-ENGINE* :LEGACY"
  :author "Nikolai Matiushev"
  :license "MIT"
  :depends-on ("cl-stack-calendars/tests")
  :perform (test-op (o c)
                    (progv (list (find-symbol "*CALENDAR-ENGINE*" "CL-STACK-CALENDARS")) '(:legacy)
                      (unless (symbol-call :rove :run "cl-stack-calendars/tests")
                        (error "tests failed for ~A under :legacy" (component-name c))))))

;;; Since 0.54.0 the logic engine is part of the primary system; this alias
;;; keeps (asdf:load-system "cl-stack-calendars/logic") working for 0.52-0.53
;;; users.
(defsystem "cl-stack-calendars/logic"
  :description "Alias of cl-stack-calendars (the logic engine moved into it in 0.54.0)"
  :author "Nikolai Matiushev"
  :license "MIT"
  :depends-on ("cl-stack-calendars")
  :in-order-to ((test-op (test-op "cl-stack-calendars/logic/tests"))))

(defsystem "cl-stack-calendars/logic/tests"
  :description "Logic engine vs the legacy engine (USFED, GBLO, JP, RU + decrees), RU production-calendar gold, proofs; CAL_LOGIC_SWEEP=1 for every calendar"
  :depends-on ("cl-stack-calendars/logic" "rove")
  :pathname "tests/logic"
  :serial t
  :components ((:file "package")
               (:file "comparison-test"))
  :perform (test-op (o c)
                    (unless (symbol-call :rove :run c)
                      (error "tests failed for ~A" (component-name c)))))
