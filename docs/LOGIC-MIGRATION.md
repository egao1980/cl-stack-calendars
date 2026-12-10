# Holiday rules on the logic family: migration design

**Status:** phase 1 of 6 done (#150), 2026-12-10, cl-stack-calendars 0.52.0 on logic-protocol 0.6.0 / logic-backend-datalog 0.6.0. The shadow engine is the secondary system `cl-stack-calendars/logic` (`src/logic/`, `tests/logic/`). The primary system does not load it and does not depend on anything new. First written as draft PR #57 on 0.4.1 (2026-11-27); this version replaces it.

**Why:** the workspace rule *rules and logic go through the logic family* ([logic.md](https://github.com/egao1980/cl-stack/blob/main/docs/capabilities/logic.md), Track L). The engine review (#27, #28, #29, #31, #33, #34, #36) found that most of the engine's correctness bugs came from hand-rolled precedence. Many of those were fixed in place since (0.5.0–0.51.2), but the engine still decides observance with an `ecase` policy table (`observance-moves`), a `claimed` set threaded through a placement loop, and seven whole-year pass functions written in Lisp. Moving them to rule modules makes each decision cite its statute and makes explanations free.

---

## 1. Today's precedence semantics (0.51.2)

Function names refer to `src/rules.lisp`, `src/rule-calendar.lisp`, `src/composite-calendar.lisp` and `src/versioned-calendar.lisp`. Re-read for 0.51.2; §1.4 was not re-checked.

### 1.1 One year map (`%rule-calendar-year-map calendar Y`)

1. **Rule entries** (`%rule-year-entries`). Every nominal date of every rule valid in Y. A computed rule can give several (`rule-nominal-dates`, #28: both occurrences of a Hijri date in one Gregorian year). If the calendar has some rule with an `:observed` policy (and no furikae chain), Y−1 and Y+1 are read too. `observance-moves` maps the statute keyword through `canonicalize-observed` onto a mechanical atom and returns *keep the nominal?* and *substitute direction* (`:forward`, `:backward`, `:next-day` or none). It is a pure function of the policy and the weekday, against the calendar's weekend **in force on that day** (#31 eras).
2. **Two passes, order-independent** (`%observe-rule-entries`, #27):
   - every kept nominal that is not suppressed is claimed and emitted;
   - substitutes are placed in nominal-date order (ties by name), each on the first day in its direction that is not a weekend day and not claimed (`place-substitute`); `:next-day` is dropped when its day is taken. A placed day is claimed. Under `:decree-cancels-substitute` (RU ст. 112 ч. 5) a substitute whose nominal or own day is a decree FROM is not emitted, but its day stays claimed;
   - `:bridge` extras are added last and claim nothing. No starter uses `:bridge`.
   Substitute days take `calendar-substitute-name` ("~a (observed)" USFED, "~a (substitute day)" AU) when set.
3. **国民の休日** (`apply-sandwich-holidays`) when `sandwich-holidays-p`, from `sandwich-from` (a year or a date, to the day).
4. **振替休日 chain** (`apply-jp-furikae-chain`, JP only) between `furikae-from` and `furikae-chain-from` (next day only) and after (walk to the first day that is not a holiday).
5. **Whole-year pass** (`calendar-observance-pass`): a Lisp function of (calendar, year, pairs) that adds a statute's substitutes after looking at every holiday of the year: HK, KR, MY (+ MY-KUL), TH, TH-BANK, TW, VN (see the Phase 2 inventory).
6. **Names.** Coinciding rule holidays keep every name, sorted and joined with "; " (`%merge-holiday-names`).
7. **Decree transfers** whose TO is in Y and not suppressed are added; a transfer names a day only when no rule does.

### 1.2 Queries

- `holiday-p`: a suppressed date → NIL. Otherwise the cached maps of Y−1, Y and Y+1, first hit wins. Year maps are cached per calendar (#34) and dropped on `setf` of a calendar slot, `clear-calendar-cache` and a new data root.
- `weekend-day-p` (rule calendar): the weekday is in the weekend in force on that day **and** the date is not a `calendar-working-days` entry.
- `business-day-p`: not `weekend-day-p` and not `holiday-p`.

So for business days: **suppressed > holiday > working-day override > weekend**. A decree working day that is also a holiday is not a business day (RU 6 and 7 January 2024).

### 1.3 Composite and versioned

#29 is fixed in place: `composite-calendar` and `versioned-calendar` have their own `weekend-day-p` / `business-day-p` / `weekend-days-on`, so constituents' working-day overrides count, and an empty intersection has no holidays.

### 1.4 Corpus inference (`corpus-inference.lisp`)

Selection heuristics (≥ 30 years for a fixed day, ≥ 25 for an Easter offset, 2024-only de-duplication). Not precedence; phase 6 moves it to sat-protocol (§2.6). Not re-checked for 0.52.0.

---

## 2. Mapping onto the logic family

### 2.1 Backend: `logic-backend-datalog` (stratified negation)

| Candidate | Verdict |
|---|---|
| **logic-protocol + logic-backend-datalog 0.6.0** | **Use it.** Observance is deterministic. Everything in §1.1–1.3 fits stratified Datalog over a finite per-year window of day facts. Proofs, why-not traces, `explain :depth`, `proof-rules`. |
| ASP (`logic-backend-asp`) | Not needed. Optimal answers can tie, and a tie means a non-deterministic calendar. Fits corpus inference instead (§2.6). |
| Prolog | Not needed: no search, no function symbols beyond day successor. |
| policy-protocol | Wrong shape (permit / forbid / ask). |
| sat-protocol | Analysis and selection (corpus inference; "can two substitutes ever collide"). |

### 2.2 What stays in Lisp

The Datalog backend has **no arithmetic and no function symbols**. So nominal dates stay Lisp functions (Easter, nth weekday, equinoxes, lunar and Hijri dates, list-valued since #28) and become base facts. Day arithmetic becomes facts, dates as Rata Die integers so `<`, `<=`, `>=` compare dates.

Base facts per (calendar, year), window 1 December Y−1 … 31 January Y+1 (about 427 days):

- `(nominal D NAME POLICY)` for each nominal date of Y−1, Y, Y+1 inside the window, after the validity window and `:observed-from`;
- `(day D)`, `(next-day D D+1)`, `(weekday D W)`, `(ymd D Y M DOM)`, `(window-start D)`;
- `(weekend-dow D)` from the weekend **in force on D** (#31 eras), `(working-override D)`, `(suppressed D)`, `(transfer-to D NAME)`, `(transfer-from D)`;
- `(sub-label NAME LABEL)`: the substitute-day name, from `calendar-substitute-name` (Datalog has no string functions);
- `(era :sandwich-from D)`, `(era :furikae-from D)`, `(era :furikae-chain-from D)`;
- `(succ N N+1)` for N in 0…64 (queue counters).

About 2,000–3,500 facts per year. `next` is a reserved relation name (`+reserved-relation-names+`), hence `next-day`.

### 2.3 Rule modules (`src/logic/rules.lisp`)

Each observance policy is a **named rule module that keeps its statute** (`define-rule-module NAME (:authority … :uri …) rules…`). Every rule carries `(:module NAME :authority …)` in its `rule-properties`, so `logic-explain-holiday` returns the proof together with the statutes it used (`proof-authorities`, on `lp:proof-rules`). Which modules a calendar loads is a data lookup (`*policy-modules*`).

**Core precedence** (every rule calendar), one stratum each:

```lisp
(rule (nominal-live ?d ?n ?p) :- (nominal ?d ?n ?p) (not (suppressed ?d)))
(rule (occupied ?d)           :- (nominal-live ?d ?n ?p))
(rule (occupied ?d)           :- (transfer-to ?d ?n) (not (suppressed ?d)))
(rule (rest-dow ?d)           :- (weekend-dow ?d) (not (working-override ?d)))   ; override beats weekend
(rule (holiday ?d ?n)         :- (observed ?d ?n) (not (suppressed ?d)))         ; suppressed beats holiday
(rule (holiday-day ?d)        :- (holiday ?d ?n))
(rule (business-day ?d)       :- (day ?d) (not (rest-dow ?d)) (not (holiday-day ?d)))  ; holiday beats override
```

Occupancy is computed before any substitute is placed (the engine's two passes, by stratification).

**US federal in-lieu** (5 U.S.C. § 6103(b), EO 11582 § 3(a)): Sat → the preceding Fri, Sun → the following Mon, observed **unconditionally** as § 6103(b) reads; the moved day takes the `sub-label`. A collision keeps both names and yields an `in-lieu-collision` fact.

**Exclusive substitutes: one first-in-first-out queue per policy** (`:substitute-queue`). A policy module defines `(arrive P D NAME)` and `(free P D)`; the queue walks the window with `q-in` / `q-out` and `succ` counters, so the k-th arrival takes the k-th free day after it, in date order. `(observed T LABEL)` comes from `(substitute P T H)` unless the policy says `(sub-cancelled P T H)`; a cancelled substitute keeps its day taken, as the engine does.

- `:uk-proclamation-substitute`: a weekday nominal is observed as is; a weekend nominal arrives and is not itself listed; a free day is a non-weekend day that is not occupied.
- `:ru-tk-112-transfer` (ТК РФ ст. 112 ч. 2 and ч. 5): the nominal is observed. A weekend nominal arrives unless it is 1–8 January **from 2013** (`(ymd ?d ?y 1 ?dom) (<= ?dom 8) (>= ?y 2013)`, ФЗ от 23.04.2012 № 35-ФЗ). A free day is not a rest day (a decree working Saturday works) and not occupied. ч. 5: a substitute is cancelled when a decree's FROM is the nominal or the substitute day (2013-02-25, 2014-02-24, 2019-02-25, 2025-02-24, 2025-03-10).

**Japan** (祝日法 第3条): `:jp-shukujitsu`, `:jp-kokumin-no-kyujitsu` (第3条第3項), `:jp-furikae` (第3条第2項; 昭和48年法律第10号 next day only, 平成19年法律第5号 walk).

**Decree transfers**: `(observed D NAME) :- (transfer-to D NAME)`.

### 2.4 Composite modes as rule-set union / intersection (#29)

One program over constituent models: `(constituent C)`, `(member-holiday C D NAME)`, `(member-business C D)`. `:composite-union`: a holiday if any constituent has one, a business day only when every constituent works. `:composite-intersection`: a holiday only when every constituent has one (none: no holidays), a business day when any works.

### 2.5 Era-aware weekends (#31)

`(weekend-dow D)` is a per-day fact from `weekend-days-on`, so eras need no rule change. Done in phase 1.

### 2.6 Corpus inference (#33)

A selection problem: candidate rules as facts with the corpus days they cover, weak constraints for uncovered days, spurious days and rule count, sat-protocol `minimize`. Offline. Phase 6.

### 2.7 Bitemporal facts (#93)

Knowledge time fits the fact layer, not the rules: each decree, proclamation or notice fact gets `(known FACT-ID FROM)`, and a query `:as-known-on T` builds the year model from the facts known at T (one more fact filter in `calendar-year-facts`; the cache key gains T). Statute rules carry their entry-into-force date the same way. Nothing is built for this in phase 1; the design keeps every data-derived input (`transfer-*`, `working-override`, `suppressed`) a plain base fact so it can carry a known-from date later.

---

## 3. Order-dependent bugs: where each one stands

| Bug | Engine 0.51.2 | Shadow engine |
|---|---|---|
| #27.1 a substitute swallows a later-listed holiday (RU 1994-05-03) | fixed in place (two passes) | by construction (occupancy stratum) |
| #27.2 `:us-federal-in-lieu` drops a holiday on a collision | no longer drops it: moves on to the next free weekday | keeps both names on the in-lieu day, as § 6103(b) reads (kept difference, §4.1) |
| #27.3 substitutes not shared across New Year | fixed (Y−1…Y+1 claimed) | window 1 Dec … 31 Jan |
| #27 names lost on coincidences | fixed ("; " join) | `holiday` is a relation |
| UK substitute names (26/27 Dec) | fixed | by construction |
| #29 composite / versioned overrides, empty intersection | fixed in place | composite modules |
| #36.3 `:sandwich-from` date bound | fixed | eras are dates |
| RU ч. 2 on top of a decree that moved the same day | fixed (`:decree-cancels-substitute`) | `sub-cancelled` |

---

## 4. Shadow engine and results

```
src/logic/package.lisp   ; cl-stack-calendars/logic
src/logic/rules.lisp     ; define-rule-module + the modules of §2.3–2.4
src/logic/facts.lisp     ; calendar-year-facts, module selection, unsupported-observance
src/logic/engine.lisp    ; per-year programs, cache, logic-holiday-p / -business-day-p /
                         ; -holidays-between, logic-explain-holiday, composite models
tests/logic/             ; cl-stack-calendars/logic/tests
```

`cl-repo test cl-stack-calendars/logic` runs in about 10 s (CI job `test-logic`). `CAL_LOGIC_SWEEP=1` adds the sweep of §4.2 and the timings of §5 (about 2 min more).

A rule the shadow cannot express signals `unsupported-observance` (a `calendar-error`) with restarts `continue` (observe the nominal date only; leave a pass or bridge out) and `skip-rule`. `with-unsupported-as-nominal` answers `continue` for the sweep.

### 4.1 2000–2040, the four calendars

Compared day by day (`holiday-p`, `business-day-p`) and by name (`holidays-between`). The test asserts the exact difference lists.

| Calendar | Day differences | Name differences |
|---|---|---|
| USFED | 0 | 0 |
| GBLO | 0 | 0 (the draft's 12 UK names: the engine is fixed) |
| JP | 0 | 0 (GW 2008/2020 chains, Silver Week 2009/2015/2026) |
| RU (registered: every decree) | 0 | — |
| RU statute only (no decree) | 0 | — |
| RU with each year's decree (`russian-holidays-calendar :year Y`) | 0 (the draft's 3 days: the engine is fixed) | — |

**RU against the production calendar** (`data/tests/ru-production-calendar-gold.sexp`, data.gov.ru 2000–2009, КонсультантПлюс 2010–2027): 0 mismatches for the registered RU and for every `:year Y` calendar, holiday and business status both. Probes also pass: 2013-02-25, 2014-02-24, 2019-02-25, 2025-02-24 and 2025-03-10 are working days while 2013-05-10, 2014-11-03, 2019-05-10, 2025-05-08 and 2025-06-13 are days off; January weekend holidays before 2013 move by ч. 2 (2005-01-10, 2006-01-09, 2011-01-10, 2012-01-09); 2022-01-10 does not.

**Adjudicated differences kept:** none on the four calendars. Every entry of the draft's list is dropped because engine and shadow now agree:

- GBLO 26/27 Dec 2005, 2011, 2016, 2022, 2033, 2039 — both say Boxing Day on the 26th and Christmas Day on the 27th ([gov.uk/bank-holidays](https://www.gov.uk/bank-holidays));
- RU 2019-02-25, 2025-02-24, 2025-03-10 — both say working day (Постановление Правительства РФ от 01.10.2018 № 1163; от 04.10.2024 № 1335, [publication.pravo.gov.ru](http://publication.pravo.gov.ru/));
- RU 1994-05-03 — both say day off (Постановление Правительства РФ от 22.04.1994 № 351).

One semantic difference stays, outside the four calendars (probe `probe-nearest`: "Eve" 24 Dec, "Xmas" 25 Dec in-lieu, 2021): the shadow observes Xmas on Friday 24th with both names, as 5 U.S.C. § 6103(b) reads ("the Friday immediately before is a legal public holiday"); the engine moves Xmas on to Thursday 23rd. No registered calendar has such a collision in 1990–2050. Phase 2 decides it per policy ([5 U.S.C. § 6103(b)](https://uscode.house.gov/view.xhtml?req=granuleid:USC-prelim-title5-section6103)).

### 4.2 Sweep: every registered calendar, 1990–2050

Entries: the 160 registered rule calendars plus the rule sets inside the 46 registered exchange calendars that have rules (206 in all), each over 1990–2050; then the 59 per-year decree constructors (`russian-holidays-calendar :year Y`, `uk-bank-holidays-calendar :year Y`, `china-holidays-calendar :year Y`, …), each on its own year Y; then the 3 registered composites. The 71 `country-holiday-calendar`s are date lists with no observance step, so there is nothing to compare. Policies the shadow lacks observe the nominal date only (`with-unsupported-as-nominal`), so a difference is a missing policy, not a bug.

| | Entries | Differ | Days | Several names kept |
|---|---|---|---|---|
| Registered rule calendars + exchange rule sets | 206 | 31 | 3,121 | 546 days in 111 calendars |
| Per-year decree constructors (each year alone) | 59 | 17 | 2,276 | 373 days in 44 calendars |
| Composites (DE-BY, ES-CT, US-CA; union) | 3 | 0 | 0 | — |

**Every differing entry uses a feature the shadow does not have yet**, and the test asserts that bound. Every calendar whose features are all covered (US, USFED, GB, GBLO, JP, RU, CN and its decree days, the 2-constituent composites, all list-nominal Hijri calendars, all weekend-era calendars, every decree / working-day / suppressed-date calendar) matches the engine on every day of 1990–2050. Per-calendar counts are in the Phase 2 inventory.

"Several names kept" counts days where the shadow holds two or more names. The sweep compares holiday and business status only; names are compared for the four calendars of §4.1 (no differences there).

---

## 5. Performance

Measured on SBCL 2.6.11, arm64 (macOS), logic-backend-datalog 0.6.0, `CAL_LOGIC_SWEEP=1` (test `performance-numbers`). Cold means both caches empty. KR and CN run with their pass left out (shadow side), so their shadow numbers are a lower bound.

| What | Engine 0.51.2 | Shadow |
|---|---|---|
| One year, cold (sweep, 206 calendars × 61 years) | 2.1 s for 3 maps per year (≈ 0.06 ms per map) | 43.4 s (≈ 3.5 ms per year model) |
| `holidays-between` 2000–2040, cold: KR | 0.060 s | 0.276 s |
| CN | 0.041 s | 0.223 s |
| JP | 0.015 s | 0.154 s |
| RU | 0.009 s | 0.324 s |
| GBLO | 0.008 s | 0.258 s |
| USFED | 0.008 s | 0.132 s |
| 14,975 `business-day-p` calls, warm | KR 57 ms, CN 42 ms, JP 13 ms, RU 8 ms, GBLO 6 ms, USFED 7 ms | 3.9 ms for each |
| Four-calendar test (41 years + listing, cold) | — | USFED 138 ms, GBLO 269 ms, JP 159 ms, RU 331 ms |

Since the draft the engine caches its year maps (#34), so the draft's 50–160× gain on multi-decade queries is gone: cold, the shadow is now 5–35× slower per year, because each year model is a few thousand facts through semi-naive evaluation. Warm, the shadow is faster (one hash lookup per query; the engine looks in up to three maps and checks the working-day set). Where the time goes is the same as in the draft: building the facts in Lisp and adding them to the program, not rule compilation. Phase 2 options: share the day facts across calendars, compute nominals once per year, and the `min` aggregate (logic-protocol#7) to drop the queue's counter facts and walk.

Proofs: a substitute's proof threads the queue walk from the window start (height 314 for RU 1994-05-03). `logic-explain-holiday :depth 3` gives height 4 and still lists every statute used.

---

## 6. Public API: unchanged

`holiday-p`, `business-day-p`, `weekend-day-p`, `holidays-between`, `business-days-between`, `next-business-day`, `previous-business-day`, `add-business-days`, `adjust-date`, `event-schedule`, `define-calendar` and its clause syntax, the statute keywords, `make-composite-calendar`, `versioned-calendar` and the registry keep their signatures. At the switch (phase 4) only the methods on `rule-calendar` and `composite-calendar` change their bodies to read the cached year model.

Visible changes expected at the switch: the US in-lieu collision of §4.1, if phase 2 keeps it. Additive: `explain-holiday` (proof plus statutes) and `explain-business-day` (why-not).

---

## 7. Migration steps (#150)

1. **Shadow system, four calendars** — **done in 0.52.0**: `cl-stack-calendars/logic` on logic-protocol / logic-backend-datalog 0.6.0, RU ч. 5 cancellation and the 2013+ January bound, RU production-calendar oracle, refreshed difference list (empty), all-calendar sweep with the Phase 2 inventory, portable cache, CI job.
2. **Every policy and pass** (Phase 2 inventory below): rule modules for each remaining statute keyword, the mechanical atoms the exchange rule sets use, and the seven whole-year passes. Uses logic-protocol#7 (stratified `min`/`count`) once it ships, so "first free day after D" becomes one rule instead of the queue walk.
3. **`compare-engines` in CI** over 1990–2050 for every calendar and per-year decree constructor, against an exact adjudicated-difference file; each entry cites its statute, decree or gazette.
4. **Switch.** `rule-calendar` / `composite-calendar` read the logic year model; the old map stays one release behind `*calendar-engine* :legacy`. The existing suite passes untouched, plus `explain-holiday` for RU 1994-05-03 naming ТК РФ ст. 112.
5. **Delete** `observance-moves`, `place-substitute`, `%observe-rule-entries`, the sandwich / furikae functions and the pass functions.
6. **Corpus inference** on sat-protocol with the coverage gate (#33).

---

## 8. Risks

- **Silent behaviour drift.** Mitigated by the exact difference lists: the test fails on a new or vanished difference.
- **Window edge.** A substitute chain that starts before 1 December of Y−1 is not seen. None is close.
- **Queue bound.** Counters stop at 64 pending substitutes per window; the worst calendar has about 10.
- **Cache and threads.** Solved portably in phase 1: year models live in the calendar's own engine cache under one key (so they go with the calendar and are dropped with it on `setf`, `clear-calendar-cache` and a new data root; no weak table needed), behind an `atomic-protocol` reference to a copy-on-write table (no synchronized table needed). The parsed module rules sit behind another atomic reference. The engine's own cache is still `#+sbcl :synchronized` (primary system, not changed here).
- **Performance** with every policy attached (TH, KR, TW passes, CN decree days): measure again in phase 2.

## 9. Gaps in the logic libraries

| # | Gap | State (2026-12-10) | Effect here |
|---|---|---|---|
| A | No stratified aggregates (`min`, `count`) and no successor built-in | [logic-protocol#7](https://github.com/egao1980/logic-protocol/issues/7) open, being worked on | The substitute queue needs `succ` counters and a `next-day` walk; with `min` it is one rule. Not blocking |
| B | Proofs of long recursions as deep as the walk | closed: 0.4.0 `explain :depth`, `truncate-proof`, `proof-rules` | Used: `logic-explain-holiday :depth` cuts the proof (height 314 → 4 for RU 1994-05-03); authorities come from `proof-rules` of the whole proof |
| C | Reserved relation names and their error | closed: 0.4.0 `+reserved-relation-names+`, the error names the word | `next-day` stays |

Nothing else in logic-protocol 0.6.0 got in the way: the 0.2.0 API used by the draft (`parse-rule :name :properties`, `make-program :rules :facts`, `program-facts :relation`, `explain`) is unchanged. 0.6.0 reads floats as rationals; the facts here are integers and strings.

## 10. PR sequence

1. Draft #57 (design + prototype on 0.4.1) — superseded by phase 1.
2. In-place engine fixes (#11, #27–#36, #44, …) — done 0.5.0–0.51.2.
3. logic-protocol gaps: B and C shipped (0.4.0); A (logic-protocol#7) in progress.
4. **Phase 1** — this PR, 0.52.0.
5. Phase 2: every policy and pass (inventory below).
6. Phase 3: `compare-engines` CI with the adjudicated file.
7. Phase 4: switch-over with `explain-holiday`.
8. Phase 5: legacy removal.
9. Phase 6: corpus inference on sat-protocol (#33).

---

## Phase 2 inventory

From `src/rules.lisp` (`*observed-policies*`, `canonicalize-observed`, `observance-moves`, `apply-bridge-days`), `src/rule-calendar.lisp`, `src/transfer.lisp`, `src/weekends.lisp`, the `starter-*.lisp` files and `data/exchanges/calendars/*.sexp`, cross-checked with the sweep's `calendar-features` output (1990–2050). "Diff" is the sweep's day-difference count with the feature observed on its nominal date (§4.2). Phase 1 implements none of the missing items.

### Statute observance keywords

| Keyword | Atom (`canonicalize-observed`) | Engine behaviour | Calendars | Shadow | Diff |
|---|---|---|---|---|---|
| `:us-federal-in-lieu` | `:nearest-weekday` | Sat → back, Sun → forward, nominal dropped | US, USFED | yes (unconditional, §4.1) | 0 |
| `:uk-proclamation-substitute` | `:next-weekday` | weekend → forward, nominal dropped | GB, GBLO | yes | 0 |
| `:ru-tk-112-transfer` | itself | nominal kept, weekend → forward; 1–8 Jan exempt from 2013; ч. 5 cancels | RU | yes | 0 |
| `:jp-furikae` (per rule) | itself | Sunday → forward | JP rules carry it, but JP's furikae chain replaces per-rule observance | calendar-level module | 0 |
| `:jp-kokumin-no-kyujitsu` | `:sandwich` (calendar flag) | 国民の休日 | JP | yes | 0 |
| `:au-substitute-day` | `:substitute-next` | nominal kept, weekend → forward | AU | no | 71 |
| `:kz-holidays-law-art-5` | `:substitute-next` | same, from 2001-12-14 | KZ (+ `:year`) | no | 176 |
| `:bg-kt-154-2` | `:substitute-next` | same, from 2017 | BG (+ `:year`) | no | 98 |
| `:lv-holidays-law-art-1` | `:substitute-next` | same (4 May, 18 Nov, festival day) | LV (+ `:year`) | no | 24 |
| `:sn-loi-74-52-art-2` | `:sunday-next` | nominal kept, Sunday → forward | SN (+ `:year`) | no | 18 |
| `:zw-cap-10-21-s-2-1` | `:sunday-next` | same | ZW (+ `:year`) | no | 72 |
| `:zm-cap-272-s-2-2` | `:sunday-next` | same | ZM (+ `:year`) | no | 66 |
| `:sg-holidays-act-s-4-2` | `:sunday-next` | same | SG (+ `:year`) | no | 101 |
| `:za-public-holidays-act-s-2-1` | `:sunday-monday` | nominal kept, Sunday → the Monday only if free (`:next-day`) | ZA (+ `:year`) | no | 72 |
| `:ke-cap-110-s-4` | `:sunday-to-monday` | Sunday → forward, nominal dropped; Saturday kept | KE (+ `:year`) | no | 146 |
| `:mw-cap-18-05-s-4` | `:next-weekday` | weekend → forward, nominal dropped | MW (+ `:year`) | no | 314 |
| `:nyse-rule-7-2` | itself | Sat → Fri unless Fri ends a month or year, Sun → Mon | NYSE rules | no | 106 |

Each missing keyword is one of five shapes, all of which the queue of §2.3 can express with its own `arrive` / `free` / keep rules: keep + forward on weekend (`:substitute-next`), keep + forward on Sunday (`:sunday-next`), keep + next day only if free (`:sunday-monday`), drop + forward on Sunday (`:sunday-to-monday`), drop + forward on weekend (`:next-weekday`). `:nearest-weekday` and `:nyse-rule-7-2` need a backward walk: the engine's Saturday case skips claimed days backwards, the shadow's US module does not (§4.1).

### Mechanical atoms used directly (exchange data files)

| Atom | Rule sets | Shadow |
|---|---|---|
| `:nearest-weekday` | CME, CME-ENERGY, CME-EQUITY, CME-FX, CME-GRAINS, CME-INTEREST-RATE, CME-METALS, NYSE | no |
| `:sunday-to-monday` | the 7 CME sets, NYSE, IFEU, XSES | no |
| `:substitute-next` | XDUB, XTSE | no |
| `:nyse-rule-7-2` | NYSE | no |
| `:monday`, `:previous-weekday` | none | no |

Sweep differences: CME, CME-ENERGY, CME-EQUITY, CME-FX, CME-INTEREST-RATE, CME-METALS 52 each, CME-GRAINS 98, NYSE 106, IFEU 22, XSES 70, XDUB 29, XTSE 70. Exchange calendars are `exchange-holiday-calendar`s holding a rule calendar; the sweep compares that inner rule calendar only (notices and sessions are not observance).

### Bridge modes

| Mode | Calendars | Shadow |
|---|---|---|
| `:bridge :adjacent` (Mon before a Tue holiday, Fri after a Thu holiday) | none | no (signals `unsupported-observance`) |

### Whole-year passes (`:observance-pass`)

| Pass | Statute | Calendars | Shadow | Diff |
|---|---|---|---|---|
| `hk-cap149-pass` | Cap. 149 Schedule (Sunday → following day) + s. 6(2) (two general holidays on one day → next free day, one per extra) | HK | no | 67 |
| `kr-daeche-gonghyuil-pass` | 관공서의 공휴일에 관한 규정 제3조 (대체공휴일: kinds, weekend and weekday coincidences) | KR (+ `:year`) | no | 118 |
| `my-cuti-ganti-pass` | Holidays Act 1951 s. 3 (weekly holiday → next day, or the day after) | MY, MY-KUL (+ `:year`) | no | 125, 153 |
| `th-government-substitute-pass`, `th-bank-substitute-pass` | วันหยุดชดเชย (government offices; financial institutions) | TH, TH-BANK (+ `:year`) | no | 228, 219 |
| `tw-bujia-pass` | 週休二日實施辦法 第3條 and later 補假 rules | TW (+ `:year`) | no | 184 |
| `vn-nghi-bu-pass` | BLLĐ 1994 Điều 73, 2012 Điều 115(3), 2019 Điều 111(3) (nghỉ bù; weekly rest by era) | VN (+ `:year`) | no | 162 |
| `apply-sandwich-holidays` (calendar flag) | 祝日法第3条第3項 | JP | yes | 0 |
| `apply-jp-furikae-chain` (calendar flag) | 祝日法第3条第2項 | JP | yes | 0 |

These passes read every holiday of the year at once (coincidences, kinds, eras). In Datalog they become modules over `nominal-live` plus a coincidence count, which wants logic-protocol#7's `count`.

### Per-year decree constructors (`&key year`)

59 constructors (`china-`, `uk-bank-`, `russian-`, `target-`, the EU members, `indonesia-`, `philippines-`, `vietnam-`, `south-korea-`, `malaysia-`, `kuala-lumpur-`, `taiwan-`, `thailand-`, `thailand-bank-`, `india-`, the MENA and African constructors, …; full list in `*per-year-constructors*` in the test). All build on the shadow for every year 1990–2050. 42 match the engine on every year, `russian-holidays-calendar :year` included. The 17 that differ are exactly the calendars above with a missing policy or pass, with the same counts: SG 101, TH 228, TH-BANK 219, BG 98, LV 24, VN 162, KR 118, MY 125, MY-KUL 153, TW 184, KZ 176, SN 18, ZA 72, KE 146, ZW 72, ZM 66, MW 314.

### Other inputs (all covered)

| Input | Calendars | Shadow |
|---|---|---|
| List-valued nominals (#28: several dates of one rule in a year, mostly Hijri) | 57: AE, AF, AZ, BD, BF, BJ, CI, CM, DZ, EG, ET, GH, GN, ID, ID-CUTI, IN, IQ, IR, JO, KE, KG, KR, KW, KZ, LB, LK, LY, MA, MG, ML, MM, MW, MY, MY-KUL, NE, NG, NP, OM, PH, PK, SA, SD, SG, SL, SN, SO, SY, TD, TG, TJ, TN, TR, TZ, UG, UZ, VN, YE | yes (`rule-nominal-dates`) |
| Weekend eras (#31/#44) | 14: AE, DZ, IQ, JO, KW, LY, NP, OM, PK, SA, SD, YE, XSAU and XTAE rule sets | yes (`weekend-days-on` per day) |
| Decree transfers (`transfer-to` / `transfer-from`) | 48 | yes |
| Working-day overrides | BD, BG, CN, HU, LV, RU, TW (and others) | yes |
| Suppressed dates | BD, EG, GB, GBLO, GR, ID, ID-CUTI, OM, PH, PK (and others) | yes |
| `:decree-cancels-substitute` (ч. 5) | RU | yes (`sub-cancelled`) |
| `calendar-substitute-name` | USFED ("~a (observed)"), AU ("~a (substitute day)") | yes (`sub-label`) |
| Composites (union, intersection) | DE-BY, ES-CT, US-CA (union) | yes, 0 differences |

### Phase 2 work list

1. Five queue shapes for the 11 missing statute keywords (AU, KZ, BG, LV, SN, ZW, ZM, SG, ZA, KE, MW) and the exchange atoms (XDUB, XTSE, XSES, IFEU, CME sets).
2. A backward walk for `:nearest-weekday` / `:nyse-rule-7-2`, and a decision on the US in-lieu collision (§4.1).
3. The six whole-year passes (HK, KR, MY, TH ×2, TW, VN), ideally on `count` / `min` from logic-protocol#7.
4. `:bridge :adjacent` (no users: port it for completeness or drop it).
5. Then turn §4.2's counts into an exact adjudicated list (phase 3).
