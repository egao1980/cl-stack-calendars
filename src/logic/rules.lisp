(in-package #:cl-stack-calendars/logic)

;;;; Observance policies as named rule modules (stratified Datalog with
;;;; aggregates, logic-protocol 0.7).
;;;;
;;;; Every module keeps the statute it implements in :AUTHORITY; each rule it
;;;; contributes carries (:module NAME :authority …) in its RULE-PROPERTIES,
;;;; so a proof of (holiday D NAME) cites the statutes it used.
;;;;
;;;; Base facts (FACTS.LISP builds them per calendar and year window; dates
;;;; are Rata Die integers, so <, <=, >= compare dates). Only the relations
;;;; the calendar's modules list in :NEEDS are built.
;;;;
;;;;   (day D) (window-start D)         always
;;;;   (weekend-dow D)                  D's weekday is a weekend day on D (eras, #31)
;;;;   (weekday D W)                    when a module needs them, and only for
;;;;                                    the weekdays W it names: (weekday 6 7)
;;;;   (next-day D E)                   days within two days of a nominal date
;;;;                                    or decree day (every rule that steps a
;;;;                                    day steps from one of those)
;;;;   (ymd D Y M DOM)                  nominal dates only
;;;;   (monday-before D M), (monday-after D M)  nominal dates only: the Monday
;;;;                                    on or before D, the Monday after D
;;;;   (month-start D)                  the first day of each month
;;;;   (working-override D)             decree working day (CALENDAR-WORKING-DAYS)
;;;;   (suppressed D)                   proclamation removed D (SUPPRESSED-DATES)
;;;;   (transfer-to D NAME)             decree extra day off (CALENDAR-TRANSFERS)
;;;;   (transfer-from D)                a rest day the decree itself moves
;;;;   (known KIND D ISSUED PUBLISHED)  when a data row says when it was issued
;;;;                                    and published (#93; not read by rules yet)
;;;;   (sub-label NAME LABEL)           LABEL names a substitute day of NAME
;;;;   (label KIND NAME LABEL)          a pass's day name built from NAME
;;;;   (nominal D NAME POLICY)          a rule's nominal date, POLICY a statute
;;;;                                    keyword or :NONE (validity window and
;;;;                                    :OBSERVED-FROM already applied)
;;;;   (bridged NAME)                   NAME's rule has :BRIDGE :ADJACENT
;;;;   (era KEY D)                      dates where a statute version starts
;;;;
;;;; NEXT is reserved by logic-protocol (Dedalus time-step heads), hence
;;;; NEXT-DAY. Nominal date arithmetic (Easter, nth weekday, equinoxes, lunar
;;;; dates) stays in Lisp: the Datalog backend has no function symbols and
;;;; no arithmetic. Only the decisions about which day wins live here.

(defstruct (rule-module (:constructor %make-rule-module))
  (name nil :type keyword)
  (authority nil)
  (uri nil)
  (needs '() :type list)
  (forms '() :type list))

(defvar *rule-modules* (make-hash-table :test 'eq)
  "NAME → RULE-MODULE.")

(eval-when (:compile-toplevel :load-toplevel :execute)
(defun queue-forms (arrive free sub)
  "Rules of one first-in-first-out substitute queue. ARRIVE (Q H K) says an
arrival on day H with key K needs a day of queue Q; FREE (Q D) says D may
take one. SUB (Q H K T): arrivals in (H, K) order, each takes the first free
day after itself and after the previous arrival's day (logic-protocol 0.7
README). The aggregates read only ARRIVE and FREE, so it stratifies."
  (flet ((s (suffix) (intern (format nil "~a-~a" (symbol-name sub) suffix)
                             '#:cl-stack-calendars/logic)))
    (let ((day (s "DAY")) (prev (s "PREV")) (before (s "BEFORE")) (last (s "LAST"))
          (has-prev (s "HAS-PREV")) (used (s "USED")))
      `((rule (,used ?q) :- (,arrive ?q ?h ?k))
        (rule (,day ?q ?h) :- (,arrive ?q ?h ?k))
        (rule (,prev ?q ?h ?k ?h ?j) :-
              (,arrive ?q ?h ?k) (aggregate :max ?j ?k1 (,arrive ?q ?h ?k1) (< ?k1 ?k)))
        (rule (,before ?q ?h ?p) :-
              (,day ?q ?h) (aggregate :max ?p ?h1 (,day ?q ?h1) (< ?h1 ?h)))
        (rule (,last ?q ?h ?j) :- (,day ?q ?h) (aggregate :max ?j ?k2 (,arrive ?q ?h ?k2)))
        (rule (,prev ?q ?h ?k ?p ?j) :-
              (,arrive ?q ?h ?k) (aggregate :count 0 (,arrive ?q ?h ?k3) (< ?k3 ?k))
              (,before ?q ?h ?p) (,last ?q ?p ?j))
        (rule (,has-prev ?q ?h ?k) :- (,prev ?q ?h ?k ?p ?j))
        (rule (,sub ?q ?h ?k ?t) :-
              (,arrive ?q ?h ?k) (not (,has-prev ?q ?h ?k))
              (aggregate :min ?t ?d (,free ?q ?d) (> ?d ?h)))
        (rule (,sub ?q ?h ?k ?t) :-
              (,prev ?q ?h ?k ?p ?j) (,sub ?q ?p ?j ?u)
              (aggregate :min ?t ?d2 (,free ?q ?d2) (> ?d2 ?h) (> ?d2 ?u)))))))

(defun %expand-module-forms (forms)
  (loop for f in forms
        if (and (consp f) (eq (first f) :queue))
          append (apply #'queue-forms (rest f))
        else collect f)))

(defmacro define-rule-module (name (&key authority uri needs) &body forms)
  "Register rule module NAME: FORMS are logic-protocol surface rules
(rule HEAD :- LIT…), read in this package; (:QUEUE ARRIVE FREE SUB) adds the
rules of one substitute queue (QUEUE-FORMS). AUTHORITY cites the statute;
NEEDS lists the optional base relations it reads: (WEEKDAY W…), NEXT-DAY,
YMD, MONTH-START."
  `(setf (gethash ,name *rule-modules*)
         (%make-rule-module :name ,name :authority ',authority :uri ',uri
                            :needs ',needs
                            :forms ',(%expand-module-forms forms))))

(defun find-rule-module (name)
  (or (gethash name *rule-modules*)
      (error 'cal:calendar-error
             :message (format nil "no logic rule module ~s" name))))

(defun list-rule-modules ()
  (sort (loop for k being the hash-keys of *rule-modules* collect k)
        #'string< :key #'symbol-name))

(defun module-rules (module)
  "MODULE's forms parsed into RULE objects that cite its authority."
  (let ((m (if (rule-module-p module) module (find-rule-module module))))
    (loop for form in (rule-module-forms m)
          for i from 0
          collect (lp:parse-rule form
                                 :name (format nil "~(~a~)/~d" (rule-module-name m) i)
                                 :properties (list :module (rule-module-name m)
                                                   :authority (rule-module-authority m)
                                                   :uri (rule-module-uri m))))))

;;; --- precedence (every rule calendar) -----------------------------------
;;;
;;; What beats what, by construction (one stratum each, no clause order):
;;;   suppressed  >  holiday  >  working-day override  >  weekend.
;;; A day that any live nominal or decree transfer names is OCCUPIED, and no
;;; substitute may land on an occupied day, whichever rule is listed first.
;;; OBSERVED is what the statute modules give; PRE-HOLIDAY is that without
;;; suppressed days (the rule days a whole-year pass looks at); PASS-OBSERVED
;;; is what a pass adds.

(define-rule-module :core-precedence
    (:authority "cl-stack-calendars engine contract: a suppressed date is never a holiday; a holiday is never a business day; a decree working day is not a weekend day")
  (rule (nominal-live ?d ?n ?p) :- (nominal ?d ?n ?p) (not (suppressed ?d)))
  (rule (occupied ?d) :- (nominal-live ?d ?n ?p))
  (rule (occupied ?d) :- (transfer-to ?d ?n) (not (suppressed ?d)))
  (rule (rest-dow ?d) :- (weekend-dow ?d) (not (working-override ?d)))
  (rule (pre-holiday ?d ?n) :- (observed ?d ?n) (not (suppressed ?d)))
  (rule (holiday ?d ?n) :- (pre-holiday ?d ?n))
  (rule (holiday ?d ?n) :- (pass-observed ?d ?n) (not (suppressed ?d)))
  ;; A decree day off names the day only when no rule does (the engine's
  ;; year map); it is a holiday either way.
  (rule (rule-named ?d) :- (pre-holiday ?d ?n))
  (rule (rule-named ?d) :- (pass-observed ?d ?n) (not (suppressed ?d)))
  (rule (holiday ?d ?n) :- (transfer-to ?d ?n) (not (suppressed ?d)) (not (rule-named ?d)))
  (rule (holiday-day ?d) :- (holiday ?d ?n))
  ;; DAY-STATUS is what a year model reads back in one query: each holiday
  ;; name, 0 for a business day (BUSINESS-DAY, module :BUSINESS-DAY), and
  ;; :REST for a rest day of the week (WEEKEND-DAY-P).
  (rule (day-status ?d ?n) :- (holiday ?d ?n))
  (rule (day-status ?d 0) :- (day ?d) (not (rest-dow ?d)) (not (holiday-day ?d)))
  (rule (day-status ?d :rest) :- (rest-dow ?d)))

(define-rule-module :business-day
    (:authority "cl-stack-calendars engine contract: a business day is no rest day and no holiday (loaded where a program is kept for EXPLAIN)")
  (rule (business-day ?d) :- (day-status ?d 0)))

(define-rule-module :nominal-observance
    (:authority "The rule's own :AUTHORITY: a holiday with no observance policy is observed on its nominal date")
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :none)))

;;; --- US: 5 U.S.C. § 6103(b) + EO 11582 § 3(a) ------------------------------

(define-rule-module :us-federal-in-lieu
    (:authority ("5 U.S.C. § 6103(b)(1): instead of a holiday that occurs on a Saturday, the Friday immediately before is a legal public holiday (employees whose basic workweek is Monday through Friday); the text names no other day, also when that Friday is already a holiday"
                 "Exec. Order No. 11582 § 3(a) (Sunday → the next workday)")
     :uri ("https://www.govinfo.gov/content/pkg/USCODE-2023-title5/html/USCODE-2023-title5-partIII-subpartE-chap61-subchapI-sec6103.htm"
           "https://www.archives.gov/federal-register/codification/executive-order/11582.html")
     :needs ((weekday 6 7) next-day))
  (rule (in-lieu ?d ?n ?d) :- (nominal-live ?d ?n :us-federal-in-lieu) (not (weekend-dow ?d)))
  (rule (in-lieu ?f ?n ?d) :- (nominal-live ?d ?n :us-federal-in-lieu) (weekday ?d 6) (next-day ?f ?d))
  (rule (in-lieu ?m ?n ?d) :- (nominal-live ?d ?n :us-federal-in-lieu) (weekday ?d 7) (next-day ?d ?m))
  (rule (observed ?d ?n) :- (in-lieu ?d ?n ?d))
  (rule (observed ?t ?l) :- (in-lieu ?t ?n ?d) (/= ?t ?d) (sub-label ?n ?l))
  ;; § 6103(b) is unconditional: the in-lieu day is a holiday even when it
  ;; is already one. Nothing vanishes; the coincidence is a fact to report.
  (rule (in-lieu-collision ?t ?n ?m) :- (in-lieu ?t ?n ?d) (nominal-live ?t ?m ?p) (/= ?n ?m)))

;;; --- exclusive substitutes: first in, first out ---------------------------
;;;
;;; A statute module says which nominal days ARRIVE (need a substitute day)
;;; and on which queue. Queues differ by what a free day is:
;;;   :WEEKDAY  no weekend day and not occupied (the weekend in force, #31);
;;;   :WORKDAY  a working day ("рабочий день", "работен ден", "darbdiena"):
;;;             a decree working Saturday counts, and not occupied.
;;; Arrival keys are holiday names, so two holidays on one day take two days
;;; in name order. Date order and exclusivity come from QUEUE-FORMS.

(define-rule-module :substitute-queue
    (:authority "Exclusive substitute days, assigned in date order: each holiday that needs a substitute takes the first free day after itself and after the previous one's (BFDA 1971 proclamations: Christmas and Boxing Day substitutes are distinct days; ТК РФ ст. 112 ч. 2; КТ чл. 154 ал. 2 'първият или първите два работни дни')")
  (:queue arrive free sub)
  (rule (free :weekday ?d) :- (sub-used :weekday) (day ?d) (not (weekend-dow ?d)) (not (occupied ?d)))
  (rule (free :workday ?d) :- (sub-used :workday) (day ?d) (not (rest-dow ?d)) (not (occupied ?d)))
  (rule (substitute ?q ?t ?h ?n) :- (sub ?q ?h ?n ?t))
  ;; A policy may cancel a placed substitute (SUB-CANCELLED); the day stays
  ;; taken, so no later substitute moves onto it.
  (rule (observed ?t ?l) :- (sub ?q ?h ?n ?t) (sub-label ?n ?l) (not (sub-cancelled ?q ?t ?h)))
  ;; A holiday that finds no free day in the window (a weekend of every
  ;; day): the year model signals CALENDAR-ERROR when it reads this back.
  (rule (sub-placed ?q ?h ?n) :- (sub ?q ?h ?n ?t))
  (rule (day-status ?h :unplaced) :- (arrive ?q ?h ?n) (not (sub-placed ?q ?h ?n))))

(define-rule-module :backward-substitute
    (:authority "A Saturday holiday observed on the nearest earlier weekday that is no weekend day and not occupied (the rule's own :AUTHORITY: exchange holiday rules, NYSE Rule 7.2)")
  (rule (back-sub ?h ?n ?t) :- (back-arrive ?h ?n) (aggregate :max ?t ?d (back-free ?d) (< ?d ?h)))
  (rule (observed ?t ?l) :- (back-sub ?h ?n ?t) (sub-label ?n ?l))
  (rule (back-placed ?h ?n) :- (back-sub ?h ?n ?t))
  (rule (day-status ?h :unplaced) :- (back-arrive ?h ?n) (not (back-placed ?h ?n)))
  (rule (back-free ?d) :- (day ?d) (not (weekend-dow ?d)) (not (occupied ?d))))

(define-rule-module :uk-proclamation-substitute
    (:authority ("Banking and Financial Dealings Act 1971 s.1 & Sch.1; Royal Proclamations (substitute weekday when a bank holiday falls on a weekend — normally the following Monday; exclusive across Christmas/Boxing)")
     :uri ("https://www.legislation.gov.uk/ukpga/1971/80" "https://www.gov.uk/bank-holidays"))
  ;; The bank holiday is the substitute weekday; the weekend date itself is
  ;; not listed (gov.uk lists only the substitute).
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :uk-proclamation-substitute) (not (weekend-dow ?d)))
  (rule (arrive :weekday ?d ?n) :-
        (nominal-live ?d ?n :uk-proclamation-substitute) (weekend-dow ?d)))

(define-rule-module :ru-tk-112-transfer
    (:authority ("Трудовой кодекс РФ ст. 112 ч. 2 — при совпадении выходного и нерабочего праздничного дня выходной переносится на следующий после праздничного рабочий день; с 2013 г. (ФЗ от 23.04.2012 № 35-ФЗ) — за исключением выходных, совпадающих с праздниками 1–8 января"
                 "Трудовой кодекс РФ ст. 112 ч. 5 — Правительство РФ переносит выходные дни нормативным актом; перенесённый постановлением выходной не переносится повторно по ч. 2")
     :uri ("https://www.consultant.ru/document/cons_doc_LAW_34683/")
     :needs (ymd))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :ru-tk-112-transfer))
  ;; ФЗ № 35-ФЗ (in force 2012-04-24, first applied to 2013): 1–8 January
  ;; holidays on a weekend move only by decree. Before 2013 they moved by ч. 2
  ;; like any other (КЗоТ ст. 65, ТК ст. 112 in its 2001 wording).
  (rule (ru-new-year-block ?d) :- (nominal-live ?d ?n :ru-tk-112-transfer)
        (ymd ?d ?y 1 ?dom) (<= ?dom 8) (>= ?y 2013))
  ;; "следующий рабочий день": a decree working Saturday is a working day.
  (rule (arrive :workday ?d ?n) :-
        (nominal-live ?d ?n :ru-tk-112-transfer) (weekend-dow ?d)
        (not (ru-new-year-block ?d)))
  ;; ч. 5: a decree whose FROM is the holiday itself or its ч. 2 substitute day
  ;; moved that rest day elsewhere, so the substitute is no day off (2013-02-25,
  ;; 2014-02-24, 2019-02-25, 2025-02-24, 2025-03-10). The day stays taken.
  (rule (sub-cancelled :workday ?t ?h) :-
        (sub :workday ?h ?n ?t) (nominal-live ?h ?n :ru-tk-112-transfer) (transfer-from ?h))
  (rule (sub-cancelled :workday ?t ?h) :-
        (sub :workday ?h ?n ?t) (nominal-live ?h ?n :ru-tk-112-transfer) (transfer-from ?t)))

;;; Keep the holiday, add the next free day when it falls on a weekend.

(define-rule-module :au-substitute-day
    (:authority ("Fair Work Act 2009 (Cth) s. 115(2)-(3) — a day a State or Territory law substitutes for a listed holiday is the public holiday"
                 "State and Territory public holiday acts — New Year's Day and Australia Day on a Saturday or Sunday add the following Monday; Christmas Day and Boxing Day on a weekend add the next free weekdays")
     :uri ("https://www.legislation.gov.au/C2009A00028/latest/text"
           "https://data.gov.au/data/dataset/australian-holidays-machine-readable-dataset"))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :au-substitute-day))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :au-substitute-day) (weekend-dow ?d)))

(define-rule-module :kz-holidays-law-art-5
    (:authority ("Закон РК от 13 декабря 2001 года № 267 «О праздниках в Республике Казахстан», ст. 5 — при совпадении выходного и праздничного дней выходным днем является следующий после праздничного рабочий день")
     :uri ("https://adilet.zan.kz/rus/docs/Z010000267_"))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :kz-holidays-law-art-5))
  ;; "следующий после праздничного рабочий день": the next working day.
  (rule (arrive :workday ?d ?n) :- (nominal-live ?d ?n :kz-holidays-law-art-5) (weekend-dow ?d)))

(define-rule-module :bg-kt-154-2
    (:authority ("Кодекс на труда чл. 154, ал. 2 (ДВ бр. 105 от 30.12.2016, в сила от 01.01.2017) — когато официалните празници, с изключение на Великденските празници, съвпадат със събота и/или неделя, първият или първите два работни дни след тях са неприсъствени")
     :uri ("https://dv.parliament.bg/DVWeb/showMaterialDV.jsp?idMat=110584"))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :bg-kt-154-2))
  ;; "първият или първите два работни дни след тях": working days, one each.
  (rule (arrive :workday ?d ?n) :- (nominal-live ?d ?n :bg-kt-154-2) (weekend-dow ?d)))

(define-rule-module :lv-holidays-law-art-1
    (:authority ("Likums \"Par svētku, atceres un atzīmējamām dienām\" 1. panta trešā daļa — ja svētku dienas 4. maijs un 18. novembris iekrīt sestdienā vai svētdienā, nākamo darbdienu nosaka par brīvdienu")
     :uri ("https://likumi.lv/ta/id/72608"))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :lv-holidays-law-art-1))
  ;; "nākamo darbdienu": the next working day.
  (rule (arrive :workday ?d ?n) :- (nominal-live ?d ?n :lv-holidays-law-art-1) (weekend-dow ?d)))

(define-rule-module :substitute-next
    (:authority "Mechanical atom :SUBSTITUTE-NEXT (exchange rule sets; the rule's own :AUTHORITY cites the exchange notice): the holiday stays, a weekend one adds the next free weekday")
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :substitute-next))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :substitute-next) (weekend-dow ?d)))

