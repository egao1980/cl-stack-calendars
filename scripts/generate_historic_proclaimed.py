#!/usr/bin/env python3
"""Build data/<key>/proclaimed.sexp for the former-state calendars (#166)
from the research files (~/.cache/cl-stack-calendars/historic/<key>/research.json,
their "yearly" rows).

    uv run --no-project python -I scripts/generate_historic_proclaimed.py KEY [KEY ...]
    uv run --no-project python -I scripts/generate_historic_proclaimed.py --gold KEY [KEY ...]

With --gold: data/tests/<key>-holiday-gold.sexp from the research's
"official_lists" entries that print dates (the statute-only entries with no
dates are left out), at the confidence the research records. Never from the
calendar under test.

KEY is the lower-case ISO 3166-3 code (cshh, ddde, ...). Each key has a
CLASSIFY function: it maps one yearly row to (KIND, NAME) with KIND
":holidays" (a day off the rules do not give), ":working" (a weekend day
worked), ":suppressed" (a rule day a decree moves away) or None (left out:
the rules give the day, the row is regional, or its status is unknown).
Left-out rows are listed in the block's :dates-note. Each row keeps its own
decree, URL, issued and published dates; the block's :authority joins the
year's decrees. docs/NEW-COUNTRY.md section 2. This script never reads the
Lisp calendars.
"""

from __future__ import annotations

import datetime as dt
import json
import sys
from collections import OrderedDict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RESEARCH = Path.home() / ".cache" / "cl-stack-calendars" / "historic"


