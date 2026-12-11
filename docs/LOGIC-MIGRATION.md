# Holiday rules on the logic family: migration design

**Status:** phase 5 of 6 done (#150), 2026-12-10, cl-stack-calendars 0.56.0 on logic-protocol / logic-backend-datalog 0.8.0. The logic engine is the only engine: every calendar kind answers from it (rule, composite, corpus `country-calendar`, data and exchange calendars, §2.8). The old year maps were deleted in 0.56.0; their answers are frozen in `tests/logic/legacy-oracle.sexp` (§4.3), and `*calendar-engine* :legacy` signals `calendar-engine-removed`. The sweep of every registered calendar against the frozen answers and exact adjudicated day and name lists is a standing CI gate. `cl-stack-calendars/logic` is an alias system. First written as draft PR #57 on 0.4.1 (2026-11-27); phase 1 was 0.52.0, phase 2 0.53.0.

**Why:** the workspace rule *rules and logic go through the logic family* ([logic.md](https://github.com/egao1980/cl-stack/blob/main/docs/capabilities/logic.md), Track L). The engine review (#27, #28, #29, #31, #33, #34, #36) found that most of the engine's correctness bugs came from hand-rolled precedence. Many of those were fixed in place since (0.5.0–0.51.2), but the engine still decides observance with an `ecase` policy table (`observance-moves`), a `claimed` set threaded through a placement loop, and seven whole-year pass functions written in Lisp. Moving them to rule modules makes each decision cite its statute and makes explanations free.

---

## 1. The old engine's precedence semantics (0.51.2–0.55.x, deleted in 0.56.0)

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
| **logic-protocol + logic-backend-datalog 0.7.0** | **Use it.** Observance is deterministic. Everything in §1.1–1.3 fits stratified Datalog with `min`/`max`/`count` aggregates over a finite per-year window of day facts. Proofs, why-not traces, `explain :depth`, `proof-rules`, `proof-aggregates`. |
| ASP (`logic-backend-asp`) | Not needed. Optimal answers can tie, and a tie means a non-deterministic calendar. Fits corpus inference instead (§2.6). |
| Prolog | Not needed: no search, no function symbols beyond day successor. |
| policy-protocol | Wrong shape (permit / forbid / ask). |
| sat-protocol | Analysis and selection (corpus inference; "can two substitutes ever collide"). |

### 2.2 What stays in Lisp

The Datalog backend has **no arithmetic and no function symbols**. So nominal dates stay Lisp functions (Easter, nth weekday, equinoxes, lunar and Hijri dates, list-valued since #28) and become base facts. Dates are Rata Die integers, so `<`, `<=`, `>=` compare dates and `min` / `max` pick the first or last day. Lisp builds facts and reads the model back; it decides nothing.

Base facts per (calendar, year), window 1 December Y−1 … 31 January Y+1 (about 427 days). Only what the calendar's modules list in `:needs` is built:

- `(nominal D NAME POLICY)` for each nominal date of Y−1, Y, Y+1 inside the window, after the validity window and `:observed-from` (nominal dates are cached per calendar and year);
- `(day D)`, `(window-start D)`, `(weekend-dow D)` from the weekend **in force on D** (#31 eras): always;
- `(weekday D W)` only for the weekdays a module names (`(weekday 6 7)`, TW and bridges also 4 and 2), `(next-day D E)` only for days within two days of a nominal date or decree day, `(ymd D Y M DOM)` only for nominal dates, `(month-start D)` (NYSE);
- `(working-override D)`, `(suppressed D)`, `(transfer-to D NAME)`, `(transfer-from D)`, and `(known KIND D ISSUED PUBLISHED)` where the data row has those dates (§2.7);
- `(sub-label NAME LABEL)`, `(label KIND NAME LABEL)` (pass day names such as "Nghỉ bù ~a"; Datalog has no string functions), `(bridged NAME)`;
- `(era KEY D)`: the day each cited statute version starts (JP 第3条, KR 제3조 versions, TW 補假 rules, VN weekly rest, TH substitute rule).

The calendar-independent facts (`day`, `weekday`, `month-start`) are built once per year and shared by every calendar. RU needs about 600 facts per year, JP about 800. `next` is a reserved relation name, hence `next-day`.

### 2.3 Rule modules (`src/logic/rules.lisp`)

Each observance policy is a **named rule module that keeps its statute** (`define-rule-module NAME (:authority … :uri … :needs …) rules…`). Every rule carries `(:module NAME :authority … :uri …)` in its `rule-properties`, so `logic-explain-holiday` returns the proof together with the statutes it used (`proof-authorities`, on `lp:proof-rules`). Which modules a calendar loads is a data lookup (`*policy-modules*` for statute keywords and atoms, `*pass-modules*` for whole-year passes).

**Core precedence** (every rule calendar), one stratum each:

```lisp
(rule (nominal-live ?d ?n ?p) :- (nominal ?d ?n ?p) (not (suppressed ?d)))
(rule (occupied ?d)           :- (nominal-live ?d ?n ?p))
(rule (occupied ?d)           :- (transfer-to ?d ?n) (not (suppressed ?d)))
(rule (rest-dow ?d)           :- (weekend-dow ?d) (not (working-override ?d)))   ; override beats weekend
(rule (pre-holiday ?d ?n)     :- (observed ?d ?n) (not (suppressed ?d)))         ; suppressed beats holiday
(rule (holiday ?d ?n)         :- (pre-holiday ?d ?n))
(rule (holiday ?d ?n)         :- (pass-observed ?d ?n) (not (suppressed ?d)))
(rule (holiday ?d ?n)         :- (transfer-to ?d ?n) (not (suppressed ?d)) (not (rule-named ?d)))
(rule (day-status ?d 0)       :- (day ?d) (not (rest-dow ?d)) (not (holiday-day ?d)))  ; holiday beats override
```

`observed` is what the statute modules give, `pre-holiday` the rule days a whole-year pass reads, `pass-observed` what a pass adds. A decree day off names the day only when no rule does (as the engine's year map). `day-status` (a holiday name, or 0 for a business day) is what a year model reads back in one query; module `:business-day` adds `(business-day ?d)` for programs kept for explanations.

**Exclusive substitutes: first in, first out on aggregates** (`queue-forms`, logic-protocol#7). A statute module says which nominal days arrive on which queue; a queue says what a free day is:

```lisp
(rule (sub-prev ?q ?h ?k ?h ?j) :- (arrive ?q ?h ?k) (aggregate :max ?j ?k1 (arrive ?q ?h ?k1) (< ?k1 ?k)))
(rule (sub-before ?q ?h ?p)     :- (sub-day ?q ?h) (aggregate :max ?p ?h1 (sub-day ?q ?h1) (< ?h1 ?h)))
(rule (sub-prev ?q ?h ?k ?p ?j) :- (arrive ?q ?h ?k) (aggregate :count 0 (arrive ?q ?h ?k3) (< ?k3 ?k))
                                   (sub-before ?q ?h ?p) (sub-last ?q ?p ?j))
(rule (sub ?q ?h ?k ?t) :- (arrive ?q ?h ?k) (not (sub-has-prev ?q ?h ?k))
                           (aggregate :min ?t ?d (free ?q ?d) (> ?d ?h)))
(rule (sub ?q ?h ?k ?t) :- (sub-prev ?q ?h ?k ?p ?j) (sub ?q ?p ?j ?u)
                           (aggregate :min ?t ?d2 (free ?q ?d2) (> ?d2 ?h) (> ?d2 ?u)))
```

Arrivals are ordered by day, then by key (the holiday name, so two holidays on one day take two days in name order, as the engine's tie-break). Each takes the first free day after itself and after the previous arrival's day. The order is in the rules; the recursion goes through the ordinary atom `sub`, so it stratifies. The `succ` counters and the day-by-day walk of phase 1 are gone: the proof of RU 1994-05-03 has height 10 (was 314).

Queues: `:weekday` (no weekend day, not occupied) and `:workday` (a working day: a decree working Saturday counts, not occupied). A cancelled substitute (`sub-cancelled`, RU ч. 5) keeps its day taken. Whole-year passes use a second queue (`p-arrive` / `p-free` / `p-sub`) a stratum above.

| Module | Statute (rule metadata) | Shape |
|---|---|---|
| `:us-federal-in-lieu` | 5 U.S.C. § 6103(b)(1); EO 11582 § 3(a) | Sat → the Friday, Sun → the Monday, unconditional (§4.1) |
| `:uk-proclamation-substitute` | BFDA 1971 s.1, Sch.1; proclamations | weekend → moves, `:weekday` queue |
| `:ru-tk-112-transfer` | ТК РФ ст. 112 ч. 2, ч. 5; 35-ФЗ | kept; weekend → `:workday` (1–8 Jan exempt from 2013); ч. 5 cancels |
| `:au-substitute-day` | Fair Work Act 2009 s. 115; state acts | kept; weekend → `:weekday` |
| `:kz-holidays-law-art-5` | Закон РК № 267 ст. 5 | kept; weekend → `:workday` ("следующий рабочий день") |
| `:bg-kt-154-2` | КТ чл. 154 ал. 2 | kept; weekend → `:workday` ("работни дни") |
| `:lv-holidays-law-art-1` | Likums … 1. panta 3. daļa | kept; weekend → `:workday` ("nākamo darbdienu") |
| `:sn-loi-74-52-art-2`, `:zw-cap-10-21-s-2-1`, `:zm-cap-272-s-2-2`, `:sg-holidays-act-s-4-2` | Loi 74-52 art. 2; Cap. 10:21 s. 2(1); Cap. 272 s. 2(2); Holidays Act 1998 s. 4(2) | kept; Sunday → `:weekday` |
| `:za-public-holidays-act-s-2-1` | Act 36 of 1994 s. 2(1) | kept; Sunday → the Monday only if free |
| `:ke-cap-110-s-4` | Cap. 110 s. 4 | Sunday → moves, `:weekday`; Saturday kept |
| `:mw-cap-18-05-s-4` | Cap. 18:05 s. 4 | weekend → moves, `:weekday` |
| `:yu-sfrj-6-73-art-2` | Sl. list SFRJ 6/73 čl. 2 st. 2 | kept; Sunday → `:workday` after both days of the pair (YUCS 1973–1997) |
| `:yu-srj-29-97-art-2` | Sl. list SRJ 29/97 čl. 2 st. 2 | kept; Sunday → `:workday`, not 9 May (YUCS, CSXX) |
| `:rs-43-2001-art-3` | Sl. glasnik RS 43/2001 čl. 3 st. 4 (2001 text) | kept; Sunday → the next day only if free (CSXX Sretenje) |
| `:an-pb-1954-92-art-1-2` | P.B. 1954 no. 92 art. 1 lid 2; Arbeidsregeling 2000 art. 23 lid 2 | Labour Day: Sunday, or a decree's Queen's Day on 1 May → moves, `:workday` (ANHH) |
| `:tt-chap-19-05-s-3-2` | TT Chap. 19:05 s. 3(2) | kept; Sunday, or the later-named of two on one day → queue `:tt-next-day` (no Sunday, Saturday allowed) |
| `:bb-cap-352-proviso-a`, `-b`, `-c` | BB Cap. 352 First Schedule proviso (a), (b), (c) | (a) Sunday → moves, `:weekday`; (b) 1 Aug: Sunday moves, Monday kept, both → `:weekday` (the Tuesday); (c) Christmas kept, Sunday → `:weekday` |
| `:bs-ch-36-s-3`, `:gd-cap-25-schedule` | BS Ch. 36 s. 3 proviso; GD Cap. 25 Schedule note | kept; Sunday → the next day only if free |
| `:kn-cap-23-23-schedule`, `:kn-cap-23-23-boxing-day` (+ `:kn-cap-23-23-christmas`) | KN Cap. 23.23 Schedule | Sunday → moves, `:weekday`; Boxing Day on a Sunday moves; Christmas kept, Sunday → `:weekday` |
| `:ms-public-holidays-schedule` | MS Cap. 6.09 Schedule (1999, 2017); Act 13 of 2024 s. 9 | weekend → moves, `:weekday`; the later-named of two on one day → `:weekday` |
| `:ag-cap-354-sunday`, `:ag-cap-354-weekend` | AG Cap. 354 Schedule (Acts 10/2003, 8/2005, 23/2019) | Sunday (or Saturday and Sunday) → moves, `:weekday` |
| `:bm-1947-s-5`, `:bm-1947-bermuda-day` | BM Public Holidays Act 1947 ss. 5, 7A; Schedule before 2017 : 42 | kept; weekend or clash → `:weekday`; Bermuda Day moves off the weekend |
| `:jm-cap-148-schedule-sunday`, `:jm-cap-148-schedule-item-4` | JM Holidays (Public General) Act, Schedule items 1, 4, 5, 7 | Sunday → moves; Labour Day weekend → moves |
| `:ky-schedule-para-1-10` (`:ky-schedule-para-1`, `:ky-schedule-para-10`) | KY Public Holidays Act (2007 Revision) Schedule paras 1, 10 | New Year weekend → moves; Christmas/Boxing Sunday → moves |
| `:tc-cap-21-02-s-2` | TC Cap. 21.02 s. 2(1) | weekend → moves, `:weekday` |
| `:gy-cap-19-07-s-3-1` | GY Cap. 19:07 s. 3(1) | kept; Sunday → `:weekday` |
| `:dm-chap-19-10-s-9` | DM Chap. 19:10 s. 9 | kept; Sunday or clash → `:weekday` |
| `:lc-cap-17-01-schedule` | LC Cap. 17.01 Schedule note | kept; Sunday or clash → queue `:lc-next-day` (Saturday allowed) |
| `:ai-rra-p130-1-reg-1` (`:ai-weekend-monday`, `:ai-boxing-day`, `:ai-previous-friday`) | AI R.R.A. P130-1 reg. 1(1) | weekend or Whit Monday clash → moves; Boxing Saturday → moves; 19 Dec weekend → back to Friday |
| `:bz-cap-289-s-3` (`:bz-sunday-monday`, `:bz-mondayised`) | BZ Cap. 289 s. 3(2)-(4) | Sunday → the Monday if free, else kept; Tue-Thu → the Monday before, Fri/Sun → `:weekday` |
| `:vc-cap-274-sunday` | VC Cap. 274 (PMO lists) | kept; Sunday → `:weekday` |
| `:vg-cap-199-s-5` | VG Cap. 199 s. 5 proclamations (practice) | weekend → moves, `:weekday` |
| `:gi-bfda-s-2-orders` | GI BFDA 1973-20 s. 2, the yearly Orders (practice) | weekend → moves, `:weekday` |
| `:je-1952-schedule` (`:je-1952-sunday-moves`, `:je-2004-new-year`, `:je-1952-christmas`, `:je-2004-christmas`) | JE 1952 Act Schedule, R&O.123/2004 | Sunday → moves; Saturday New Year / Christmas kept + `:weekday` (from 2004); Christmas kept, Sunday → `:weekday` |
| `:je-2010-schedule-1` (`:je-2010-christmas`) | JE 2010 Act Sch. Pt 1 paras 3, 7 | weekend → moves; Christmas kept, weekend → `:weekday` |
| `:je-liberation-day` | JE 2010 Act Sch. Pt 1 para 5(2) | not on a Sunday, no substitute |
| `:gg-1994-sunday` | GG 1994 Ordinance (inferred) | kept; Sunday → `:weekday` |
| `:gg-2009-s-1` (`:gg-2009-christmas`) | GG 1994 Ordinance s. 1 (2009 text) | weekend → moves; Christmas kept, weekend → `:weekday` |
| `:mc-loi-798-art-1-al-2` | MC Loi n° 798 art. 1 al. 2 | Sunday → moves, `:weekday` |
| `:ic-et-37-2-decree` | IC ET art. 37.2, RD 2001/1983 art. 45 | not on a Sunday; Mondays only by decree (rows) |
| `:mk-zakon-cl-3` | MK Закон за празниците чл. 3 | kept; Sunday → the next day when free (no queue) |
| `:xk-ligji-03-l-064-neni-4` | XK Ligji 03/L-064 neni 4 | kept; weekend → `:weekday`, chained |
| `:al-ligji-7651` | AL Ligji 7651, Kodi i Punës neni 86 (BoA lists) | kept; weekend → `:weekday`, chained |
| `:im-gov-lists` | IM gov.im lists (Act not read) | weekend → moves, `:weekday` |
| `:iot-second-schedule-item-13` | CC, CX WA Act Second Schedule item 13 (Applied Laws Ordinances 1992) | Saturday or Sunday → moves to the following Monday (no queue) |
| `:iot-second-schedule-items-14-15` | CC, CX Second Schedule items 14-15 | Saturday → Monday, Sunday or Monday → Tuesday (moves) |
| `:arbeidsregeling-2000-art-23-2` | Antillean Arbeidsregeling 2000 / Arbeidswet 2000 BES art. 23(2), SX (3a) | Sunday → moves, `:weekday`; Saturday stays |
| `:to-cap-8-11-s-2-proviso` | Tonga Public Holidays Act s. 2 proviso (Act 10 of 2010) | Tue/Wed → Monday before; Thu-Sun → Monday after (moves) |
| `:to-cap-8-11-s-2-further-proviso` | Tonga s. 2 further proviso (Act 5 of 2013) | Sunday → Monday (moves) |
| `:ck-pha-1999-s-3-2` | Cook Islands Public Holidays Act 1999 s. 3(2) | weekend → moves, `:substitute-queue` |
| `:nf-ea-s-9-weekend-monday` | Norfolk Island Employment Act s. 9(a), (g) | kept + Sat/Sun adds next Monday |
| `:nf-ea-s-9-sunday-monday` | NI Employment Act s. 9(c) | kept + Sunday adds Monday |
| `:nf-ea-s-9-b` | NI Employment Act s. 9(b) | Sat/Sun → next Monday (moves) |
| `:nf-ea-s-9-k-l` | NI Employment Act s. 9(k)-(l) | kept + weekend adds the day two later (27/28 Dec) |
| `:bn-pmo-circular-in-lieu` | Brunei PMO circulars | Fri/Sun → next free day (moves, `:substitute-queue`) |
| `:bh-pm-circular-compensation` | Bahrain PM circulars | kept + Fri/Sat adds next free working day (`:substitute-queue`) |
| `:aw-av-2013-art-22-2` | Aruba Arbeidsverordening 2013 art. 22(2) | Sunday → moves, `:weekday` |
| `:pr-cp-art-387` | Puerto Rico Código Político art. 387 | kept + Sunday adds next Monday |
| `:mu-pha-s-3-3` | Mauritius Public Holidays Act s. 3(3) (2026) | kept + Sunday adds the next day (`:observed-from` 2026-08-13) |
| `:na-pha-1990-s-1-2` | Namibia Act 26 of 1990 s. 1(2) | kept; Sunday → the Monday only if free |
| `:sh-cap-158-s-2-2` | Saint Helena Cap. 158 s. 2(2) | Christmas Sat/Sun → the following Tuesday (moves) |
| `:bw-cap-03-07-s-2-1-i`, `-ii`, `-iii` | Botswana Cap. 03:07 s. 2(1) provisos | kept; Sunday → Monday if free; (ii) Monday adds Tuesday; (iii) Saturday adds Monday |
| `:gq-decreto-9-2007-art-4` | Equatorial Guinea Decreto 9/2007 art. 4 | kept; Sunday → `:weekday` |
| `:st-ct-2019-art-185-2` | São Tomé Código do Trabalho art. 185.º n.º 2 | Sat → Friday, Sun → Monday (moves) |
| `:sz-pha-1938-s-2-a`, `-b` | Eswatini Public Holidays Act 1938 s. 2 provisos | kept; Sunday adds Monday; (b) Boxing Day on Monday adds Tuesday |
| `:ws-pha-2008-s-2-l`, `-l-m` | Samoa Public Holidays Act 2008 s. 2 paras (l), (m) | kept; Sunday adds Monday; (m) New Year / Christmas also add Tuesday |
| `:pw-pnca-1-s-702` | 1 PNCA § 702(a) (RPPL 2-15 § 2; RPPL 10-15 § 1) | kept; Saturday adds the Friday before, Sunday adds the Monday after; § 701 days only |
| `:nr-psa-2016-s-81-2-a-d` | Nauru PSA 2016 s. 81(2)(a), (d) | Boxing Day on Saturday → Monday; on Sunday the (d) days stand (moves) |
| `:nr-psa-2016-s-81-2-c-d` | Nauru PSA 2016 s. 81(2)(c), (d) | Christmas on Sunday → Tuesday; on Saturday → Monday and Tuesday (moves) |
| `:nr-psa-2016-s-81-2-b` | Nauru PSA 2016 s. 81(2)(b) | Independence Day on Saturday or Sunday → the following Monday and Tuesday (moves) |
| `:nr-psa-2016-s-81-2-a` | Nauru Public Service Act 2016 s. 81(2)(a) | Saturday or Sunday → the following Monday (moves) |
| `:sb-pha-cap-151-s-2-2` | Cap. 151 s. 2(1) proviso and s. 2(2) (26 December) | kept; Sunday adds the Monday, Monday adds the Tuesday |
| `:sb-pha-cap-151-s-2-1` | Solomon Islands Public Holidays Act Cap. 151 s. 2(1) proviso | kept; Sunday adds the Monday; Saturday not moved |
| `:fm-fsmc-1-s-602` | 1 F.S.M.C. § 602 (PL 1-28, PL 4-86) | Saturday → the Friday before, Sunday → the Monday after (moves) |
| `:ki-pho-cap-81-s-2-3` | Kiribati Cap. 81 s. 2(1), (3) (26 December) | kept; Saturday adds Monday, Sunday adds Monday and Tuesday, Monday adds Tuesday |
| `:ki-pho-cap-81-s-2-1` | Kiribati Public Holidays Ordinance Cap. 81 s. 2(1) proviso | kept; Saturday or Sunday adds the next Monday |
| `:tv-pha-s-2-3` | Tuvalu Cap. 4.50 s. 2(1), (3) | 2 Oct / 26 Dec kept; Saturday adds Monday, Sunday adds Monday and Tuesday, Monday adds Tuesday |
| `:tv-pha-s-2-1` | Tuvalu Public Holidays Act Cap. 4.50 s. 2(1) proviso | kept; Saturday or Sunday adds the next Monday |
| `:mh-mirc-ch-9-s-902` | Public Holidays Act 1988 (1 MIRC Ch. 9) § 902 proviso | kept; Saturday adds the Friday before, Sunday adds the Monday after |
| `:me-zakon-cl-3` | ME Zakon o državnim i drugim praznicima čl. 2-3 | kept; Sunday → `:weekday` (a Sunday first day lands on the Tuesday) |
| `:nyse-rule-7-2` | NYSE Rule 7.2 | Sat → Friday unless the Friday ends a month (`month-start`), Sun → `:weekday` |
| `:nearest-weekday`, `:sunday-to-monday`, `:substitute-next`, `:sunday-next`, `:sunday-monday`, `:next-weekday` (+ `:monday`), `:previous-weekday` | mechanical atoms; the data rule's `:authority` cites the exchange | as named; backward moves take the nearest earlier free weekday (`:max`) |
| `:bridge-adjacent` | a rule's `:bridge :adjacent` (no registered user; kept for parity) | Tue → Mon, Thu → Fri |
| `:jp-shukujitsu`, `:jp-kokumin-no-kyujitsu`, `:jp-furikae` | 祝日法 第2条, 第3条第3項, 第3条第2項 (昭和48年法律第10号, 平成19年法律第5号) | as phase 1 |
| `:hk-cap149` | Cap. 149 Schedule items (Sunday → the day following); s. 6(2) | s. 6(2): each general holiday after the first on a day → next day that is no Sunday and no general holiday |
| `:kr-daeche-gonghyuil` | 관공서의 공휴일에 관한 규정 제2조, 제3조 (제24828호, 제31930호, 제33448호, 제36290호) | kinds (제2조) and the kinds each version covers are rules; Saturday allowed as 대체공휴일 before 2021-08-04 |
| `:my-cuti-ganti` | Holidays Act 1951 (Act 369) s. 3 | one per Sunday → the day following, or the day after it |
| `:th-substitute` + `:th-government-units` / `:th-bank-units` | มติ ครม. 26 ธ.ค. 2538 / 1 พ.ค. 2544 (ว 83) / 3 ก.พ. 2547; ประกาศ ธปท. | per weekend: each holiday (1995–2001) or one day (from 1 Jul 2001); BOT: Songkran counts one less, mid-year day none |
| `:tw-bujia` | 週休二日實施辦法 第3條; 紀念日及節日實施辦法 第5條, 第5條之1 / 條例 第8條 | 春節 weekend days after the last 春節 day; Sat → workday before, Sun → after; 兒童節 on 民族掃墓節 |
| `:vn-nghi-bu` | BLLĐ 1994 Đ. 73, 2012 Đ. 115(3), 2019 Đ. 111(3); QĐ 188/1999 | each holiday on the weekly rest → next working day |

**Decree transfers**: in core precedence.

### 2.4 Composite modes as rule-set union / intersection (#29)

One program over constituent models: `(constituent C)`, `(member-holiday C D NAME)`, `(member-business C D)`. `:composite-union`: a holiday if any constituent has one, a business day only when every constituent works. `:composite-intersection`: a holiday only when every constituent has one (none: no holidays), a business day when any works.

### 2.5 Era-aware weekends (#31)

`(weekend-dow D)` is a per-day fact from `weekend-days-on`, so eras need no rule change. Done in phase 1.

### 2.6 Corpus inference (#33)

A selection problem: candidate rules as facts with the corpus days they cover, weak constraints for uncovered days, spurious days and rule count, sat-protocol `minimize`. Offline. Phase 6.

### 2.7 Bitemporal facts (#93)

Knowledge time fits the fact layer, not the rules. Since phase 2 a data-derived fact can carry when it became known: `(known KIND D ISSUED PUBLISHED)` next to the fact, KIND one of `:transfer-to`, `:transfer-from`, `:working-override`, `:suppressed`, `:era`; ISSUED and PUBLISHED are RDs or `:unknown`. No rule reads `known` yet. A later `:as-known-on T` filters the base facts by `PUBLISHED <= T` before the year model is built (the cache key gains T); the facts keep their shape.

Where the dates come from: `calendar-row-provenance` (a generic function per calendar class). Done for TH and TH-BANK (every data/th row and block head has `:issued` / `:published`) and for the TH substitute-rule eras (`*th-substitute-eras*`). Many other data files carry the dates too (PL, the EU members, African and MENA statutes, 53 exchange files), but the primary system's loaders drop them: `calendar-transfer` and `calendar-working-day` have no slot for them. Adding those slots is a primary-system change, left for the #93 work (issue #161).

### 2.8 Date-list calendars (0.55.0, #166)

`country-holiday-calendar` (the date-holidays corpus, and a `normative-country-calendar` loaded with `:types`), `data-calendar` and `exchange-holiday-calendar` answer from logic year models too (`src/logic/lists.lisp`). A listed day is a base fact; Lisp builds the facts and orders the names for display.

Base facts per (calendar, year), the year itself (no substitutes, so no window):

- `(listed D NAME TYPE ROW)`: one per listed row; ROW indexes the model's row vector, which keeps the row's source for `explain-holiday` (TYPE `:none` for an untyped data row);
- `(row-kind ROW KIND)`: `:corpus`, `:normative` (a starter's holiday, for a wrapper with `:types`), `:data`;
- `(counted-type TYPE)`: the `:types` a country calendar was loaded with, else every type in the rows (a wrapper without `:types`: `:public`);
- `(normative-starter)`: a hand starter replaces the corpus `:public` rows;
- `(stands-for A D NAME)`: attested row A (an `attested-country-calendar` fact, kind `:attested`, #249) stands for the corpus row D NAME; rule `overruled` drops that row (ER: a Ministry of Information report wins over the corpus date for its year);
- `(weekend-dow D)`: the weekend in force on D (a wrapper: the starter's rest days); `(working-override D)` where a kind has decree working days (none today).

Module `:listed-days`:

```lisp
(rule (replaced ?r)     :- (listed ?d ?n :public ?r) (row-kind ?r :corpus) (normative-starter))
(rule (overruled ?r)    :- (listed ?d ?n ?t ?r) (row-kind ?r :corpus)
                           (stands-for ?a ?d ?n) (row-kind ?a :attested))
(rule (counted ?d ?r)   :- (listed ?d ?n ?t ?r) (counted-type ?t) (not (replaced ?r))
                           (not (overruled ?r)))
(rule (holiday-day ?d)  :- (counted ?d ?r))
(rule (rest-dow ?d)     :- (weekend-dow ?d) (not (working-override ?d)))
(rule (day-status ?d ?r)     :- (counted ?d ?r))
(rule (day-status ?d 0)      :- (day ?d) (not (rest-dow ?d)) (not (holiday-day ?d)))
(rule (day-status ?d :rest)  :- (rest-dow ?d))
```

The cached model leaves the 365 `(day D)` facts out: a business day is a day with no status, which is what `(day-status D 0)` derives (they are built for `explain-holiday`). A GT year model costs about 0.07 ms this way, 0.37 ms with the day facts.

**Exchanges**: one model per exchange calendar and year joins its notices, the year model of its rule set and its civil bases: `(notice-closed D NAME I)` / `(notice-open D NOTE I)` (I the notice's position), `(rule-holiday D NAME)` from the rule set's own logic model, `(base-holiday D NAME B)` for each base B on its active days, `(base-except B NAME)`, `(base-unknown D B)` for a day a strict base does not cover. Module `:exchange-closures` holds the precedence that was Lisp: a notice's closure unless a later notice opens the day; else a notice's opening; else the exchange's rules; else the first base (`:min` over B) with a holiday not in its `:except`; a notice that opens a weekend day makes it a trading day. A day the first deciding base does not cover reads back `:ask`, and `holiday-p` asks that base, which signals `calendar-out-of-range` as before (XICE before 2000).

**Versioned calendars**: a snapshot is a calendar, and so a fact set of its own kind; `versioned-calendar` reads the snapshot's model.

`explain-holiday`: a listed row explains as `:listed`, citing the row: "date-holidays corpus, not normative: DATE NAME TYPE (source, license; data/countries/CC.sexp)", "data-calendar NAME row: DATE NAME (file)", or the exchange notice (title, URI, issued). A wrapper's starter day explains through the starter, an exchange's rule day through its rule set, a base's day through the base calendar plus the base row's `:authority`; a notice that opens a day is `:working-day`. Corpus days never cite a statute.

Coverage and strictness are checked before the model is read, exactly as before (`call-with-coverage`, same restarts); `holidays-between` reads the year tables only when the whole range is covered, else it goes day by day and signals on the first uncovered day.

New country calendars: docs/NEW-COUNTRY.md (statute rules + `data/<cc>/proclaimed.sexp` through one loader).

---

## 3. Order-dependent bugs: where each one stands

| Bug | Engine 0.51.2 | Shadow engine |
|---|---|---|
| #27.1 a substitute swallows a later-listed holiday (RU 1994-05-03) | fixed in place (two passes) | by construction (occupancy stratum) |
| #27.2 `:us-federal-in-lieu` drops a holiday on a collision | no longer drops it: moves on to the next free weekday (wrong by § 6103(b), #160) | keeps both names on the Friday, as § 6103(b)(1) reads (§4.1) |
| #27.3 substitutes not shared across New Year | fixed (Y−1…Y+1 claimed) | window 1 Dec … 31 Jan |
| #27 names lost on coincidences | fixed ("; " join) | `holiday` is a relation |
| UK substitute names (26/27 Dec) | fixed | by construction |
| #29 composite / versioned overrides, empty intersection | fixed in place | composite modules |
| #36.3 `:sandwich-from` date bound | fixed | eras are dates |
| RU ч. 2 on top of a decree that moved the same day | fixed (`:decree-cancels-substitute`) | `sub-cancelled` |
| a whole-year pass does not see the next year's holidays (MY 2006-12-31) | open (#159) | window |

---

## 4. Logic engine and results

In the primary system since 0.54.0 (phases 1–3: the shadow system `cl-stack-calendars/logic`).

```
src/logic/package.lisp   ; cl-stack-calendars/logic (loaded right after the main package)
src/logic/rules.lisp     ; define-rule-module, queue-forms, the modules of §2.3–2.4
src/logic/facts.lisp     ; calendar-year-facts, module selection, provenance, unsupported-observance
src/logic/engine.lisp    ; shared rule programs, per-year copy-program, cache, logic-holiday-p /
                         ; -business-day-p / -weekend-day-p, composite models (cached, stamped)
src/logic/explain.lisp   ; explain-holiday, holiday-explanation
src/logic/lists.lisp     ; date-list kinds (§2.8): listed-day facts, exchange model, their explanations
tests/logic/             ; cl-stack-calendars/logic/tests: against legacy-oracle.sexp (§4.3),
                         ; adjudicated-differences.sexp, adjudicated-name-differences.sexp
tests/engine-switch-test.lisp  ; *calendar-engine* :legacy signals, explain-holiday, concurrent readers
tests/list-kinds-test.lisp     ; date-list kinds against their old lookups (kept in the test)
```

`cl-repo test cl-stack-calendars/logic` runs in about 10 s (CI job `test-logic`). `CAL_LOGIC_SWEEP=1` adds the sweep of §4.2, the window-edge property over every calendar (§8) and the timings of §5 (about 60 s more). Since phase 3 the sweep is a standing gate: workflow `sweep-logic.yml` runs weekly and on pull requests that touch `src/logic/`, `src/rules.lisp`, the calendar kinds, `src/starter-*.lisp`, `data/` or `tests/logic/*.sexp`; since 0.56.0 it also runs the primary suite with `CAL_LOGIC_SWEEP=1` for the date-list sweep.

A rule the shadow cannot express signals `unsupported-observance` (a `calendar-error`) with restarts `continue` and `skip-rule`. Since phase 2 no registered calendar signals it; the sweep asserts that.

### 4.1 2000–2040, the four calendars

Compared day by day (`holiday-p`, `business-day-p`) and by name (`holidays-between`). The test asserts the exact difference lists.

| Calendar | Day differences | Name differences |
|---|---|---|
| USFED | 0 | 0 |
| GBLO | 0 | 0 |
| JP | 0 | 0 (GW 2008/2020 chains, Silver Week 2009/2015/2026) |
| RU (registered: every decree) | 0 | — |
| RU statute only (no decree) | 0 | — |
| RU with each year's decree (`russian-holidays-calendar :year Y`) | 0 | — |

**RU against the production calendar** (`data/tests/ru-production-calendar-gold.sexp`, data.gov.ru 2000–2009, КонсультантПлюс 2010–2027): 0 mismatches for the registered RU and for every `:year Y` calendar, holiday and business status both. Probes: 2013-02-25, 2014-02-24, 2019-02-25, 2025-02-24 and 2025-03-10 are working days while 2013-05-10, 2014-11-03, 2019-05-10, 2025-05-08 and 2025-06-13 are days off; January weekend holidays before 2013 move by ч. 2; 2022-01-10 does not.

**US in-lieu collision: decided for the statute.** [5 U.S.C. § 6103(b)](https://www.govinfo.gov/content/pkg/USCODE-2023-title5/html/USCODE-2023-title5-partIII-subpartE-chap61-subchapI-sec6103.htm) applies to "a legal public holiday and any other day declared to be a holiday by Federal statute or Executive order", and (b)(1) reads: "Instead of a holiday that occurs on a Saturday, the Friday immediately before is a legal public holiday for … employees whose basic workweek is Monday through Friday". It names no other day, also when that Friday is already a holiday. [EO 11582](https://www.archives.gov/federal-register/codification/executive-order/11582.html) § 3 covers Sunday holidays only (the next workday); § 4(b) (Saturday or Friday, chosen in advance) is for employees without a regular schedule, and § 6103(d) (another day) only for compressed schedules. So for the probe (an EO Christmas Eve on Friday 24 Dec 2021, Christmas on Saturday 25 Dec) the shadow's reading stands: Friday 24th is the holiday for both, and Thursday 23rd is not. The engine moves Christmas on to Thursday 23rd; that is the wrong side (#160). Test `in-lieu-never-vanishes` asserts the decided reading and that the collision is reported as an `in-lieu-collision` fact. No registered calendar has such a collision in 1990–2050, so nothing shipped changes.

### 4.2 Sweep: every registered calendar, 1990–2050

Entries: the 160 registered rule calendars plus the rule sets inside the 46 registered exchange calendars that have rules (206 in all), each over 1990–2050; then the 59 per-year decree constructors, each on its own year Y; then the 3 registered composites. The date-list kinds have their own sweep (`sweep-list-kinds-1990-2050`, 0.55.0): every corpus code over its coverage and two years each side, every normative code with `:types '(:bank)`, and all 60 exchange calendars over 1990–2050, logic model against the old lookup (exchanges: the old lookup over the same logic answers of their rule sets and bases). Zero differences.

| | Entries | Phase 1 (missing policies on the nominal date) | Phase 2 |
|---|---|---|---|
| Registered rule calendars + exchange rule sets | 206 | 31 differ, 3,121 days | 1 differs, 1 day (adjudicated) |
| Per-year decree constructors (each year alone) | 59 | 17 differ, 2,276 days | 1 differs, 1 day (adjudicated) |
| Composites (DE-BY, ES-CT, US-CA; union) | 3 | 0 | 0 |
| `unsupported-observance` signalled | | 48 entries | none |

The test (`sweep-all-registered-1990-2050`) compares the differing days with `tests/logic/adjudicated-differences.sexp` and fails on a new or a vanished one. The list:

| Calendar | Day | Engine | Shadow | Right | Source |
|---|---|---|---|---|---|
| MY-KUL, `kuala-lumpur-holidays-calendar :year 2007` | 2007-01-02 | working day | Cuti (Akta 369 s. 3) | shadow (#159) | Holidays Act 1951 (Act 369) s. 3 proviso: "if any such public holiday shall fall on a weekly holiday … then the day following shall be a public holiday … if such day is already a public holiday, then the day following shall be a public holiday" ([text](https://lawplayer.com/my/act/act-369), a secondary copy; lom.agc.gov.my refuses the request). Phase 3: Bursa Malaysia's own holiday list, [archived 13 Nov 2006](https://web.archive.org/web/20061113151614/http://www.bursamalaysia.com/website/bm/about_us/our_holidays.html), has "Hari Raya Haji (Eid-ul-Adha) Sun 31* Dec" (2006), "New Year's Day Mon 1* Jan" (2007) and the note "*If a public holiday falls on Sunday, the following day shall be a public holiday, and if this day is already a holiday, then the next day shall be a public holiday" — so 2 Jan. No JPM list, gazette notice or Bank Negara notice for these dates was found. The engine's 2006 pass does not see 2007's New Year. |

**Names (phase 3).** The sweep also compares the name of every day both engines call a holiday, against `tests/logic/adjudicated-name-differences.sexp` (exact, like the day list). 70 entries, in five classes, the logic engine right in each: `:adjacent-year` (13: the engine's `holiday-p` takes the first year map that names the day, so Eid al-Adha day 2–4 of 2006 hides New Year's Day 2007), `:coinciding-rows` (26: two rows of a BD or IN official list on one day; the engine names a decree day after its first row), `:th-weekend-substitute` (28: Sat 31 Dec + Sun 1 Jan get one Monday; BOT names it for both days), `:jp-art-3-3` (2) and `:issue-159` (1). The JP class was a shadow bug too: 祝日法 第3条第3項 as enacted by [昭和60年法律第103号](https://www.shugiin.go.jp/internet/itdb_housei.nsf/html/houritsu/10319851227103.htm) excludes "前項に規定する休日にあたる日" until 2006, so 4 May 1992 and 1998 are 振替休日 only; both engines also called them 国民の休日. Fixed in `:jp-kokumin-no-kyujitsu`.

One difference found on the way was the shadow's: TW 2020-04-02 and 2037-04-02. 兒童節 on 民族掃墓節 (Sat 4 April) moves to Friday 3 April (第5條), and the Saturday 補假 of 民族掃墓節 must then take Thursday 2 April; the first draft let both take Friday. Fixed (the moved 兒童節 is taken first); the DGPA calendar for 2020 ([政府行政機關辦公日曆表, data.gov.tw 14718](https://data.gov.tw/dataset/14718), frozen in `data/tests/tw-holiday-gold.sexp`) has 補假 on Thursday 2 April and 兒童節 on Friday 3 April.

The shadow keeps several names on 485 days in 110 calendars (the engine joins them with "; " too). Names are compared for the four calendars of §4.1 only.

---

### 4.3 The frozen oracle (phase 5, 0.56.0)

Before the old engine was deleted, `scripts/freeze-legacy-oracle.lisp` (run on 0.55.0, `*calendar-engine* :legacy`) wrote its answers to `tests/logic/legacy-oracle.sexp`: 268 entries (the 160 registered rule calendars, the 46 exchange rule sets, the 59 per-year constructors on each year, the 3 composites), 1990–2050, day status and names. Per entry a name vector and per year the holidays (day of year, name index) and the days whose business status is not "neither a holiday nor a weekend day" (decreed working weekend days); an entry equal to an earlier one is stored as `:same-as`. 1.1 MB.

Proof, one recorded run on the commit before the deletion: `CAL_ORACLE_VERIFY=1` rebuilt the answers from the live old engine and compared them with the file (268 entries, 0 differ, 9 s); in the same `CAL_LOGIC_SWEEP=1` run the live sweep (logic vs old engine) and `sweep-against-frozen-oracle` (logic vs file) both matched the two adjudicated lists (2 day rows, 70 name rows; composites agree).

Since 0.56.0 the oracle is that file. `sweep-against-frozen-oracle` (opt-in, about 20 s) compares every entry's logic year models with it and fails on a new or a vanished difference, as the live sweep did; `frozen-answers-2000-2040` checks USFED, GBLO, JP, RU and the RU per-year decrees on every run, `phase-2-modules-2015-2030` one calendar per module. The script needs a 0.55.x checkout to run again; a calendar added after 0.55.0 has no frozen answers and is checked by its own gold tests (docs/NEW-COUNTRY.md).

The date-list kinds have no frozen file: their old lookups are a few lines (read the corpus or data table; the exchange precedence), so `tests/list-kinds-test.lisp` keeps them as the oracle (`sweep-list-kinds-1990-2050`, opt-in).

## 5. Performance

Measured on SBCL 2.6.11, arm64 (macOS), logic-backend-datalog 0.7.0, `CAL_LOGIC_SWEEP=1` (test `performance-numbers`). Cold means the calendar's caches are empty; the shared rule program for the calendar's modules is built once per process (a few ms) and is not counted.

| What | Engine 0.51.2 | Shadow, phase 1 | Shadow, phase 2 | Phase 2 ratio |
|---|---|---|---|---|
| Sweep, year models (206 entries × 61 years) | 2.0 s (3 maps per year) | 43.4 s (missing policies left out) | 12.9 s, every policy | |
| `holidays-between` 2000–2040, cold: KR | 0.059 s | 0.276 s (no pass) | 0.101 s | **1.7×** |
| CN | 0.041 s | 0.223 s | 0.064 s | **1.6×** |
| JP | 0.014 s | 0.154 s | 0.048 s | 3.4× |
| RU | 0.009 s | 0.324 s | 0.051 s | 5.5× |
| TH | 0.009 s | — | 0.069 s | 7.4× |
| GBLO | 0.008 s | 0.258 s | 0.042 s | 5.2× |
| USFED | 0.008 s | 0.132 s | 0.041 s | 4.8× |
| 14,975 `business-day-p` calls, warm | KR 56 ms, CN 41 ms, JP 13 ms, RU 8 ms, TH 8 ms | 3.9 ms | 3.8–4.1 ms | faster |

**Target (within 3× on KR, CN, JP, RU, TH): met for KR and CN, missed for JP (3.4×), RU (5.5×) and TH (7.4×).** A year model now costs about 1.2 ms (RU) to 1.7 ms (TH), against 0.2 ms for the engine's three year maps.

What changed in phase 2:

- one rules-only program per module set, stratified once and shared by every calendar and year that loads those modules; each year is a `query … :assume facts` overlay (nothing written, thread-safe by logic-protocol's `:assume` contract);
- this also skips `update`'s sort of the whole delta by `fact<`, which was about 25% of `make-program` (logic-protocol#21);
- one output relation (`day-status`) read in one query, no `program-facts` sort;
- facts fed only as the modules need them (§2.2), day facts shared across calendars, nominal dates cached per calendar;
- the queue on `min`/`max` (no `succ` counters, no day walk).

Where the time goes now (sb-sprof, 60 × 41 RU year models, cumulative): `lp:query` 93%, of which the backend's `%maintain` 73% (`%insert-auto` 44%, `%rtab-insert` 29%, `%join-deltas` 19%, aggregates 6%); `puthash/equal` 41% and `grow-hash-table` 22% plus allocation: about half of the time is the backend growing its per-relation, per-argument index tables while a stratum fills them. Lisp-side fact building is about 5%, logic-protocol's fact check and answer sort about 9%. The remaining factor is in logic-backend-datalog (logic-backend-datalog#20: size the tables from the base counts, or index argument positions lazily). No Lisp-side shortcut bypasses the rules.

**Phase 4, through the protocol** (`cal:holidays-between` / `cal:business-day-p` under each `*calendar-engine*`, test `performance-numbers`; the year model now also carries the rest days for `weekend-day-p`):

| Calendar | Cold `holidays-between` 2000–2040, legacy | logic | ratio | 14,975 `business-day-p` warm, legacy | logic |
|---|---|---|---|---|---|
| KR | 0.059 s | 0.180 s | 3.1× | 5.8 ms | 4.0 ms |
| CN | 0.043 s | 0.073 s | 1.7× | 5.9 ms | 4.1 ms |
| JP | 0.016 s | 0.059 s | 3.7× | 5.9 ms | 4.1 ms |
| RU | 0.010 s | 0.061 s | 6.4× | 5.9 ms | 4.1 ms |
| TH | 0.010 s | 0.078 s | 8.2× | 5.9 ms | 4.1 ms |
| USFED | 0.008 s | 0.051 s | 6.2× | 5.6 ms | 4.1 ms |
| NYSE (XNYS) | 0.012 s | 0.073 s | 5.9× | 8.5 ms | 6.5 ms |

Primary `cl-repo test` wall time on the same Mac, fasls cached: 37.7 s on 0.53.0, 54.2 s on 0.54.0 (1.4×). Cold year models stay the cost; the backend lane (logic-backend-datalog#20, logic-protocol#21) is expected to recover it.

**0.54.1, logic-protocol / logic-backend-datalog 0.8.0** (same test and Mac; a quiet run, each figure the second of two):

| Calendar | Cold `holidays-between` 2000–2040, legacy | logic 0.54.0 | logic 0.54.1 | ratio 0.54.1 | 14,975 `business-day-p` warm, legacy | logic |
|---|---|---|---|---|---|---|
| KR | 0.059 s | 0.180 s | 0.066 s | **1.1×** | 5.7 ms | 3.9 ms |
| CN | 0.044 s | 0.073 s | 0.042 s | **1.0×** | 5.8 ms | 4.0 ms |
| JP | 0.014 s | 0.059 s | 0.019 s | **1.3×** | 5.7 ms | 4.1 ms |
| RU | 0.009 s | 0.061 s | 0.016 s | **1.7×** | 5.7 ms | 4.0 ms |
| TH | 0.009 s | 0.078 s | 0.024 s | **2.6×** | 5.7 ms | 4.0 ms |
| USFED | 0.008 s | 0.051 s | 0.013 s | **1.6×** | 5.5 ms | 3.9 ms |
| NYSE (XNYS) | 0.012 s | 0.073 s | 0.027 s | **2.3×** | 8.2 ms | 6.5 ms |

**Target (within 3× of legacy on KR, CN, JP, RU, TH, USFED, XNYS): met on all seven.** The dependency bump alone gave 1.2–3.1× (TH 3.1×); the rest came from two changes here:

- each year is `(copy-program rules-only :facts year-facts)` and its `day-status` facts are read straight from the backend. Per model, ms: TH 0.51 against 0.57 for `query … :assume` and 0.75 for `make-program`; RU 0.35 / 0.39 / 0.55; KR 0.39 / 0.41 / 0.67. `:assume` sorts its answers into binding lists, which we do not need. So the `:assume` workaround for logic-protocol#21 is gone, and the plain `make-program` path is still the slowest. `explain-holiday` uses the same copy, once per call, for all its proofs;
- `holidays-between` on a rule calendar reads the year models' holiday tables, one year at a time; it walked every day through `holiday-p` (about 4 ms per 41 years). A calendar with coverage still goes day by day. NYSE goes through the exchange calendar's own `holiday-p`, day by day.

Where the time goes now (sb-sprof, 100 × cold 2000–2040): TH: `copy-program` 87% (backend fresh load 73%), `calendar-year-facts` 7%, reading the model 2%. RU: `copy-program` 82%, `calendar-year-facts` 12%, model 2%. Nothing plainly wasteful is left on this side; the facts are about 0.05 ms per year.

Primary `cl-repo test` wall time, fasls cached: 34.5 s on 0.54.1 (54.2 s on 0.54.0, 37.7 s on 0.53.0).

**0.55.0, date-list kinds** (same test and Mac, `performance-numbers-list-kinds`; legacy = the old hash lookup, which needs no year model):

| Calendar | Cold `holidays-between` 2000–2040, legacy | logic | ratio | 14,975 `business-day-p` warm, legacy | logic |
|---|---|---|---|---|---|
| GT (corpus) | 0.007 s | 0.003 s | 0.5× | 5.1 ms | 7.3 ms |
| AO (corpus) | 0.007 s | 0.003 s | 0.4× | 5.1 ms | 7.3 ms |
| DE `:types (:public :bank)` | 0.009 s | 0.007 s | 0.8× | 6.1 ms | 4.3 ms |
| XPAR (exchange) | 0.008 s | 0.017 s | 2.2× | 6.0 ms | 4.7 ms |
| NYSE (exchange) | 0.012 s | 0.031 s | 2.5× | 8.8 ms | 8.0 ms |
| data calendar, 3 rows a year | 0.0008 s | 0.0025 s | 2.9× | 0.8 ms | 4.2 ms |

Cold `holidays-between` on a list kind reads year tables (the old path called `holiday-p` per day), so the corpus got faster. A cold walk of 14,975 `business-day-p` calls builds 41 year models: GT 10–17 ms against 5 ms. Warm lookups are O(1) hash reads of the cached model; a corpus calendar's warm `business-day-p` costs about 0.5 µs (coverage check plus two lookups). Exchanges against 0.54.1 (rule set on logic, notices and bases in Lisp): NYSE 0.025 s → 0.031 s, XPAR 0.014 s → 0.017 s cold.

Proofs: a substitute's proof is now one aggregate step (height 10 for RU 1994-05-03, 4 with `:depth 3`), and still lists every statute used.

---

## 6. Public API (0.54.0)

`holiday-p`, `business-day-p`, `weekend-day-p`, `holidays-between`, `business-days-between`, `next-business-day`, `previous-business-day`, `add-business-days`, `adjust-date`, `event-schedule`, `define-calendar` and its clause syntax, the statute keywords, `make-composite-calendar`, `versioned-calendar` and the registry keep their signatures. The methods on `rule-calendar` (`holiday-p`, `weekend-day-p`, `business-day-p`) and `composite-calendar` (`holiday-p`, `business-day-p`) read the cached year model; everything else (`holidays-between`, `holiday-info`, exchange calendars, `versioned-calendar`, the per-year constructors) goes through them. `calendar-coverage` is unchanged: a strict calendar still signals `calendar-out-of-range` from `holiday-p`, and its `business-day-p` goes through `holiday-p`.

New:

- `*calendar-engine*`: `:logic` (default) or `:legacy` (the old year maps, for one release). Since 0.56.0 only `:logic`: `:legacy` signals `calendar-engine-removed` (a `calendar-error`; `continue` answers with the logic engine), naming 0.55.x as the last release with it; the variable goes in 0.57.0. Logic models sit under `:logic-year-models` / `:logic-nominals`, a composite's models in its own slot. An unknown value is a `type-error`.
- `explain-holiday calendar date &key depth` → a list of `holiday-explanation` (`holiday-explanation-status`, `-name`, `-authorities`, `-modules`, `-proof`). Status `:holiday` (the rule's own date), `:substitute` (a day a statute derives: substitute, in lieu, 振替休日, 国民の休日), `:decree`, `:listed` (a row of a date list: corpus, data file, exchange notice; since 0.55.0), `:working-day`, `:weekend`, `:suppressed` or `:business-day`. Authorities: the statutes of the rule modules the proof used (not the engine's own contract modules), then the data rows at its leaves (a rule's `:authority`, a decree row's). A plain business day gives `("no rule applies")`. For a rule calendar it always uses the logic engine, whatever `*calendar-engine*` is; composite, versioned and exchange calendars explain through their parts; since 0.55.0 corpus and data calendars explain their rows (§2.8).

Visible changes at the switch: the two corrected days (#159, #160) and the 70 name differences of `tests/logic/adjudicated-name-differences.sexp` (§4.2). Not done: `explain-business-day` as a separate function (the `:business-day` / `:weekend` / `:working-day` statuses of `explain-holiday` carry the proof).

---

## 7. Migration steps (#150)

1. **Shadow system, four calendars** — done in 0.52.0.
2. **Every policy and pass** — **done in 0.53.0**: logic-protocol / logic-backend-datalog 0.7.0 aggregates; the substitute queue on `min`/`max`; statute modules for AU, KZ, BG, LV, SN, ZW, ZM, SG, ZA, KE, MW and NYSE Rule 7.2; the exchange atoms; the HK, KR (#84), MY, TH, TH-BANK, TW and VN passes; `:bridge :adjacent`; the § 6103(b) decision; `known` facts (#93); shared rule programs with `:assume` overlays.
3. **`compare-engines` in CI** over 1990–2050 for every calendar and per-year decree constructor, against exact adjudicated day and name lists — **done**: workflow `sweep-logic.yml` (weekly + path-filtered pull requests), name comparison everywhere, the window-edge property, MY-KUL 2007-01-02 settled on Bursa Malaysia's 2006/2007 list.
4. **Switch** — **done in 0.54.0**: `rule-calendar` / `composite-calendar` read the logic year model; the old map stays one release behind `*calendar-engine* :legacy`. The existing primary suite passes under `:logic` with one test changed (the #160 collision, now engine-aware) and under `:legacy` (`cl-stack-calendars/legacy-tests`, a CI job); `explain-holiday` for RU 1994-05-03 names ТК РФ ст. 112 and ПП № 351.
4b. **Every kind on the engine** — **done in 0.55.0** (#166): corpus, data and exchange calendars as listed-day facts (§2.8), `explain-holiday` `:listed`, the proclaimed-days loader for new countries (docs/NEW-COUNTRY.md), aliases for renamed states.
5. **Delete** — **done in 0.56.0**: the old engine's answers frozen first (§4.3); then `observance-moves`, `canonicalize-observed`, `place-substitute`, `observe-dates`, `apply-bridge-days`, `%observe-rule-entries`, `%rule-calendar-year-map`, the sandwich / furikae functions, the seven whole-year pass functions (HK, KR, MY, TH, TH-BANK, TW, VN; `:observance-pass` now names their rule modules), `*observed-policies*`, the corpus / data / exchange lookups, `cl-stack-calendars/legacy-tests` and the `test-legacy` CI job. About 970 lines of `src/`.
6. **Corpus inference** on sat-protocol with the coverage gate (#33).

---

## 8. Risks

- **Silent behaviour drift.** Mitigated by the exact difference lists: the test fails on a new or vanished difference.
- **Window edge.** A substitute chain that starts before 1 December of Y−1 is not seen. None is close. Test `window-edge`: a year model is the same with a window of 3 months (13 calendars, 2000–2030) and, in the sweep, 6 months (every registered calendar, 1990–2050) on each side (`*window-months*`).
- **Backward and forward moves in one calendar** (CME, NYSE, TW): a backward move takes the nearest earlier free day and does not see forward substitutes placed before it; the engine's single claimed set does. No such collision occurs in 1990–2050 (sweep).
- **Two holidays with the same name on one day** share one arrival key and so one substitute. None in 1990–2050.
- **Cache and threads.** Year models live in the calendar's engine cache behind an atomic reference to a copy-on-write table; parsed rules and rule programs sit behind atomic references; each year is a `copy-program` of the shared program, which only reads it (logic-protocol 0.8.0 contract; test `concurrent-readers-cold-cache`).
- **Performance**: see §5. Since 0.54.1 every measured calendar is within 3× of the legacy engine; about 85% of a cold year is the backend's `copy-program`.

## 9. Gaps in the logic libraries

| # | Gap | State (2026-12-10) | Effect here |
|---|---|---|---|
| A | Stratified aggregates (`min`, `max`, `count`) | closed: logic-protocol 0.7.0 (#7), logic-backend-datalog 0.7.0 | The queue is one aggregate per step |
| B | Proofs of long recursions as deep as the walk | closed: 0.4.0 `explain :depth`, `proof-rules` | Moot since the walk is gone (height 10) |
| C | Reserved relation names and their error | closed: 0.4.0 | `next-day` stays |
| D | `update` sorts the whole delta by `fact<` | closed: logic-protocol 0.8.0 (#21, lazy sort) | Each year is a `copy-program` (0.54.1) |
| E | Index table growth dominates small programs | closed: logic-backend-datalog 0.8.0 (#20: lazy indexes, fresh-load path) | Every calendar within 3× of legacy (§5) |

Aggregates fit as documented: `:count 0` for "none", empty `:min` derives nothing, distinct local names in two aggregates of one rule, string `<` for name keys.

## 10. PR sequence

1. Draft #57 (design + prototype on 0.4.1) — superseded by phase 1.
2. In-place engine fixes (#11, #27–#36, #44, …) — done 0.5.0–0.51.2.
3. logic-protocol gaps A–C — shipped (0.4.0, 0.7.0).
4. Phase 1 — 0.52.0 (#157).
5. **Phase 2** — this PR, 0.53.0: every policy and pass, sweep against the adjudicated file.
6. Phase 3: standing `compare-engines` gate with name comparison (`sweep-logic.yml`) — #163.
7. Phase 4: switch-over with `explain-holiday` — 0.54.0.
8. Phase 5: legacy removal — 0.56.0.
9. Phase 6: corpus inference on sat-protocol (#33).

---

## Phase 2 inventory: done

Every item of the phase 1 inventory has a module (§2.3); the sweep confirms each against the engine.

| Item | Calendars | Module | Day differences, phase 1 → 2 |
|---|---|---|---|
| `:au-substitute-day` | AU | `:au-substitute-day` | 71 → 0 |
| `:kz-holidays-law-art-5` | KZ (+ `:year`) | `:kz-holidays-law-art-5` | 176 → 0 |
| `:bg-kt-154-2` | BG (+ `:year`) | `:bg-kt-154-2` | 98 → 0 |
| `:lv-holidays-law-art-1` | LV (+ `:year`) | `:lv-holidays-law-art-1` | 24 → 0 |
| `:sn-loi-74-52-art-2` | SN (+ `:year`) | `:sn-loi-74-52-art-2` | 18 → 0 |
| `:zw-cap-10-21-s-2-1` | ZW (+ `:year`) | `:zw-cap-10-21-s-2-1` | 72 → 0 |
| `:zm-cap-272-s-2-2` | ZM (+ `:year`) | `:zm-cap-272-s-2-2` | 66 → 0 |
| `:sg-holidays-act-s-4-2` | SG (+ `:year`) | `:sg-holidays-act-s-4-2` | 101 → 0 |
| `:za-public-holidays-act-s-2-1` | ZA (+ `:year`) | `:za-public-holidays-act-s-2-1` | 72 → 0 |
| `:ke-cap-110-s-4` | KE (+ `:year`) | `:ke-cap-110-s-4` | 146 → 0 |
| `:mw-cap-18-05-s-4` | MW (+ `:year`) | `:mw-cap-18-05-s-4` | 314 → 0 |
| `:nyse-rule-7-2`, `:nearest-weekday`, `:sunday-to-monday` | NYSE, 7 CME sets, IFEU, XSES | atoms | 106, 52 × 6, 98, 22, 70 → 0 |
| `:substitute-next` | XDUB, XTSE | `:substitute-next` | 29, 70 → 0 |
| `:bridge :adjacent` | none | `:bridge-adjacent` (parity; test `bridge-adjacent`) | — |
| HK pass | HK | `:hk-cap149` | 67 → 0 |
| KR pass (#84) | KR (+ `:year`) | `:kr-daeche-gonghyuil` | 118 → 0 |
| MY pass | MY, MY-KUL (+ `:year`) | `:my-cuti-ganti` | 125, 153 → 0, 1 (adjudicated, engine wrong) |
| TH passes | TH, TH-BANK (+ `:year`) | `:th-substitute` + units | 228, 219 → 0 |
| TW pass | TW (+ `:year`) | `:tw-bujia` | 184 → 0 |
| VN pass | VN (+ `:year`) | `:vn-nghi-bu` | 162 → 0 |

Test `phase-2-modules-2015-2030` runs one calendar per module against the engine in the default test run (16 years each), so CI covers every module without the full sweep.
