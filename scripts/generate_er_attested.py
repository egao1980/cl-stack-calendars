#!/usr/bin/env python3
"""Build data/er/attested.sexp: the Eritrean holidays a source attests for a
date (egao1980/cl-stack-calendars#249), each with that source.

    uv run --no-project python -I scripts/generate_er_attested.py

Rows: the dated "yearly" rows of ~/.cache/cl-stack-calendars/er/research.json
(Ministry of Information reports on the day), less the ones whose date the
report leaves open, plus REFETCHED: reports cited in 0.68.0 and re-read on
2026-12-11. Each row names the corpus row (data/countries/ER.sexp) it stands
for: the same holiday within 3 days in that year, or nil. The calendar drops
that corpus row (rule OVERRULED of module :LISTED-DAYS). No row is computed
or estimated; this script never reads the Lisp calendars.
"""

from __future__ import annotations

import json
import re
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RESEARCH = Path.home() / ".cache" / "cl-stack-calendars" / "er" / "research.json"
CORPUS = ROOT / "data" / "countries" / "ER.sexp"
OUT = ROOT / "data" / "er" / "attested.sexp"

MOI = "Ministry of Information (shabait.com) report of the celebration on the day; a report, not a holiday notice"

# Our name -> the corpus row name of the same holiday.
CORPUS_NAME = {
    "Eid al-Fitr": "End of Ramadan (Eid al-Fitr)",
    "Eid al-Adha": "Feast of the Sacrifice (Eid al-Adha)",
    "Mawlid": "Birthday of Muhammad (Mawlid)",
    "Easter (Fasika)": "ፋሲካ",
    "Ge'ez Christmas (Lidet)": "Orthodox Christmas",
    "Epiphany (Timket)": "ጥምቀት",
    "International Women's Day": "መዓልቲ ኣነስቲ",
    "Independence Day": "መዓልቲ ናጽነት",
    "Martyrs' Day": "መዓልቲ ስውኣት",
    "Revolution Day": "ባሕቲ መስከረም",
    "Ge'ez New Year (Kudus Yohannes)": "ግዕዝ አዲስ ዓመት",
    "Meskel": "Meskel",
}

# Reports cited by 0.68.0 outside research.json, re-read 2026-12-11 (WebFetch).
REFETCHED = [
    {"date": "2018-01-07", "name": "Ge'ez Christmas (Lidet)", "confidence": "secondary",
     "url": "https://shabait.com/2018/01/08/geez-christmas-celebrated-nationwide/",
     "notes": "Sawa, 08 January 2018: 'celebrated nationwide on 7 January 2018'; the body describes Sawa only"},
    {"date": "2024-01-20", "name": "Epiphany (Timket)", "confidence": "primary",
     "url": "https://shabait.com/2024/01/20/timket-celebrated-nationwide/",
     "notes": "Asmara, 20 January 2024: 'celebrated today across the country'. research.json cites an APO copy "
              "saying 19 January (african.business, HTTP 403 on 2026-12-11, not re-read)"},
    {"date": "2019-03-08", "name": "International Women's Day", "confidence": "primary",
     "url": "https://shabait.com/2019/03/08/international-womens-day-colorfully-celebrated-nationwide/",
     "notes": "Asmara, 08 March 2019: 'colorfully celebrated nationwide'; no word on a day off"},
    {"date": "2016-05-24", "name": "Independence Day", "confidence": "primary",
     "url": "https://shabait.com/2016/05/24/eritreas-silver-jubilee-independence-anniversary-celebrated-with-deep-enthusiasm/",
     "notes": "Asmara, 24 May 2016: celebrations 'conducted Today'"},
    {"date": "2014-06-20", "name": "Martyrs' Day", "confidence": "primary",
     "url": "https://shabait.com/2014/06/20/martyrs-day-commemorated-with-patriotic-zeal-at-home-and-abroad/",
     "notes": "Asmara, 20 June 2014: 'today commemorated inside the country and abroad'"},
    {"date": "2016-09-01", "name": "Revolution Day", "confidence": "primary",
     "url": "https://shabait.com/2016/09/02/55th-anniversary-of-the-armed-struggle-for-independence-commemorated-nationwide/",
     "notes": "Asmara, 02 September 2016: observed nationwide on Thursday (1 September)"},
    {"date": "2018-09-27", "name": "Meskel", "confidence": "primary",
     "url": "https://shabait.com/2018/09/27/meskel-holiday-celebrated-nationwide/",
     "notes": "Asmara, 27 September 2018: 'celebrated today, 27 September nationwide'"},
    {"date": "2026-09-11", "name": "Ge'ez New Year (Kudus Yohannes)", "confidence": "secondary",
     "url": "https://shabait.com/2026/09/11/public-celebration-in-connection-with-kudus-yohannes-holiday/",
     "notes": "Barentu, 11 September 2026: one local celebration 'in connection with Kudus Yohannes Holiday'; "
              "the date is the dateline's"},
]


