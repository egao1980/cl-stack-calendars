---
system: cl-stack-calendars
test-system: cl-stack-calendars/tests
brief: README.md
---

# cl-stack-calendars#147: sessions traded for the day but not settled

Slice: README.md section "Abbreviated sessions without a settlement (#147)". Its locked decisions stay locked.

- Notice row kind `:unsettled` (with `:authority`), read by the exchange calendar next to `:no-settlement` / `:settlement`.
- New exported `exchange-calendar-unsettled-p` and `exchange-unsettled-p`; `exchange-no-settlement-p`, `exchange-settlement-day-p` and `exchange-trade-date` as the brief says.
- Data: the four CME equity days in `data/exchanges/calendars/CME.sexp` move from `:no-settlement` to `:unsettled` rows citing the URLs the brief lists. Keep the rest of each notice as is.
- Docstrings and the format comment at the top of `src/exchange-calendar.lisp` describe `:unsettled`.

Failing tests: `tests/cme-calendar-test.lisp` (`cme-schedules-day-by-day` row 2021-04-02 equity, `cme-unsettled-sessions`, `cme-unsettled-rows-cite-advisories`). All other tests stay green.

Do not bump the version or edit README.md, the changelog or tests/ (the coordinator does the release bits).
Lisp files: lisp-mcp edits only (`mcp__lisp-code__*`), never Edit/Write/sed on .lisp/.asd. Live image: one lisp-image session named after your step (`repl-spawn` name, pass `connection` on every call), disconnect it with kill before you finish. One sbcl/cl-repo process at a time.
