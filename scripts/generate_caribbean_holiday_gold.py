#!/usr/bin/env python3
"""Build the Commonwealth Caribbean gold fixtures (egao1980/cl-stack-calendars#166):
data/tests/<cc>-holiday-gold.sexp from the official lists marked "primary" and
<cc>-secondary-holiday-gold.sexp from the other lists.

    uv run --no-project python -I scripts/generate_caribbean_holiday_gold.py CC [CC ...]

Input: the research file of each code,
~/.cache/cl-stack-calendars/<cc>/research.json (its "official_lists": year,
url, confidence, dates). Two lists of one year are merged (a Sunday one list
prints and the other leaves out). STATUTE_ADDED (below) adds a day a list
leaves out although the Act or a later proclamation makes it a holiday (a
Sunday substitute the list does not print, a proclamation made after the list
was published); STATUTE_REMOVED takes out a list day the Act moves. Each such
row says which section or notice and why, and is recorded in the fixture's
:statute-added / :statute-removed. This script never reads the Lisp calendars.

Years between the first and last list with no list are :gaps (not checked).
"""

from __future__ import annotations

import json
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RESEARCH = Path.home() / ".cache" / "cl-stack-calendars"
GENERATED = "2026-12-10"

# CC -> [(ISO date, name, why)]: days the Act makes holidays that a list omits.
STATUTE_ADDED: dict[str, list[tuple[str, str, str]]] = {
    "GD": [
        ("2010-02-08", "Independence Day (Sunday 7 Feb)", "Cap. 25 Schedule note; the gov.gd page prints it"),
        ("2011-05-02", "Labour Day (Sunday 1 May)", "Cap. 25 Schedule note: Sunday -> the Monday; the gov.gd page does not print substitutes"),
        ("2011-12-27", "Bank Holiday (Christmas on Sunday)", "S.R.O. 35 of 2011, after the page was captured"),
        ("2012-01-02", "New Year's Day (Sunday 1 Jan)", "Cap. 25 Schedule note"),
        ("2015-10-26", "Thanksgiving Day (Sunday 25 Oct)", "Cap. 25 Schedule note"),
        ("2016-02-08", "Independence Day (Sunday 7 Feb)", "Cap. 25 Schedule note"),
        ("2016-05-02", "Labour Day (Sunday 1 May)", "Cap. 25 Schedule note"),
        ("2016-12-27", "Bank Holiday (Christmas on Sunday)", "S.R.O. 61 of 2016"),
        ("2017-01-02", "New Year's Day (Sunday 1 Jan)", "Cap. 25 Schedule note"),
        ("2023-07-04", "CARICOM 50th Anniversary", "S.R.O. 22 of 2023, after the lists were published"),
        ("2026-10-26", "Thanksgiving Day (Sunday 25 Oct)", "Cap. 25 Schedule note; the 2026 list does not print the Monday"),
        ("2013-02-22", "Bank Holiday", "S.R.O. 6 of 2013, after the page was captured"),
        ("2018-03-14", "Bank Holiday", "S.R.O. 10 of 2018, after the page was captured"),
        ("2023-10-19", "National Heroes' Day", "S.R.O. 39 of 2023, after the lists were published"),
        ("2025-10-19", "National Heroes' Day", "the list prints 'Sunday 19th October Holiday (Monday 20th October)'"),
    ],
    "MS": [
        ("2020-12-28", "Boxing Day (Saturday 26 Dec)", "Cap. 6.09 Schedule para 3 (Act 3 of 2017): a Saturday holiday gives the Monday; the 2020 list prints the nominal dates"),
        ("2022-07-20", "National Day of Prayer and Thanksgiving", "S.R.O. 27 of 2022, after the updated list of May 2022"),
        ("2022-09-19", "State Funeral of Queen Elizabeth II", "S.R.O. 43 of 2022, after the updated list of May 2022"),
        ("2023-04-12", "Funeral of Sir Howard Fergus", "S.R.O. 6 of 2023, after the list of February 2023"),
        ("2023-06-19", "King's Birthday", "Government of Montserrat release of 15 Jun 2023, after the list of February 2023"),
        ("2023-07-12", "National Day of Prayer and Thanksgiving", "S.R.O. 15 of 2023 (Schedule item 1(ga)), after the list of February 2023"),
    ],
}