def q(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def ymd(d: date) -> str:
    return f"({d.year} {d.month} {d.day})"


def iso(s: str) -> date:
    return date.fromisoformat(s)


def url_date(url: str) -> date | None:
    m = re.search(r"/(\d{4})/(\d{2})/(\d{2})/", url)
    return date(int(m.group(1)), int(m.group(2)), int(m.group(3))) if m else None


def corpus_rows() -> list[tuple[date, str]]:
    text = CORPUS.read_text(encoding="utf-8")
    return [(date(int(y), int(m), int(d)), n)
            for y, m, d, n in re.findall(r'\((\d{4}) (\d+) (\d+) "([^"]*)"', text)]


def research_rows() -> list[dict]:
    rows = []
    for row in json.loads(RESEARCH.read_text())["yearly"]:
        if row.get("confidence") not in ("primary", "secondary"):
            continue  # 2025 Mawlid: dateline 4 September, body 'today, 05 September'
        notes = (row.get("notes") or "").split("Source:")[0].strip()
        rows.append({"date": row["date"], "name": row["name"],
                     "confidence": row["confidence"], "url": row["url"], "notes": notes or None})
    return rows


def main() -> None:
    corpus = corpus_rows()
    facts = sorted(research_rows() + REFETCHED, key=lambda r: (r["date"], r["name"]))
    out = [";;;; Eritrea: holidays a source attests for a date, each with that source",
           ";;;; (egao1980/cl-stack-calendars#249). No holiday law or official list was found;",
           ";;;; these are the days a Ministry of Information report puts on a date.",
           ";;;; :corpus is the corpus row (data/countries/ER.sexp) the fact stands for;",
           ";;;; that row is dropped (rule OVERRULED, module :LISTED-DAYS). Every other",
           ";;;; day answers from the corpus. Generated by scripts/generate_er_attested.py.",
           "("]
    for r in facts:
        d = iso(r["date"])
        want = CORPUS_NAME[r["name"]]
        near = [(c, n) for c, n in corpus
                if n == want and c.year == d.year and abs((c - d).days) <= 3]
        near.sort(key=lambda cn: abs((cn[0] - d).days))
        match = near[0] if near else None
        published = url_date(r["url"])
        out.append(f" (:date {ymd(d)} :name {q(r['name'])} :confidence :{r['confidence']}")
        out.append(f"  :authority {q(MOI)}")
        out.append(f"  :uri {q(r['url'])} :published {ymd(published) if published else 'nil'}")
        out.append(f"  :corpus {('(' + ymd(match[0]) + ' ' + q(match[1]) + ')') if match else 'nil'}")
        if match and match[0] != d:
            out.append(f"  ;; corpus has {match[0].isoformat()}: the report wins for {d.year}")
        out.append(f"  :note {q(r['notes']) if r.get('notes') else 'nil'})")
    out.append(")")
    OUT.write_text("\n".join(out) + "\n", encoding="utf-8")
    print(f"{len(facts)} facts -> {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
