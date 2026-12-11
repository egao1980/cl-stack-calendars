# Adding a country calendar

Since 0.55.0. One way for every new country: statute days as rules, proclaimed days from one data file per country, gold tests from the official lists.

## 1. Statute days: `define-calendar`

Days a law fixes (fixed dates, nth weekdays, Easter offsets, lunar or Hijri dates) are rules. Each rule cites its article in `:authority`; a weekend substitute rule is an `:observed` statute keyword with its own rule module (`src/logic/rules.lisp`, docs/LOGIC-MIGRATION.md §2.3). Put the calendar in the regional `src/starter-*.lisp` file.

```lisp
(define-calendar fooland-holidays-calendar (:register "XF" :constructor fooland-holidays-calendar)
  (:fixed "New Year's Day" 1 1 :from 1991 :authority "Public Holidays Act 1991 art. 2(a)")
  (:easter "Easter Monday" 1 :from 1991 :authority "Public Holidays Act 1991 art. 2(b)")
  (:computed "Eid al-Fitr" #'eid-al-fitr :from 1991 :authority "Public Holidays Act 1991 art. 2(c); tabular date when no proclamation"))

(define-proclaimed-days "XF" fooland-holidays-calendar "xf/proclaimed.sexp")
```

`define-proclaimed-days` defines the constructor `(fooland-holidays-calendar &key year)` (every year's proclaimed days, or one year's), and `xf-confidence` / `xf-provisional-year-p`, which `scripts/generate-coverage-table.lisp` reads for docs/COVERAGE.md. `:register` with `:constructor` makes `(find-calendar "XF")` build the calendar with every year of the file.