# CC -> [(ISO date, why)]: list days the Act says are no holiday (a weekend
# day the Act moves); recorded in the fixture's :statute-removed.
STATUTE_REMOVED: dict[str, list[tuple[str, str]]] = {
    "MS": [
        ("2020-12-26", "Cap. 6.09 Schedule para 3 (Act 3 of 2017): a Saturday holiday is kept on the Monday; the 2020 list prints the nominal date (the 2022-2026 lists print only the day kept)"),
    ],
}


def q(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def fixture(cc: str, research: dict, lists: list[dict], kind: str) -> str | None:
    if not lists:
        return None
    by_year: dict[int, dict[str, str]] = defaultdict(dict)
    sources = []
    for lst in sorted(lists, key=lambda l: l["year"]):
        sources.append((lst["year"], lst["url"]))
        for iso, name in lst["dates"]:
            assert int(iso[:4]) == lst["year"], (cc, iso, lst["year"])
            by_year[lst["year"]].setdefault(iso, name)
    added = []
    if kind == "primary":
        for iso, name, why in STATUTE_ADDED.get(cc, []):
            y = int(iso[:4])
            if y in by_year and iso not in by_year[y]:
                by_year[y][iso] = name
                added.append((iso, name, why))
    removed = []
    if kind == "primary":
        for iso, why in STATUTE_REMOVED.get(cc, []):
            y = int(iso[:4])
            if iso in by_year.get(y, {}):
                del by_year[y][iso]
                removed.append((iso, why))
    years = sorted(by_year)
    first, last = years[0], years[-1]
    gaps = [y for y in range(first, last + 1) if y not in by_year]
    label = f"{research['name']} public holidays {first}-{last}"
    lines = [
        f";; {label}: {'official lists' if kind == 'primary' else 'secondary lists'} for {cc}, issue #166.",
        ";; Regenerate: uv run --no-project python -I scripts/generate_caribbean_holiday_gold.py " + cc,
        ";; :days lists every holiday as (YEAR MONTH DAY NAME); any other day is not one.",
        "(",
        f" :country {q(cc)}",
        f" :generated {q(GENERATED)}",
        f" :from {first} :to {last}",
    ]
    if kind != "primary":
        lines.append(" :confidence :secondary")
    lines.append(f" :gaps ({' '.join(map(str, gaps))})")
    lines.append(" :weekends ((nil 6 7))")
    lines.append(" :sources")
    lines.append(" (")
    for act in research.get("acts", []):
        if act.get("url"):
            lines.append(f"  (:title {q(act['title'] + ', ' + act['citation'])} :uri {q(act['url'])})")
    for y, url in sources:
        lines.append(f"  (:title {q(f'Official list {y}')} :uri {q(url)})")
    lines.append(" )")
    if added:
        lines.append(" :statute-added")
        lines.append(" (")
        for iso, name, why in added:
            lines.append(f"  ({q(iso)} {q(name)} {q(why)})")
        lines.append(" )")
    if removed:
        lines.append(" :statute-removed")
        lines.append(" (")
        for iso, why in removed:
            lines.append(f"  ({q(iso)} {q(why)})")
        lines.append(" )")
    lines.append(" :days")
    lines.append(" (")
    for y in years:
        for iso in sorted(by_year[y]):
            yy, mm, dd = (int(x) for x in iso.split("-"))
            lines.append(f"  ({yy} {mm} {dd} {q(by_year[y][iso])})")
    lines.append(" ))")
    return "\n".join(lines) + "\n"


def main(codes: list[str]) -> None:
    for cc in codes:
        cc = cc.upper()
        research = json.loads((RESEARCH / cc.lower() / "research.json").read_text())
        primary = [l for l in research["official_lists"] if l.get("confidence") == "primary"]
        secondary = [l for l in research["official_lists"] if l.get("confidence") != "primary"]
        for kind, lists, name in (("primary", primary, f"{cc.lower()}-holiday-gold.sexp"),
                                  ("secondary", secondary, f"{cc.lower()}-secondary-holiday-gold.sexp")):
            text = fixture(cc, research, lists, kind)
            path = ROOT / "data" / "tests" / name
            if text:
                path.write_text(text)
                print(f"wrote {path.relative_to(ROOT)}")


if __name__ == "__main__":
    main(sys.argv[1:])