;;; Keep the holiday, add the next free day when it falls on a Sunday.

(define-rule-module :sn-loi-74-52-art-2
    (:authority ("Loi n° 74-52 du 4 novembre 1974 relative à la fête nationale et aux fêtes légales, art. 2 — quand la Korité et la Tabaski tombent un dimanche, le lundi suivant est férié")
     :uri ("https://web.archive.org/web/20250608105243/https://www.dri.gouv.sn/sites/default/files/an-documents/LOI%20N1974%2052%20DU%204%20NOVEMBRE%201974.pdf")
     :needs ((weekday 6 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :sn-loi-74-52-art-2))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :sn-loi-74-52-art-2) (weekday ?d 7)))

(define-rule-module :zw-cap-10-21-s-2-1
    (:authority ("Public Holidays and Prohibition of Business Act [Chapter 10:21] s. 2(1) — (i) a public holiday on a Sunday makes the following Monday one; (ii) when 26 December is a Monday, the Tuesday following is one too")
     :uri ("https://web.archive.org/web/20260417054800id_/https://zimlii.org/akn/zw/act/1969/19/eng@2016-12-31")
     :needs ((weekday 6 7)))
  ;; (i) and (ii) together: a Sunday holiday adds the next weekday that is not
  ;; already a holiday (Christmas on a Sunday: Boxing Day Monday, Tuesday).
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :zw-cap-10-21-s-2-1))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :zw-cap-10-21-s-2-1) (weekday ?d 7)))

(define-rule-module :zm-cap-272-s-2-2
    (:authority ("Public Holidays Act (Cap. 272) s. 2(2) — when a public holiday falls on a Sunday, the following day is a public holiday")
     :uri ("https://www.parliament.gov.zm/sites/default/files/documents/acts/Public%20Holidays%20Act.pdf")
     :needs ((weekday 6 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :zm-cap-272-s-2-2))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :zm-cap-272-s-2-2) (weekday ?d 7)))

(define-rule-module :sg-holidays-act-s-4-2
    (:authority ("Holidays Act 1998 (Singapore) s. 4(2) — if any day specified in the Schedule falls on a Sunday, the day next following not being itself a public holiday is declared a public holiday; the Sunday stays one (s. 4(1))")
     :uri ("https://sso.agc.gov.sg/Act/HA1998")
     :needs ((weekday 6 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :sg-holidays-act-s-4-2))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :sg-holidays-act-s-4-2) (weekday ?d 7)))

(define-rule-module :sunday-next
    (:authority "Mechanical atom :SUNDAY-NEXT: a Sunday holiday stays and adds the next free weekday"
     :needs ((weekday 6 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :sunday-next))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :sunday-next) (weekday ?d 7)))

;;; Keep the holiday; a Sunday one adds the Monday only when it is free.

(define-rule-module :za-public-holidays-act-s-2-1
    (:authority ("Public Holidays Act 36 of 1994 s. 2(1) — whenever any public holiday falls on a Sunday, the following Monday shall be a public holiday; no further day when that Monday is already one (Home Affairs, 13 Oct 2005)")
     :uri ("https://www.gov.za/sites/default/files/gcis_document/201409/act36of1994.pdf")
     :needs ((weekday 6 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :za-public-holidays-act-s-2-1))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :za-public-holidays-act-s-2-1) (weekday ?d 7)
        (next-day ?d ?m) (not (weekend-dow ?m)) (not (occupied ?m)) (sub-label ?n ?l)))

(define-rule-module :sunday-monday
    (:authority "Mechanical atom :SUNDAY-MONDAY: a Sunday holiday stays and adds the Monday when that Monday is free"
     :needs ((weekday 6 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :sunday-monday))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :sunday-monday) (weekday ?d 7)
        (next-day ?d ?m) (not (weekend-dow ?m)) (not (occupied ?m)) (sub-label ?n ?l)))

;;; The holiday moves: a Sunday one to the next free day.

(define-rule-module :ke-cap-110-s-4
    (:authority ("Public Holidays Act (Cap. 110) s. 4 (Act 2 of 1984) — where a day in Part I of the Schedule falls on a Sunday, the first succeeding day, not being a public holiday, shall be a public holiday and the first-mentioned day shall cease to be a public holiday")
     :uri ("https://web.archive.org/web/20250118013422/https://new.kenyalaw.org/akn/ke/act/1912/21/eng@2024-04-26")
     :needs ((weekday 6 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :ke-cap-110-s-4) (not (weekday ?d 7)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :ke-cap-110-s-4) (weekday ?d 7)))

(define-rule-module :sunday-to-monday
    (:authority "Mechanical atom :SUNDAY-TO-MONDAY (exchange rule sets): a Sunday holiday moves to the next free weekday; a Saturday one is not moved"
     :needs ((weekday 6 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :sunday-to-monday) (not (weekday ?d 7)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :sunday-to-monday) (weekday ?d 7)))

;;; The holiday moves: a weekend one to the next free day.

(define-rule-module :mw-cap-18-05-s-4
    (:authority ("Public Holidays Act (Cap. 18:05) s. 4 — a public holiday on a Saturday or Sunday ceases to be one and the next day that is not a Sunday or a public holiday is a public holiday")
     :uri ("https://web.archive.org/web/20211202034241id_/https://malawilii.org/akn/mw/act/1967/11/eng@2014-12-31"))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :mw-cap-18-05-s-4) (not (weekend-dow ?d)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :mw-cap-18-05-s-4) (weekend-dow ?d)))

;;; --- Former states (#166): each statute's own words ---------------------------

(define-rule-module :yu-sfrj-6-73-art-2
    (:authority ("Zakon o praznicima SFRJ (Sl. list SFRJ 6/73) čl. 2 st. 2 — ako jedan od dana iz stava 1 (1-2 januar, 1-2 maj, 29-30 novembar) pada u nedelju, smatra se kao praznik i prvi naredni radni dan posle ta dva dana")
     :uri ("https://portalfo2.pravosudje.ba/vstvfo-api/vijest/download/157981")
     :needs ((weekday 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :yu-sfrj-6-73-art-2))
  ;; "prvi naredni radni dan posle ta dva dana": the other day of the pair is
  ;; occupied, so the first free working day falls after both.
  (rule (arrive :workday ?d ?n) :- (nominal-live ?d ?n :yu-sfrj-6-73-art-2) (weekday ?d 7)))

(define-rule-module :yu-srj-29-97-art-2
    (:authority ("Zakon o državnim praznicima SRJ (Sl. list SRJ 29/97, 63/2002) čl. 2 st. 2 — ako jedan od datuma iz stava 1, osim 9. maja, padne u nedelju, ne radi se prvog narednog radnog dana")
     :uri ("http://demo.paragraf.rs/demo/combined/Old/t/t2002_11/t11_0065.htm")
     :needs ((weekday 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :yu-srj-29-97-art-2))
  (rule (arrive :workday ?d ?n) :- (nominal-live ?d ?n :yu-srj-29-97-art-2) (weekday ?d 7)))

(define-rule-module :rs-43-2001-art-3
    (:authority ("Zakon o državnim i drugim praznicima u Republici Srbiji (Sl. glasnik RS 43/2001) čl. 3 st. 4 (2001 text) — ako praznik iz člana 1 (Sretenje) padne u nedelju, ne radi se prvog narednog dana")
     :uri ("https://otvorenavlada.rs/extfiles/5482/pz_drzavni_praznici148lat.doc")
     :needs ((weekday 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :rs-43-2001-art-3))
  ;; "prvog narednog dana": the next day, not the next working day.
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :rs-43-2001-art-3) (weekday ?d 7)
        (next-day ?d ?m) (not (occupied ?m)) (sub-label ?n ?l)))

(define-rule-module :an-pb-1954-92-art-1-2
    (:authority ("Landsbesluit P.B. 1954 no. 92 art. 1 lid 2 (as amended; cited by the RVD notice of 1977-04-15 and the Minister of Labour notice of 1994) — de Dag van de Arbeid wordt, aangezien de eerste mei op een zondag valt, verschoven naar de eerstvolgende werkdag"
                 "Arbeidsregeling 2000 (P.B. 2000 no. 67) art. 23 lid 2 — de Dag van de Arbeid wordt gevierd op 1 mei, tenzij die dag op een zondag valt of op die dag de verjaardag van de Koningin officieel wordt gevierd, in welke gevallen de Dag van de Arbeid op de eerst volgende werkdag wordt gevierd")
     :uri ("https://resolver.kb.nl/resolve?urn=ddd:010639126:mpeg21:a0059:ocr"
           "https://lokaleregelgeving.overheid.nl/CVDR10375/1")
     :needs ((weekday 7)))
  ;; Moves: on a Sunday, or on a day the decree rows make the official
  ;; Queen's Day, Labour Day is kept on the next working day instead.
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :an-pb-1954-92-art-1-2) (not (weekday ?d 7))
        (not (an-other-day-off ?d)))
  (rule (an-other-day-off ?d) :- (transfer-to ?d ?m))
  (rule (arrive :workday ?d ?n) :- (nominal-live ?d ?n :an-pb-1954-92-art-1-2) (weekday ?d 7))
  (rule (arrive :workday ?d ?n) :- (nominal-live ?d ?n :an-pb-1954-92-art-1-2) (an-other-day-off ?d)))

;;; --- Commonwealth Caribbean (#166): each statute's own words ---------------

(define-rule-module :tt-chap-19-05-s-3-2
    (:authority ("Public Holidays and Festivals Act (Trinidad and Tobago) Chap. 19:05 s. 3(2) [45 of 1979] — where a public holiday falls on a Sunday or where two public holidays fall on the same day, the next following day that (apart from this subsection) is not a public holiday shall be a public holiday")
     :uri ("https://laws.gov.tt/ttdll-web2/revision/download/78757?type=act")
     :needs ((weekday 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :tt-chap-19-05-s-3-2))
  (rule (arrive :tt-next-day ?d ?n) :- (nominal-live ?d ?n :tt-chap-19-05-s-3-2) (weekday ?d 7))
  ;; Two on one day: the one later in name order takes the next day.
  (rule (arrive :tt-next-day ?d ?n) :- (nominal-live ?d ?n :tt-chap-19-05-s-3-2)
        (nominal-live ?d ?m ?p) (< ?m ?n))
  ;; "the next following day … not a public holiday": a Saturday counts, a
  ;; Sunday (a common-law holiday, Schedule note) does not.
  (rule (free :tt-next-day ?d) :- (sub-used :tt-next-day) (day ?d) (not (weekday ?d 7))
        (not (occupied ?d))))

(define-rule-module :bb-cap-352-proviso-a
    (:authority ("Public Holidays Act (Barbados) Cap. 352, First Schedule — 1 January, 21 January, 28 April, 1 May, 30 November and 26 December are public holidays 'if a week day'; proviso (a): where any of them falls on a Sunday, the next following Monday shall be a public holiday")
     :uri ("https://www.barbadoslawcourts.gov.bb/assets/content/pdfs/statutes/PublicHolidaysCAP352.pdf")
     :needs ((weekday 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :bb-cap-352-proviso-a) (not (weekday ?d 7)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :bb-cap-352-proviso-a) (weekday ?d 7)))

(define-rule-module :bb-cap-352-proviso-b
    (:authority ("Public Holidays Act (Barbados) Cap. 352, First Schedule — 1 August (Emancipation Day) 'if a week day'; proviso (b): where 1 August falls on a Sunday or a Monday, the next following Tuesday shall be a public holiday")
     :uri ("https://www.barbadoslawcourts.gov.bb/assets/content/pdfs/statutes/PublicHolidaysCAP352.pdf")
     :needs ((weekday 1 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :bb-cap-352-proviso-b) (not (weekday ?d 7)))
  ;; Sunday: Monday is Kadooment Day, so the next free weekday is the Tuesday.
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :bb-cap-352-proviso-b) (weekday ?d 7))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :bb-cap-352-proviso-b) (weekday ?d 1)))

(define-rule-module :bb-cap-352-proviso-c
    (:authority ("Public Holidays Act (Barbados) Cap. 352, First Schedule — Christmas Day; proviso (c): where 25 December falls on a Sunday, the next following Tuesday shall be a public holiday")
     :uri ("https://www.barbadoslawcourts.gov.bb/assets/content/pdfs/statutes/PublicHolidaysCAP352.pdf")
     :needs ((weekday 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :bb-cap-352-proviso-c))
  ;; Monday 26 December is Boxing Day, so the next free weekday is the Tuesday.
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :bb-cap-352-proviso-c) (weekday ?d 7)))

(define-rule-module :bs-ch-36-s-3
    (:authority ("Public Holidays Act (The Bahamas) Ch. 36 s. 3 proviso (46 of 1962 s. 2) — when any public holiday shall fall on a Sunday the following day shall be observed and kept as a public holiday; no further day when that day is already one (the Act is silent on Christmas on a Sunday)")
     :uri ("http://laws.bahamas.gov.bs/cms/images/LEGISLATION/PRINCIPAL/1938/1938-0015/1938-0015_2.pdf")
     :needs ((weekday 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :bs-ch-36-s-3))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :bs-ch-36-s-3) (weekday ?d 7)
        (next-day ?d ?m) (not (occupied ?m)) (sub-label ?n ?l)))

