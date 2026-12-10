#!/usr/bin/env python3
"""Build data/<cc>/proclaimed.sexp for the #166 Africa batch from the research
files (~/.cache/cl-stack-calendars/<cc>/research.json, its "yearly" rows).

    uv run --no-project python -I scripts/generate_africa_proclaimed.py CC [CC ...]

Each code has a CLASSIFY function: it maps one yearly row to (KIND, NAME) with
KIND :appointed (a statute day whose date the notice fixes, read by the rule
through APPOINTED-DATES), :holidays (a day the rules do not give),
:suppressed (a rule day a proclamation moves away) or None (the rules already
give the day, or the day is out of scope). EXTRA adds rows the research
records outside "yearly" (a weekend day a proclamation replaces). BLOCK_CONF
marks a year whose block still leans on an estimate. docs/NEW-COUNTRY.md
section 2. This script never reads the Lisp calendars.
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


# --- Mauritius -------------------------------------------------------------------

MU_NAMES = {
    "Thaipoosam Cavadee": "Thaipoosam Cavadee",
    "Maha Shivaratree": "Maha Shivaratree",
    "Chinese Spring Festival": "Chinese Spring Festival",
    "Ugadi/Ougadi": "Ougadi",
    "Eid-Ul-Fitr": "Eid-Ul-Fitr",
    "Ganesh Chaturthi": "Ganesh Chaturthi",
    "Divali": "Divali",
}


def classify_mu(row):
    if row["kind"] == "substitute":
        return None  # s.3(3) from 2026-08-13 gives it
    if row["kind"] == "one-off":
        return (":holidays", "Public Holiday (special, s. 7)")
    return (":appointed", MU_NAMES[row["name"]])


def authority_mu(row):
    notes = row.get("notes") or ""
    m = re.match(r"(General Notice No\. \d+ of \d+)", notes)
    if row["kind"] == "one-off":
        m2 = re.match(r"(Proclamation No\. \d+ of \d+)", notes)
        return f"{m2.group(1) if m2 else 'Proclamation'} under the Public Holidays Act s. 7"
    base = f"Prime Minister's Office notice of the public holidays for {row['year']}"
    return f"{base}, {m.group(1)}" if m else base


# --- Gabon -----------------------------------------------------------------------


def classify_ga(row):
    name = row["name"]
    if "récupérable" in name and "payé" not in name:
        return None  # a day off made up later, not a paid holiday (left out)
    if "Aïd el-Fitr" in name:
        return (":appointed", "Aïd el-Fitr")
    if "Aïd el-Kébir" in name:
        return (":appointed", "Aïd el-Kébir")
    if row["kind"] == "one-off":
        if "referendum" in name:
            return (":holidays", "Référendum constitutionnel")
        if "Presidential election" in name:
            return (":holidays", "Élection présidentielle")
        if "Legislative" in name:
            return (":holidays", "Élections législatives et locales")
    return None  # a decree day the communiqué confirms


def authority_ga(row):
    if "info241" in row["url"] and row["year"] == 2025:
        return "Communiqué du ministre du Travail Patrick Barbera Isaac (texte cité par info241, 25 sept. 2025)"
    if "gabonreview" in row["url"]:
        return "Communiqué du ministère du Travail (cité par GabonReview)"
    if "info241" in row["url"]:
        return "Communiqué du ministère du Travail (cité par info241); référendum convoqué par décret n°0407/PR/MIS du 21/10/2024"
    if "lunion" in row["url"]:
        return "Communiqué du ministère du Travail (reproduit dans L'Union)"
    if "travail.gouv.ga" in row["url"]:
        return "Ministère du Travail, liste des jours fériés (page datée 22/03/2018, dates de 2016)"
    return "Communiqué du ministère du Travail (publié par Gabonmediatime)"


# --- Namibia ---------------------------------------------------------------------


def classify_na(row):
    return (":holidays", row["name"].replace(" (public holiday)", ""))


def authority_na(row):
    m = re.match(r"(Proclamation No\. \d+ of \d+)(?:, (GG \d+))?", row.get("notes") or "")
    p = m.group(1) if m else "Proclamation"
    gg = f", {m.group(2).replace('GG', 'Government Gazette')}" if m and m.group(2) else ""
    return f"{p}{gg}, Public Holidays Act 1990 s. 1(3)"


# --- Saint Helena ----------------------------------------------------------------


def classify_sh(row):
    name = row["name"]
    if "Ascension only" in name or name.endswith("(Ascension)"):
        return None  # Ascension only (out of scope)
    if "government holiday" in name:
        return None  # civil-service day (out of scope)
    if "s.2(2)" in name:
        return None  # automatic, :sh-cap-158-s-2-2
    if name.startswith("Queen's Official Birthday"):
        return (":appointed", "Queen's Official Birthday")
    if name.startswith("Birthday of HM King Charles III"):
        if row["year"] == 2023:
            return (":holidays", "Birthday of His Majesty King Charles III")
        return None  # the Schedule as amended by Ord 2 of 2024 gives it
    if row["kind"] == "substitute":
        if name.startswith("Boxing Day in lieu"):
            return (":holidays", "Public Holiday in lieu of Boxing Day")
        if name.startswith("St Helena Day in lieu"):
            return (":holidays", "Public Holiday in lieu of St Helena Day")
    if row["kind"] == "one-off":
        return (":holidays", re.sub(r" \(St Helena and Ascension\)", "", name))
    raise ValueError(("SH", row))


def authority_sh(row):
    notes = row.get("notes") or ""
    url = row["url"]
    if "EX-GAZ" in url:
        m = re.search(r"Gazette Extraordinary No\. \d+.*?notice No\. \d+", notes)
        kind = "Proclamation under s. 2(3)" if "s.2(3)" in notes else "Direction under s. 5(2)"
        if "s.5(2) directions Nos." in notes:
            return "Directions under s. 5(2), Nos. 207 (St Helena) and 208 (Ascension), Gazette Extraordinary No. 94 of 13 Sep 2022"
        if "Gazette Extraordinary No. 121" in notes:
            return ("Proclamation under s. 2(3) (notice No. 211) and direction under s. 5(2) (notice No. 212), "
                    "Gazette Extraordinary No. 121 of 2 Nov 2021")
        return f"{kind}, {m.group(0) if m else 'Gazette Extraordinary'}"
    if "?p=" in url:
        return "Direction under s. 5(2), Saint Helena Government public notice"
    base = f"Chief Secretary, Public and Government Holidays {row['year']} (St Helena island)"
    return base + ("; the s. 2(3) proclamation itself not seen" if row["kind"] == "substitute" else "")


# --- Botswana --------------------------------------------------------------------


def classify_bw(row):
    if row["date"] == "2019-07-02":
        return None  # only in python-holidays: no source
    return (":holidays", "Public holiday (s. 3 declaration)")


def authority_bw(row):
    if row["date"] == "2025-09-29":
        return "Declaration of Public Holiday, G.N. No. 564 of 2025 (Extraordinary Gazette of 26 Sep 2025), Public Holidays Act s. 3; gazette text read from a Scribd copy"
    if row["date"].startswith("2026"):
        return "Government declaration as reported by the Botswana Stock Exchange public notice of 12 May 2026 (gazette notice not seen)"
    return "President's declaration (Public Holidays Act s. 3) as reported by the Daily News, the government news agency (gazette notice not seen)"


# --- Mauritania ------------------------------------------------------------------


def classify_mr(row):
    name = row["name"]
    if name.startswith("Eid al-Fitr"):
        return (":appointed", "Aïd el-Fitr")
    if name.startswith("Eid al-Adha"):
        return (":appointed", "Aïd el-Adha")
    if name.startswith("Compensated holiday"):
        return (":holidays", "Jour férié compensé (عطلة معوضة)")
    raise ValueError(("MR", row))


def authority_mr(row):
    if row["kind"] == "proclaimed":
        return ("Décret présidentiel annoncé par l'AMI (Loi 92.018 art. 3): the Eid date is implied by the days "
                "the decree names after it")
    return "Décret présidentiel (Loi 92.018 art. 3) annoncé par l'Agence Mauritanienne d'Information"


# --- Guinea-Bissau ---------------------------------------------------------------


def classify_gw(row):
    name = row["name"]
    if row.get("confidence") != "primary":
        return None  # inferred or from secondary calendars
    if name.startswith("Korité"):
        return (":appointed", "Korité")
    if name.startswith("Tabaski") and "feriado nacional" in name:
        return (":appointed", "Tabaski")
    return None  # dispensa de serviço: civil service only


def authority_gw(row):
    if row["date"] == "2025-03-31":
        return ("Communiqué do Governo (ANG, 28 Mar 2025): 'dispensa de serviço' citing Decreto n.º 1/2023 art. 1.º "
                "(the mandatory holidays); Lusa reports it as a holiday")
    return "Communiqué do Governo citing Decreto n.º 1/2023 (as reported by ANG / Lusa)"


# --- Comoros ---------------------------------------------------------------------


def classify_km(row):
    if row["year"] < 2026:
        return None  # before Décret 25-147 the corpus answers
    return (":holidays", "Jour chômé et payé (pont)")


def authority_km(row):
    return "Décret N°25-154/PR du 26 décembre 2025, under Décret 25-147/PR arts 3-4 (munganyo.km, the government decree portal)"


# --- Eritrea ---------------------------------------------------------------------


def classify_er(row):
    if row.get("confidence") != "primary":
        return None  # 2025 Mawlid: dateline and body disagree
    name = row["name"]
    for key in ("Eid al-Fitr", "Eid al-Adha", "Mawlid"):
        if name.startswith(key):
            return (":appointed", key)
    return None  # Easter: computed


def authority_er(row):
    return ("Ministry of Information (shabait.com) report of the nationwide celebration on the day; a report, "
            "not a holiday notice")


# --- The Gambia ------------------------------------------------------------------

GM_ISLAMIC = (("Koriteh", "Koriteh"), ("Tobaski", "Tobaski"), ("Yawm", "Yawm al-Ashura"),
              ("Maulud", "Mawlid al-Nabi (Gamo)"), ("Mawlid", "Mawlid al-Nabi (Gamo)"),
              ("Maulid", "Mawlid al-Nabi (Gamo)"))


def classify_gm(row):
    name = row["name"]
    for key, label in GM_ISLAMIC:
        if name.startswith(key):
            return (":appointed", label)
    if row["kind"] == "substitute":
        return (":holidays", name.replace(" - observed Monday", " (observed Monday)"))
    if row["kind"] == "one-off":
        return (":holidays", name)
    return None  # fixed and Easter days: computed


def authority_gm(row):
    return ("Office of the President press release (op.gov.gm / statehouse.gov.gm), declared under s. 76(1) "
            "of the 1997 Constitution")


ROW_FIX = {
    # Re-checked 2026-12-10: the communiqué text is quoted in full by info241.
    ("GA", "2025-09-27"): {"confidence": "primary", "published": "2025-09-25",
                           "url": "https://web.archive.org/web/20260307182549/https://info241.com/gabon-le-samedi-27-septembre-declare-jour-ferie-pour-les,2558"},
    # Re-checked 2026-12-10: G.N. No. 564 of 2025, text visible in the copy.
    ("BW", "2025-09-29"): {"confidence": "primary"},
}

# Rows the research records outside "yearly": a weekend day a proclamation
# replaces by another (s. 2(3)), as :suppressed.
EXTRA = {
    "SH": [
        {"year": 2015, "date": "2015-12-26", "kind": "suppressed", "name": "Boxing Day (Saturday; replaced by Monday 28 December)",
         "url": "https://web.archive.org/web/20241219152350/https://www.sainthelena.gov.sh/wp-content/uploads/2012/08/Public-Holidays-2015.pdf",
         "issued": "2014-11-12", "published": None, "confidence": "primary"},
        {"year": 2020, "date": "2020-12-26", "kind": "suppressed", "name": "Boxing Day (Saturday; replaced by Monday 28 December)",
         "url": "https://web.archive.org/web/20250831203105/https://www.sainthelena.gov.sh/wp-content/uploads/2019/11/Public-Holidays-2020.pdf",
         "issued": "2019-09-23", "published": None, "confidence": "primary"},
        {"year": 2021, "date": "2021-12-26", "kind": "suppressed", "name": "Boxing Day (Sunday; replaced by Monday 27 December)",
         "url": "https://web.archive.org/web/20240626101426/https://www.sainthelena.gov.sh/wp-content/uploads/2020/08/200824_Public-Holidays-2021.pdf",
         "issued": "2020-08-24", "published": None, "confidence": "primary"},
        {"year": 2022, "date": "2022-05-21", "kind": "suppressed", "name": "St Helena Day (Saturday; replaced by Friday 20 May)",
         "url": "https://www.sainthelena.gov.sh/app/uploads/gazette/EX-GAZ-121-Proclamation-St-Helena-Day-Queens-Platinum-Jubilee.pdf",
         "issued": "2021-11-02", "published": "2021-11-02", "confidence": "primary",
         "notes": "Proclamation under s.2(3), Gazette Extraordinary No. 121 of 2 Nov 2021, notice No. 211."},
        {"year": 2026, "date": "2026-12-26", "kind": "suppressed", "name": "Boxing Day (Saturday; replaced by Monday 28 December)",
         "url": "https://web.archive.org/web/2026/https://www.sainthelena.gov.sh/wp-content/uploads/2025/08/EX-GAZ-97-Proclamation-Boxing-Day-2026.pdf",
         "issued": "2025-08-04", "published": "2025-08-07", "confidence": "primary",
         "notes": "Proclamation under s.2(3), Gazette Extraordinary No. 97 of 7 Aug 2025, notice No. 165, given 4 Aug 2025."},
        {"year": 2027, "date": "2027-12-26", "kind": "suppressed", "name": "Boxing Day (Sunday; replaced by Monday 27 December)",
         "url": "https://www.sainthelena.gov.sh/app/uploads/2026/08/EX-GAZ-83-Proclamation_Boxing-Day-2027.pdf",
         "issued": "2026-08-17", "published": "2026-08-17", "confidence": "primary",
         "notes": "Proclamation under s.2(3), Gazette Extraordinary No. 83 of 17 Aug 2026, notice No. 151."},
    ],
}

# (CC, year) -> block confidence when the year still leans on an estimate.
BLOCK_CONF = {
    ("GA", 2023): "provisional",  # Aïd el-Fitr communiqué not found
    ("GA", 2025): "provisional",  # Aïd el-Fitr communiqué not found
    ("SH", 2023): "secondary",  # no yearly list found
    ("MR", 2024): "provisional",  # Mawlid and 1 Muharram estimated
    ("MR", 2025): "provisional",
    ("MR", 2026): "provisional",
    ("GW", 2025): "secondary",  # Decreto 1/2023 conflicts with the Labour Code
    ("GW", 2026): "provisional",  # Tabaski communiqué not found
    ("BW", 2024): "secondary",  # Act amendments after 2006 unknown
    ("BW", 2025): "secondary",
    ("KM", 2026): "provisional",  # Islamic days estimated
}
# Eritrea: secondary where all of Eid al-Fitr, Eid al-Adha and Mawlid are
# reported, else provisional (an estimate stands in).
for _y in range(2000, 2041):
    BLOCK_CONF[("ER", _y)] = "secondary" if _y in (2011, 2014, 2024, 2026) else "provisional"
# The Gambia: 2025 has every declared day; other years lean on estimates.
for _y in range(2020, 2027):
    BLOCK_CONF[("GM", _y)] = "primary" if _y == 2025 else "provisional"

NOTES = {
    ("MU", 2026): "GN 611 of 2026 (25 May 2026) replaces GN 1195 of 2025, which had Ganesh Chaturthi on 16 September; Divali Sunday 8 November gives Monday 9 November by s. 3(3) (PMO communiqué of 2 October 2026)",
    ("MU", 2027): "Ganesh Chaturthi Sunday 5 September gives Monday 6 September by s. 3(3) (GN 1088 of 2026 footnote)",
    ("GA", 2024): "14-15 November (veille du référendum) were 'fériés, chômés et récupérables' and are left out",
    ("GA", 2025): "11 April and 2 May were 'récupérables' and are left out; Aïd el-Fitr 2025 communiqué not found (tabular estimate)",
    ("GA", 2023): "Aïd el-Fitr 2023 communiqué not found (tabular estimate)",
    ("SH", 2022): "the State Funeral direction was given for St Helena and for Ascension separately",
}

HEADERS = {
    "MU": ";;;; Mauritius: the festival days of the PMO yearly notices (Public Holidays Act,\n"
          ";;;; First Schedule items 8-14, dates fixed each year) as :appointed rows, and the\n"
          ";;;; s. 7 special days. Eid-Ul-Fitr in each notice is provisional ('subject to\n"
          ";;;; confirmation ... visibility of the moon'): those rows say :provisional.\n"
          ";;;; docs/NEW-COUNTRY.md, egao1980/cl-stack-calendars#166.",
    "GA": ";;;; Gabon: Ministry of Labour communiqués. Eid dates as :appointed rows, election\n"
          ";;;; and referendum days as :holidays. Days 'fériés, chômés et récupérables' (17 April,\n"
          ";;;; election eves) are made up later and left out. docs/NEW-COUNTRY.md, #166.",
    "NA": ";;;; Namibia: one-off public holidays proclaimed under the Public Holidays Act 1990\n"
          ";;;; s. 1(3). docs/NEW-COUNTRY.md, egao1980/cl-stack-calendars#166.",
    "SH": ";;;; Saint Helena (island): the Queen's Official Birthday notices, s. 2(3)\n"
          ";;;; proclamations (a weekend holiday replaced by the Friday before or the Monday\n"
          ";;;; after) and s. 5(2) directions. Government holidays (New Year, Whit Monday,\n"
          ";;;; August Bank Holiday) and Ascension-only days are out of scope.\n"
          ";;;; docs/NEW-COUNTRY.md, egao1980/cl-stack-calendars#166.",
    "MR": ";;;; Mauritania: Eid dates implied by the presidential decrees (AMI) as :appointed\n"
          ";;;; rows, and the compensated days the decrees grant (Loi 92.018 art. 3) as\n"
          ";;;; :holidays. docs/NEW-COUNTRY.md, egao1980/cl-stack-calendars#166.",
    "GW": ";;;; Guinea-Bissau: Korité and Tabaski as the government communiqués fix them\n"
          ";;;; (:appointed). Days of 'dispensa de serviço' (civil service only) are out of\n"
          ";;;; scope. docs/NEW-COUNTRY.md, egao1980/cl-stack-calendars#166.",
    "GQ": ";;;; Equatorial Guinea: no yearly instrument found (the 2024 AFCON day rests on a\n"
          ";;;; foreign newspaper not read). docs/NEW-COUNTRY.md, #166.",
    "ST": ";;;; São Tomé and Príncipe: no rows; the 2020-07-13 Monday follows from art. 185.º\n"
          ";;;; n.º 2, tolerâncias de ponto are civil-service days. docs/NEW-COUNTRY.md, #166.",
    "SZ": ";;;; Eswatini: no yearly notice found (Umhlanga and Incwala days are announced\n"
          ";;;; each year and are left out). docs/NEW-COUNTRY.md, #166.",
    "BI": ";;;; Burundi: no decree under art. 3 or art. 4 found for 2021 on (the 2022 Monday\n"
          ";;;; cases rest on Wikipedia only). docs/NEW-COUNTRY.md, #166.",
    "KM": ";;;; Comoros: days declared chômé et payé by decree under Décret 25-147/PR arts 3-4\n"
          ";;;; (2026 on; earlier years stay on the corpus). docs/NEW-COUNTRY.md, #166.",
    "ER": ";;;; Eritrea: Islamic holiday dates as the Ministry of Information's on-the-day\n"
          ";;;; reports give them (:appointed). docs/NEW-COUNTRY.md, egao1980/cl-stack-calendars#166.",
    "GM": ";;;; The Gambia: Office of the President declarations 2020-2026. Islamic days as\n"
          ";;;; :appointed (the declared days, also when only a Monday was declared), Monday\n"
          ";;;; substitutes and one-off days as :holidays. docs/NEW-COUNTRY.md, #166.",
    "BW": ";;;; Botswana: special public holidays declared under the Public Holidays Act s. 3.\n"
          ";;;; docs/NEW-COUNTRY.md, egao1980/cl-stack-calendars#166.",
}

CLASSIFY = {"KM": classify_km, "ER": classify_er, "GM": classify_gm, "SZ": lambda row: None, "MR": classify_mr, "GW": classify_gw,
            "GQ": lambda row: None, "ST": lambda row: None, "BI": lambda row: None,
            "MU": classify_mu, "GA": classify_ga, "NA": classify_na, "SH": classify_sh, "BW": classify_bw}
AUTHORITY = {"KM": authority_km, "ER": authority_er, "GM": authority_gm, "SZ": str, "MR": authority_mr, "GW": authority_gw,
             "GQ": str, "ST": str, "BI": str,
             "MU": authority_mu, "GA": authority_ga, "NA": authority_na, "SH": authority_sh, "BW": authority_bw}


def classify(cc, row):
    if row.get("kind") == "suppressed":
        return (":suppressed", row["name"])
    return CLASSIFY[cc](row)


def row_confidence(cc, row, kind, name):
    if cc == "MU" and name == "Eid-Ul-Fitr":
        return "provisional"
    return row.get("confidence", "primary")


def build(cc: str) -> str:
    research = json.loads((RESEARCH / cc.lower() / "research.json").read_text())
    rows = []
    for row in research.get("yearly", []) + EXTRA.get(cc, []):
        if not row.get("date") or not row.get("url"):
            continue
        row = {**row, **ROW_FIX.get((cc, row["date"]), {})}
        rows.append(row)
    by_year = defaultdict(list)
    for row in rows:
        by_year[row["year"]].append(row)
    out = [HEADERS[cc], "("]
    for year in sorted(by_year):
        entries = []
        seen = set()
        for row in sorted(by_year[year], key=lambda r: r["date"]):
            c = classify(cc, row)
            if c is None or (c, row["date"]) in seen:
                continue
            seen.add((c, row["date"]))
            entries.append((c, row))
        if not entries:
            continue
        head = entries[0][1]
        confs = {row.get("confidence", "primary") for _, row in entries}
        conf = BLOCK_CONF.get((cc, year)) or ("secondary" if confs == {"secondary"} else "primary")
        block_auth = AUTHORITY[cc](head)
        out.append(f" (:year {year} :confidence :{conf}")
        out.append(f"  :authority {q(block_auth)}")
        out.append(f"  :uri {q(head['url'])}")
        out.append(f"  :issued {ymd(head.get('issued'))} :published {ymd(head.get('published'))}")
        notes = []
        if not head.get("issued") or not head.get("published"):
            notes.append("issued / published dates as far as the notice shows them")
        if (cc, year) in NOTES:
            notes.append(NOTES[(cc, year)])
        if notes:
            out.append(f"  :dates-note {q('; '.join(notes))}")
        groups = defaultdict(list)
        for (kind, name), row in entries:
            groups[kind].append((name, row))
        for kind in (":appointed", ":holidays", ":suppressed"):
            if not groups.get(kind):
                continue
            out.append(f"  {kind}")
            items = []
            for name, row in groups[kind]:
                item = f"(:date {ymd(row['date'])} :name {q(name)}"
                auth = AUTHORITY[cc](row)
                if row["url"] != head["url"] or auth != block_auth:
                    item += (f"\n    :authority {q(auth)} :uri {q(row['url'])}"
                             f"\n    :issued {ymd(row.get('issued'))} :published {ymd(row.get('published'))}")
                rc = row_confidence(cc, row, kind, name)
                if rc != conf:
                    item += f" :confidence :{rc}"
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