- **Thin years stay on the corpus.** With `:coverage (2007)`, `find-calendar` signals before 2007, and `country-calendar` answers those years from the corpus (`country-calendar-corpus`), as a corpus-only code would; `explain-holiday` cites the corpus row there. Use it where the research can't settle the early rules (KY before the 2007 Revision).
- **Years the sources support.** `:coverage (2000)` (or `(2000 . 2026)`) on `define-calendar`: `holiday-p` (and `country-calendar`) signals `calendar-out-of-range` outside it; the sweeps in tests/registry-data-years-test.lisp and tests/list-kinds-test.lisp skip those years. Use the first year the research covers; don't let a statute rule answer for years nobody checked.
- **How sure each year is.** `define-proclaimed-days … :years ((2000 2007 :provisional) (2008 nil :primary))`: the confidence of a year with no block (a block's own `:confidence` wins). The first range that holds the year wins, so put single years before an open range: `((2032 2032 :provisional) (2000 nil :primary))`. A block may say `:confidence :provisional` when its year still leans on an estimate (one notice found, another not). `:primary` where the statute alone settles the year, `:secondary` where only secondary sources back a rule, `:provisional` where a day depends on a proclamation not found (estimates stand in). `xf-provisional-year-p` is true only for `:provisional` years after the last block.
- **A statute day whose date is appointed** (TT Divali "date to be appointed by the President by Notification", KN Carnival Day): not a transfer, or the statute's Sunday rule would not apply to it. Make it a rule that reads `:appointed` rows (§2), and keep the estimate for other years as its own rule, named as one:

```lisp
  (:computed "Divali" (appointed-dates "xf/proclaimed.sexp" "Divali") :observed :xf-act-s-3
   :authority "Act s. 3 Schedule: date appointed by Notification (data/xf/proclaimed.sexp)")
  (:computed "Divali (estimated)" (unless-appointed "xf/proclaimed.sexp" "Divali" #'my-deepavali-estimate)
   :observed :xf-act-s-3 :authority "Act s. 3 Schedule; ESTIMATE, only in a year with no Notification")
```

- **Authority strings at read time.** `:authority` is quoted by the macro, so a shared string goes in `(eval-when (:compile-toplevel :load-toplevel :execute) (defparameter +xf-act+ "…"))` and is used as `#.+xf-act+`.
- **Observance module.** One per statute wording, citing its section (src/logic/rules.lisp), with its keyword in `*policy-modules*` (src/logic/facts.lisp). Shapes in use: kept + Sunday → next free weekday (`:substitute-queue`, `arrive :weekday`); moves (observed only off the weekend); kept + the Monday only if free (`next-day`, no queue); collisions ("two holidays on one day": the later-named one arrives, `(nominal-live ?d ?m ?p) (< ?m ?n)`); a queue of its own when the free day differs (`free :tt-next-day` lets a Saturday in). Reuse a module only when the statute reads the same; the proof cites the module's statute, so a module for another country's Act is wrong there.

## 2. Proclaimed days: `data/<cc>/proclaimed.sexp`

One block per year that has a published list, decree or gazette notice:

```lisp
((:year 2024
  :confidence :primary                 ; :primary = the official text; :secondary = a copy, news, a later list
  :authority "Decree No. 12/2023 on the 2024 holidays"
  :uri "https://gazette.example/2023/12"
  :issued (2023 11 2) :published (2023 11 3)   ; NIL each when not found, with :dates-note "…"
  :holidays ((:date (2024 4 10) :name "Eid al-Fitr")             ; a day off the rules do not give
             (:date (2024 12 30) :name "Bridge day"
              :authority "Decree No. 9/2024" :uri "https://gazette.example/2024/9"
              :issued (2024 10 1) :published (2024 10 4)))      ; a row can carry its own source
  :suppressed ((:date (2024 4 9) :name "tabular Eid al-Fitr"))   ; a rule day the decree cancels or moves
  :working ((:date (2024 12 28) :name "Saturday worked for 30 December")))
 …)
```

- A row without `:authority`, `:uri`, `:issued`, `:published` or `:confidence` takes the block's.
- `:holidays` rows become decree transfers, `:suppressed` rows suppressed dates, `:working` rows working-day overrides of the `rule-calendar`. `:appointed` rows (`(:date (2024 10 31) :name "Divali")`) are read only by rules through `appointed-dates` (§1).
- Which rows to write: a day the rules already give (a Sunday substitute the statute makes automatic, a notice that only confirms a date) is not a row; cite such notices in tests. A list or proclamation that goes against the statute is a row (`:holidays` adds, `:suppressed` removes) and the conflict goes in docs/AUTHORITIES.md with both sources. Part days, island-only days and days for one group stay out (note them in AUTHORITIES.md). The logic engine reads them as `(transfer-to …)`, `(suppressed …)` and `(working-override …)` facts, each with `(known KIND D ISSUED PUBLISHED)` (#93).
- A malformed file signals `invalid-holiday-rule` at load: a block without `:year` or `:authority`, a `:confidence` other than `:primary` / `:secondary`, a row without a `(Y M D)` `:date`, a row outside its block's year, two blocks for one year.
- Example: `data/tests/proclaimed/xx.sexp` (test fixture). TH, SG and MY predate this loader and keep their own formats.

## 3. Provenance and coverage

- `explain-holiday` cites a proclaimed day as its row: authority, URI, issued and published dates, confidence (status `:decree`, `:suppressed` or `:working-day`). A rule day cites the rule's statute. A corpus day (`country-calendar` without a starter) says "date-holidays corpus, not normative".
- `(xf-confidence year)`: the block's `:primary` / `:secondary`, `:provisional` after the last block (rules only), NIL before the first. `proclaimed-years`, `proclaimed-rows` and `proclaimed-confidence` take the data path.
- docs/COVERAGE.md: regenerate with `cl-repo run -- ros -l scripts/generate-coverage-table.lisp -q`. It lists the gold years, the first provisional year and the years that are not `:primary`.
- When the date-holidays corpus has the code, add it to `*country-calendar-normative*` (src/country-calendar.lisp) with what is wrong in the corpus, so `country-calendar` answers from the starter.
- A code that was corpus-only leaves that list: lower the count in `tests/corpus-derived-test.lisp` and the `:corpus` row of docs/AUTHORITIES.md ("Corpus-only codes"); fix tests that used it as a corpus example.
- Export the constructor and `xf-confidence` / `xf-provisional-year-p` (src/package.lisp), and list the code in `*year-data-calendars*` (tests/registry-data-years-test.lisp: a registered constructor taking `:year` must be swept) and `*per-year-constructors*` (tests/logic/comparison-test.lisp).

## 4. Gold tests

- Gold: `data/tests/<cc>-holiday-gold.sexp` with `:country`, `:from`, `:to`, `:sources` (each with `:uri`), `:weekends`, `:gaps` (years with no source) and `:days` ((Y M D NAME) for every day off). Build it from the official lists, not from the calendar under test; keep the generator in `scripts/`. A lower-confidence span goes in `<cc>-secondary-holiday-gold.sexp` with `:confidence :secondary`.
- Generator tables: `LIST_SKIPPED` leaves a list out (one that prints fixed dates only); `EASTER_SUNDAY` adds Easter Sunday where the Act has it and the lists don't. Two lists of one year that disagree are merged; remove the wrong one's days with `STATUTE_REMOVED` and note the conflict in docs/AUTHORITIES.md (VC 2023 Carnival: ECCB vs PMO).
- After editing a rule module in a live image, also `(cl-stack-calendars/logic::clear-logic-cache)`: compiled rule programs are shared and kept.
- Sparse lists (a few years out of many): `:from` the first list year, `:to` the last, the years between without a list in `:gaps`. Years with no list get statute spot tests instead, one at each era boundary, not a generated gold. `scripts/generate_caribbean_holiday_gold.py` does this from a research file; it merges two lists of one year, and its `STATUTE_ADDED` / `STATUTE_REMOVED` tables fix a list that omits a day the Act makes automatic (a Sunday substitute the page never prints) or that predates a proclamation, each with its section, recorded in the fixture (`:statute-added`, `:statute-removed`). Holiday status on a Sunday counts: check whether the lists print the Sunday or only the day kept, and choose the module shape (kept or moves) that matches.
- Test: `(define-mena-gold-tests "XF" fooland-holidays-calendar 2000 :corpus nil)` in the regional test file checks the registered calendar and every `:year` calendar against the gold, day by day (holiday and business day); it wants a gold to 2040. For sparse lists use `(define-caribbean-gold-tests "XF" fooland-holidays-calendar)` (tests/caribbean-holiday-gold-test.lisp): registration and provenance, the primary and secondary gold over their own spans (skipped when there is none), and `%spot` for statute dates. Add probes for each decree's odd days.
- Iterating in a live image: after editing a module or a data file, `(clear-data-caches)`, `(clear-country-calendar-cache)` and `(clear-calendar-cache (find-calendar "XF"))`, or the registered instance keeps its old year models.
- Run `cl-repo test`; the sweep (`CAL_LOGIC_SWEEP=1 cl-repo test cl-stack-calendars/logic`) picks up every registered calendar.

## 5. A former state (#166)

- **Code.** The ISO 3166-3 four-letter code (`CSHH`, `VDVN`). Add the old alpha-2 as an alias (`register-calendar-alias … :renamed`) only where it is no current code and named one state; never `CS`.
- **Registry only.** `:register` + `:constructor`; no `data/countries/index.sexp` entry, so `country-calendar` and `define-caribbean-gold-tests` do not apply (see `tests/historic-states-test.lisp` helpers).
- **Constructor.** `define-calendar … :constructor` only registers the name: define the function (`make-instance`), or use `define-proclaimed-days` when there are decree rows.
- **Coverage gaps.** `:coverage ((1946 . 1946) (1959 . 1976))` leaves out the years no source covers; out-of-range signals there.
- **Confidence.** Define `<code>-confidence` (the coverage table looks it up by name), even for a rule-only calendar.
- **Same rules as another calendar.** A thin subclass with its own `:coverage` and `:weekend-days` (`BYAA` on `USSR`); an alias would answer for every year.
- **Half days** (VDVN's Tết eve) have no mechanism: leave them out and say so.
- **Suite year.** `%suite-year` asks the last covered year when coverage ends before 2024.

## 6. No law, but attested dates (#249)

When no holiday law or official list is found, write no `define-calendar`: rules from a secondary list and estimated dates would read as normative. Record only what a source puts on a date, and let the corpus answer the rest (ER: Ministry of Information reports).

- **Data.** `data/<cc>/attested.sexp`: one row per (date, holiday) a source attests, `(:date (Y M D) :name … :authority … :uri … :published (Y M D) :confidence :primary|:secondary :corpus ((Y M D) "corpus name") :note …)`. `:corpus` is the corpus row of the same holiday that year (or NIL). Build it with a script (`scripts/generate_er_attested.py`); a bad row signals `invalid-holiday-rule` at load.
- **Which rows.** A report that says the holiday was kept on that day. Not a row: a day only the corpus or a secondary list has, an opinion column, a date the source leaves open (dateline and body disagree), an estimate.
- **Register.** Add `("CC" . "cc/attested.sexp")` to `*country-calendar-attested*` (src/country-calendar.lisp). `country-calendar` and `find-calendar` then give an `attested-country-calendar`; provenance `:attested`, not normative, not corpus-only. No constructor, no `…-confidence`.
- **Precedence.** Rule `overruled` of `:listed-days`: a fact drops the corpus row it stands for, on its own date or another one of that year. Record each dropped row with a different date in docs/AUTHORITIES.md ("Attested facts over the corpus").
- **Explain.** A fact: `:listed`, "attested, not normative: …" with its source. A dropped corpus date: `:suppressed`, citing both. Any other day: the corpus row.
- **Tests.** Each fact is a holiday and explains with its source; a corpus-only day explains as corpus; a dropped row is gone that year and kept in another; every row of the covered years is `:corpus` or `:attested` (tests/africa-holiday-gold-test.lisp, ER). Add the code to `corpus-calendars-match-the-table` (tests/list-kinds-test.lisp), whose oracle reads the facts.