(define-rule-module :gd-cap-25-schedule
    (:authority ("Bank Holidays Act (Grenada) Cap. 25, Schedule, closing note — when any of the above days falls on a Sunday, the Monday immediately next following shall be a Bank Holiday; s. 6 — bank holidays are public holidays in all public offices; no further day when that Monday is already one (Christmas on a Sunday: 27 December only by s. 7 proclamation)")
     :uri ("https://grenadaparliament.gd/wp-content/uploads/2021/08/Cap25-BANK-HOLIDAYS-ACT.pdf")
     :needs ((weekday 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :gd-cap-25-schedule))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :gd-cap-25-schedule) (weekday ?d 7)
        (next-day ?d ?m) (not (occupied ?m)) (sub-label ?n ?l)))

(define-rule-module :kn-cap-23-23-schedule
    (:authority ("Public Holidays Act (St. Christopher and Nevis) Cap. 23.23, Schedule — if any of the above-mentioned days fall on a Sunday the next following Monday shall be a public holiday (the Government lists name only the Monday: 2021-09-20, 2027-09-20)")
     :uri ("https://lawcommission.gov.kn/wp-content/documents/Revised-Acts-of-St-Kitts-and-Nevis/Revised-Acts-of-St-Kitts-and-Nevis-2009/Ch-23_23-Public-Holidays-Act.pdf")
     :needs ((weekday 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :kn-cap-23-23-schedule) (not (weekday ?d 7)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :kn-cap-23-23-schedule) (weekday ?d 7)))

(define-rule-module :kn-cap-23-23-boxing-day
    (:authority ("Public Holidays Act (St. Christopher and Nevis) Cap. 23.23, Schedule — Boxing Day, that is the day after Christmas Day, but if Christmas Day falls on a Saturday, then the next following Monday shall be a public holiday, and if Christmas Day falls on a Sunday, then the next following Monday and Tuesday shall be public holidays")
     :uri ("https://lawcommission.gov.kn/wp-content/documents/Revised-Acts-of-St-Kitts-and-Nevis/Revised-Acts-of-St-Kitts-and-Nevis-2009/Ch-23_23-Public-Holidays-Act.pdf")
     :needs ((weekday 7)))
  ;; Boxing Day on a Sunday (Christmas on a Saturday) moves to the Monday.
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :kn-cap-23-23-boxing-day) (not (weekday ?d 7)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :kn-cap-23-23-boxing-day) (weekday ?d 7))
  ;; Christmas on a Sunday: Monday is Boxing Day, the Tuesday is added.
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :kn-cap-23-23-christmas))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :kn-cap-23-23-christmas) (weekday ?d 7)))

(define-rule-module :ms-public-holidays-schedule
    (:authority ("Public Holidays Act (Montserrat) Cap. 6.09, Schedule NOTE (Act 14 of 1999) — if any public holiday falls on a Saturday or Sunday the next following Monday shall be a public holiday; on a Saturday and the next Sunday, the next Monday and Tuesday; two on the same day, the next following day other than a Saturday or Sunday"
                 "Cap. 6.09 Schedule paras 3-6 (Act 3 of 2017, from 8 May 2017) — as before, and a weekend holiday followed by a Monday holiday gives the Tuesday"
                 "Public Holidays Act 2024 (Act 13 of 2024) s. 9 — if a public holiday coincides with another or falls on a Saturday or Sunday, the next succeeding day that is not a public holiday or a Saturday or Sunday shall be kept as a public holiday")
     :uri ("https://web.archive.org/web/20160815182016/http://agc.gov.ms/wp-content/uploads/2011/10/Public-Holidays-Act1.pdf"
           "https://parliament.ms/wp-content/uploads/2022/03/6.09-Public-Holidays-Act.pdf"
           "https://parliament.ms/wp-content/uploads/2026/05/Act-No.-13-of-2024-Public-Holidays-Act-2024-For-Assent-01.05.2024.pdf"))
  ;; The official lists name only the weekday kept (2022-01-03, 2024-03-18).
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :ms-public-holidays-schedule) (not (weekend-dow ?d)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :ms-public-holidays-schedule) (weekend-dow ?d))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :ms-public-holidays-schedule)
        (not (weekend-dow ?d)) (nominal-live ?d ?m ?p) (< ?m ?n)))

(define-rule-module :ag-cap-354-sunday
    (:authority ("Public Holidays Act (Antigua and Barbuda) Cap. 354, Schedule (as replaced by Act 8 of 2005 and Act 23 of 2019) — New Year's Day: when the first day of January falls on a Sunday the following Monday shall be a public holiday; Boxing Day: when the 26th falls on a Sunday, the following Monday (and Tuesday) shall be public holidays (before 2020: Christmas on a Sunday gives the Monday and Tuesday)")
     :uri ("https://laws.gov.ag/wp-content/uploads/2020/02/No.-23-of-2019-Public-Holidays-Amendment-Act-2019.pdf")
     :needs ((weekday 7)))
  ;; The lists name only the Monday (2026-11-02).
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :ag-cap-354-sunday) (not (weekday ?d 7)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :ag-cap-354-sunday) (weekday ?d 7)))

(define-rule-module :ag-cap-354-weekend
    (:authority ("Public Holidays Act (Antigua and Barbuda) Cap. 354, Schedule — Independence Day (Act 10 of 2003, from 16 Oct 2003), New Year's Day (Act 10 of 2003 to Act 8 of 2005), Sir Vere Cornwall Bird Snr. Day and Christmas Day (Act 23 of 2019): when the day falls on a Saturday or a Sunday the following Monday (for Christmas: Monday and Tuesday) shall be a public holiday")
     :uri ("https://laws.gov.ag/wp-content/uploads/2020/02/No.-23-of-2019-Public-Holidays-Amendment-Act-2019.pdf"
           "https://laws.gov.ag/wp-content/uploads/2018/08/a2003-10.pdf"))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :ag-cap-354-weekend) (not (weekend-dow ?d)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :ag-cap-354-weekend) (weekend-dow ?d)))

(define-rule-module :bm-1947-s-5
    (:authority ("Public Holidays Act 1947 (Bermuda) s. 5(1) — where any public holiday coincides with another public holiday, the next succeeding day that is not itself a public holiday shall be kept as a public holiday; the Schedule makes every Sunday a public holiday"
                 "s. 7A — public offices close on the day after a Saturday public holiday; the Gazette notices since 2022 keep that Monday as a public holiday under the Act")
     :uri ("https://www.bermudalaws.bm/Laws/Consolidated%20Law/1947/Public%20Holidays%20Act%201947"))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :bm-1947-s-5))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :bm-1947-s-5) (weekend-dow ?d))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :bm-1947-s-5) (not (weekend-dow ?d))
        (nominal-live ?d ?m ?p) (< ?m ?n)))

(define-rule-module :bm-1947-bermuda-day
    (:authority ("Public Holidays Act 1947 (Bermuda), Schedule before the 2017 : 42 amendment — Bermuda Day, 24th May, except that where the 24th May falls on a Saturday or a Sunday, then the next following Monday shall be Bermuda Day")
     :uri ("https://www.bermudalaws.bm/Laws/Annual%20Law/Acts/2017/Public%20Holidays%20Amendment%20Act%202017"))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :bm-1947-bermuda-day) (not (weekend-dow ?d)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :bm-1947-bermuda-day) (weekend-dow ?d)))

(define-rule-module :jm-cap-148-schedule-sunday
    (:authority ("The Holidays (Public General) Act (Jamaica), Schedule items 1 and 5 — New Year's Day, Emancipation Day (1 August) and Independence Day (6 August), or in case the day falls on a Sunday, the day after (the following Monday); Christmas Day (government lists) — when it falls on a Sunday, item 7 makes 26 and 27 December holidays")
     :uri ("https://laws.moj.gov.jm/library/statute/the-holidays-public-general-act/download")
     :needs ((weekday 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :jm-cap-148-schedule-sunday) (not (weekday ?d 7)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :jm-cap-148-schedule-sunday) (weekday ?d 7)))

(define-rule-module :jm-cap-148-schedule-item-4
    (:authority ("The Holidays (Public General) Act (Jamaica), Schedule item 4 — the 23rd day of May (or in case it falls on Saturday or Sunday, then the following Monday), National Labour Day")
     :uri ("https://laws.moj.gov.jm/library/statute/the-holidays-public-general-act/download"))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :jm-cap-148-schedule-item-4) (not (weekend-dow ?d)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :jm-cap-148-schedule-item-4) (weekend-dow ?d)))

(define-rule-module :ky-schedule-para-1-10
    (:authority ("Public Holidays Act (2007 Revision) (Cayman Islands), Schedule para 1 — New Year's Day, or in case it falls on a Saturday or Sunday, then the following Monday"
                 "Schedule para 10 — the day after Christmas Day, or when Christmas Day falls on a Saturday then the following Monday, or when Christmas Day falls on a Sunday then the following Monday and Tuesday")
     :uri ("https://legislation.gov.ky/cms/images/LEGISLATION/PRINCIPAL/1964/1964-0140/PublicHolidaysAct_2007%20Revision_g.pdf")
     :needs ((weekday 7)))
  ;; :ky-schedule-para-1: New Year's Day moves off the weekend.
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :ky-schedule-para-1) (not (weekend-dow ?d)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :ky-schedule-para-1) (weekend-dow ?d))
  ;; :ky-schedule-para-10: Boxing Day on a Sunday (Christmas on a Saturday)
  ;; is the Monday; Christmas on a Sunday adds the Tuesday (the 2016 list
  ;; names the Monday and Tuesday only).
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :ky-schedule-para-10) (not (weekday ?d 7)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :ky-schedule-para-10) (weekday ?d 7)))

(define-rule-module :tc-cap-21-02-s-2
    (:authority ("Public Holidays Act (Turks and Caicos Islands) Cap. 21.02 s. 2(1) — if any of those holidays falls on a Saturday or Sunday the following Monday shall be a public holiday (the 2016 list: Christmas on a Sunday gives Monday 26, Boxing Day Tuesday 27; the lists name only the Monday)")
     :uri ("https://www.gov.tc/agc/component/edocman/21-02-public-holidays-ordinance-2/fdocument?Itemid=9999"))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :tc-cap-21-02-s-2) (not (weekend-dow ?d)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :tc-cap-21-02-s-2) (weekend-dow ?d)))

(define-rule-module :gy-cap-19-07-s-3-1
    (:authority ("Public Holidays Act (Guyana) Cap. 19:07 s. 3(1) — every Sunday is a public holiday; the first week-day of January; Labour Day, Christmas Day, Phagwah, Deepavali, Eid-Ul-Azha and Youman Nabi, or, if that day is a Sunday, the following day; the 26th December, or if a Sunday the following day, unless Christmas Day falls on a Sunday, and then the Tuesday (the lists print the Sunday too: 2026-11-08 and 2026-11-09)")
     :uri ("https://mola.gov.gy/laws/Volume%206%20Cap.%2018.01%20-%2023.011696968337.pdf")
     :needs ((weekday 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :gy-cap-19-07-s-3-1))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :gy-cap-19-07-s-3-1) (weekday ?d 7)))

(define-rule-module :dm-chap-19-10-s-9
    (:authority ("Public Holidays Act (Dominica) Chap. 19:10 s. 9 — where in any year two public holidays fall on the same day, the next succeeding day not being itself a public holiday shall be observed as a public holiday; the Schedule makes every Sunday a public holiday, so a Sunday holiday gives the next free day")
     :uri ("http://www.dominica.gov.dm/laws/chapters/chap19-10.pdf")
     :needs ((weekday 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :dm-chap-19-10-s-9))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :dm-chap-19-10-s-9) (weekday ?d 7))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :dm-chap-19-10-s-9) (not (weekday ?d 7))
        (nominal-live ?d ?m ?p) (< ?m ?n)))

(define-rule-module :lc-cap-17-01-schedule
    (:authority ("Bank Holidays Act (Saint Lucia) Cap. 17.01, Schedule note — if any of the above days fall on a Sunday, or bank holiday, the Monday, or other day, immediately next following not being a holiday is a bank holiday; s. 8 — bank holidays are kept as public holidays at the public offices")
     :uri ("https://www.attorneygeneralchambers.com/laws-of-saint-lucia/bank-holidays-act/schedule")
     :needs ((weekday 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :lc-cap-17-01-schedule))
  (rule (arrive :lc-next-day ?d ?n) :- (nominal-live ?d ?n :lc-cap-17-01-schedule) (weekday ?d 7))
  (rule (arrive :lc-next-day ?d ?n) :- (nominal-live ?d ?n :lc-cap-17-01-schedule)
        (nominal-live ?d ?m ?p) (< ?m ?n))
  ;; "the … day immediately next following not being a holiday": a Saturday counts.
  (rule (free :lc-next-day ?d) :- (sub-used :lc-next-day) (day ?d) (not (weekday ?d 7))
        (not (occupied ?d))))

(define-rule-module :ai-rra-p130-1-reg-1
    (:authority ("Public Holidays Regulations (Anguilla) R.R.A. P130-1 reg. 1(1) (as at 15 Dec 2010) — New Year's Day, James Ronald Webster Day, Labour Day, Anguilla Day, Christmas Day: if the day falls on a Saturday or Sunday the next following Monday (Anguilla Day: the Tuesday when that Monday is Whit Monday; 31 May when 30 May is Whit Monday; Christmas on a Sunday: the Monday and Tuesday); Boxing Day: on a Saturday the next Monday, no clause for a Sunday; National Heroes and Heroines Day (19 December): on a Saturday or Sunday the previous Friday")
     :uri ("https://laws.gov.ai/storage/pdfs/2010%20AXA%20Revised%20Statutes%20and%20Regulations/PDF%20(Regulations)/P-R.R.A.s/P130-Public%20Holidays%20Regulations.pdf")
     :needs ((weekday 6)))
  ;; :ai-weekend-monday: moves off the weekend, or off a clash (Anguilla Day on Whit Monday).
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :ai-weekend-monday) (not (weekend-dow ?d))
        (not (ai-clash ?d ?n)))
  ;; Only Anguilla Day can clash (with Whit Monday, a rule with no policy).
  (rule (ai-clash ?d ?n) :- (nominal-live ?d ?n :ai-weekend-monday) (nominal-live ?d ?m :none))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :ai-weekend-monday) (weekend-dow ?d))
  (rule (arrive :weekday ?d ?n) :- (ai-clash ?d ?n) (not (weekend-dow ?d)))
  ;; :ai-boxing-day: a Saturday moves to the Monday; a Sunday stays.
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :ai-boxing-day) (not (weekday ?d 6)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :ai-boxing-day) (weekday ?d 6))
  ;; :ai-previous-friday: a weekend 19 December goes back to the Friday.
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :ai-previous-friday) (not (weekend-dow ?d)))
  (rule (back-arrive ?d ?n) :- (nominal-live ?d ?n :ai-previous-friday) (weekend-dow ?d)))

(define-rule-module :bz-cap-289-s-3
    (:authority ("Holidays Act (Belize) Cap. 289 s. 3(2) — if any holiday falls on a Sunday, the following Monday shall be observed in substitution for Sunday unless otherwise ordered by the Minister (the 2022 notice keeps Christmas on Sunday 25 December, Monday being Boxing Day)"
                 "s. 3(3)-(4) — 9 March, 24 May (to 2021) and 12 October: on a Tuesday, Wednesday or Thursday the preceding Monday, on a Friday or Sunday the following Monday")
     :uri ("https://belizejudiciary.org/download/Laws-of-Belize-Update-2011/VOLUME%2014/Cap%20289%20Holidays%20Act.pdf"
           "https://policytracker.bz/wp-content/uploads/2022/09/Jan-2021-BCCI-Holiday-Act-proposals.pdf")
     :needs ((weekday 1 2 3 4 5 7) next-day))
  ;; :bz-sunday-monday (s. 3(2)).
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :bz-sunday-monday) (not (weekday ?d 7)))
  (rule (observed ?m ?n) :- (nominal-live ?d ?n :bz-sunday-monday) (weekday ?d 7)
        (next-day ?d ?m) (not (occupied ?m)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :bz-sunday-monday) (weekday ?d 7)
        (next-day ?d ?m) (occupied ?m))
  ;; :bz-mondayised (s. 3(3)-(4)).
  (rule (bz-midweek ?d) :- (day ?d) (weekday ?d 2))
  (rule (bz-midweek ?d) :- (day ?d) (weekday ?d 3))
  (rule (bz-midweek ?d) :- (day ?d) (weekday ?d 4))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :bz-mondayised) (not (bz-midweek ?d))
        (not (weekday ?d 5)) (not (weekday ?d 7)))
  (rule (observed ?m ?n) :- (nominal-live ?d ?n :bz-mondayised) (bz-midweek ?d)
        (aggregate :max ?m ?x (weekday ?x 1) (< ?x ?d)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :bz-mondayised) (weekday ?d 5))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :bz-mondayised) (weekday ?d 7)))

