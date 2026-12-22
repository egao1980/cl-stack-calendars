;;;; Adjudicated day differences between the old engine (to 0.55.x; its
;;;; answers frozen in legacy-oracle.sexp) and the logic engine (#150),
;;;; 1990-2050, every registered rule calendar and exchange rule set, every
;;;; per-year constructor on its own year. "engine" below is the old engine,
;;;; "shadow" the logic engine. The sweep (CAL_LOGIC_SWEEP=1, test
;;;; sweep-against-frozen-oracle) fails on any difference not listed here and
;;;; on any listed one that went away.
;;;;
;;;; :calendar   the sweep label
;;;; :date       ISO date
;;;; :engine / :shadow   what each side says (holiday name or NIL)
;;;; :right      :shadow or :engine
;;;;
;;;; :source / :uri  the primary source(s) the decision rests on
;;;; :issue      the issue filed for the wrong side, if any
;;;; :checked    what was looked for and not found

((:calendar "MY-KUL" :date "2007-01-02"
  :engine nil :shadow "Cuti (Akta 369 s. 3)" :right :shadow
  :why "Hari Raya Haji 1427 was Sunday 31 Dec 2006 in the Federal Territory; the day following, 1 Jan 2007, is already a public holiday (New Year's Day), so s. 3 gives the day following that, Tue 2 Jan 2007. The engine's 2006 pass does not see 2007's New Year's Day and puts the substitute on 1 Jan, where it vanishes."
  :source ("Bursa Malaysia, Holidays 2006 and 2007, archived 13 Nov 2006 (same in the 8 Jan and 12 Feb 2007 snapshots): 'Hari Raya Haji (Eid-ul-Adha) Sun 31* Dec' (2006); 'New Year's Day Mon 1* Jan' (2007); 'Note: *If a public holiday falls on Sunday, the following day shall be a public holiday, and if this day is already a holiday, then the next day shall be a public holiday.'"
           "Holidays Act 1951 (Act 369) s. 3 proviso: if any such public holiday shall fall on a weekly holiday ... then the day following shall be a public holiday ... if such day is already a public holiday, then the day following shall be a public holiday (secondary copy; lom.agc.gov.my refused the request)")
  :uri ("https://web.archive.org/web/20061113151614/http://www.bursamalaysia.com/website/bm/about_us/our_holidays.html"
        "https://web.archive.org/web/20070108025121/http://www.bursamalaysia.com/website/bm/about_us/our_holidays.html"
        "https://lawplayer.com/my/act/act-369")
  :checked "No JPM / BKPP 'Hari Kelepasan Am 2006/2007' list, P.U.(B) gazette notice or Bank Negara notice for these dates was found (nothing archived for kabinet.gov.my, jpm.gov.my, pmo.gov.my in 2006-07). Bursa's list is the exchange's own, contemporaneous, and restates s. 3; the KLCI has no session on 1 or 2 Jan 2007 (vendor daily data, not a source)."
  :issue 159)
 (:calendar "kuala-lumpur-holidays-calendar :year" :date "2007-01-02"
  :engine nil :shadow "Cuti (Akta 369 s. 3)" :right :shadow
  :why "As MY-KUL 2007-01-02 (the :year 2007 calendar)."
  :source "As MY-KUL 2007-01-02"
  :uri "https://web.archive.org/web/20061113151614/http://www.bursamalaysia.com/website/bm/about_us/our_holidays.html"
  :issue 159)
 (:calendar "GB" :date "1999-12-31"
  :engine nil :shadow "Millennium bank holiday" :right :shadow
  :why "Royal Proclamation 22 Jun 1999 (BFDA 1971 s.1(3)) appointed Friday 31 December 1999 a bank holiday; the old engine's data had no 1999 block."
  :source "Royal Proclamation 22 Jun 1999 — Millennium bank holiday (London Gazette 55541, notice L-55541-3)"
  :uri "https://www.thegazette.co.uk/notice/L-55541-3"
  :issue 63)
 (:calendar "GBLO" :date "1999-12-31"
  :engine nil :shadow "Millennium bank holiday" :right :shadow
  :why "As GB 1999-12-31."
  :source "As GB 1999-12-31"
  :uri "https://www.thegazette.co.uk/notice/L-55541-3"
  :issue 63)
 (:calendar "uk-bank-holidays-calendar :year" :date "1999-12-31"
  :engine nil :shadow "Millennium bank holiday" :right :shadow
  :why "As GB 1999-12-31 (the :year 1999 calendar)."
  :source "As GB 1999-12-31"
  :uri "https://www.thegazette.co.uk/notice/L-55541-3"
  :issue 63))
