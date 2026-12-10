#!/usr/bin/env python3
"""Build the gold fixtures of the #166 rule calendars (egao1980/cl-stack-calendars#166:
the Commonwealth Caribbean, the small European states and territories, the
Pacific, Asian, Gulf and Dutch Caribbean batches):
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
    "JM": [
        ("2021-12-26", "Boxing Day (Sunday)", "Schedule item 7: the day after Christmas Day is the holiday; the BOJ list prints only the s. 7 Monday"),
        ("2027-12-26", "Boxing Day (Sunday)", "Schedule item 7; the BOJ list prints only the Monday"),
    ],
    "KY": [
        ("2009-11-06", "Constitution commencement holiday", "Public Holidays Order, 2009 (SL 33 of 2009), after the list of Dec 2008"),
        ("2021-12-25", "Christmas Day (Saturday)", "Schedule para 9: Christmas Day; the list prints only the weekdays kept"),
    ],
    "AI": [
        ("2021-12-26", "Boxing Day (Sunday)", "R.R.A. P130-1 reg. 1(1)(g): no clause for Boxing Day on a Sunday, so the day stays; the list prints the Tuesday kept"),
    ],
    "LC": [
        ("2015-02-23", "Independence Day (Sunday 22 Feb)", "Cap. 17.01 Schedule note; the Chamber list does not print substitutes"),
        ("2015-12-14", "National Day (Sunday 13 Dec)", "Cap. 17.01 Schedule note"),
    ],
    "VC": [
        ("2019-06-11", "Public Holiday", "S.R.&O. No. 14 of 2019, after the list"),
        ("2020-08-03", "Carnival Monday", "S.R.&O. No. 21 of 2020 moved Carnival, after the list"),
        ("2020-08-04", "Carnival Tuesday", "S.R.&O. No. 21 of 2020"),
        ("2020-11-06", "Public Holiday", "S.R.&O. No. 32 of 2020, after the list"),
        ("2021-01-22", "Public Holiday", "S.R.&O. No. 1 of 2021"),
        ("2021-01-25", "Public Holiday", "S.R.&O. No. 1 of 2021"),
        ("2025-11-28", "Public Holiday", "S.R.&O. 2025 No. 28 (retroactive, after the general election), after the list"),
    ],
    "VG": [
        ("2019-12-11", "State Funeral of the Hon. Ralph T. O'Neal", "Government release of 29 Nov 2019, after the list"),
        ("2023-05-08", "Coronation of King Charles III", "Government release of 29 Mar 2023, after the list"),
        ("2023-05-29", "Whit Monday", "Cap. 199 Schedule; the 2023 list copy (bvi.org.uk) leaves it out"),
        ("2023-06-16", "Sovereign's Birthday", "Government release of 29 Mar 2023, replacing the 9 June of the list"),
    ],
    "JE": [
        ("2010-12-25", "Christmas Day (Saturday)", "customary general holiday (2010 Act Sch. Pt 1 para 7(1)); gov.je prints only the substitute days"),
        ("2011-12-25", "Christmas Day (Sunday)", "customary general holiday; gov.je prints only the substitute days"),
        ("2021-12-25", "Christmas Day (Saturday)", "customary general holiday; gov.je prints only the substitute days"),
        ("2022-12-25", "Christmas Day (Sunday)", "customary general holiday; gov.je prints only the substitute days"),
        ("2027-12-25", "Christmas Day (Saturday)", "customary general holiday; gov.je prints only the substitute days"),
        ("2023-05-08", "Coronation of His Majesty King Charles III", "R&O.14/2023, after the January 2023 snapshot"),
    ],
    "GG": [
        ("2021-12-25", "Christmas Day (Saturday)", "customary law holiday; gov.gg prints only the substitute days"),
        ("2022-12-25", "Christmas Day (Sunday)", "customary law holiday; gov.gg prints only the substitute days"),
        ("2027-12-25", "Christmas Day (Saturday)", "customary law holiday; gov.gg prints only the substitute days"),
        ("2022-09-19", "State Funeral of Queen Elizabeth II", "States of Guernsey announcement of 10 Sep 2022 (BBC News); the gov.gg list leaves it out (secondary)"),
    ],
    "MK": [
        ("2011-10-24", "substitute non-working day (23 Oct on a Sunday)", "чл. 3 and the 2011 programme's own footnote (***); the list names only 2 May"),
    ],
    "AL": [
        ("2019-04-22", "substitute (Pashkët Katolike on a Sunday)", "the 2019 list's footnote: a weekend holiday gives the Monday off; no dates listed"),
        ("2019-04-29", "substitute (Pashkët Ortodokse on a Sunday)", "the 2019 list's footnote"),
        ("2019-08-12", "substitute (Kurban Bajrami on a Sunday)", "the 2019 list's footnote"),
        ("2019-12-09", "substitute (Dita e Rinisë on a Sunday)", "the 2019 list's footnote"),
        ("2021-01-04", "substitute (2 January on a Saturday)", "the 2021 list's footnote; the captured page lists only the Nov-Dec substitutes"),
        ("2021-03-15", "substitute (Dita e Verës on a Sunday)", "the 2021 list's footnote"),
        ("2021-04-05", "substitute (Pashkët Katolike on a Sunday)", "the 2021 list's footnote"),
        ("2021-05-03", "substitute (1 May on a Saturday)", "the 2021 list's footnote"),
        ("2021-05-04", "substitute (Pashkët Ortodokse on a Sunday)", "the 2021 list's footnote: the following working days, Monday and Tuesday"),
        ("2021-09-06", "substitute (Shenjt Tereza on a Sunday)", "the 2021 list's footnote"),
    ],
    "SX": [
        ("2019-01-01", "New Year's Day", "Arbeidsregeling 2000 art. 23(1)(a); the schedule page for 2019 leaves it out"),
        ("2023-01-01", "New Year's Day", "Arbeidsregeling 2000 art. 23(1)(a); the schedule page for 2023 leaves it out"),
    ],
    "CW": [
        ("2023-05-28", "Pinksterzondag", "Arbeidsregeling 2000 art. 23(1)(f), still in the 2022 consolidation; the Government list leaves out this Sunday"),
    ],
    "TO": [
        ("2021-12-26", "Boxing Day (Sunday)", "Cap. 8.11 s. 2(a): the day immediately succeeding Christmas Day, not moved; the PMO list prints only the Monday Cabinet added"),
        ("2026-06-26", "200th year of the arrival of Christianity", "Cabinet special day (s. 2(b)), after the November 2025 list (Matangi Tonga, secondary)"),
    ],
    "AG": [
        ("2026-05-01", "Day following the general election", "Schedule item 9 (Act 8 of 2014); polling day 30 April 2026, after the March list"),
    ],
    "GY": [
        ("2019-10-28", "Deepavali (Sunday 27 Oct)", "s. 3(1): Sunday -> the following day"),
        ("2019-08-12", "Eid-ul-Adha (Sunday 11 Aug)", "Cap. 19:07 s. 3(1): a Sunday Eid gives the following day; the list prints the Sunday"),
        ("2023-01-02", "New Year's Day", "s. 3(1) first week-day of January; Ministry notice of 29 Nov 2022"),
        ("2023-06-29", "Eid-ul-Adha", "Ministry notice of 19 Jun 2023 (the list's 28 June was tentative)"),
        ("2023-11-13", "Deepavali (Sunday 12 Nov)", "s. 3(1): Sunday -> the following day"),
        ("2024-05-06", "Arrival Day (Sunday substitute)", "s. 6 notice of 9 Apr 2024"),
        ("2024-05-27", "Independence Day (Sunday substitute)", "s. 6 notice of 9 Apr 2024"),
        ("2024-06-17", "Eid-ul-Adha", "Ministry notice of 10 Jun 2024 (the list's Sunday 16 June was tentative)"),
        ("2024-09-16", "Youman Nabi (Sunday 15 Sep)", "s. 3(1): Sunday -> the following day"),
        ("2025-02-24", "Republic Day (Sunday substitute)", "s. 6 notice of 6 Feb 2025"),
        ("2025-06-07", "Eid-ul-Adha", "Ministry notice of 28 May 2025 (the list's 6 June was tentative)"),
        ("2027-05-17", "Eid-ul-Adha (Sunday 16 May)", "s. 3(1): Sunday -> the following day"),
        ("2027-08-16", "Youman Nabi (Sunday 15 Aug)", "s. 3(1): Sunday -> the following day"),
        ("2027-12-27", "Boxing Day (Sunday 26 Dec)", "s. 3(1): Sunday -> the following day"),
    ],
}

STATUTE_ADDED.update({
    "MU": [
        ("2019-07-29", "Public Holiday (special, s. 7)", "Proclamation No. 27 of 2019 (Government Gazette No. 78 of 27 July 2019), after the list"),
        ("2019-09-09", "Public Holiday (special, s. 7)", "Proclamation No. 26 of 2019 (Government Gazette No. 78 of 27 July 2019), after the list"),
    ],
    "SH": [
        ("2022-09-19", "State Funeral of HM Queen Elizabeth II", "s. 5(2) direction No. 207, Gazette Extraordinary No. 94 of 13 Sep 2022, after the list"),
    ],
    "GQ": [
        ("2015-04-02", "Jueves Santo", "Easter 2015 was 5 April; the reprint prints Jueves Santo on 3 April"),
        ("2015-06-04", "Corpus Christi", "Decreto 9/2007 art. 2 C; the reprint leaves it out"),
        ("2024-12-09", "Inmaculada Concepción (Sunday 8 Dec)", "Decreto 9/2007 art. 4: the next working day; the reprint prints no substitutes"),
    ],
    "ST": [
        ("2026-01-05", "Dia do Rei Amador (Sunday 4 Jan)", "Código do Trabalho art. 185.º n.º 2: Sunday -> the Monday; the portal prints no substitutes"),
        ("2026-07-13", "Independência (Sunday 12 Jul)", "art. 185.º n.º 2"),
        ("2026-09-07", "Forças Armadas (Sunday 6 Sep)", "art. 185.º n.º 2"),
    ],
    "GA": [
        ("2016-03-27", "Pâques", "Décret 715/1992 art. 1 ('Pâques et lundi de Pâques'); the ministry page leaves it out"),
        ("2016-05-16", "Lundi de Pentecôte", "Décret 715/1992 art. 1; the ministry page leaves it out"),
    ],
})

# CC -> {year: why}: lists left out of the gold (they give fixed dates only).
LIST_SKIPPED: dict[str, dict[int, str]] = {
    "LC": {2001: "the 2001 government page lists only the fixed dates"},
    # MC: one Journal de Monaco circular per holiday; years where the site
    # search missed some are left out (the rules still answer them).
    "MC": {
        1999: "before coverage",
        2000: "no circular found for 1, 20 November, 8, 25 December",
        2001: "no circular found for 1 January",
        2003: "no circular found for 27 January",
        2007: "no circular found for Ascension",
        2009: "no circular found for Whit Monday, 19 November",
        2011: "no circular found for January-November days",
        2020: "no circular found for Fete-Dieu",
    },
}

# TO: the 2018 and 2023 releases list only the days moved.
LIST_SKIPPED["TO"] = {2018: "the release lists only the moved days (spot tests)",
                      2023: "the release lists only the moved days (spot tests)"}

# GW: the Portuguese Embassy list follows Decreto 1/2023 and prints no Eid dates.
LIST_SKIPPED["GM"] = {2021: "the advisory lists only the rest of 2021 (from 19 July), dates TBA for two days (spot tests)"}
LIST_SKIPPED["GW"] = {2025: "embassy list: follows Decreto 1/2023 (the Code is followed), no Eid dates (spot tests)"}

# LI: the LLV calendars list state-staff days off, not the ArG Art. 18 days.
for _y in (2024, 2025, 2027):
    LIST_SKIPPED.setdefault("LI", {})[_y] = "LLV calendar: civil-service days (spot tests only)"

# BT: the 2017-18 list ends with January 2018 (the Fire Female Bird year); 2018 is not covered.
LIST_SKIPPED["BT"] = {2018: "the 2017-18 list gives only 2 and 17 January 2018 (part year, not covered)"}

# CC -> marker: list entries whose name holds it are out of scope.
# MK: [community] tags name the чл. 4 days of one confession or community.
# SH: government-office days (New Year, Whit Monday, August Bank Holiday) are
# not in the Ordinance (case-insensitive match).
NAME_DROPPED: dict[str, str] = {"MK": "[", "SH": "government"}
# BT: Thimphu Drubchoe and Tshechu are marked "(Thimphu only)" (one Dzongkhag).
NAME_DROPPED["BT"] = "thimphu only"

# CC whose Act makes Easter Sunday a holiday though the lists leave it out.
EASTER_SUNDAY: dict[str, str] = {
    "AI": "R.R.A. P130-1 reg. 1(1)(c): Easter Sunday",
}


def easter(year: int) -> str:
    """Gregorian Easter Sunday of YEAR as ISO (anonymous algorithm)."""
    a, b, c = year % 19, year // 100, year % 100
    d, e = b // 4, b % 4
    f = (b + 8) // 25
    g = (b - f + 1) // 3
    h = (19 * a + b - d - g + 15) % 30
    i, k = c // 4, c % 4
    l = (32 + 2 * e + 2 * i - h - k) % 7
    m = (a + 11 * h + 22 * l) // 451
    month = (h + l - 7 * m + 114) // 31
    day = (h + l - 7 * m + 114) % 31 + 1
    return f"{year:04d}-{month:02d}-{day:02d}"


# CC -> [(ISO date, why)]: list days the Act says are no holiday (a weekend
# day the Act moves); recorded in the fixture's :statute-removed.
STATUTE_REMOVED: dict[str, list[tuple[str, str]]] = {
    "AL": [
        ("2022-05-25", "VKM 18.05.2022: the list says only the BoA Tirana seat closes (not national)"),
        ("2025-05-15", "VKM 09.04.2025: some state institutions only"),
        ("2025-05-16", "VKM 09.04.2025: some state institutions only"),
    ],
    "XK": [
        ("2024-03-31", "neni 2.1 (j): the holiday is Easter Monday; the list prints the Sunday as festa"),
        ("2024-05-05", "neni 2.1 (k): Easter Monday is the holiday"),
        ("2025-04-20", "neni 2.1 (j)-(k): Easter Monday is the holiday"),
    ],
    "JE": [
        ("2010-05-09", "1952 Act Schedule: the ninth day of May, if a week day; gov.je prints the Sunday date"),
        ("2027-05-09", "2010 Act Sch. Pt 1 para 5(2): weekday or Saturday only; gov.je prints the Sunday 'no substitute'"),
    ],
    "MS": [
        ("2020-12-26", "Cap. 6.09 Schedule para 3 (Act 3 of 2017): a Saturday holiday is kept on the Monday; the 2020 list prints the nominal date (the 2022-2026 lists print only the day kept)"),
    ],
    "GY": [
        ("2023-06-28", "Ministry notice of 19 Jun 2023 set Eid-ul-Adha on 29 June"),
        ("2024-06-16", "Ministry notice of 10 Jun 2024 declared Monday 17 June"),
        ("2025-06-06", "Ministry notice of 28 May 2025 set Eid-ul-Adha on 7 June"),
    ],
    "GQ": [
        ("2015-04-04", "Easter 2015 was 5 April: Viernes Santo is 3 April (the reprint prints 4 April)"),
    ],
    "ST": [
        ("2026-01-04", "art. 185.º n.º 2: a Sunday holiday transita to the Monday"),
        ("2026-07-12", "art. 185.º n.º 2"),
        ("2026-09-06", "art. 185.º n.º 2"),
        ("2026-01-17", "Príncipe day (Lei 6/2019 art. 2.º), regional: out of scope"),
        ("2026-04-29", "Príncipe day, regional: out of scope"),
        ("2026-08-15", "Príncipe day (São Lourenço / Santo António), regional: out of scope"),
    ],
    "SH": [
        ("2026-12-26", "s. 2(3) proclamation (Gazette Extraordinary No. 97 of 2025): Monday 28 December in lieu of that Saturday; the list prints both"),
    ],
    "GA": [
        ("2016-04-17", "Journée nationale de la Femme: 'férié, chômé et récupérable' (made up later), not a paid holiday"),
    ],
    "VG": [
        ("2023-06-09", "Government release of 29 Mar 2023 moved the Sovereign's Birthday to 16 June"),
    ],
    "VC": [
        ("2020-07-06", "S.R.&O. No. 21 of 2020: Carnival moved to 3-4 August"),
        ("2020-07-07", "S.R.&O. No. 21 of 2020"),
        ("2021-07-05", "S.R.&O. No. 21 of 2021: Carnival moved to 6-7 September"),
        ("2021-07-06", "S.R.&O. No. 21 of 2021"),
        ("2023-07-03", "the ECCB list has Carnival on 3-4 July; the Government (PMO) list has 10-11 July, which this follows"),
        ("2023-07-04", "as 2023-07-03"),
    ],
}


# The header's parenthesis names the scope (generate-coverage-table.lisp).
LABEL_NAME: dict[str, str] = {"CC": "Cocos Keeling Islands", "MO": "Macao"}

# Weekend eras written into the fixture (default Saturday-Sunday).
WEEKENDS: dict[str, str] = {"BN": "((nil 5 7))"}
# MV: MMA working days Sunday to Thursday (2016 and today; weekends.lisp).
WEEKENDS["MV"] = "((nil 5 6))"

# A list may print a day of the next year (BN 2006: 1 January 2007 in lieu).
NEXT_YEAR_DROPPED: set[str] = {"BN"}


def q(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def fixture(cc: str, research: dict, lists: list[dict], kind: str) -> str | None:
    if not lists:
        return None
    by_year: dict[int, dict[str, str]] = defaultdict(dict)
    sources = []
    lists = [l for l in lists if l["year"] not in LIST_SKIPPED.get(cc, {})]
    if not lists:
        return None
    for lst in sorted(lists, key=lambda l: l["year"]):
        sources.append((lst["year"], lst["url"]))
        for iso, name in lst["dates"]:
            if cc in NAME_DROPPED and NAME_DROPPED[cc].lower() in name.lower():
                continue
            if cc in NEXT_YEAR_DROPPED and int(iso[:4]) == lst["year"] + 1:
                continue
            assert int(iso[:4]) == lst["year"], (cc, iso, lst["year"])
            by_year[lst["year"]].setdefault(iso, name)
    added = []
    extra = list(STATUTE_ADDED.get(cc, []))
    if cc in EASTER_SUNDAY:
        extra += [(easter(y), "Easter Sunday", EASTER_SUNDAY[cc]) for y in sorted(by_year)]
    if True:  # primary and secondary lists alike
        for iso, name, why in extra:
            y = int(iso[:4])
            if y in by_year and iso not in by_year[y]:
                by_year[y][iso] = name
                added.append((iso, name, why))
    removed = []
    if True:
        for iso, why in STATUTE_REMOVED.get(cc, []):
            y = int(iso[:4])
            if iso in by_year.get(y, {}):
                del by_year[y][iso]
                removed.append((iso, why))
    years = sorted(by_year)
    first, last = years[0], years[-1]
    gaps = [y for y in range(first, last + 1) if y not in by_year]
    label = f"{LABEL_NAME.get(cc, research['name'])} public holidays {first}-{last}"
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
    lines.append(f" :weekends {WEEKENDS.get(cc, '((nil 6 7))')}")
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