(define-rule-module :vc-cap-274-sunday
    (:authority ("Public Holidays Act (Saint Vincent and the Grenadines) Cap. 274, as the Office of the Prime Minister applies it (the Act's text was not seen) — where a public holiday falls on a Sunday, the following Monday shall be observed as the public holiday (the lists keep the Sunday too)")
     :uri ("https://pmoffice.gov.vc/pmoffice/index.php/public-holidays")
     :needs ((weekday 7)))
  ;; The PMO lists print the Sunday and the Monday (2019-10-27, 2021-08-01).
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :vc-cap-274-sunday))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :vc-cap-274-sunday) (weekday ?d 7)))

(define-rule-module :vg-cap-199-s-5
    (:authority ("Public Holidays Act (Virgin Islands) Cap. 199 s. 5(b): no weekend rule in the Act; each year's proclamation and Cabinet list (2015-2027) moves a Saturday or Sunday holiday to the next free weekday, and this module states that practice (years with no proclamation are provisional)")
     :uri ("https://laws.gov.vg/sites/default/files/2025-12/SI%20No%2094%20of%202025-Proclamation%20declaring%20Public%20Holidays%20in%202026.pdf"))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :vg-cap-199-s-5) (not (weekend-dow ?d)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :vg-cap-199-s-5) (weekend-dow ?d)))

;;; --- Small European states (#166): each statute's own words ----------------

(define-rule-module :gi-bfda-s-2-orders
    (:authority ("Banking and Financial Dealings Act (Gibraltar) 1973-20 s. 2(2)-(3) — the Government may by order appoint bank and public holidays and another day in place of one; the Schedule: 27th December in a year in which 25th or 26th December is a Sunday"
                 "Bank and Public Holidays Orders 2000-2026 — each Order keeps a Saturday or Sunday holiday on the next weekday not already a holiday, and lists only that day; the Orders' other moves are rows in data/gi/proclaimed.sexp")
     :uri ("https://gibraltarlaws.gov.gi/uploads/legislations/banking-and-financial-dealings/1973-20/1973-20(14-06-07).pdf"))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :gi-bfda-s-2-orders) (not (weekend-dow ?d)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :gi-bfda-s-2-orders) (weekend-dow ?d)))

(define-rule-module :je-1952-schedule
    (:authority ("Public Holidays and Bank Holidays (Jersey) Act 1952 (R&O.3038), Schedule — New Year's Day, if a week day; the second day of January, if New Year's Day falls on a Sunday; the twenty-sixth day of December, if a week day; the twenty-seventh day of December, if either Christmas Day or the twenty-sixth day of December falls on a Sunday (a week day includes a Saturday: a Saturday 26 December needed its own Act in 1998 and 2009); Christmas Day is a customary holiday"
                 "Public Holidays and Bank Holidays (Jersey) Act 2004 (R&O.123/2004, in force 12 Oct 2004), inserting — the third day of January, if New Year's Day falls on a Saturday; the twenty-eighth day of December if Christmas Day falls on a Saturday")
     :uri ("https://web.archive.org/web/20241224061844/http://www.jerseylaw.je/laws/enacted/Pages/RO-3038.aspx"
           "https://www.jerseylaw.je/laws/enacted/Pages/RO-123-2004.aspx")
     :needs ((weekday 6 7)))
  ;; :je-1952-sunday-moves (New Year's Day to 11 Oct 2004, Boxing Day): a
  ;; Sunday gives the next free weekday instead.
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :je-1952-sunday-moves) (not (weekday ?d 7)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :je-1952-sunday-moves) (weekday ?d 7))
  ;; :je-2004-new-year: a Saturday stays and adds 3 January; a Sunday moves.
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :je-2004-new-year) (not (weekday ?d 7)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :je-2004-new-year) (weekend-dow ?d))
  ;; :je-1952-christmas stays; a Sunday adds the next free weekday (27th).
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :je-1952-christmas))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :je-1952-christmas) (weekday ?d 7))
  ;; :je-2004-christmas: a Saturday adds one too (28th, after Boxing Day's 27th).
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :je-2004-christmas))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :je-2004-christmas) (weekend-dow ?d)))

(define-rule-module :je-2010-schedule-1
    (:authority ("Public Holidays and Bank Holidays (Jersey) Act 2010 (R&O.96/2010), Schedule Part 1 — para 1: \"weekday\" means Monday to Friday; para 3: 1st January if it is a weekday, else Monday 3rd (Saturday) or Monday 2nd January (Sunday); para 7(2)-(5): 26th December if it is a weekday; Saturday → Monday 28th; Sunday → Monday 27th and Tuesday 28th; Monday → Tuesday 27th also")
     :uri ("https://www.jerseylaw.je/laws/current/PDFs/RO_96_2010.pdf"))
  ;; New Year's Day and Boxing Day move off the weekend; Christmas Day (a
  ;; customary holiday, para 7(1)) stays and takes the next free weekday:
  ;; together they give the days of para 7(3)-(5).
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :je-2010-schedule-1) (not (weekend-dow ?d)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :je-2010-schedule-1) (weekend-dow ?d))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :je-2010-christmas))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :je-2010-christmas) (weekend-dow ?d)))

(define-rule-module :je-liberation-day
    (:authority ("Public Holidays and Bank Holidays (Jersey) Act 2010 (R&O.96/2010), Schedule Part 1 para 5(2) — Liberation Day (9th May) is to be observed as a public holiday if it is a weekday or Saturday; no substitute (1952 Act Schedule: the ninth day of May, if a week day)")
     :uri ("https://www.jerseylaw.je/laws/current/PDFs/RO_96_2010.pdf")
     :needs ((weekday 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :je-liberation-day) (not (weekday ?d 7))))

(define-rule-module :gg-1994-sunday
    (:authority ("Public Holidays Ordinance, 1994 (Guernsey) s. 1 before the 2009 substitution — only Sunday substitutes were automatic: New Year's Day on a Sunday gives 2 January, Christmas Day or Boxing Day on a Sunday gives the next free weekday; Saturday substitutes needed their own Ordinance (1993, 1998, 2004). The 1994 text was not read: inferred from those Ordinances (secondary)")
     :uri ("https://web.archive.org/web/20250427183127/https://guernseylegalresources.gg/CHttpHandler.ashx?documentid=55185")
     :needs ((weekday 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :gg-1994-sunday))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :gg-1994-sunday) (weekday ?d 7)))

(define-rule-module :gg-2009-s-1
    (:authority ("Public Holidays Ordinance, 1994 (Guernsey) s. 1 as substituted by the Public Holidays Ordinance, 2009 (No. VI of 2010, in force 15 Dec 2009) — (a) New Year's Day, if a weekday; (b) 2nd January when New Year's Day falls on a Sunday; (c) 3rd January when it falls on a Saturday; (i) 26th December, Boxing Day, if a weekday; (j) 27th December when Christmas Day or Boxing Day falls on a Sunday; (k) 28th December when Christmas Day or Boxing Day falls on a Saturday; \"weekday\" does not include a Saturday")
     :uri ("https://web.archive.org/web/20230930101652/https://guernseylegalresources.gg/CHttpHandler.ashx?documentid=55179"))
  ;; :gg-2009-s-1 (New Year's Day, Boxing Day) moves off the weekend;
  ;; :gg-2009-christmas (Christmas Day, a customary holiday) stays and takes
  ;; the next free weekday: together the days of (j) and (k).
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :gg-2009-s-1) (not (weekend-dow ?d)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :gg-2009-s-1) (weekend-dow ?d))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :gg-2009-christmas))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :gg-2009-christmas) (weekend-dow ?d)))

(define-rule-module :mc-loi-798-art-1-al-2
    (:authority ("Loi n° 798 du 18 février 1966 portant fixation des jours fériés légaux (Monaco), art. 1er al. 2 — lorsque la fête du Prince régnant, le premier jour de l'an, le premier mai, les jours de l'Assomption, de la Toussaint et de la Noël tombent un dimanche, le lundi qui suit sera jour férié légal (the Direction du Travail circulars: « reporté au lundi », the Sunday is not listed)")
     :uri ("https://legimonaco.mc/tnc/loi/1966/02-18-798/")
     :needs ((weekday 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :mc-loi-798-art-1-al-2) (not (weekday ?d 7)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :mc-loi-798-art-1-al-2) (weekday ?d 7)))

(define-rule-module :ic-et-37-2-decree
    (:authority ("Estatuto de los Trabajadores (RDLeg 2/2015, before it RDLeg 1/1995) art. 37.2 and RD 2001/1983 art. 45.2-45.3 — the rest of a holiday on a Sunday moves to the Monday, but the autonomous communities may replace those Mondays with their own days; the Canary Islands decree of each year lists the region's days and never the Sunday, and names a Monday only when it chooses one (rows in data/ic/proclaimed.sexp)")
     :uri ("https://www.boe.es/buscar/act.php?id=BOE-A-2015-11430"
           "https://www.boe.es/buscar/act.php?id=BOE-A-1983-20906")
     :needs ((weekday 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :ic-et-37-2-decree) (not (weekday ?d 7))))

;; --- North Macedonia, Montenegro (#166) ---

(define-rule-module :mk-zakon-cl-3
    (:authority ("Закон за празниците на Република Македонија (Сл. весник 21/98, 18/07), чл. 3 — Доколку празниците од членот 2 паѓаат во недела, наредниот ден се смета за неработен; no further day when that day is already a holiday (programmes 2016, 2020, 2022); a Saturday is not replaced")
     :uri ("https://web.archive.org/web/20160303175740/http://www.mtsp.gov.mk/WBStorage/Files/zakon_praznici.pdf")
     :needs ((weekday 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :mk-zakon-cl-3))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :mk-zakon-cl-3) (weekday ?d 7)
        (next-day ?d ?m) (not (occupied ?m)) (sub-label ?n ?l)))

(define-rule-module :me-zakon-cl-3
    (:authority ("Zakon o državnim i drugim praznicima (Sl. list RCG 27/07; Sl. list CG 36/13, 145/21, 3/23, 30/23), čl. 2-3 — each holiday is kept two days, the day and the next; Ukoliko je praznik nedjelja, neradna su dva naredna dana. Ukoliko je drugi praznični dan nedjelja, neradni je prvi naredni dan; a Saturday is not replaced (Ministry notice 09.11.2026)")
     :uri ("https://www.paragraf.me/propisi-crnegore/zakon-o-drzavnim-i-drugim-praznicima.html"
           "https://www.gov.me/clanak/obavjestenje-o-neradnim-danima-povodom-njegosevog-dana")
     :needs ((weekday 7)))
  ;; Both days are rules; a Sunday first day arrives on the Tuesday (the
  ;; Monday is the second day), a Sunday second day on the Monday.
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :me-zakon-cl-3))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :me-zakon-cl-3) (weekday ?d 7)))

;; --- Kosovo, Albania, Isle of Man (#166) ---

(define-rule-module :xk-ligji-03-l-064-neni-4
    (:authority ("Ligji Nr. 03/L-064 për festat zyrtare në Republikën e Kosovës, neni 4 — Kur ditët e festave zyrtare të cekura në nenin 2 bien ditën e shtunë ose të diel, ditë pushimi do të jenë ditët pasardhëse të punës (the 2024 and 2025 calendars list the weekend day and the rest day)")
     :uri ("https://gzk.rks-gov.net/ActDetail.aspx?ActID=2539"))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :xk-ligji-03-l-064-neni-4))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :xk-ligji-03-l-064-neni-4) (weekend-dow ?d)))

(define-rule-module :al-ligji-7651
    (:authority ("Ligji nr. 7651, datë 21.12.1992 Për festat zyrtare e ditët përkujtimore (i ndryshuar); Kodi i Punës neni 86 — kur festa apo festat zyrtare bie/bien në ditën apo ditët e pushimit javor (e shtunë dhe/ose e diel), pushimi shtyhet në ditën apo ditët pasardhëse të punës (e hënë dhe e martë): the Bank of Albania lists 2021-2027; the law text was not read (secondary)")
     :uri ("https://www.bankofalbania.org/Shtypi/Kalendari_i_festave_zyrtare_2026/"
           "https://inspektoriatipunes.gov.al/wp-content/uploads/2025/04/ADDITIONAL-REMUNERATION-11.3.2025.pdf"))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :al-ligji-7651))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :al-ligji-7651) (weekend-dow ?d)))

(define-rule-module :im-gov-lists
    (:authority ("Isle of Man Government bank holiday lists 2013-2026 (gov.im) — a Saturday or Sunday holiday is kept on the next weekday not already a holiday, and the list names only that day; the Bank Holidays Act 1989 was not read (secondary)")
     :uri ("http://web.archive.org/web/20260913154716id_/https://www.gov.im/categories/home-and-neighbourhood/bank-holidays/"))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :im-gov-lists) (not (weekend-dow ?d)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :im-gov-lists) (weekend-dow ?d)))

;; --- Indian Ocean Territories, Dutch Caribbean (#166) ---

(define-rule-module :iot-second-schedule-item-13
    (:authority ("Public and Bank Holidays Act 1972 (WA)(CKI) and (WA)(CI), Second Schedule as substituted by the Cocos (Keeling) Islands Applied Laws Ordinance 1992 and the Christmas Island Applied Laws Ordinance 1992, Sch. 1 Part 29, item 13 — If a day referred to in item … falls on a Saturday or Sunday—the immediately following Monday (the notices print only the Monday, 'in lieu of')")
     :uri ("https://www.legislation.gov.au/F2006B01318/latest/text"
           "https://www.legislation.gov.au/F2006B00507/latest/text")
     :needs ((weekday 6 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :iot-second-schedule-item-13)
        (not (weekday ?d 6)) (not (weekday ?d 7)))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :iot-second-schedule-item-13) (weekday ?d 6)
        (next-day ?d ?s) (next-day ?s ?m) (sub-label ?n ?l))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :iot-second-schedule-item-13) (weekday ?d 7)
        (next-day ?d ?m) (sub-label ?n ?l)))

(define-rule-module :iot-second-schedule-items-14-15
    (:authority ("Public and Bank Holidays Act 1972 (WA)(CKI) and (WA)(CI), Second Schedule as substituted by the Applied Laws Ordinances 1992, Sch. 1 Part 29, items 14-15 — If the day … falls on a Saturday—the immediately following Monday; … on a Sunday or Monday—the immediately following Tuesday (Boxing Day; on Christmas Island also Chinese New Year Day 2)")
     :uri ("https://www.legislation.gov.au/F2006B01318/latest/text"
           "https://www.legislation.gov.au/F2006B00507/latest/text")
     :needs ((weekday 1 6 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :iot-second-schedule-items-14-15)
        (not (weekday ?d 6)) (not (weekday ?d 7)) (not (weekday ?d 1)))
  ;; Saturday + 2 is the Monday, Sunday + 2 and Monday + 1 the Tuesday.
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :iot-second-schedule-items-14-15) (weekday ?d 6)
        (next-day ?d ?s) (next-day ?s ?m) (sub-label ?n ?l))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :iot-second-schedule-items-14-15) (weekday ?d 7)
        (next-day ?d ?s) (next-day ?s ?m) (sub-label ?n ?l))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :iot-second-schedule-items-14-15) (weekday ?d 1)
        (next-day ?d ?m) (sub-label ?n ?l)))

;; --- Tonga, French Polynesia, Cook Islands, Norfolk Island, American Samoa, Suriname (#166) ---

(define-rule-module :to-cap-8-11-s-2-proviso
    (:authority ("Public Holidays Act (Cap. 8.11) s. 2 proviso, as replaced by Act 10 of 2010 (in force 2010-05-21) — when any public holiday specified, except Christmas Day, the day immediately succeeding Christmas Day, New Years Day, Good Friday, Easter Monday, ANZAC Day, Birthday of the reigning Sovereign and Birthday of the Heir to the Crown, falls upon a Thursday, Friday, Saturday or Sunday, that public holiday shall be celebrated on the next following Monday; and if it falls on a Tuesday or Wednesday, … on the Monday before the actual public holiday")
     :uri ("http://web.archive.org/web/20240531232255/https://ago.gov.to/cms/images/LEGISLATION/PRINCIPAL/1919/1919-0008/PublicHolidaysAct_3.pdf")
     :needs ((weekday 1 2 3) monday-near))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :to-cap-8-11-s-2-proviso) (weekday ?d 1))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :to-cap-8-11-s-2-proviso) (weekday ?d 2)
        (monday-before ?d ?m) (sub-label ?n ?l))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :to-cap-8-11-s-2-proviso) (weekday ?d 3)
        (monday-before ?d ?m) (sub-label ?n ?l))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :to-cap-8-11-s-2-proviso)
        (not (weekday ?d 1)) (not (weekday ?d 2)) (not (weekday ?d 3))
        (monday-after ?d ?m) (sub-label ?n ?l)))

