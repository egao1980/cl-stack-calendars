#!/usr/bin/env python3
"""Build data/<cc>/proclaimed.sexp for the #166 rule calendars of the
Pacific / Asia / Gulf and Dutch Caribbean batches from the research files
(~/.cache/cl-stack-calendars/<cc>/research.json, its "yearly" rows).

    uv run --no-project python -I scripts/generate_pacific_proclaimed.py CC [CC ...]

Each code has a CLASSIFY function below: it maps one yearly row to
(KIND, NAME) with KIND :appointed (a statute day whose date the notice fixes,
read by the rule through APPOINTED-DATES), :holidays (a day the rules do not
give), :suppressed (a rule day a decree moves away) or None (the rules already
give the day, or the row is superseded). Superseded rows are listed in the
block's :dates-note so the correction stays visible. Rows without a URL are
left out (they came from secondary aggregators, not a source).
docs/NEW-COUNTRY.md section 2. This script never reads the Lisp calendars.
"""

from __future__ import annotations

import json
import re
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RESEARCH = Path.home() / ".cache" / "cl-stack-calendars"


def q(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def ymd(iso: str | None) -> str:
    if not iso:
        return "nil"
    parts = iso.split("-")
    if len(parts) != 3:
        return "nil"
    return "(" + " ".join(str(int(p)) for p in parts) + ")"


# --- per-code classification -------------------------------------------------

def _iot_common(name: str):
    if "superseded" in name:
        return None
    if "Hari Raya Puasa" in name:
        return (":appointed", "Hari Raya Puasa")
    if "Hari Raya Haji" in name:
        return (":appointed", "Hari Raya Haji")
    if "National Day of Mourning" in name:
        return (":holidays", "National Day of Mourning for Her Majesty the Queen")
    if name.startswith("New Year's Day (in lieu"):
        return None  # item 13 gives it
    return "unknown"


def classify_cc(row):
    name = row["name"]
    r = _iot_common(name)
    if r != "unknown":
        return r
    if "Self Determination" in name or "Self-Determination" in name:
        return (":appointed", "Act of Self-Determination Day")
    if "Maulad" in name or "Maulaud" in name:
        return (":appointed", "Hari Maulad Nabi")
    if "Islamic New Year" in name:
        return (":appointed", "Islamic New Year")
    if "Queen's Birthday" in name or "King's Birthday" in name:
        return (":appointed", "Sovereign's Birthday")
    raise ValueError(("CC", row))


def classify_cx(row):
    name = row["name"]
    r = _iot_common(name)
    if r != "unknown":
        return r
    if "Chinese New Year" in name:
        return (":appointed", "Chinese New Year")  # Day 1 / Day 2 by date order
    if "Labour Day" in name:
        return (":appointed", "Labour Day")
    raise ValueError(("CX", row))


def classify_sx(row):
    if row["name"] == "Carnival Day":
        return (":appointed", "Carnival Day")
    return None  # King's Day and 1 July moves: the rules give them


PY_SUPPRESSED = {
    "2013-03-04": ("2013-03-01", "Día de los Héroes"),
    "2013-06-10": ("2013-06-12", "Día de la Paz del Chaco"),
    "2017-02-27": ("2017-03-01", "Día de los Héroes"),
    "2017-08-14": ("2017-08-15", "Día de la Fundación de Asunción"),
    "2017-10-02": ("2017-09-29", "Día de la Victoria de Boquerón"),
    "2022-02-28": ("2022-03-01", "Día de los Héroes"),
    "2022-10-03": ("2022-09-29", "Día de la Victoria de Boquerón"),
    "2025-03-03": ("2025-03-01", "Día de los Héroes"),
    "2025-06-16": ("2025-06-12", "Día de la Paz del Chaco"),
    "2026-06-22": ("2026-06-20", "Día de la Jura de la Constitución"),
    "2026-09-28": ("2026-09-29", "Día de la Victoria de Boquerón"),
}

# Re-read 2026-12-10: the decree numbers the press names.
PY_AUTHORITY = {
    2011: "Ley N° 4316/2011 (Bicentenario de la Independencia), art. 1",
    2013: "Decreto N° 9393 (Ley 1723/2001), as reported by ABC Color, 26 Dec 2012",
    2017: "Decreto N° 6292 (Ley 1723/2001), as reported by Última Hora, 23 Nov 2016",
    2022: "Decreto N° 6618 (Ley 1723/2001), as reported by Última Hora, 4 Feb 2022",
    2025: "Decreto of December 2024 (Ley 1723/2001; number not given), as reported by Última Hora, 17 Dec 2024",
    "2025-12-26": "Decreto N° 5040/2025 (Ley 7544/2025 art. 4)",
    "2026-06-22": "Decreto N° 6215/2026 (Ley 7544/2025 art. 3)",
    "2026-06-30": "Decreto N° 6280/2026 (Ley 7544/2025 art. 4; number as reported), as reported by minutouno.com, 29 Jun 2026",
    "2026-09-28": "Decreto of 20 Aug 2026 (Ley 7544/2025 art. 3; number not given), as reported by Hoy, 21 Aug 2026",
}


def classify_py(row):
    if not row.get("url"):
        return None
    return (":holidays", row["name"])


def classify_fj(row):
    return (":holidays", row["name"])


BN_NAMES = [("Tahun Baru Cina", "Tahun Baru Cina"), ("Awal Tahun Hij", "Awal Tahun Hijriah"),
            ("Maulud Nabi", "Maulud Nabi"), ("Isra", "Isra' dan Mi'raj"),
            ("Awal Ramadhan", "Awal Ramadhan"), ("Nuzul", "Nuzul Al-Qur'an"),
            ("Aidil Fitri", "Hari Raya Aidil Fitri"), ("Aidilfitri", "Hari Raya Aidil Fitri"),
            ("Aidiladha", "Hari Raya Aidil Adha"), ("Aidil Adha", "Hari Raya Aidil Adha")]


def classify_bn(row):
    # The moving days as the circular fixes them (their nominal day: the in
    # lieu day comes from the rule); the fixed days are rules.
    for key, name in BN_NAMES:
        if key in row["name"]:
            return (":appointed", name)
    return None


BH_NAMES = {"Ashura": "Ashura", "Arafah Day": "Arafah Day", "Eid al-Adha": "Eid al-Adha",
            "Hijri New Year 1448": "Hijri New Year"}


def classify_bh(row):
    if row.get("kind") == "substitute" or not row.get("date"):
        return None
    return (":appointed", BH_NAMES[row["name"]]) if row["name"] in BH_NAMES else None


CLASSIFY = {"CC": classify_cc, "CX": classify_cx, "SX": classify_sx, "PY": classify_py,
            "FJ": classify_fj, "BN": classify_bn, "BH": classify_bh}

HEADERS = {
    "CC": ";;;; Cocos (Keeling) Islands: the Administrator's notices of public holidays under\n"
          ";;;; ss 7 and 8 of the Public and Bank Holidays Act 1972 (WA)(CKI), 2007-2027\n"
          ";;;; (CKI and IOT Gazette, from 2018 the Federal Register of Legislation). The\n"
          ";;;; Islamic days, Act of Self-Determination Day and the Sovereign's Birthday as\n"
          ";;;; each notice fixes them (:appointed); a superseded notice is named in\n"
          ";;;; :dates-note. docs/NEW-COUNTRY.md, egao1980/cl-stack-calendars#166.",
    "CX": ";;;; Christmas Island: the Administrator's notices of public holidays under ss 7\n"
          ";;;; and 8 of the Public and Bank Holidays Act 1972 (WA)(CI), 2007-2027 (CI and\n"
          ";;;; IOT Gazette, from 2018 the Federal Register of Legislation). Chinese New Year\n"
          ";;;; (both days), Labour Day and the Islamic days as each notice fixes them\n"
          ";;;; (:appointed; the two Chinese New Year rows in date order: Day 1, Day 2).\n"
          ";;;; docs/NEW-COUNTRY.md, egao1980/cl-stack-calendars#166.",
    "SX": ";;;; Sint Maarten: Carnival Day (Arbeidsregeling 2000 art. 23(1)(b), the day\n"
          ";;;; before the carnival parade) as the Department of Labour schedule prints\n"
          ";;;; it, 2014-2024 (:appointed). The other days follow from art. 23.\n"
          ";;;; docs/NEW-COUNTRY.md, egao1980/cl-stack-calendars#166.",
    "PY": ";;;; Paraguay: one-off laws and the Executive decrees that move a holiday to a\n"
          ";;;; Monday (Ley 1723/2001, from 2025-09-03 Ley 7544/2025 art. 3) or add one\n"
          ";;;; (Ley 7544/2025 art. 4). A decree whose text was read is :primary; a move\n"
          ";;;; known from the press only is :secondary. Moves known only from python-holidays\n"
          ";;;; are not rows (those years are :provisional). docs/NEW-COUNTRY.md,\n"
          ";;;; egao1980/cl-stack-calendars#166.",
    "FJ": ";;;; Fiji: the Minister's yearly declarations of public holidays (Employment\n"
          ";;;; Relations Act 2007 ss 64-65; Gazette), every day of the year as a row. Lists\n"
          ";;;; found: 2016, 2017 (Gazette Notices 68/2015, 68/2016 via the Government's\n"
          ";;;; releases), 2023-2027 (fiji.gov.fj), 2026 Gazette Notice 95/2026. Other years\n"
          ";;;; stay on the corpus. docs/NEW-COUNTRY.md, egao1980/cl-stack-calendars#166.",
    "BN": ";;;; Brunei: the moving days of the PMO circulars on public holidays (Surat\n"
          ";;;; Keliling Jabatan Perdana Menteri) for 2006, 2010, 2018-2020, 2022-2024, at\n"
          ";;;; their nominal day (:appointed; the day 'sebagai ganti' follows from the rule\n"
          ";;;; :bn-pmo-circular-in-lieu). The fixed days are rules. Other years stay on the\n"
          ";;;; corpus. docs/NEW-COUNTRY.md, egao1980/cl-stack-calendars#166.",
    "BH": ";;;; Bahrain: the Islamic days as the Prime Minister's circulars fix them\n"
          ";;;; (:appointed; pmo.gov.bh news items of the circulars). The compensation days\n"
          ";;;; follow from the rule :bh-pm-circular-compensation; New Year is a rule. Years\n"
          ";;;; or days with no circular found have tabular estimates. Re-read 2026-12-10.\n"
          ";;;; docs/NEW-COUNTRY.md, egao1980/cl-stack-calendars#166.",
}


NOTES = {
    ("BN", 2010): "the circular lists Hari Raya Aidil Fitri on Saturday 11 September (in lieu of Friday 10 September, 1 Syawal) and Monday 13 September (4 Syawal); the nominal days here are 1 and 2 Syawal (10, 11 September), which give the same two dates",
    ("BN", 2006): "Hari Raya Aidiladha 1427 on Sunday 31 December 2006 is replaced by Monday 1 January 2007 (in this circular; 2007 itself stays on the corpus)",
    ("FJ", 2026): "GN 95/2026 (9 Oct 2026) rescinds Gazette Notice No. 70 of 2025 (date not seen; its list, as fiji.gov.fj still shows it, had Fiji Day on Saturday 10 October and no observed Monday)",
    ("CX", 2013): "the notice prints 'Chinese New Year (Day 2) Monday 11 February' and 'Day 1 Tuesday 12 February (in lieu of Sunday 10 February)': the labels look swapped; the dates are the notice's",
    ("CC", 2023): "notices 01/2023 and 03/2023 print 'Thursday, 6 June 2023' for the King's Birthday; 6 June 2023 was a Tuesday (the date wins)",
}


def row_authority(cc, row):
    if cc == "PY":
        d = row.get("orig_date", row["date"])
        return PY_AUTHORITY.get(d) or PY_AUTHORITY[row["year"]]
    notice = row.get("notice") or ""
    if cc in ("CC", "CX"):
        terr = "Cocos (Keeling) Islands" if cc == "CC" else "Christmas Island"
        return f"Administrator of the Indian Ocean Territories, {terr} public holidays notice: {notice}"
    if cc == "SX":
        return "Ministry VSA, Department of Labour, Public Holiday Schedule (sintmaartengov.org)"
    if cc == "BN":
        return f"Prime Minister's Office circular on public holidays (Surat Keliling Jabatan Perdana Menteri), {row.get('notice') or ''}"
    if cc == "BH":
        return "Prime Minister's circular, as published by the Prime Minister's Office (pmo.gov.bh / crownprince.bh news item)"
    if cc == "FJ":
        return f"Declaration of public holidays (Employment Relations Act 2007 ss 64-65): {notice}"
    return notice


def build(cc: str) -> str:
    research = json.loads((RESEARCH / cc.lower() / "research.json").read_text())
    rows = list(research.get("yearly", []))
    if cc == "CX":
        # The 2016 notice is known through the official list only.
        lst = next(l for l in research["official_lists"] if l["year"] == 2016)
        for iso, name in lst["dates"]:
            if any(k in name for k in ("Chinese", "Labour", "Hari Raya")):
                rows.append({"year": 2016, "date": iso, "name": name, "kind": "proclaimed",
                             "issued": "2015-08-03", "published": None, "url": lst["url"],
                             "notice": "IOT Gazette 03/2015 (Community Bulletin A38/2015, scanned)",
                             "confidence": "primary"})
    if cc == "BN":
        fixed = []
        for row in rows:
            row = dict(row)
            if row["date"] == "2010-09-13":
                row["date"] = "2010-09-11"
            elif row.get("in_lieu_of"):
                row["date"] = row["in_lieu_of"]
            fixed.append(row)
        rows = fixed
    by_year = defaultdict(list)
    for row in rows:
        if row.get("date"):
            if cc == "BH":
                # Known through the PMO news items, not the circular text.
                row = {**row, "confidence": "secondary"}
            by_year[row["year"]].append(row)
    out = [HEADERS[cc], "("]
    for year in sorted(by_year):
        entries = []
        superseded = []
        for row in sorted(by_year[year], key=lambda r: r["date"]):
            if "superseded" in row["name"] or row.get("kind") == "superseded":
                superseded.append(row)
                continue
            c = CLASSIFY[cc](row)
            if c is None:
                continue
            entries.append((c, row))
        if not entries:
            continue
        # Chinese New Year: Day 1 and Day 2 by date order.
        if cc == "CX":
            n = 0
            fixed = []
            for (kind, name), row in entries:
                if name == "Chinese New Year":
                    n += 1
                    name = f"Chinese New Year (Day {n})"
                fixed.append(((kind, name), row))
            entries = fixed
        # One Sovereign's Birthday per year (2023: renamed by a later notice).
        seen = set()
        uniq = []
        for (kind, name), row in entries:
            key = (kind, name, row["date"])
            if key in seen:
                continue
            seen.add(key)
            uniq.append(((kind, name), row))
        entries = uniq
        head = entries[0][1]
        confs = {row.get("confidence", "primary") for _, row in entries}
        conf = "secondary" if "secondary" in confs else "primary"
        block_auth = row_authority(cc, head)
        out.append(f" (:year {year} :confidence :{conf}")
        out.append(f"  :authority {q(block_auth)}")
        out.append(f"  :uri {q(head['url'])}")
        out.append(f"  :issued {ymd(head.get('issued'))} :published {ymd(head.get('published'))}")
        notes = []
        if not head.get("issued") or not head.get("published") or len(head.get("issued") or "") < 10:
            notes.append("issued / published dates as far as the notice shows them")
        for s in superseded:
            notes.append(f"superseded: {s['date']} {s['name'].replace(' [superseded]', '')} ({s.get('notice') or s['url']})")
        if (cc, year) in NOTES:
            notes.append(NOTES[(cc, year)])
        if notes:
            out.append(f"  :dates-note {q('; '.join(notes))}")
        groups = defaultdict(list)
        for (kind, name), row in entries:
            groups[kind].append((name, row))
        if cc == "PY":
            for (kind, name), row in entries:
                if row["date"] in PY_SUPPRESSED:
                    sdate, sname = PY_SUPPRESSED[row["date"]]
                    groups[":suppressed"].append((sname + " (moved by decree)", {**row, "date": sdate, "orig_date": row["date"]}))
        for kind in (":appointed", ":holidays", ":suppressed"):
            if not groups.get(kind):
                continue
            out.append(f"  {kind}")
            items = []
            for name, row in groups[kind]:
                item = f"(:date {ymd(row['date'])} :name {q(name)}"
                auth = row_authority(cc, row)
                if row["url"] != head["url"] or auth != block_auth:
                    item += (f"\n    :authority {q(auth)} :uri {q(row['url'])}"
                             f"\n    :issued {ymd(row.get('issued'))} :published {ymd(row.get('published'))}")
                if row.get("confidence", "primary") != conf:
                    item += f" :confidence :{row['confidence']}"
                item += ")"
                items.append(item)
            out.append("  (" + "\n   ".join(items) + ")")
        out[-1] += ")"
    out.append(")")
    return "\n".join(out) + "\n"


def main(codes):
    for cc in codes:
        cc = cc.upper()
        path = ROOT / "data" / cc.lower() / "proclaimed.sexp"
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(build(cc))
        print(f"wrote {path.relative_to(ROOT)}")


if __name__ == "__main__":
    main(sys.argv[1:])
