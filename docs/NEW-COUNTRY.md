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
- `:holidays` rows become decree transfers, `:suppressed` rows suppressed dates, `:working` rows working-day overrides of the `rule-calendar`. The logic engine reads them as `(transfer-to …)`, `(suppressed …)` and `(working-override …)` facts, each with `(known KIND D ISSUED PUBLISHED)` (#93).
- A malformed file signals `invalid-holiday-rule` at load: a block without `:year` or `:authority`, a `:confidence` other than `:primary` / `:secondary`, a row without a `(Y M D)` `:date`, a row outside its block's year, two blocks for one year.
- Example: `data/tests/proclaimed/xx.sexp` (test fixture). TH, SG and MY predate this loader and keep their own formats.

## 3. Provenance and coverage

- `explain-holiday` cites a proclaimed day as its row: authority, URI, issued and published dates, confidence (status `:decree`, `:suppressed` or `:working-day`). A rule day cites the rule's statute. A corpus day (`country-calendar` without a starter) says "date-holidays corpus, not normative".
- `(xf-confidence year)`: the block's `:primary` / `:secondary`, `:provisional` after the last block (rules only), NIL before the first. `proclaimed-years`, `proclaimed-rows` and `proclaimed-confidence` take the data path.
- docs/COVERAGE.md: regenerate with `cl-repo run -- ros -l scripts/generate-coverage-table.lisp -q`. It lists the gold years, the first provisional year and the years that are not `:primary`.
- When the date-holidays corpus has the code, add it to `*country-calendar-normative*` (src/country-calendar.lisp) with what is wrong in the corpus, so `country-calendar` answers from the starter.

## 4. Gold tests

- Gold: `data/tests/<cc>-holiday-gold.sexp` with `:country`, `:from`, `:to`, `:sources` (each with `:uri`), `:weekends`, `:gaps` (years with no source) and `:days` ((Y M D NAME) for every day off). Build it from the official lists, not from the calendar under test; keep the generator in `scripts/`. A lower-confidence span goes in `<cc>-secondary-holiday-gold.sexp` with `:confidence :secondary`.
- Test: `(define-mena-gold-tests "XF" fooland-holidays-calendar 2000 :corpus nil)` in the regional test file checks the registered calendar and every `:year` calendar against the gold, day by day (holiday and business day). Add probes for each decree's odd days.
- Run `cl-repo test`; the sweep (`CAL_LOGIC_SWEEP=1 cl-repo test cl-stack-calendars/logic`) picks up every registered calendar.