(define-rule-module :to-cap-8-11-s-2-further-proviso
    (:authority ("Public Holidays Act (Cap. 8.11) s. 2 further proviso, inserted by Act 5 of 2013 (in force 2013-06-28) — the Birthday of the reigning Sovereign of Tonga and the Birthday of the Heir to the Crown of Tonga shall be celebrated on the day it falls, unless it falls on a Sunday in which case it would be celebrated on the next following Monday")
     :uri ("http://web.archive.org/web/20240531232255/https://ago.gov.to/cms/images/LEGISLATION/PRINCIPAL/1919/1919-0008/PublicHolidaysAct_3.pdf"
           "http://web.archive.org/web/20250128143333/http://www.paclii.org/to/legis/num_act/pha2013243/")
     :needs ((weekday 7) monday-near))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :to-cap-8-11-s-2-further-proviso) (not (weekday ?d 7)))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :to-cap-8-11-s-2-further-proviso) (weekday ?d 7)
        (monday-after ?d ?m) (sub-label ?n ?l)))

;; Cook Islands, Norfolk Island.

(define-rule-module :ck-pha-1999-s-3-2
    (:authority ("Public Holidays Act 1999 (Cook Islands) s. 3(2) — where a public holiday (other than a Sunday and ANZAC Day) falls on a Saturday or a Sunday, the holiday shall be observed on the following Monday; Christmas Day and Boxing Day, New Year's Day and the day following it on a Saturday and Sunday are observed on the next Monday and Tuesday")
     :uri ("http://web.archive.org/web/20250129183702/http://www.paclii.org/ck/legis/num_act/pha1999163/"))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :ck-pha-1999-s-3-2) (not (weekend-dow ?d)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :ck-pha-1999-s-3-2) (weekend-dow ?d)))

(define-rule-module :nf-ea-s-9-weekend-monday
    (:authority ("Employment Act 1988 (NI) s. 9(a), (g) as substituted by F2016L01949 (from 2017) — New Year's Day, Bounty Day: the day and, if that day is a Saturday or Sunday, the next Monday")
     :uri ("https://www.legislation.gov.au/C2015Q00125/2022-09-20/text")
     :needs ((weekday 6 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :nf-ea-s-9-weekend-monday))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :nf-ea-s-9-weekend-monday) (weekday ?d 6)
        (next-day ?d ?s) (next-day ?s ?m) (sub-label ?n ?l))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :nf-ea-s-9-weekend-monday) (weekday ?d 7)
        (next-day ?d ?m) (sub-label ?n ?l)))

(define-rule-module :nf-ea-s-9-sunday-monday
    (:authority ("Employment Act 1988 (NI) s. 9(c) as substituted by F2016L01949 — Foundation Day: 6 March and, if that day is a Sunday, the next Monday")
     :uri ("https://www.legislation.gov.au/C2015Q00125/2022-09-20/text")
     :needs ((weekday 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :nf-ea-s-9-sunday-monday))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :nf-ea-s-9-sunday-monday) (weekday ?d 7)
        (next-day ?d ?m) (sub-label ?n ?l)))

(define-rule-module :nf-ea-s-9-b
    (:authority ("Employment Act 1988 (NI) s. 9(b) as substituted by F2016L01949 — Australia Day: 26 January, or, if that day is a Saturday or Sunday, the next Monday")
     :uri ("https://www.legislation.gov.au/C2015Q00125/2022-09-20/text")
     :needs ((weekday 6 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :nf-ea-s-9-b) (not (weekday ?d 6)) (not (weekday ?d 7)))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :nf-ea-s-9-b) (weekday ?d 6)
        (next-day ?d ?s) (next-day ?s ?m) (sub-label ?n ?l))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :nf-ea-s-9-b) (weekday ?d 7)
        (next-day ?d ?m) (sub-label ?n ?l)))

(define-rule-module :nf-ea-s-9-k-l
    (:authority ("Employment Act 1988 (NI) s. 9(k)-(l) as substituted by F2016L01949 (from 2016) — Christmas Day: 25 December and, if that day is a Saturday or Sunday, 27 December; Boxing Day: 26 December and, if that day is a Saturday or Sunday, 28 December")
     :uri ("https://www.legislation.gov.au/C2015Q00125/2022-09-20/text")
     :needs ((weekday 6 7) next-day))
  ;; 27 and 28 December are two days after the 25th and 26th.
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :nf-ea-s-9-k-l))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :nf-ea-s-9-k-l) (weekend-dow ?d)
        (next-day ?d ?s) (next-day ?s ?m) (sub-label ?n ?l)))

;; Brunei, Bahrain, Aruba, Puerto Rico.

(define-rule-module :bn-pmo-circular-in-lieu
    (:authority ("PMO circulars on public holidays (Surat Keliling Jabatan Perdana Menteri 11/2005, 8/2009, 8/2017, 11/2018, 6/2019, 10/2021, 4/2022, 4/2023) — a holiday on a Friday or Sunday (the weekly rest days) is replaced 'sebagai ganti' by the next day that is no rest day and no holiday (Friday -> Saturday, Sunday -> Monday); a Saturday holiday stays")
     :uri ("http://web.archive.org/web/20220125022931/http://jpm.gov.bn/Circulars%20PDF%20Library/jpmsk06-2019.pdf"
           "http://web.archive.org/web/20250428091155/https://www.jpm.gov.bn/Circulars%20PDF%20Library/jpmsk04-2023.pdf"))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :bn-pmo-circular-in-lieu) (not (weekend-dow ?d)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :bn-pmo-circular-in-lieu) (weekend-dow ?d)))

(define-rule-module :bh-pm-circular-compensation
    (:authority ("Prime Minister's holiday circulars 2021-2026 (pmo.gov.bh) — a holiday on the weekly holiday (Friday, Saturday) stays and is compensated by the next working day that is no holiday (New Year 2022 -> Sunday 2 January; Ashura 2025 -> Monday 7 July; Eid al-Adha 2026 -> Sunday 31 May)")
     :uri ("https://www.pmo.gov.bh/en/article/hrh-the-crown-prince-and-prime-minister-issues-new-year-holiday-circular"
           "https://www.pmo.gov.bh/en/article/hrh-the-crown-prince-and-prime-minister-issues-ashura-holiday-circular-1447"
           "https://www.pmo.gov.bh/en/article/hrh-the-crown-prince-and-prime-minister-issues-circular-on-the-eid-al-adha-holiday-2026"))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :bh-pm-circular-compensation))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :bh-pm-circular-compensation) (weekend-dow ?d)))

(define-rule-module :aw-av-2013-art-22-2
    (:authority ("Arbeidsverordening 2013 (AB 2013 no. 14) art. 22(2) — Indien de Dag van de Arbeid op een zondag valt of op een dag dat wordt aangemerkt als feest- en herdenkingsdag, wordt de eerstvolgende werkdag als de Dag van de Arbeid aangemerkt; a Saturday stays. The clash (Ascension Day on 1 May) next falls in 2160, so only the Sunday case is a rule")
     :uri ("https://web.archive.org/web/20250212184919/https://cuatro.sim-cdn.nl/arubaoverheid2858bd/uploads/ab2013no.14_0.pdf?cb=WDbZKYCl")
     :needs ((weekday 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :aw-av-2013-art-22-2) (not (weekday ?d 7)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :aw-av-2013-art-22-2) (weekday ?d 7)))

(define-rule-module :pr-cp-art-387
    (:authority ("Código Político de 1902 art. 387 (1 L.P.R.A. § 71) as amended by Ley 111-2014 — Siempre que cualquiera de dichos días ocurriere en domingo, será día de fiesta el lunes siguiente (the Sunday is a día de fiesta too); no Saturday rule")
     :uri ("https://www.lexjuris.com/lexlex/Leyes2014/lexl2014111.htm")
     :needs ((weekday 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :pr-cp-art-387))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :pr-cp-art-387) (weekday ?d 7)
        (next-day ?d ?m) (sub-label ?n ?l)))

;; Africa (#166): Mauritius, Namibia, Saint Helena, Botswana.

(define-rule-module :mu-pha-s-3-3
    (:authority ("Public Holidays Act (Mauritius) s. 3(3) as replaced by the Economic and Financial Measures (Miscellaneous Provisions) Act 2026 s. 46 (in force 2026-08-13) — Where any day specified in the second column of the Third Schedule falls on a Sunday, the following day shall be observed as public holiday; the Sunday stays (First Schedule item 1: Sundays); no Saturday rule, no rule for two holidays on one day")
     :uri ("https://mauritiusassembly.govmu.org/mauritiusassembly/wp-content/uploads/2026/08/Act1326.pdf")
     :needs ((weekday 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :mu-pha-s-3-3))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :mu-pha-s-3-3) (weekday ?d 7)
        (next-day ?d ?m) (sub-label ?n ?l)))

(define-rule-module :na-pha-1990-s-1-2
    (:authority ("Public Holidays Act, 1990 (Namibia, Act 26 of 1990) s. 1(2) — When a public holiday falls on a Sunday the following Monday shall also be a public holiday, unless that Monday is a public holiday; no Saturday rule")
     :uri ("http://web.archive.org/web/20251016005359/https://namiblii.org/akn/na/act/1990/26/eng@2004-12-17")
     :needs ((weekday 6 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :na-pha-1990-s-1-2))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :na-pha-1990-s-1-2) (weekday ?d 7)
        (next-day ?d ?m) (not (weekend-dow ?m)) (not (occupied ?m)) (sub-label ?n ?l)))

(define-rule-module :sh-cap-158-s-2-2
    (:authority ("Public Holidays Ordinance (Saint Helena, Cap. 158) s. 2(2) (Ord 5/1981, Ord 2/1988) — If Christmas Day falls on a Saturday or Sunday, the following Tuesday will be observed as a public holiday; the yearly lists print only the Tuesday (2021, 2022, 2027). Other weekend holidays move only by proclamation (s. 2(3)): data rows")
     :uri ("https://web.archive.org/web/20231129081100/https://www.sainthelena.gov.sh/wp-content/uploads/2013/01/Public-Holidays-Ordinance.pdf")
     :needs ((weekday 6 7) monday-near next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :sh-cap-158-s-2-2) (not (weekday ?d 6)) (not (weekday ?d 7)))
  (rule (observed ?t ?l) :- (nominal-live ?d ?n :sh-cap-158-s-2-2) (weekday ?d 6)
        (monday-after ?d ?m) (next-day ?m ?t) (sub-label ?n ?l))
  (rule (observed ?t ?l) :- (nominal-live ?d ?n :sh-cap-158-s-2-2) (weekday ?d 7)
        (monday-after ?d ?m) (next-day ?m ?t) (sub-label ?n ?l)))

(define-rule-module :bw-cap-03-07-s-2-1-i
    (:authority ("Public Holidays Act (Botswana, Cap. 03:07, consolidation in force 2006-09-15) s. 2(1) proviso (i) — when any of the said days fall on a Sunday the following Monday shall be observed as a public holiday (no further day when that Monday is a Schedule day: proviso (ii) covers those)")
     :uri ("https://web.archive.org/web/20231103081712/http://www.ilo.org/dyn/travail/docs/1766/Public%20Holidays%20Act.pdf")
     :needs ((weekday 6 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :bw-cap-03-07-s-2-1-i))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :bw-cap-03-07-s-2-1-i) (weekday ?d 7)
        (next-day ?d ?m) (not (weekend-dow ?m)) (not (occupied ?m)) (sub-label ?n ?l)))

(define-rule-module :bw-cap-03-07-s-2-1-ii
    (:authority ("Public Holidays Act (Botswana, Cap. 03:07) s. 2(1) provisos (i) and (ii) — a Sunday gives the following Monday; if 2nd January, 1st October or Boxing Day falls on a Monday, the following Tuesday shall be observed as a public holiday")
     :uri ("https://web.archive.org/web/20231103081712/http://www.ilo.org/dyn/travail/docs/1766/Public%20Holidays%20Act.pdf")
     :needs ((weekday 1 6 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :bw-cap-03-07-s-2-1-ii))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :bw-cap-03-07-s-2-1-ii) (weekday ?d 7)
        (next-day ?d ?m) (not (weekend-dow ?m)) (not (occupied ?m)) (sub-label ?n ?l))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :bw-cap-03-07-s-2-1-ii) (weekday ?d 1)
        (next-day ?d ?m) (sub-label ?n ?l)))

(define-rule-module :bw-cap-03-07-s-2-1-iii
    (:authority ("Public Holidays Act (Botswana, Cap. 03:07) s. 2(1) provisos (i) and (iii) — Botswana Day on a Sunday gives the following Monday (1 October, a Schedule day; then proviso (ii) gives the Tuesday); when Botswana Day falls on a Saturday, the next following Monday shall be observed as a public holiday (also the Monday of 1 October on a Sunday; no third day)")
     :uri ("https://web.archive.org/web/20231103081712/http://www.ilo.org/dyn/travail/docs/1766/Public%20Holidays%20Act.pdf")
     :needs ((weekday 6 7) next-day monday-near))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :bw-cap-03-07-s-2-1-iii))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :bw-cap-03-07-s-2-1-iii) (weekday ?d 7)
        (next-day ?d ?m) (not (weekend-dow ?m)) (not (occupied ?m)) (sub-label ?n ?l))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :bw-cap-03-07-s-2-1-iii) (weekday ?d 6)
        (monday-after ?d ?m) (sub-label ?n ?l)))

;; Africa (#166): Equatorial Guinea, São Tomé and Príncipe.

(define-rule-module :gq-decreto-9-2007-art-4
    (:authority ("Decreto Núm. 9/2007, de 5 de febrero (Guinea Ecuatorial), art. 4 — Cuando una de las fiestas reconocidas en esta disposición recayera en un día inhábil, también será feriado el primer día hábil siguiente; Sunday read as the día inhábil (whether Saturday is one is not settled: the labour law was not read)")
     :uri ("https://web.archive.org/web/20250518185011/https://boe.gob.gq/files/Decreto%20de%20Fijaci%C3%B3n%20de%20los%20D%C3%ADas%20Feriados%20en%20Guinea%20Ecuatorial.pdf")
     :needs ((weekday 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :gq-decreto-9-2007-art-4))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :gq-decreto-9-2007-art-4) (weekday ?d 7)))

(define-rule-module :st-ct-2019-art-185-2
    (:authority ("Código do Trabalho (São Tomé e Príncipe, Lei n.º 6/2019, in force 2019-07-10) art. 185.º n.º 2 — Quando determinado feriado obrigatório calhe num sábado este é antecipado para a sexta-feira anterior e se no domingo, transita para a segunda-feira seguinte; the text names no other day, also when that day is already a holiday")
     :uri ("https://bwcimplementation.org/sites/default/files/resource/ST_Labour%20Code_PT.pdf")
     :needs ((weekday 6 7) next-day))
  (rule (in-lieu ?d ?n ?d) :- (nominal-live ?d ?n :st-ct-2019-art-185-2) (not (weekend-dow ?d)))
  (rule (in-lieu ?f ?n ?d) :- (nominal-live ?d ?n :st-ct-2019-art-185-2) (weekday ?d 6) (next-day ?f ?d))
  (rule (in-lieu ?m ?n ?d) :- (nominal-live ?d ?n :st-ct-2019-art-185-2) (weekday ?d 7) (next-day ?d ?m))
  (rule (observed ?d ?n) :- (in-lieu ?d ?n ?d))
  (rule (observed ?t ?l) :- (in-lieu ?t ?n ?d) (/= ?t ?d) (sub-label ?n ?l)))

;; Oceania (#166): Marshall Islands.

(define-rule-module :mh-mirc-ch-9-s-902
    (:authority ("Public Holidays Act 1988 (Marshall Islands, 1 MIRC Ch. 9) § 902 proviso — if any public holiday referred to in the Schedule hereto falls on a Saturday, the Friday preceding or if it falls on a Sunday the following Monday shall be a public holiday, unless otherwise directed by the Public Service Commission in consultation with the Cabinet. The Schedule day stays a holiday; the Friday or Monday is added")
     :uri ("https://rmiparliament.org/cms/images/LEGISLATION/PRINCIPAL/1988/1988-0016/1988-0016_2.pdf")
     :needs ((weekday 6 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :mh-mirc-ch-9-s-902))
  (rule (observed ?f ?l) :- (nominal-live ?d ?n :mh-mirc-ch-9-s-902) (weekday ?d 6)
        (next-day ?f ?d) (sub-label ?n ?l))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :mh-mirc-ch-9-s-902) (weekday ?d 7)
        (next-day ?d ?m) (sub-label ?n ?l)))

