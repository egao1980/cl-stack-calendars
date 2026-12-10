;;;; Adjudicated day differences between the engine and the logic shadow
;;;; engine (cl-stack-calendars/logic, #150), 1990-2050, every registered
;;;; rule calendar and exchange rule set, every per-year constructor on its
;;;; own year. The sweep (CAL_LOGIC_SWEEP=1, test sweep-all-registered-1990-2050)
;;;; fails on any difference not listed here and on any listed one that went
;;;; away.
;;;;
;;;; :calendar   the sweep label
;;;; :date       ISO date
;;;; :engine / :shadow   what each side says (holiday name or NIL)
;;;; :right      :shadow or :engine
;;;; :source     the primary source the decision rests on, with :uri
;;;; :issue      the issue filed for the wrong side, if any

((:calendar "MY-KUL" :date "2007-01-02"
  :engine nil :shadow "Cuti (Akta 369 s. 3)" :right :shadow
  :why "Hari Raya Haji (estimate: 2007 has no JPM list in data/my) is Sunday 31 Dec 2006; the day following, 1 Jan 2007, is already a public holiday in the Federal Territory, so s. 3 gives the day following that, Tue 2 Jan 2007. The engine's 2006 pass does not see 2007's New Year's Day and puts the substitute on 1 Jan, where it vanishes."
  :source "Holidays Act 1951 (Act 369) s. 3 proviso: if any such public holiday shall fall on a weekly holiday ... then the day following shall be a public holiday ... if such day is already a public holiday, then the day following shall be a public holiday"
  :uri "https://lawplayer.com/my/act/act-369"
  :issue 159)
 (:calendar "kuala-lumpur-holidays-calendar :year" :date "2007-01-02"
  :engine nil :shadow "Cuti (Akta 369 s. 3)" :right :shadow
  :why "As MY-KUL 2007-01-02 (the :year 2007 calendar)."
  :source "Holidays Act 1951 (Act 369) s. 3 proviso"
  :uri "https://lawplayer.com/my/act/act-369"
  :issue 159))
