;;;; The logic engine (docs/LOGIC-MIGRATION.md, #150): holiday observance and
;;;; precedence as logic-protocol rules on the Datalog backend. Since 0.54.0
;;;; part of the primary system: RULE-CALENDAR and COMPOSITE-CALENDAR read
;;;; its year models unless CL-STACK-CALENDARS:*CALENDAR-ENGINE* is :LEGACY.

(defpackage #:cl-stack-calendars/logic
  (:use #:cl)
  (:local-nicknames (#:cal #:cl-stack-calendars)
                    (#:dt #:datetime-protocol)
                    (#:lp #:logic-protocol))
  (:export
   ;; rule modules (rules.lisp)
   #:rule-module #:rule-module-name #:rule-module-authority #:rule-module-uri
   #:rule-module-forms #:find-rule-module #:list-rule-modules #:define-rule-module
   #:module-rules
   ;; conditions
   #:unsupported-observance #:unsupported-observance-policy
   #:unsupported-observance-rule #:skip-rule #:with-unsupported-as-nominal
   ;; facts (facts.lisp)
   #:calendar-year-facts #:calendar-rule-modules #:year-window #:*window-months*
   #:calendar-row-provenance #:module-facts #:queue-forms
   ;; engine (engine.lisp)
   #:year-model #:year-model-year #:year-model-program #:year-model-holidays
   #:year-model-business #:year-model-rest #:build-year-model #:calendar-year-model #:clear-logic-cache
   #:logic-holiday-p #:logic-business-day-p #:logic-weekend-day-p #:logic-holidays-between
   #:logic-explain-holiday #:proof-authorities
   #:composite-year-model #:logic-composite-holiday-p #:logic-composite-business-day-p
   #:composite-calendar-year-model #:engine-stamp
   #:logic-composite-calendar-holiday-p #:logic-composite-calendar-business-day-p
   ;; date-list kinds and exchanges (lists.lisp)
   #:list-row #:list-row-rd #:list-row-name #:list-row-type #:list-row-kind #:list-row-source
   #:list-year-rows #:list-year-facts #:list-year-model #:list-rest-day-p #:list-counted-types
   #:list-date-rows #:list-holiday-p #:list-business-day-p #:list-weekend-day-p
   #:list-holidays-between #:row-citation
   #:exchange-year-facts #:exchange-year-model #:exchange-holiday-p
   #:exchange-weekend-day-p #:exchange-business-day-p))