;; Oceania (#166): Tuvalu.

(define-rule-module :tv-pha-s-2-1
    (:authority ("Public Holidays Act (Tuvalu, Cap. 4.50, 2022 Rev.; Cap. 22.10, 2008 Rev.) s. 2(1) proviso — if any public holiday falls on a Saturday or a Sunday, the Monday next following shall be a public holiday unless otherwise ordered by the Minister by notice; the day itself stays a public holiday")
     :uri ("https://www.tuvalu-legislation.tv/cms/images/LEGISLATION/PRINCIPAL/1937/1937-0005/1937-0005_2.pdf")
     :needs ((weekday 6 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :tv-pha-s-2-1))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :tv-pha-s-2-1) (weekday ?d 6)
        (next-day ?d ?s) (next-day ?s ?m) (sub-label ?n ?l))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :tv-pha-s-2-1) (weekday ?d 7)
        (next-day ?d ?m) (sub-label ?n ?l)))

(define-rule-module :tv-pha-s-2-3
    (:authority ("Public Holidays Act (Tuvalu, Cap. 4.50, 2022 Rev.; Cap. 22.10, 2008 Rev.) s. 2(1) proviso and s. 2(3) — 2 October and 26 December: on a Saturday the Monday next following (s. 2(1)); when either day falls on a Sunday the Monday and Tuesday next following shall be public holidays, and when either day falls on a Monday the Tuesday next following (s. 2(3)); the day itself stays a public holiday")
     :uri ("https://www.tuvalu-legislation.tv/cms/images/LEGISLATION/PRINCIPAL/1937/1937-0005/1937-0005_2.pdf")
     :needs ((weekday 1 6 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :tv-pha-s-2-3))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :tv-pha-s-2-3) (weekday ?d 6)
        (next-day ?d ?s) (next-day ?s ?m) (sub-label ?n ?l))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :tv-pha-s-2-3) (weekday ?d 7)
        (next-day ?d ?m) (sub-label ?n ?l))
  (rule (observed ?t ?l) :- (nominal-live ?d ?n :tv-pha-s-2-3) (weekday ?d 7)
        (next-day ?d ?m) (next-day ?m ?t) (sub-label ?n ?l))
  (rule (observed ?t ?l) :- (nominal-live ?d ?n :tv-pha-s-2-3) (weekday ?d 1)
        (next-day ?d ?t) (sub-label ?n ?l)))

;; Oceania (#166): Kiribati.

(define-rule-module :ki-pho-cap-81-s-2-1
    (:authority ("Public Holidays Ordinance (Kiribati, Cap. 81, Laws of the Gilbert Islands Revised Edition 1977) s. 2(1) proviso — if any public holiday falls on a Saturday or a Sunday, the Monday next following shall be a public holiday unless otherwise ordered by the Minister by notice; the day itself stays a public holiday")
     :uri ("http://web.archive.org/web/2024/http://www.paclii.org/ki/legis/consol_act/pho216/")
     :needs ((weekday 6 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :ki-pho-cap-81-s-2-1))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :ki-pho-cap-81-s-2-1) (weekday ?d 6)
        (next-day ?d ?s) (next-day ?s ?m) (sub-label ?n ?l))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :ki-pho-cap-81-s-2-1) (weekday ?d 7)
        (next-day ?d ?m) (sub-label ?n ?l)))

(define-rule-module :ki-pho-cap-81-s-2-3
    (:authority ("Public Holidays Ordinance (Kiribati, Cap. 81, Revised Edition 1977) s. 2(1) proviso and s. 2(3) — 26 December: on a Saturday the Monday next following (s. 2(1)); when the 26th day of December falls on a Sunday the Monday and Tuesday next following shall be public holidays, and when it falls on a Monday the Tuesday next following (s. 2(3)); the day itself stays a public holiday")
     :uri ("http://web.archive.org/web/2024/http://www.paclii.org/ki/legis/consol_act/pho216/")
     :needs ((weekday 1 6 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :ki-pho-cap-81-s-2-3))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :ki-pho-cap-81-s-2-3) (weekday ?d 6)
        (next-day ?d ?s) (next-day ?s ?m) (sub-label ?n ?l))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :ki-pho-cap-81-s-2-3) (weekday ?d 7)
        (next-day ?d ?m) (sub-label ?n ?l))
  (rule (observed ?t ?l) :- (nominal-live ?d ?n :ki-pho-cap-81-s-2-3) (weekday ?d 7)
        (next-day ?d ?m) (next-day ?m ?t) (sub-label ?n ?l))
  (rule (observed ?t ?l) :- (nominal-live ?d ?n :ki-pho-cap-81-s-2-3) (weekday ?d 1)
        (next-day ?d ?t) (sub-label ?n ?l)))
;; Oceania (#166): Micronesia (Federated States of).

(define-rule-module :fm-fsmc-1-s-602
    (:authority ("1 F.S.M.C. § 602 (PL 1-28 § 1; PL 4-86 § 2) — All holidays set forth in section 601 of this chapter shall, if they occur on a Saturday, be observed on the preceding Friday, and shall, if they occur on a Sunday, be observed on the following Monday. The day moves: the Saturday or Sunday is not a holiday; the text names no other day, also when that Friday or Monday is already a holiday")
     :uri ("http://fsmlaw.org/fsm/code/title01/t1ch6_2014.html")
     :needs ((weekday 6 7) next-day))
  (rule (in-lieu ?d ?n ?d) :- (nominal-live ?d ?n :fm-fsmc-1-s-602) (not (weekday ?d 6)) (not (weekday ?d 7)))
  (rule (in-lieu ?f ?n ?d) :- (nominal-live ?d ?n :fm-fsmc-1-s-602) (weekday ?d 6) (next-day ?f ?d))
  (rule (in-lieu ?m ?n ?d) :- (nominal-live ?d ?n :fm-fsmc-1-s-602) (weekday ?d 7) (next-day ?d ?m))
  (rule (observed ?d ?n) :- (in-lieu ?d ?n ?d))
  (rule (observed ?t ?l) :- (in-lieu ?t ?n ?d) (/= ?t ?d) (sub-label ?n ?l)))
;; Oceania (#166): Solomon Islands.

(define-rule-module :sb-pha-cap-151-s-2-1
    (:authority ("Public Holidays Act (Solomon Islands, Cap. 151, 1996 Edition) s. 2(1) proviso — if any public holiday falls on a Sunday the Monday next following shall be a public holiday unless otherwise ordered by the Minister by notice; the Sunday stays (the 2017 notice LN 68 of 2016 lists both); a Saturday is not moved")
     :uri ("http://www.paclii.org/sb/legis/consol_act/pha163/")
     :needs ((weekday 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :sb-pha-cap-151-s-2-1))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :sb-pha-cap-151-s-2-1) (weekday ?d 7)
        (next-day ?d ?m) (sub-label ?n ?l)))

(define-rule-module :sb-pha-cap-151-s-2-2
    (:authority ("Public Holidays Act (Solomon Islands, Cap. 151, 1996 Edition) s. 2(1) proviso and s. 2(2) — the twenty-sixth day of December on a Sunday gives the Monday next following (s. 2(1)); when the twenty-sixth day of December falls on a Monday the day following shall be a public holiday (s. 2(2)); the day itself stays")
     :uri ("http://www.paclii.org/sb/legis/consol_act/pha163/")
     :needs ((weekday 1 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :sb-pha-cap-151-s-2-2))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :sb-pha-cap-151-s-2-2) (weekday ?d 7)
        (next-day ?d ?m) (sub-label ?n ?l))
  (rule (observed ?t ?l) :- (nominal-live ?d ?n :sb-pha-cap-151-s-2-2) (weekday ?d 1)
        (next-day ?d ?t) (sub-label ?n ?l)))
;; Oceania (#166): Nauru.

(define-rule-module :nr-psa-2016-s-81-2-a
    (:authority ("Public Service Act 2016 (Nauru, No. 11 of 2016) s. 81(2)(a) — if a public holiday other than Independence Day or Christmas Day falls on a Saturday or Sunday, there is no holiday on the day and instead the following Monday is a holiday in the public service (moves)")
     :uri ("http://www.paclii.org/nr/legis/num_act/psa2016152/"
           "http://web.archive.org/web/20241227074925/http://www.paclii.org/nr/legis/num_act/psa2016152/")
     :needs ((weekday 6 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :nr-psa-2016-s-81-2-a)
        (not (weekday ?d 6)) (not (weekday ?d 7)))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :nr-psa-2016-s-81-2-a) (weekday ?d 6)
        (next-day ?d ?s) (next-day ?s ?m) (sub-label ?n ?l))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :nr-psa-2016-s-81-2-a) (weekday ?d 7)
        (next-day ?d ?m) (sub-label ?n ?l)))

(define-rule-module :nr-psa-2016-s-81-2-b
    (:authority ("Public Service Act 2016 (Nauru) s. 81(2)(b) — if Independence Day falls on a Saturday or Sunday, there is no holiday on the day and instead the following Monday and Tuesday are holidays in the public service (moves)")
     :uri ("http://www.paclii.org/nr/legis/num_act/psa2016152/"
           "http://web.archive.org/web/20241227074925/http://www.paclii.org/nr/legis/num_act/psa2016152/")
     :needs ((weekday 6 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :nr-psa-2016-s-81-2-b)
        (not (weekday ?d 6)) (not (weekday ?d 7)))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :nr-psa-2016-s-81-2-b) (weekday ?d 6)
        (next-day ?d ?s) (next-day ?s ?m) (sub-label ?n ?l))
  (rule (observed ?t ?l) :- (nominal-live ?d ?n :nr-psa-2016-s-81-2-b) (weekday ?d 6)
        (next-day ?d ?s) (next-day ?s ?m) (next-day ?m ?t) (sub-label ?n ?l))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :nr-psa-2016-s-81-2-b) (weekday ?d 7)
        (next-day ?d ?m) (sub-label ?n ?l))
  (rule (observed ?t ?l) :- (nominal-live ?d ?n :nr-psa-2016-s-81-2-b) (weekday ?d 7)
        (next-day ?d ?m) (next-day ?m ?t) (sub-label ?n ?l)))

(define-rule-module :nr-psa-2016-s-81-2-c-d
    (:authority ("Public Service Act 2016 (Nauru) s. 81(2)(c), (d) — if Christmas Day falls on a Sunday, there is no holiday on the day and instead the following Tuesday is a holiday in the public service; if Christmas Day falls on a Saturday, there is no holiday on the day or for Boxing Day on the following Sunday and instead the following Monday and Tuesday are holidays in the public service (moves)")
     :uri ("http://www.paclii.org/nr/legis/num_act/psa2016152/"
           "http://web.archive.org/web/20241227074925/http://www.paclii.org/nr/legis/num_act/psa2016152/")
     :needs ((weekday 6 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :nr-psa-2016-s-81-2-c-d)
        (not (weekday ?d 6)) (not (weekday ?d 7)))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :nr-psa-2016-s-81-2-c-d) (weekday ?d 6)
        (next-day ?d ?s) (next-day ?s ?m) (sub-label ?n ?l))
  (rule (observed ?t ?l) :- (nominal-live ?d ?n :nr-psa-2016-s-81-2-c-d) (weekday ?d 6)
        (next-day ?d ?s) (next-day ?s ?m) (next-day ?m ?t) (sub-label ?n ?l))
  (rule (observed ?t ?l) :- (nominal-live ?d ?n :nr-psa-2016-s-81-2-c-d) (weekday ?d 7)
        (next-day ?d ?m) (next-day ?m ?t) (sub-label ?n ?l)))

(define-rule-module :nr-psa-2016-s-81-2-a-d
    (:authority ("Public Service Act 2016 (Nauru) s. 81(2)(a), (d) — Boxing Day: on a Saturday there is no holiday on the day and the following Monday is a holiday (para (a)); on a Sunday (Christmas Day on the Saturday) there is no holiday for Boxing Day and the Monday and Tuesday that para (d) gives stand for both days (moves)")
     :uri ("http://www.paclii.org/nr/legis/num_act/psa2016152/"
           "http://web.archive.org/web/20241227074925/http://www.paclii.org/nr/legis/num_act/psa2016152/")
     :needs ((weekday 6 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :nr-psa-2016-s-81-2-a-d)
        (not (weekday ?d 6)) (not (weekday ?d 7)))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :nr-psa-2016-s-81-2-a-d) (weekday ?d 6)
        (next-day ?d ?s) (next-day ?s ?m) (sub-label ?n ?l)))

;; Oceania (#166): Palau.

(define-rule-module :pw-pnca-1-s-702
    (:authority ("Palau National Code Annotated, Title 1, § 702(a) (RPPL 2-15 § 2, re-enacted by RPPL 10-15 § 1, 2017) — if any of the holidays enumerated in section 701 falls on Sunday, the following Monday shall be observed as a holiday; if on Saturday, the preceding Friday shall be observed as a holiday. The § 701 day stays a legal holiday; the Friday or Monday is added. Not applied to days the President declares (not 'enumerated in section 701')")
     :uri ("http://www.paclii.org/pw/legis/consol_act/pncgpt1409.pdf"
           "http://web.archive.org/web/2025/https://paclii.org/pw/legis/num_act/fdrn10152017172.pdf")
     :needs ((weekday 6 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :pw-pnca-1-s-702))
  (rule (observed ?f ?l) :- (nominal-live ?d ?n :pw-pnca-1-s-702) (weekday ?d 6)
        (next-day ?f ?d) (sub-label ?n ?l))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :pw-pnca-1-s-702) (weekday ?d 7)
        (next-day ?d ?m) (sub-label ?n ?l)))

;; Oceania (#166): Samoa.

(define-rule-module :ws-pha-2008-s-2-l
    (:authority ("Public Holidays Act 2008 (Samoa, No. 3, consolidated to 31 Dec 2022) s. 2 'public holiday' para (l) — the Monday after the days referred to in paragraphs (a), (b), (c), (d) and (h) where that day falls on a Sunday; the Sunday stays (the MCIL lists print both); a Saturday is not moved. Para (h) is Mothers' Day (always a Monday): applied to Independence Day (i) as the Ministry of Commerce, Industry and Labour does (1 June 2025 -> 2 June)")
     :uri ("http://web.archive.org/web/20241230020041/https://paclii.org/ws/legis/consol_act_2022/pha2008163.pdf")
     :needs ((weekday 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :ws-pha-2008-s-2-l))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :ws-pha-2008-s-2-l) (weekday ?d 7)
        (next-day ?d ?m) (sub-label ?n ?l)))

(define-rule-module :ws-pha-2008-s-2-l-m
    (:authority ("Public Holidays Act 2008 (Samoa) s. 2 'public holiday' paras (l) and (m) — Christmas Day or New Year's Day on a Sunday: the Monday after (para (l); that Monday is Boxing Day or 2 January already) and the Tuesday after (para (m)(i), (ii)); the Sunday stays")
     :uri ("http://web.archive.org/web/20241230020041/https://paclii.org/ws/legis/consol_act_2022/pha2008163.pdf")
     :needs ((weekday 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :ws-pha-2008-s-2-l-m))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :ws-pha-2008-s-2-l-m) (weekday ?d 7)
        (next-day ?d ?m) (sub-label ?n ?l))
  (rule (observed ?t ?l) :- (nominal-live ?d ?n :ws-pha-2008-s-2-l-m) (weekday ?d 7)
        (next-day ?d ?m) (next-day ?m ?t) (sub-label ?n ?l)))

;; Africa (#166): Eswatini.

(define-rule-module :sz-pha-1938-s-2-a
    (:authority ("Public Holidays Act, 1938 (Eswatini, Act 71 of 1938, consolidated 1998) s. 2 proviso (a) — if any such day falls on a Sunday the following Monday shall be observed as a public holiday; unconditional (no 'unless' clause), no Saturday rule")
     :uri ("http://web.archive.org/web/20250916041649/https://eswatinilii.org/akn/sz/act/1938/71/eng@1998-12-01")
     :needs ((weekday 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :sz-pha-1938-s-2-a))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :sz-pha-1938-s-2-a) (weekday ?d 7)
        (next-day ?d ?m) (sub-label ?n ?l)))