def q(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def ymd(iso: str | None) -> str:
    if not iso:
        return "nil"
    y, m, d = (int(p) for p in iso.split("-"))
    return f"({y} {m} {d})"


def weekday(iso: str) -> int:
    return dt.date.fromisoformat(iso).isoweekday()


def cap(s: str) -> str:
    return s[:1].upper() + s[1:]


# --- per-key classification --------------------------------------------------

def classify_cshh(row):
    """CSHH 1962-1990: government resolutions published as Sbírka decrees."""
    if row.get("region"):
        return None, "Slovak Socialist Republic only (regional, left out)"
    if row["date"] == "1990-12-24":
        return None, "24 December is a statutory day of rest from 1990 (167/1990); the rule gives it"
    kind = row["kind"]
    name = cap(row["name"])
    if kind in ("one-off", "substitute"):
        return ":holidays", name
    if kind == "moved-working-day":
        if weekday(row["date"]) >= 6:
            return ":working", name
        # A weekday "made working": the statutory day of rest was moved away.
        return ":suppressed", name
    raise SystemExit(f"cshh: unknown kind {kind!r} on {row['date']}")


def classify_ddde(row):
    """DDDE: only the one-off 8 May 1985; the rest are rules or unknown."""
    if row["kind"] == "moved-working-day":
        return None, "Easter-week and Whit-week Saturdays: a rule (VO 1967 s. 7(1)(b), (c)) 1968-1977; 1978-1979 status unknown"
    if row["date"] in ("1990-04-16", "1990-05-24"):
        return None, "restored statute day, a rule"
    if row["confidence"] == "unknown":
        return None, f"{row['name']}: status unknown (regional, left out)"
    if row["date"] == "1985-05-08":
        return ":holidays", "Tag der Befreiung (Liberation Day, 40th anniversary)"
    return ":holidays", cap(row["name"])


ANHH_RULE = {
    "1977-05-02", "1983-05-02", "1988-05-02", "1994-05-02", "1978-05-02", "1958-05-01",
}


def classify_anhh(row):
    """ANHH: one-off days and Queen's Day moves. Labour Day moves from 1977
    are the rule (P.B. 1954 no. 92 art. 1 lid 2), so their rows are spot
    tests; island-only rows are left out; 1954 is before the coverage."""
    d = row["date"]
    if d in ANHH_RULE:
        return None, "Labour Day: given by the rule (P.B. 1954 no. 92 art. 1 lid 2), kept as a spot test"
    if d in ("1984-07-02", "1995-05-02"):
        return None, f"{row['name']}: one island only (regional, left out)"
    if d < "1955-01-01":
        return None, "before the coverage (1955)"
    if row["name"].startswith("Queen's Day"):
        return ":holidays", "Koninginnedag (Queen's Day)"
    if d == "1966-05-02" or d == "1967-05-02":
        return ":holidays", "Dag van de Arbeid (Labour Day)"
    if d == "1955-12-29":
        return ":holidays", "Statuutdag (Charter Day, first anniversary)"
    if d == "1964-12-14":
        return ":holidays", "Extra vrije dag, tiende verjaardag van het Statuut (Charter 10th anniversary)"
    return ":holidays", cap(row["name"])


_AMIGOE = "Amigoe di Curaçao newspaper report (decision text not seen) - "

# Rows whose research entry has no "authority" field.
AUTHORITY = {
    ("anhh", "1955-12-29"): _AMIGOE + "Statuutdag 'nationale feestdag en een vrije dag'",
    ("anhh", "1964-12-14"): _AMIGOE + "'een ieder op 13, 14 en 15 december vrijaf'; legal basis not seen",
    ("anhh", "1966-05-02"): _AMIGOE + "RVD 1966-04-20: government decided Monday 2 May official free day (1 May on Sunday)",
    ("anhh", "1967-05-01"): _AMIGOE + "Queen's Day on Monday 1 May (30 April on Sunday)",
    ("anhh", "1967-05-02"): _AMIGOE + "Labour Day on Tuesday 2 May (1 May was Queen's Day)",
    ("anhh", "1978-05-01"): _AMIGOE + "Queen's Day on Monday 1 May (30 April on Sunday); Labour Day then 2 May by art. 1 lid 2",
    ("anhh", "1989-04-29"): _AMIGOE + "Queen's Day on Saturday 29 April (30 April on Sunday); Labour Day stayed Monday 1 May",
    ("anhh", "1995-04-29"): _AMIGOE + "Council of Ministers 1995-04-18: Queen's Day on Saturday 29 April 'als in Nederland'",
    ("ddde", "1985-05-08"): (
        "Beschluß des ZK der SED, des Staatsrates und des Ministerrates vom 15.1.1985, "
        "den 8. Mai 1985 als Feiertag festlich zu begehen (Dokumente der SED Bd. XX, S. 228; "
        "not found in GBl. I 1985); bpb Deutschland Archiv: 'einmalig nochmals 1985 zum "
        "gesetzlichen Feiertag erklärt' - https://www.bpb.de/themen/deutschlandarchiv/308182/der-8-mai-ein-deutscher-feiertag/"
    ),
}


def authority(key, row):
    return AUTHORITY.get((key, row["date"])) or row.get("authority") or row["name"]


CLASSIFY = {"cshh": classify_cshh, "ddde": classify_ddde, "anhh": classify_anhh}

HEADERS = {
    "cshh": (
        ";;;; Czechoslovakia (CSHH): moved working days, bridge days and working\n"
        ";;;; Saturdays 1962-1990 from the government resolutions published as decrees\n"
        ";;;; (vyhlášky) in the Sbírka zákonů, read on Slov-Lex (official Slovak-edition\n"
        ";;;; texts). Moves never applied to continuous-operation workplaces.\n"
        ";;;; Slovakia-only rows (1972-1974) are left out. Generated by\n"
        ";;;; scripts/generate_historic_proclaimed.py; egao1980/cl-stack-calendars#166.\n"
    ),
    "ddde": (
        ";;;; German Democratic Republic (DDDE): the one-off holiday of 8 May 1985.\n"
        ";;;; The Easter-week and Whit-week working Saturdays 1968-1977 and the\n"
        ";;;; alternate free Saturdays 1966-1967 are rules in src/starter-historic.lisp.\n"
        ";;;; Generated by scripts/generate_historic_proclaimed.py; #166.\n"
    ),
    "anhh": (
        ";;;; Netherlands Antilles (ANHH): one-off days off and Queen's Day moves\n"
        ";;;; (30 April on a Sunday), from newspaper reports of government decisions\n"
        ";;;; (Amigoe di Curaçao via Delpher). Labour Day moves from 1977 are the rule\n"
        ";;;; :an-pb-1954-92-art-1-2. Generated by\n"
        ";;;; scripts/generate_historic_proclaimed.py; #166.\n"
    ),
}

# Block confidence where the rows alone do not settle it.
ROW_CONFIDENCE = {
    # The Beschluß says "als Feiertag ... festlich begangen", not "arbeitsfrei";
    # bpb (secondary) calls it a statutory holiday.
    ("ddde", "1985-05-08"): ":secondary",
}


# Years whose block is :secondary although its rows are primary: CSHH
# 1968-1969, the five-day week phased in per organisation (63/1968).
YEAR_CONFIDENCE = {("cshh", 1968): ":secondary", ("cshh", 1969): ":secondary"}


def conf(key, row):
    if (key, row["date"]) in ROW_CONFIDENCE:
        return ROW_CONFIDENCE[(key, row["date"])]
    return ":primary" if row.get("confidence") == "primary" else ":secondary"


def build(key: str) -> str:
    data = json.loads((RESEARCH / key / "research.json").read_text())
    classify = CLASSIFY[key]
    blocks: "OrderedDict[int, dict]" = OrderedDict()
    for row in sorted(data.get("yearly", []), key=lambda r: r["date"]):
        year = int(row["date"][:4])
        b = blocks.setdefault(year, {"rows": {":holidays": [], ":suppressed": [], ":working": []},
                                     "auth": [], "notes": []})
        kind, name = classify(row)
        if kind is None:
            b["notes"].append(f"{row['date']} left out: {name}")
            continue
        auth = authority(key, row)
        if auth not in b["auth"]:
            b["auth"].append(auth)
        b["rows"][kind].append((row, name))
    out = [HEADERS[key], "("]
    for year, b in blocks.items():
        rows = [r for k in b["rows"] for r in b["rows"][k]]
        if not rows:
            # Every row left out: no block (the year is rules only).
            continue
        confs = {conf(key, r) for r, _ in rows}
        bconf = YEAR_CONFIDENCE.get((key, year)) or (":primary" if confs == {":primary"} else ":secondary")
        block_auth = "; ".join(b["auth"])
        first = rows[0][0]
        out.append(f" (:year {year} :confidence {bconf}")
        out.append(f"  :authority {q(block_auth)}")
        out.append(f"  :uri {q(first.get('url') or '')}")
        out.append(f"  :issued {ymd(first.get('issued'))} :published {ymd(first.get('published'))}")
        if not first.get("issued") or not first.get("published"):
            out.append(f"  :dates-note {q('issue or publication date not found')}")
        if b["notes"]:
            out.append(f"  :left-out ({' '.join(q(n) for n in b['notes'])})")
        for kind in (":holidays", ":suppressed", ":working"):
            items = b["rows"][kind]
            if not items:
                continue
            out.append(f"  {kind}")
            lines = []
            for r, name in items:
                fields = [f"(:date {ymd(r['date'])} :name {q(name)}"]
                fields.append(f":authority {q(authority(key, r))}")
                if r.get("url"):
                    fields.append(f":uri {q(r['url'])}")
                fields.append(f":issued {ymd(r.get('issued'))} :published {ymd(r.get('published'))}")
                fields.append(f":confidence {conf(key, r)})")
                lines.append("\n    ".join(fields))
            out.append("  (" + "\n   ".join(lines) + ")")
        out[-1] += ")"
    out.append(")")
    return "\n".join(out) + "\n"


# KEY -> weekend eras as the gold's :weekends (the research's weekend rows).
GOLD_WEEKENDS = {
    "ddde": "((nil 7) ((1966 4 9) 6 7))",
}


def build_gold(key: str) -> str | None:
    data = json.loads((RESEARCH / key / "research.json").read_text())
    lists = [l for l in data.get("official_lists", []) if l.get("dates")]
    if not lists:
        return None
    primary = [l for l in lists if l.get("confidence") == "primary"]
    if len(primary) != len(lists):
        raise SystemExit(f"{key}: non-primary lists need a secondary fixture")
    years = sorted(int(l["year"]) for l in lists)
    gaps = [y for y in range(years[0], years[-1] + 1) if y not in years]
    out = [f";; {data['name'].split(' (')[0]}: gold from the research's official_lists, issue #166.",
           ";; Regenerate: uv run --no-project python -I scripts/generate_historic_proclaimed.py --gold " + key,
           ";; :days lists every holiday as (YEAR MONTH DAY NAME); any other day is not one.",
           "(",
           f" :country {q(key.upper())}",
           f" :generated {q(data.get('researched', ''))}",
           f" :from {years[0]} :to {years[-1]}",
           f" :gaps ({' '.join(map(str, gaps))})",
           f" :weekends {GOLD_WEEKENDS.get(key, '((nil 6 7))')}",
           " :sources",
           " ("]
    for l in sorted(lists, key=lambda l: l["year"]):
        title = f"Official list {l['year']}: {l.get('notes', '')}"
        out.append(f"  (:title {q(title)} :uri {q(l['url'])})")
    out += [" )", " :days", " ("]
    for l in sorted(lists, key=lambda l: l["year"]):
        for iso, name in sorted(l["dates"]):
            y, m, d = (int(p) for p in iso.split("-"))
            out.append(f"  ({y} {m} {d} {q(name)})")
    out += [" )", ")"]
    return "\n".join(out) + "\n"


def main(argv):
    if not argv:
        raise SystemExit(__doc__)
    if argv[0] == "--gold":
        for key in argv[1:]:
            key = key.lower()
            text = build_gold(key)
            if text is None:
                print(f"{key}: no official list with dates")
                continue
            path = ROOT / "data" / "tests" / f"{key}-holiday-gold.sexp"
            path.write_text(text, encoding="utf-8")
            print(f"wrote {path.relative_to(ROOT)}")
        return
    for key in argv:
        key = key.lower()
        path = ROOT / "data" / key / "proclaimed.sexp"
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(build(key), encoding="utf-8")
        print(f"wrote {path.relative_to(ROOT)}")


if __name__ == "__main__":
    main(sys.argv[1:])