(define-rule-module :sz-pha-1938-s-2-b
    (:authority ("Public Holidays Act, 1938 (Eswatini) s. 2 provisos (a) and (b) — Boxing Day on a Sunday gives the following Monday; if Boxing Day falls on a Monday the following Tuesday shall be observed as a public holiday")
     :uri ("http://web.archive.org/web/20250916041649/https://eswatinilii.org/akn/sz/act/1938/71/eng@1998-12-01")
     :needs ((weekday 1 7) next-day))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :sz-pha-1938-s-2-b))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :sz-pha-1938-s-2-b) (weekday ?d 7)
        (next-day ?d ?m) (sub-label ?n ?l))
  (rule (observed ?m ?l) :- (nominal-live ?d ?n :sz-pha-1938-s-2-b) (weekday ?d 1)
        (next-day ?d ?m) (sub-label ?n ?l)))

(define-rule-module :arbeidsregeling-2000-art-23-2
    (:authority ("Landsverordening Arbeidsregeling 2000 (P.B. 2000, no. 67) art. 23(2), continued as Arbeidswet 2000 BES art. 23(2) (from 10 Oct 2010) and in Sint Maarten (art. 23(3a), AB 2012, no. 19, for 1 July) — De Dag van de Arbeid wordt jaarlijks gevierd op 1 mei, tenzij die dag op een zondag valt of op die dag de verjaardag van de Koning(in) officieel wordt gevierd, in welke gevallen de Dag van de Arbeid op de eerst volgende werkdag wordt gevierd; a Saturday stays")
     :uri ("https://lokaleregelgeving.overheid.nl/CVDR10375"
           "https://wetten.overheid.nl/BWBR0028202/"
           "https://web.archive.org/web/20250615040244/https://www.sintmaartengov.org/Documents/Official%20Publications/AB%2019%20Lvo%20Dag%20van%20Bevrijding.pdf")
     :needs ((weekday 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :arbeidsregeling-2000-art-23-2) (not (weekday ?d 7)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :arbeidsregeling-2000-art-23-2) (weekday ?d 7)))

(define-rule-module :next-weekday
    (:authority "Mechanical atoms :NEXT-WEEKDAY / :MONDAY: a weekend holiday moves to the next free weekday")
  (rule (observed ?d ?n) :- (nominal-live ?d ?n ?p) (next-weekday-policy ?p) (not (weekend-dow ?d)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n ?p) (next-weekday-policy ?p) (weekend-dow ?d))
  (rule (next-weekday-policy :next-weekday))
  (rule (next-weekday-policy :monday)))

(define-rule-module :jp-furikae-rule
    (:authority ("国民の祝日に関する法律第3条第2項 — 祝日が日曜日に当たるとき、その日後においてその日に最も近い国民の祝日でない日を休日とする（土曜は振替なし）; as a rule's :OBSERVED policy (no 第3条 calendar settings): kept, a Sunday adds the next free weekday")
     :uri ("https://www8.cao.go.jp/chosei/shukujitsu/gaiyou.html")
     :needs ((weekday 6 7)))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :jp-furikae))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :jp-furikae) (weekday ?d 7)))

(define-rule-module :previous-weekday
    (:authority "Mechanical atom :PREVIOUS-WEEKDAY: a weekend holiday moves to the nearest earlier free weekday")
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :previous-weekday) (not (weekend-dow ?d)))
  (rule (back-arrive ?d ?n) :- (nominal-live ?d ?n :previous-weekday) (weekend-dow ?d)))

;;; Saturday back, Sunday forward.

(define-rule-module :nearest-weekday
    (:authority "Mechanical atom :NEAREST-WEEKDAY (exchange rule sets; the rule's own :AUTHORITY cites the exchange): a weekend holiday moves to the nearest earlier free weekday, or, when the day before is a weekend day too, to the next free weekday")
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :nearest-weekday) (not (weekend-dow ?d)))
  (rule (nw-day-before ?d ?e) :- (nominal-live ?d ?n :nearest-weekday) (weekend-dow ?d)
        (aggregate :max ?e ?x (day ?x) (< ?x ?d)))
  (rule (back-arrive ?d ?n) :- (nominal-live ?d ?n :nearest-weekday) (nw-day-before ?d ?e)
        (not (weekend-dow ?e)))
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :nearest-weekday) (nw-day-before ?d ?e)
        (weekend-dow ?e)))

(define-rule-module :nyse-rule-7-2
    (:authority ("NYSE Rule 7.2 (Holidays) — Saturday holiday → preceding Friday closed, Sunday holiday → following Monday closed, unless unusual business conditions exist such as the ending of a monthly or yearly accounting period (a Saturday New Year's Day leaves Friday Dec 31 open)")
     :uri ("https://www.nyse.com/markets/hours-calendars")
     :needs (month-start))
  (rule (observed ?d ?n) :- (nominal-live ?d ?n :nyse-rule-7-2) (not (weekend-dow ?d)))
  (rule (nyse-day-before ?d ?e) :- (nominal-live ?d ?n :nyse-rule-7-2) (weekend-dow ?d)
        (aggregate :max ?e ?x (day ?x) (< ?x ?d)))
  ;; Sunday (the day before is a weekend day): the next free weekday.
  (rule (arrive :weekday ?d ?n) :- (nominal-live ?d ?n :nyse-rule-7-2) (nyse-day-before ?d ?e)
        (weekend-dow ?e))
  ;; Saturday: the Friday, unless the Friday is the last weekday of its
  ;; month (it ends an accounting period); then the Saturday stays as is.
  (rule (nyse-friday ?d ?n ?f) :- (nominal-live ?d ?n :nyse-rule-7-2) (nyse-day-before ?d ?f)
        (not (weekend-dow ?f)))
  (rule (nyse-weekday ?x) :- (day ?x) (not (weekend-dow ?x)))
  (rule (nyse-month-end ?f) :- (nyse-friday ?d ?n ?f) (aggregate :min ?g ?x (nyse-weekday ?x) (> ?x ?f))
        (aggregate :min ?m ?y (month-start ?y) (> ?y ?f)) (<= ?m ?g))
  (rule (observed ?d ?n) :- (nyse-friday ?d ?n ?f) (nyse-month-end ?f))
  (rule (back-arrive ?d ?n) :- (nyse-friday ?d ?n ?f) (not (nyse-month-end ?f))))

;;; --- :BRIDGE :ADJACENT ----------------------------------------------------

(define-rule-module :bridge-adjacent
    (:authority "A :BRIDGE :ADJACENT rule (only with an :AUTHORITY that cites a normative bridge): the Monday before a Tuesday holiday and the Friday after a Thursday holiday are days off too. No registered calendar uses it"
     :needs ((weekday 2 4) next-day))
  (rule (observed ?m ?n) :- (pre-bridge ?d ?n) (weekday ?d 2) (next-day ?m ?d))
  (rule (observed ?f ?n) :- (pre-bridge ?d ?n) (weekday ?d 4) (next-day ?d ?f))
  (rule (pre-bridge ?d ?n) :- (nominal-live ?d ?n ?p) (bridged ?n) (not (weekend-dow ?d))
        (not (moved-away ?d ?n)))
  (rule (moved-away ?d ?n) :- (arrive ?q ?d ?n))
  (rule (moved-away ?d ?n) :- (back-arrive ?d ?n)))

;;; --- Japan: 祝日法 第3条 ---------------------------------------------------

(define-rule-module :jp-shukujitsu
    (:authority "国民の祝日に関する法律第2条 — 国民の祝日 (the nominal dates)")
  (rule (shukujitsu ?d) :- (nominal-live ?d ?n ?p)))

(define-rule-module :jp-kokumin-no-kyujitsu
    (:authority ("国民の祝日に関する法律第3条第3項 — その前日及び翌日が「国民の祝日」である日（日曜日にあたる日及び前項に規定する休日にあたる日を除く。）は、休日とする（昭和60年法律第103号, to 2006-12-31）"
                 "同項 — （「国民の祝日」でない日に限る。）（平成17年法律第43号, from 2007-01-01）")
     :uri ("https://www.shugiin.go.jp/internet/itdb_housei.nsf/html/houritsu/10319851227103.htm"
           "https://www8.cao.go.jp/chosei/shukujitsu/gaiyou.html")
     :needs ((weekday 6 7) next-day))
  ;; Sunday is excluded as the engine does (it is a rest day already, and a
  ;; 国民の休日 is not a 祝日, so it would never trigger 振替). Before 2007 a
  ;; 振替休日 (第3条第2項) is no 国民の休日 either: JP 1992-05-04, 1998-05-04.
  (rule (observed ?m "国民の休日") :-
        (era :sandwich-from ?f) (shukujitsu ?a) (next-day ?a ?m) (next-day ?m ?b) (shukujitsu ?b)
        (not (shukujitsu ?m)) (not (weekday ?m 7)) (>= ?m ?f) (not (furikae-next-day ?m))))

(define-rule-module :jp-furikae
    (:authority ("国民の祝日に関する法律第3条第2項 — 祝日が日曜日に当たるとき、その日後においてその日に最も近い国民の祝日でない日を休日とする（平成19年法律第5号）"
                 "昭和48年法律第10号 (1973-04-12): 日曜日の祝日の翌日を休日とする")
     :uri ("https://www8.cao.go.jp/chosei/shukujitsu/gaiyou.html")
     :needs ((weekday 6 7) next-day))
  (rule (furikae-sunday ?d) :- (shukujitsu ?d) (weekday ?d 7) (era :furikae-from ?f) (>= ?d ?f))
  ;; 1973-04-12 .. 2006-12-31: the next day only, and only if it is not a 祝日.
  (rule (furikae-next-day ?m) :-
        (furikae-sunday ?d) (era :furikae-chain-from ?c) (< ?d ?c) (next-day ?d ?m)
        (not (shukujitsu ?m)))
  (rule (observed ?m "振替休日") :- (furikae-next-day ?m))
  ;; From 2007-01-01: the nearest following day that is not a 祝日.
  (rule (furikae-walk ?d ?e) :-
        (furikae-sunday ?d) (era :furikae-chain-from ?c) (>= ?d ?c) (next-day ?d ?e))
  (rule (furikae-walk ?d ?e2) :- (furikae-walk ?d ?e) (shukujitsu ?e) (next-day ?e ?e2))
  (rule (observed ?e "振替休日") :- (furikae-walk ?d ?e) (not (shukujitsu ?e))))

;;; --- whole-year passes ----------------------------------------------------
;;;
;;; A pass reads the year's rule days (PRE-HOLIDAY) and decree days
;;; (TRANSFER-TO) and adds PASS-OBSERVED days. Its exclusive days go through
;;; a second queue (P-ARRIVE / P-FREE / P-SUB), a stratum above the first.

(define-rule-module :pass-queue
    (:authority "Exclusive substitute days of a whole-year pass, assigned in date order (each statute module below says which days arrive and which are free)")
  (:queue p-arrive p-free p-sub))

;;; Hong Kong: General Holidays Ordinance (Cap. 149).

(define-rule-module :hk-cap149
    (:authority ("General Holidays Ordinance (Cap. 149) Schedule items (b), (f), (j)-(n), (p): when the day falls on a Sunday, the day following it is a general holiday"
                 "General Holidays Ordinance (Cap. 149) s. 6(2): when two general holidays fall on the same day, the next day that is not a Sunday or a general holiday is an additional general holiday")
     :uri ("https://www.elegislation.gov.hk/hk/cap149")
     :needs ((weekday 6 7) next-day))
  (rule (hk-sunday-item "The first day of January"))
  (rule (hk-sunday-item "Ching Ming Festival"))
  (rule (hk-sunday-item "Labour Day"))
  (rule (hk-sunday-item "The Birthday of the Buddha"))
  (rule (hk-sunday-item "Tuen Ng Festival"))
  (rule (hk-sunday-item "Hong Kong Special Administrative Region Establishment Day"))
  (rule (hk-sunday-item "National Day"))
  (rule (hk-sunday-item "Chung Yeung Festival"))
  (rule (hk-following ?m ?l) :- (pre-holiday ?d ?n) (weekday ?d 7) (hk-sunday-item ?n)
        (next-day ?d ?m) (label :hk ?n ?l))
  (rule (pass-observed ?m ?l) :- (hk-following ?m ?l))
  ;; s. 6(2): the general holidays of a day are its rule days and Schedule
  ;; days (a "day following" counts). Each one after the first in name
  ;; order needs an additional day.
  (rule (hk-gh ?d ?n) :- (pre-holiday ?d ?n))
  (rule (hk-gh ?d ?n) :- (hk-following ?d ?n))
  (rule (hk-gh-day ?d) :- (hk-gh ?d ?n))
  (rule (hk-first ?d ?f) :- (hk-gh-day ?d) (aggregate :min ?f ?n1 (hk-gh ?d ?n1)))
  (rule (p-arrive :hk ?d ?n) :- (hk-gh ?d ?n) (hk-first ?d ?f) (> ?n ?f))
  (rule (p-free :hk ?d) :- (p-sub-used :hk) (day ?d) (not (weekday ?d 7)) (not (hk-gh-day ?d)))
  (rule (pass-observed ?t "Additional general holiday (Cap. 149 s. 6(2))") :- (p-sub :hk ?h ?n ?t)))

;;; Korea: 관공서의 공휴일에 관한 규정 제3조 (대체공휴일), #84.

(define-rule-module :kr-daeche-gonghyuil
    (:authority ("관공서의 공휴일에 관한 규정 제3조 (대통령령 제24828호, 2013. 11. 5.): 설날·추석 연휴가 다른 공휴일과 겹치는 경우(일요일 포함), 어린이날이 토요일 또는 다른 공휴일과 겹치는 경우 그 날 다음의 첫 번째 비공휴일을 공휴일로 한다"
                 "관공서의 공휴일에 관한 규정 제3조 (대통령령 제31930호, 2021. 8. 4.): 국경일·어린이날이 토요일이나 일요일과 겹치는 경우, 설날·추석 연휴가 일요일과 겹치는 경우, 그 공휴일이 다른 공휴일과 겹치는 경우 그 날 다음의 첫 번째 비공휴일; 제3조 ③ 대체공휴일이 토요일인 경우 그 다음 비공휴일"
                 "대통령령 제33448호 (2023. 5. 4.): 부처님오신날·기독탄신일 추가; 대통령령 제36290호 (2026. 5. 1.): 노동절 추가"
                 "관공서의 공휴일에 관한 규정 제2조 (공휴일의 종류: 제2호 국경일, 제4호 설날, 제5호 부처님오신날, 제6호 노동절, 제7호 어린이날, 제9호 추석, 제10호 기독탄신일)")
     :uri ("https://www.law.go.kr/법령/관공서의공휴일에관한규정")
     :needs ((weekday 6 7)))
  ;; 제2조: which item each holiday name stands for.
  (rule (kr-kind "3·1절" :national))
  (rule (kr-kind "광복절" :national))
  (rule (kr-kind "개천절" :national))
  (rule (kr-kind "한글날" :national))
  (rule (kr-kind "제헌절" :national))
  (rule (kr-kind "설날 전날" :seol))
  (rule (kr-kind "설날" :seol))
  (rule (kr-kind "설날 다음 날" :seol))
  (rule (kr-kind "추석 전날" :chuseok))
  (rule (kr-kind "추석" :chuseok))
  (rule (kr-kind "추석 다음 날" :chuseok))
  (rule (kr-kind "석가탄신일" :buddha))
  (rule (kr-kind "부처님오신날" :buddha))
  (rule (kr-kind "노동절" :labor))
  (rule (kr-kind "어린이날" :children))
  (rule (kr-kind "기독탄신일" :xmas))
  ;; Which version of 제3조 is in force on a holiday.
  (rule (kr-era ?d :e2013) :- (pre-holiday ?d ?n) (era :kr-2013 ?a) (era :kr-2021 ?b) (>= ?d ?a) (< ?d ?b))
  (rule (kr-era ?d :e2021) :- (pre-holiday ?d ?n) (era :kr-2021 ?b) (>= ?d ?b))
  ;; 제24828호: 설날·추석 on a Sunday or another 공휴일; 어린이날 also on a Saturday.
  (rule (kr-covered ?d ?n :sat) :- (kr-era ?d :e2013) (pre-holiday ?d ?n) (kr-kind ?n :children))
  (rule (kr-covered ?d ?n :sun) :- (kr-era ?d :e2013) (pre-holiday ?d ?n) (kr-kind ?n ?k) (kr-2013-kind ?k))
  (rule (kr-2013-kind :seol))
  (rule (kr-2013-kind :chuseok))
  (rule (kr-2013-kind :children))
  ;; 제31930호, 제33448호, 제36290호: kinds covered on a Saturday or Sunday.
  (rule (kr-weekend-kind ?d ?n) :- (kr-era ?d :e2021) (pre-holiday ?d ?n) (kr-kind ?n :national))
  (rule (kr-weekend-kind ?d ?n) :- (kr-era ?d :e2021) (pre-holiday ?d ?n) (kr-kind ?n :children))
  (rule (kr-weekend-kind ?d ?n) :- (kr-era ?d :e2021) (pre-holiday ?d ?n) (kr-kind ?n :buddha)
        (era :kr-2023 ?c) (>= ?d ?c))
  (rule (kr-weekend-kind ?d ?n) :- (kr-era ?d :e2021) (pre-holiday ?d ?n) (kr-kind ?n :xmas)
        (era :kr-2023 ?c) (>= ?d ?c))
  (rule (kr-weekend-kind ?d ?n) :- (kr-era ?d :e2021) (pre-holiday ?d ?n) (kr-kind ?n :labor)
        (era :kr-2026 ?c) (>= ?d ?c))
  (rule (kr-covered ?d ?n :sat) :- (kr-weekend-kind ?d ?n))
  (rule (kr-covered ?d ?n :sun) :- (kr-weekend-kind ?d ?n))
  (rule (kr-covered ?d ?n :sun) :- (kr-era ?d :e2021) (pre-holiday ?d ?n) (kr-kind ?n :seol))
  (rule (kr-covered ?d ?n :sun) :- (kr-era ?d :e2021) (pre-holiday ?d ?n) (kr-kind ?n :chuseok))
  ;; "다른 공휴일과 겹치는 경우": on a weekday, the Sunday kinds coinciding
  ;; with another 공휴일 give one day for each holiday after the first.
  (rule (kr-overlap ?d) :- (kr-covered ?d ?n :sun) (not (weekday ?d 6)) (not (weekday ?d 7)))
  (rule (kr-first ?d ?f) :- (kr-overlap ?d) (aggregate :min ?f ?n1 (pre-holiday ?d ?n1)))
  ;; Before 2021-08-04 a 대체공휴일 may be a Saturday; from then not (제3조 ③).
  (rule (kr-queue ?d :kr-2013) :- (kr-era ?d :e2013))
  (rule (kr-queue ?d :kr-2021) :- (kr-era ?d :e2021))
  (rule (p-arrive ?q ?d ?n) :- (kr-covered ?d ?n :sat) (weekday ?d 6) (kr-queue ?d ?q))
  (rule (p-arrive ?q ?d ?n) :- (kr-covered ?d ?n :sun) (weekday ?d 7) (kr-queue ?d ?q))
  (rule (p-arrive ?q ?d ?n) :- (kr-overlap ?d) (kr-first ?d ?f) (pre-holiday ?d ?n) (> ?n ?f)
        (kr-queue ?d ?q))
  ;; 비공휴일: no Sunday, no 공휴일 of 제2조 (a rule day or a 임시공휴일).
  (rule (kr-taken ?d) :- (pre-holiday ?d ?n))
  (rule (kr-taken ?d) :- (transfer-to ?d ?n))
  (rule (p-free :kr-2013 ?d) :- (p-sub-used :kr-2013) (day ?d) (not (weekday ?d 7)) (not (kr-taken ?d)))
  (rule (p-free :kr-2021 ?d) :- (p-sub-used :kr-2021) (day ?d) (not (weekday ?d 7)) (not (weekday ?d 6))
        (not (kr-taken ?d)))
  (rule (pass-observed ?t "대체공휴일") :- (p-sub ?q ?h ?n ?t) (kr-queue ?h ?q)))

;;; Malaysia: Holidays Act 1951 (Act 369) s. 3.

(define-rule-module :my-cuti-ganti
    (:authority ("Holidays Act 1951 (Act 369) s. 3 — where a public holiday falls on a Sunday (the weekly holiday in the Saturday/Sunday states), the day following shall be a public holiday, and where that day is itself a public holiday, the day after it; two holidays on one weekday give no extra day (JPM, 31 July 2024)")
     :uri ("https://lom.agc.gov.my/act-detail.php?act=369")
     :needs ((weekday 6 7)))
  (rule (my-day ?d) :- (pre-holiday ?d ?n))
  (rule (my-day ?d) :- (transfer-to ?d ?n))
  ;; One per Sunday, however many holidays it has.
  (rule (p-arrive :my ?d 0) :- (my-day ?d) (weekday ?d 7))
  (rule (p-free :my ?d) :- (p-sub-used :my) (day ?d) (not (my-day ?d)))
  (rule (pass-observed ?t "Cuti (Akta 369 s. 3)") :- (p-sub :my ?h ?k ?t)))

;;; Thailand: วันหยุดชดเชย (Cabinet resolutions; BOT notices).

(define-rule-module :th-substitute
    (:authority ("มติ ครม. 26 ธ.ค. 2538 (สลค. ที่ นร 0205/ว 274 ลว. 27 ธ.ค. 2538): วันหยุดราชการประจำปีที่ตรงกับวันหยุดราชการประจำสัปดาห์ ให้เลื่อนไปหยุดในวันทำงานถัดไป (each holiday)"
                 "มติ ครม. 1 พ.ค. 2544 (สลค. ด่วนที่สุด ที่ นร 0205/ว 83 ลว. 11 พ.ค. 2544), from 1 Jul 2001: ให้หยุดชดเชยได้ไม่เกิน ๑ วัน (one day per weekend); confirmed by มติ ครม. 3 ก.พ. 2547 (ว 38)")
     :uri ("https://www.soc.go.th/wp-content/uploads//slkupload/44v83.pdf"
           "https://www.soc.go.th/wp-content/uploads/slkupload/47v38.pdf")
     :needs ((weekday 6 7) next-day))
  (rule (th-songkran-name "Songkran (วันสงกรานต์)"))
  ;; The rule in force on a day.
  (rule (th-rule ?d :each) :- (th-weekend-day ?d) (era :th-each ?a) (era :th-one ?b) (>= ?d ?a) (< ?d ?b))
  (rule (th-rule ?d :one) :- (th-weekend-day ?d) (era :th-one ?b) (>= ?d ?b))
  (rule (th-weekend-day ?d) :- (day ?d) (weekday ?d 6))
  (rule (th-weekend-day ?d) :- (day ?d) (weekday ?d 7))
  ;; A weekend holiday, grouped by the Sunday of its weekend.
  (rule (th-hol ?d ?n) :- (pre-holiday ?d ?n) (th-rule ?d ?r) (not (th-no-substitute ?n)))
  (rule (th-sunday ?d ?s) :- (th-hol ?d ?n) (weekday ?d 6) (next-day ?d ?s))
  (rule (th-sunday ?d ?d) :- (th-hol ?d ?n) (weekday ?d 7))
  ;; Units: each day with a holiday that is not Songkran; each Songkran day
  ;; (government) or each after the first of the weekend (TH-BANK module).
  (rule (th-unit ?s ?d) :- (th-hol ?d ?n) (not (th-songkran-name ?n)) (th-sunday ?d ?s))
  (rule (th-songkran ?s ?d) :- (th-hol ?d ?n) (th-songkran-name ?n) (th-sunday ?d ?s))
  (rule (th-first-unit ?s ?f) :- (th-group ?s) (aggregate :min ?f ?u (th-unit ?s ?u)))
  (rule (th-group ?s) :- (th-unit ?s ?d))
  (rule (p-arrive :th ?s ?d) :- (th-unit ?s ?d) (th-rule ?s :each))
  (rule (p-arrive :th ?s ?d) :- (th-first-unit ?s ?d) (th-rule ?s :one))
  ;; A working day: Monday-Friday, no holiday, rule or data day.
  (rule (th-taken ?d) :- (pre-holiday ?d ?n))
  (rule (th-taken ?d) :- (transfer-to ?d ?n))
  (rule (p-free :th ?d) :- (p-sub-used :th) (day ?d) (not (weekday ?d 6)) (not (weekday ?d 7))
        (not (th-taken ?d)))
  (rule (pass-observed ?t ?l) :- (p-sub :th ?s ?d ?t) (label :th ?s ?l)))

(define-rule-module :th-government-units
    (:authority "วันหยุดชดเชยของทางราชการ: each Songkran day on a weekend counts")
  (rule (th-unit ?s ?d) :- (th-songkran ?s ?d)))

(define-rule-module :th-bank-units
    (:authority ("ประกาศ ธปท. เรื่อง วันหยุดทำการของธนาคารพาณิชย์ (2555) หมายเหตุ 1/ (the 2547 Cabinet rule), 3/ (the mid-year closing day has no substitute); every BOT list 2000–2027: Songkran's weekend days give one day less")
     :uri ("https://www.bot.or.th/th/financial-institutions/holidays.html"))
  (rule (th-no-substitute "Mid-year closing day (วันหยุดภาคครึ่งปี)"))
  (rule (th-songkran-first ?s ?f) :- (th-songkran ?s ?d) (aggregate :min ?f ?x (th-songkran ?s ?x)))
  (rule (th-unit ?s ?d) :- (th-songkran ?s ?d) (th-songkran-first ?s ?f) (> ?d ?f)))

;;; Taiwan: 補假.

(define-rule-module :tw-bujia
    (:authority ("公務人員週休二日實施辦法 第3條 (2002-08-30 修正, from 2003): 除夕、春節 on a Saturday or Sunday get 補假 on the following workdays"
                 "紀念日及節日實施辦法 第5條之1 (from 2015) / 紀念日及節日實施條例 第8條: a day off on a Saturday gives the workday before, on a Sunday the workday after"
                 "紀念日及節日實施辦法 第5條 (from 2013): 兒童節 on the same day as 民族掃墓節 is moved to the day before, or the day after when it is a Thursday")
     :uri ("https://law.moj.gov.tw/LawClass/LawAll.aspx?pcode=D0020095"
           "https://law.moj.gov.tw/LawClass/LawAll.aspx?pcode=S0020021")
     :needs ((weekday 4 6 7) next-day))
  (rule (tw-spring-name "小年夜"))
  (rule (tw-spring-name "農曆除夕"))
  (rule (tw-spring-name "春節"))
  (rule (tw-weekend ?d) :- (day ?d) (weekday ?d 6))
  (rule (tw-weekend ?d) :- (day ?d) (weekday ?d 7))
  (rule (tw-taken ?d) :- (pre-holiday ?d ?n))
  (rule (tw-taken ?d) :- (transfer-to ?d ?n))
  (rule (p-free :tw ?d) :- (day ?d) (not (tw-weekend ?d)) (not (tw-taken ?d)))
  ;; 第5條: 兒童節 on 民族掃墓節.
  (rule (tw-children-clash ?d) :- (pre-holiday ?d "兒童節") (pre-holiday ?d "民族掃墓節")
        (era :tw-children-from ?c) (>= ?d ?c))
  (rule (tw-children-day ?e) :- (tw-children-clash ?d) (not (weekday ?d 4)) (next-day ?e ?d))
  (rule (tw-children-day ?e) :- (tw-children-clash ?d) (weekday ?d 4) (next-day ?d ?e))
  (rule (pass-observed ?e "兒童節 (與民族掃墓節同日)") :- (tw-children-moved-to ?e))
  (rule (tw-children-moved-to ?e) :- (tw-children-day ?e) (not (tw-weekend ?e)))
  ;; The moved 兒童節 is taken before any 補假 is placed (2020: 兒童節 Fri 3
  ;; April, 民族掃墓節 Sat 4 April → 補假 Thu 2 April).
  (rule (tw-taken ?e) :- (tw-children-moved-to ?e))
  ;; 第5條之1: a weekend day off (not 春節, and 兒童節 at its moved day).
  (rule (tw-day-off ?d ?n) :- (pre-holiday ?d ?n) (not (tw-spring-name ?n)) (not (tw-children-moved ?d ?n)))
  (rule (tw-day-off ?e "兒童節") :- (tw-children-day ?e))
  (rule (tw-children-moved ?d "兒童節") :- (tw-children-clash ?d))
  (rule (tw-weekend-off ?d ?n) :- (tw-day-off ?d ?n) (tw-weekend ?d) (era :tw-weekend-from ?w) (>= ?d ?w))
  (rule (p-arrive :tw ?d ?n) :- (tw-weekend-off ?d ?n) (weekday ?d 7))
  (rule (pass-observed ?t ?l) :- (tw-weekend-off ?d ?n) (weekday ?d 6)
        (aggregate :max ?t ?x (p-free :tw ?x) (< ?x ?d)) (label :tw ?n ?l))
  (rule (pass-observed ?t ?l) :- (p-sub :tw ?h ?n ?t) (label :tw ?n ?l))
  ;; 第3條: weekend 春節 days, one 補假 each after the last 春節 day.
  (rule (tw-spring ?d) :- (pre-holiday ?d ?n) (tw-spring-name ?n) (era :tw-spring-from ?s) (>= ?d ?s))
  (rule (tw-spring-end ?e) :- (tw-spring ?e) (next-day ?e ?f) (not (tw-spring ?f)))
  (rule (tw-spring-arrival ?h ?d) :- (tw-spring ?d) (tw-weekend ?d)
        (aggregate :min ?h ?y (tw-spring-end ?y) (>= ?y ?d)))
  (rule (p-arrive :tw ?h ?d) :- (tw-spring-arrival ?h ?d))
  (rule (pass-observed ?t "補假 (春節)") :- (p-sub :tw ?h ?d ?t) (tw-spring-arrival ?h ?d)))

;;; Vietnam: nghỉ bù.

(define-rule-module :vn-nghi-bu
    (:authority ("Bộ luật Lao động 1994 Điều 73; Bộ luật Lao động 2012 Điều 115(3); Bộ luật Lao động 2019 Điều 111(3): nếu ngày nghỉ lễ, tết trùng vào ngày nghỉ hằng tuần thì người lao động được nghỉ bù vào ngày làm việc kế tiếp"
                 "QĐ 188/1999/QĐ-TTg: cán bộ, công chức nghỉ thứ Bảy và Chủ nhật từ 02/10/1999 (Chủ nhật trước đó)")
     :uri ("https://thuvienphapluat.vn/van-ban/Lao-dong-Tien-luong/Bo-Luat-lao-dong-2019-333670.aspx")
     :needs ((weekday 6 7)))
  (rule (vn-rest ?d) :- (day ?d) (weekday ?d 7))
  (rule (vn-rest ?d) :- (day ?d) (weekday ?d 6) (era :vn-two-day-rest ?e) (>= ?d ?e))
  (rule (vn-taken ?d) :- (pre-holiday ?d ?n))
  (rule (vn-taken ?d) :- (transfer-to ?d ?n))
  (rule (p-arrive :vn ?d ?n) :- (pre-holiday ?d ?n) (vn-rest ?d))
  (rule (p-free :vn ?d) :- (p-sub-used :vn) (day ?d) (not (vn-rest ?d)) (not (vn-taken ?d)))
  (rule (pass-observed ?t ?l) :- (p-sub :vn ?h ?n ?t) (label :vn ?n ?l)))

;;; --- composite calendars (#29) ------------------------------------------
;;;
;;; Facts: (constituent C), (day D), (member-holiday C D NAME),
;;; (member-business C D). Constituent models come from their own programs.

(define-rule-module :composite-union
    (:authority "Joint settlement: a day is a holiday if any constituent has one, and a business day only when every constituent works (cl-stack-calendars#29)")
  (rule (holiday ?d ?n) :- (member-holiday ?c ?d ?n))
  (rule (holiday-day ?d) :- (holiday ?d ?n))
  (rule (blocked ?d) :- (constituent ?c) (day ?d) (not (member-business ?c ?d)))
  (rule (business-day ?d) :- (day ?d) (not (blocked ?d)))
  (rule (day-status ?d ?n) :- (holiday ?d ?n))
  (rule (day-status ?d 0) :- (business-day ?d)))

(define-rule-module :composite-intersection
    (:authority "A day is a holiday only when every constituent has one (no constituents: no holidays), and a business day when any constituent works (cl-stack-calendars#29)")
  (rule (has-constituent :yes) :- (constituent ?c))
  (rule (missing ?d) :- (constituent ?c) (day ?d) (not (member-holiday-day ?c ?d)))
  (rule (member-holiday-day ?c ?d) :- (member-holiday ?c ?d ?n))
  (rule (holiday-day ?d) :- (day ?d) (has-constituent :yes) (not (missing ?d)))
  (rule (holiday ?d ?n) :- (holiday-day ?d) (member-holiday ?c ?d ?n))
  (rule (business-day ?d) :- (member-business ?c ?d))
  (rule (day-status ?d ?n) :- (holiday ?d ?n))
  (rule (day-status ?d 0) :- (business-day ?d)))
