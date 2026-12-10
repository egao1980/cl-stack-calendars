# Normative authorities

Holiday **existence** (`:from` / `:to`) and **observance** (`:observed`, sandwich)
are keyed to legal / official acts — not customary summaries.

### Civil validity window (normative starters)

When filling a country calendar, **research public holidays from
`max(1900, formation/independence)` to the present** (`data/formation-years.sexp`).
That window is the scope for what belongs in the starter — not only the current
gazetted list.

For each holiday found in that span:

1. `:from` = year (or `(y m d)`) it became a statutory / gazetted public holiday.
2. `:to` = when it was abolished, replaced, or renamed away (split eras).
3. Commemorations of pre-1900 events still enter the calendar only from 1900
   (or formation, if later), unless a dedicated pre-modern calendar is modelled.
4. Colonial / predecessor states use separate calendars or `:to`-bounded eras
   (e.g. USSR vs RF) — do not silently extend the successor state's code backwards.

Example: PH Independence Day is `:from 1946 :to 1961` on 4 July, then
`:from 1962` on 12 June — both eras fall inside the research window.

| Calendar | Instrument | Role |
|----------|------------|------|
| `USFED` | [5 U.S.C. § 6103](https://uscode.house.gov/view.xhtml?req=granuleid:USC-prelim-title5-section6103) | Legal public holidays (a); Saturday in-lieu (b) |
| `USFED` | [Exec. Order No. 11582](https://www.archives.gov/federal-register/codification/executive-order/11582.html) § 3(a) | Sunday → following workday in-lieu |
| `USFED` | Pub. L. 90-363 (Uniform Monday Holiday Act) | Monday forms from 1971-01-01 |
| `USFED` | Pub. L. 98-144 | MLK Day (first observance 1986) |
| `USFED` | Pub. L. 94-97 | Veterans Day back to Nov 11 (eff. 1978) |
| `USFED` | Pub. L. 117-17 | Juneteenth (signed 2021-06-17) |
| `NYSE` | [NYSE Rule 7.2](https://www.nyse.com/markets/hours-calendars) (Holidays) | Exchange holidays (incl. Good Friday; not Columbus / Veterans Day); Saturday → Friday and Sunday → Monday, except when the Friday ends an accounting period (Saturday New Year's Day not observed) |
| `NYSE` | [NYSE, History of New York Stock Exchange Holidays](https://web.archive.org/web/20111110074209/http://www.nyse.com/pdfs/closings.pdf) | Lincoln's Birthday, Columbus Day, Armistice Day to 1953; Election Day every year through 1968, presidential years 1972–1980; Sunday → Monday; Saturday → Friday from the Board's 1959-07-03 policy (yearly exception only until 1969); MLK Day from 1998; Juneteenth from 2022; Monday holidays from 1971 |
| `NYSE` | [NYSE Special Closings, 1885–date](https://web.archive.org/web/20111110074209/http://www.nyse.com/pdfs/closings.pdf), NYSE / ICE notices | Closures, early closes and late opens as notices with `:issued` / `:published` in `data/exchanges/calendars/NYSE.sexp` (1954–1969 one-off closings, 1968 paperwork-crisis Wednesdays, mourning days, weather, 2001-09-11–14, 2012 Sandy, 2025-01-09 …). Modeled from 1953 (before: `calendar-out-of-range`); gold 1953–1969 from the NYSE record, 1970–2030 vs `exchange_calendars` (`data/tests/xnys-gold.sexp`) |
| `GBLO` | [Banking and Financial Dealings Act 1971](https://www.legislation.gov.uk/ukpga/1971/80) s.1 & Sch.1 | Statutory bank holidays + proclamation power |
| `GBLO` | [Bank Holidays Act 1871](https://en.wikipedia.org/wiki/Bank_Holidays_Act_1871) | England & Wales: Easter Mon, Whit Mon, first Mon Aug, Boxing Day (research window from 1900); Whit/Aug replaced experimentally 1965, permanently BFDA 1971 |
| `GBLO` | [gov.uk/bank-holidays](https://www.gov.uk/bank-holidays) | Published proclamation substitute dates |
| `GBLO` | Special Royal Proclamations (s.1(2)–(3)) | Extras + relocated BH in `data/gb/proclamations.sexp` (VE 1995/2020, Jubilees 2002/2012/2022, Wedding 2011, State Funeral 2022-09-19, Coronation 2023), each citing its London Gazette notice. `find-calendar "GB"` / `"GBLO"` and `(uk-bank-holidays-calendar)` apply every year; `:year N` only that year |
| `TARGET` | ECB Governing Council decisions: [31 Mar 1999](https://www.ecb.europa.eu/press/pr/date/1999/html/pr990331.en.html), [15 Jul 1999](https://www.ecb.europa.eu/press/pr/date/1999/html/pr990715_1.en.html), [25 May 2000](https://www.ecb.europa.eu/press/pr/date/2000/html/pr000525_2.en.html), [14 Dec 2000](https://www.ecb.europa.eu/press/pr/date/2000/html/pr001214_4.en.html) (long-term calendar) | Since 0.31.0 (#24): 1999 only 1 Jan and 25 Dec (Good Friday, Easter Monday, 1 May and 26 Dec from 2000), plus the additional closing days 31 Dec 1999 (Y2K) and 31 Dec 2001 (euro cash changeover) in `data/target/holidays.sexp`. No weekend in-lieu. Gold `target-holiday-gold` 1999–2040 (`python-holidays` XECB agrees) |
| `RU` | [ТК РФ ст. 112](http://www.consultant.ru/document/cons_doc_LAW_34683/) | Non-working holidays + automatic weekend transfer (ч. 2; 1–8 Jan exempt from 2013); a ч. 5 decree moving the day cancels the automatic transfer |
| `RU` | ФЗ от 29.12.2004 № 201-ФЗ | NY 1–5 Jan, Unity Day 4 Nov; drop 7 Nov & 12 Dec (from 2005) |
| `RU` | ФЗ от 23.04.2012 № 35-ФЗ | NY block adds 6 and 8 Jan; weekends on 1–8 Jan no longer transfer automatically (applied from 2013) |
| `RU` | Discretionary перенос acts (ПП / ФЗ) | Full corpus in `data/ru/transfers.sexp` (**1991–2027**; 2028+ provisional, `ru-provisional-year-p`); gaps 1998 & 2004 = no discretionary act (TK-only). 2000 = ФЗ-217 |
| `USSR` | КЗоТ СССР / Указы Президиума ВС | Late-Soviet non-working days (see starter-russian.lisp) |
| `JP` | [国民の祝日に関する法律](https://www8.cao.go.jp/chosei/shukujitsu/gaiyou.html) | 祝日 list; Art. 3(2) 振替 from **1973-04-12** (昭和48年法律第10号) + 振替 chain; Art. 3(3) 国民の休日 from 1985 (Saturday included). Checked against [内閣府 CSV](https://www8.cao.go.jp/chosei/shukujitsu/syukujitsu.csv) 1955–2027 |
| `JP` | 休日ニ関スル件（大正元年勅令19号 / 昭和2年勅令25号） | Imperial 祝祭日 1900–1948-07-19; day-precise 年号 (天長節 Meiji/Taisho/Showa, 先帝祭) |
| `JP` | 天皇の即位の日等を定める法律（平成30年法律第83号） | 2019-05-01 即位・10-22 即位礼; sandwich GW |
| `JP` | 皇室儀礼 (one-off) | 1959-04-10 結婚の儀; 1989-02-24 大喪の礼; 1990-11-12 即位礼; 1993-06-09 結婚の儀 |
| `JP` | 五輪特別措置法 | 2020–2021 moves: 海の日 / スポーツの日 / 山の日 |
| `JP` | 春分日/秋分日 | Astronomical equinox civil date at Tokyo (`+tokyo+`) |
| `CN` | 《全国年节及纪念日放假办法》 第二条: [1999 (令第270号)](https://xzfg.moj.gov.cn/front/law/detail?LawID=740), [令第513号](https://www.gov.cn/flfg/2007-12/16/content_835526.htm) (2008-01-01), [令第644号](https://www.gov.cn/flfg/2013-12/11/content_2546268.htm) (2014-01-01), [令第795号](https://www.gov.cn/zhengce/content/202411/content_6986380.htm) (2025-01-01) | Since 0.24.0 (#26), the statutory days of each era as rules: 春节 初一–初三 (to 2007, 2014–2024), 除夕–初二 (2008–2013), 除夕–初三 (from 2025); 劳动节 5/1–3 (2000–2007), 5/1 (2008–2024), 5/1–2 (from 2025); 清明 端午 中秋 from 2008; 国庆 10/1–3. Lunar dates at Beijing. |
| `CN` | Yearly 国务院办公厅 notices (国办发明电; 国发明电〔2015〕1号), [www.gov.cn](https://www.gov.cn/zhengce/zhengceku/202611/content_7085102.htm) | `data/cn/transfers.sexp` (**2000–2027**): each notice's window days that are no statutory day (named `（补休）`, `（调休）`, `（休息日）`), its 上班 days, and the amendments (2003 五一, 2015 纪念日, 〔2019〕3号, 〔2020〕1号). 2007–2027 `:confidence :primary` (gov.cn texts). **2000–2006 `:confidence :secondary`, lower confidence**: Xinhua dispatches and republications, zh.wikisource transcriptions; every such day's authority carries 低可信度. Later years provisional (`cn-provisional-year-p`, statute days only). `(china-holidays-calendar :year N)` |
| `ID` | SKB 3 Menteri tentang Hari Libur Nasional dan Cuti Bersama ([JDIH Kemnaker](https://jdih.kemnaker.go.id/peraturan/detail/3089), [Kemenko PMK](https://www.kemenkopmk.go.id/index.php/node/6444)); Keppres 19/2002, 24/2013, 24/2016, 8/2024; election-day Keppres | Since 0.21.0 (#41), hari libur nasional only. Fixed and Easter days are rules (Kenaikan, Kebangkitan from 2024, Hari Buruh from 2014, Pancasila from 2017); the moveable days of each SKB 2005–2027 with its amendments (Imlek, Isra Mikraj, Nyepi, Waisak, the Islamic days, election days) are in `data/id/skb.sexp`, which also holds the **cuti bersama**: collective leave, binding on ASN by Keppres and not on private employers, so not in `"ID"`; `(indonesia-holidays-calendar :cuti-bersama t)` adds them. Years outside 2005–2027 estimate the moveable days (`id-provisional-year-p` from 2028); no primary 2000–2004 list was found. |
| `KR` | [관공서의 공휴일에 관한 규정](https://www.law.go.kr/법령/관공서의공휴일에관한규정) (대통령령 제15939호, 제18893호, 제19674호, 제24273호, 제24828호, 제28394호, 제31930호, 제33448호, 제36290호); [공직선거법](https://ko.wikisource.org/wiki/공직선거법_(대한민국)) 제34조; KASI 음양력 | Since 0.20.0 (#39), the 관공서 공휴일 of each era: 1월 1일 (1월 2일 to 1998, 1월 3일 to 1990), 민속의 날 1985–1988 then 설날 전날·당일·다음 날 from 1989, 식목일 to 2005, 부처님오신날 (석가탄신일) from 1975, 노동절 from 2026-05-01, 제헌절 to 2007 and again from 2026-05-11, 추석 (다음 날 from 1986, 전날 from 1989), 국군의 날 1976–1990, 한글날 to 1990 and from 2013. 제3조 대체공휴일 (`kr-daeche-gonghyuil-pass`, a calendar `:observance-pass`): 설날·추석·어린이날 from 2013-11-05; 국경일 from 2021-08-04 (with the Saturday rule ③); 부처님오신날·기독탄신일 from 2023-05-04; 노동절 from 2026; one day per coinciding pair (2025-05-05 → 05-06). 제10의2호 election days from 공직선거법 제34조 (`kr-election-days`, with ②: 2018-06-13, 2022-03-09, 2030-06-12). `data/kr/temporary-holidays.sexp`: 임시공휴일 by 국무회의 (and the 2000–2006 election days, designated one by one before 제10의2호; the 2017 and 2025 궐위선거). Years after the last 월력요항 (2027) are provisional (`kr-provisional-year-p`): no 임시공휴일 is known yet. 근로자의 날 before 2026 is a paid day off for private employees (its own law), not a 관공서 공휴일. Gold: `data/tests/kr-holiday-gold.sexp`, checked against the KASI 달력자료 2021–2028; `country-calendar "KR"` defers to the starter. `(south-korea-holidays-calendar :year N)` |
| `IN` | DoPT Office Memorandum "Holidays to be observed in Central Government Offices during the year …" (yearly, F. No. 12/x-JCA; [dopt.gov.in](https://dopt.gov.in/), [documents.doptcirculars.nic.in](https://documents.doptcirculars.nic.in/), persmin.gov.in on Wayback, Department of Posts copies on [utilities.cept.gov.in](https://utilities.cept.gov.in/dop/pdfbind.ashx?id=15435)); the separate DoPT O.M.s declaring 14 April a holiday, moving an Islamic holiday after the moon is sighted, or closing the Delhi offices | Since 0.26.0 (#42), the gazetted holidays of the administrative offices of the Central Government located at Delhi/New Delhi: Annexure-I of each O.M. (14 compulsory holidays plus the 3 DoPT selects from the 12 optional ones; no substitute for a day on a weekly off, para 3.2), as printed, with the later O.M.s applied. `data/in/dopt-holidays.sexp` holds every O.M. found: the annual lists of 2002–2004 and 2007–2027, and the later O.M.s (14 April in 2000, 2003, 2005, 2006, 2008–2012 and 2014–2026; Muharram 2013, Id-ul-Fitr, Id-ul-Zuha and Id-e-Milad 2016, Muharram 2021 moved; the 14.08.2018 Id-ul-Zuha move withdrawn on 20.08.2018; 2010-10-14 Commonwealth Games and 2023-09-08 G-20 closures; restricted-list corrections 2004, 2011, 2014, 2015). The O.M. dates win over the tabular Islamic calendar. Fixed days and Good Friday are rules. Years with no annual O.M. (2000, 2001, 2005, 2006; `in-estimated-year-p`) and years after 2027 (`in-provisional-year-p`) have tabular estimates of the four Islamic holidays and no Hindu, Sikh, Jain or Buddhist day. Annexure-II (restricted holidays, two per employee, not office closures) is `(india-holidays-calendar :restricted t)`. Left out: offices outside Delhi (State coordination committees, para 3.1), poll-day closures under the Representation of the People Act s. 135B (per constituency), the half-day closing of 22 January 2024, and banks (Negotiable Instruments Act, RBI). `(india-holidays-calendar :year N)` |
| `BD` | Ministry of Public Administration (জনপ্রশাসন মন্ত্রণালয়) yearly প্রজ্ঞাপন of the holiday list with its amendments and Eid notices ([mopa.gov.bd](https://mopa.gov.bd/), archive from 2014); Cabinet Division প্রজ্ঞাপন of 2 Jul 2025 (5 August) and circular of 16 Oct 2024 (national days not observed); MoPA memo of 13 Aug 2024 (15 August 2024 cancelled) and of 7 Oct 2026 (7 November); weekend: Cabinet decisions of 5 Nov 2001 and 5 Sep 2005 | Since 0.27.0 (#47), public holidays of government offices: general (সাধারণ ছুটি) and executive-order (নির্বাহী আদেশে ছুটি) days. Fixed days are rules by era: 21 Feb, 26 Mar, 14 Apr, 1 May, 16 Dec, 25 Dec; 17 March 1997–2001 and 2010–2024 (Cabinet 23 Nov 2009; start year 1997 from secondary sources); 15 August 1996–2001 and 2008–2023 (High Court 27 Jul 2008); 7 November 2002–2007 and from 2026; 5 August from 2025. `data/bd/holidays.sexp` holds every list day at its final date (Islamic, Hindu and Buddhist days, executive-order Eid blocks, election days, the 5–7 Aug 2024 and 31 Dec 2025 days), the cancelled rule days (`:suppressed`) and the working Saturdays (`:working`): 2013–2027 `:primary`; 2002–2008 and 2010–2012 `:secondary` (the bank-holiday lists Bangladesh Bank circulated, which then matched the government list, with the general/executive split inferred), checked by their own test. 2000, 2001 and 2009 have no list. Optional holidays and the hill-district Chaitra Sankranti are left out. Weekend: Friday–Saturday from June 1997, Friday only from 2001-11-10 (with a Thursday half day, not modelled), Friday–Saturday from 2005-09-09. Years with no list (`bd-estimated-year-p`; provisional from 2028) have tabular Eid-ul-Fitr, Eid-ul-Adha, Eid-e-Milad and Jumatul Bida only. `(bangladesh-holidays-calendar :year N)` |
| `PK` | Cabinet Division yearly circular of public holidays (No. 10-1/YYYY-Min-II) and the notifications fixing the Eid, Ashura and Milad days after the Ruet-e-Hilal sighting ([cabinet.gov.pk](https://cabinet.gov.pk/)); Ministry of Interior circulars before 2022, read through the State Bank of Pakistan closure circulars and PID releases; Cabinet Division circular No. 10/01/2022-Min-II of 8 Nov 2022 (Iqbal Day); ECP Notification No. F.2(1)/2024-Cord-Vol.III (8 Feb 2024) | Since 0.27.0 (#47), federal public holidays. Fixed days are rules by era: 5 Feb from 1990, 23 Mar, 1 May, 14 Aug, 25 Dec; Iqbal Day to 2014 and from 2022 (the 2015 day was cancelled by the Ministry of Interior circular of 4 Nov 2015); Youm-e-Takbeer from 2025 (2024 by press release). `data/pk/holidays.sexp` holds the declared Eid-ul-Fitr and Eid-ul-Azha blocks, Ashura (9–10 Muharram), Eid Milad-un-Nabi and one-off days (elections 2008, 2018, 2024; the Benazir Bhutto mourning days 2007 and 2008; 2012-09-21): 2022–2026 `:primary`; 2004–2021 `:secondary`. Optional, minorities' and bank holidays, days for one city or for six-day-week offices only and the half-day of 2011-03-30 are left out. Weekend eras: Friday to 1997, Sunday, Saturday–Sunday 2010-04-24 to 2010-11-26, Sunday, Saturday–Sunday from 2011-10-15 (news and SBP sources); the 2026 temporary four-day week is not modelled. Years with no circular (`pk-estimated-year-p`; provisional from 2027) have tabular three-day Eids, two Ashura days and Milad. `(pakistan-holidays-calendar :year N)` |
| `EG` | PM decree 1193/2018 (Official Gazette 26 bis, 2 Jul 2018) and before it PM 454/1987, 2052/2002 (7 January), 387/2009 and 1355/2011 (25 January); PM 1249/2020 (moves); the yearly PM decrees on the Eid blocks, Sham el-Nessim and the moves ([manshurat.org](https://manshurat.org/) gazette scans, [cabinet.gov.eg](https://www.cabinet.gov.eg/) releases) | Since 0.28.0 (#44), official holidays of the government. Fixed days are rules by era (7 January from 2003, 25 January from 2010, 30 June from 2015, 25 April, 1 May, 23 July, 6 October) with Sham el-Nessim, the Monday after Orthodox Easter. `data/eg/holidays.sexp` holds each year's Eid blocks with their extension days, the Hijri New Year and Mawlid dates, and the moves to a Thursday or Sunday (`:suppressed` the original day): 2017–2026 `:primary`, 2014–2016 `:secondary` (youm7 reports of the Cabinet decisions). Election and opening-day closures are left out. Years with no list (`mena-estimated-year-p`; provisional from 2027) have tabular Eid blocks (eve + 3 days, Arafah + 4 days), Hijri New Year and Mawlid. `(egypt-holidays-calendar :year N)` |
| `DZ` | Loi 63-278 du 26 juillet 1963 (JORADP 53), Ord. 66-153 (19 June), Ord. 68-419 (Aïd el-Adha 2 days), Loi 05-06 (19 June dropped), Loi 18-12 (Yennayer), Loi 23-10 (JORADP 43 of 27 Jun 2023: each Eid 3 days), all read on [joradp.dz](https://www.joradp.dz/); APS notices of the Ministry of Religious Affairs | Since 0.28.0 (#44), the fêtes légales: 1 Jan, 12 Jan from 2018, 1 May, 19 June to 2004, 5 Jul, 1 Nov, Awal Moharram, Achoura, Mawlid, Aïd el-Fitr 2 days (3 from 2024), Aïd el-Adha 2 days (3 from 2023). No Christian day is a fête légale for all: Easter Monday and the others are for Christian staff only (art. 3). `data/dz/holidays.sexp`: the declared Hijri days of 2021–2026 `:primary` (2025 Awal Moharram from ICOP) and of 2009, 2011, 2012 and 2016–2020 `:secondary` (ICOP's record of the official month start). `(algeria-holidays-calendar :year N)` |
| `MA` | Décret 2-77-169 (1977) as amended by 2-00-166 (Fête du Trône 30 July, Fête de la Jeunesse 21 August), 2-23-688 (BO 7256 of 14 Dec 2023: 14 January) and 2-25-1140 (BO 7480 of 5 Feb 2026: 31 October); the public-sector table of [mmsp.gov.ma](https://www.mmsp.gov.ma/); Habous ministry moon-sighting communiqués | Since 0.28.0 (#44), jours fériés of the public administrations; Aïd al-Fitr, Aïd al-Adha and Mawlid 2 days each, 1 Muharram 1 day. `data/ma/holidays.sexp` holds the declared Hijri days of 2003–2026, all `:secondary`: the Habous communiqués as the press reported them (habous.gov.ma, MAP and the Bulletin officiel were unreachable), cross-checked with ICOP. `(morocco-holidays-calendar :year N)` |
| `IQ` | Law 110/1972 as amended (Order 18/2005, Order 25/2005); [Official Holidays Law No. 12 of 2024](https://www.moj.gov.iq/upload/pdf/4777_453.pdf) (الوقائع العراقية 4777, 27 May 2024); Council of Ministers decision of 1 Sep 2020 (3 October); PM declaration of 9 Dec 2017 (10 December); the yearly decisions of the General Secretariat ([cabinet.iq](https://cabinet.iq/), INA) | Since 0.28.0 (#44), federal official holidays: 1 Jan, 6 Jan, 21 Mar, 1 May; 14 July to 2023 (not in Law 12/2024); 16 March from 2025; 3 October from 2020; 10 December from 2017; Eid al-Ghadir from 2024. `data/iq/holidays.sexp` holds each year's declared Islamic days and Eid extensions, 2019–2026 `:primary`. Kurdistan Region days, community-only days and ad hoc closures (weather, Arbaeen, mourning, elections) are left out. `(iraq-holidays-calendar :year N)` |
| `KW` | Law 6/2010 art. 68 (the 13 official holidays); Council of Ministers decision 252/2008 (30 Ramadan); the yearly Council of Ministers / Civil Service Commission decisions (KUNA, Central Bank of Kuwait holiday notices) | Since 0.28.0 (#44), government-sector official holidays; 1 May is not one. Fixed: 1 Jan, 25 and 26 Feb. `data/kw/holidays.sexp` holds the declared Isra wal Mi'raj, Eid al-Fitr (3 days), Arafah, Eid al-Adha (3 days), Hijri New Year and Mawlid days with the rest, bridge and compensation days: 2020–2026 `:primary`, 2011–2019 `:secondary` (timeanddate and KUNA). `(kuwait-holidays-calendar :year N)` |
| `OM` | Royal Decrees [76/96](https://qanoon.om/p/1996/rd1996076/), [56/2020](https://qanoon.om/p/2020/rd2020056/), [88/2022](https://qanoon.om/p/2022/rd2022088/) and [15/2025](https://qanoon.om/p/2025/rd2025015/) (Official Gazette 584, 1339, 1471, 1581); the Ministry of Labour announcements (ONA) | Since 0.28.0 (#44): Renaissance Day (23 July) to 2019, granted yearly by the Diwan; National Day 18–19 November to 2024 and 20–21 November from 2025 (RD 15/2025, not 88/2022), though moved by announcement every year checked; Accession Day 11 January from 2023. `data/om/holidays.sexp` holds the announced days 2020–2026 (`:primary`) with the moves and weekend compensation days. `(oman-holidays-calendar :year N)` |
| `IR` | Official holidays act of 1359 as amended (1378: 3 Jumada II; 1390: 2 Shawwal; Law on Permanent Provisions of the Development Plans art. 37(h): 8 Rabi' al-awwal); the yearly holiday lists of the Calendar Center, Institute of Geophysics, University of Tehran (calendar.ut.ac.ir, Wayback copies) and its 1405 calendar on time.ir | Since 0.28.0 (#44): the Solar Hijri days (1–4, 12 and 13 Farvardin, 14 and 15 Khordad, 22 Bahman, 29 Esfand) are rules on datetime-protocol's astronomical Persian calendar (≥ 0.3.0; 1 Farvardin checked against the Calendar Center leap table 1206–1498); `data/ir/holidays.sexp` holds the lunar days of each official list 2000–2026 (the 1381 correction after moon sighting included) and the Council of Ministers closures of 2026, `:primary`. 30 Esfand of a leap year is not on the lists and is left out. Years after 2026 have tabular estimates of the lunar days. `(iran-holidays-calendar :year N)` |
| `AF` | — | Since 0.28.0 (#44 item 9), Nowruz (1 Hamal, on the astronomical Solar Hijri calendar) is a holiday to 2021, before the August 2021 suspension. The rest of the starter is not reviewed (follow-up). |
| `KZ` | Decree 2534 of 18 Oct 1995 «О праздничных днях»; [Law 267 of 13 Dec 2001 «О праздниках в Республике Казахстан»](https://adilet.zan.kz/rus/docs/Z010000267_) as amended by laws 47-IV (2008), 152-IV (2009), 509-IV (2011), 43-V (2012), 143-VII (2022) and 306-VIII (2026); Law 109 of 30 Dec 2005 and the Labour Codes 2007 (art. 96) and 2015 (art. 84 p. 5); every Government decree and (from 2023–2024) Ministry of Labour order «О переносе дней отдыха» 2000–2025, read on adilet.zan.kz (Wayback copies); egov.kz for the Kurban ait dates | Since 0.29.0 (#43 item 4), holidays and days off. Ораза айт is no holiday in any year. Fixed days are rules by era: 1–2 Jan, 8 Mar, 22 Mar (21–23 from 2010), 1 May, 9 May, 7 May from 2013, 6 July from 2008, 30 August to 2025, 15 March from 2027, 25 October 1995–2008 and from 2022, 1 December 2012–2021, 16 December and 16–17 December 2001–2021; each with the law 267 art. 5 carry-over to the next working day from 14 Dec 2001 (policy `:kz-holidays-law-art-5`). 7 January and the first day of Kurban ait are выходные дни from 2006 with no carry-over. `data/kz/holidays.sexp` holds every day of 2000–2026 at its final date: the Kurban ait dates (2006–2018 `:secondary`, from python-holidays' confirmed table; 2019–2026 egov.kz), the transferred days off and the working days, with `:issued` / `:published`; its statutes are `yearly-list-statute-eras` (from `data/<cc>/statutes.sexp`). 2027 onward: tabular Kurban ait. `(kazakhstan-holidays-calendar :year N)` |
| `SN` | [Loi 74-52 du 4 novembre 1974](https://web.archive.org/web/20250608105243/https://www.dri.gouv.sn/sites/default/files/an-documents/LOI%20N1974%2052%20DU%204%20NOVEMBRE%201974.pdf) relative à la fête nationale et aux fêtes légales, loi 83-54 (Tamxarit), [loi 2013-06 du 11 décembre 2013](https://web.archive.org/web/20250604215148/https://natlex.ilo.org/dyn/natlex2/natlex2/files/download/97261/SEN-97261.pdf) (Grand Magal de Touba); décret 2018-1942; Conseil des ministres of 22 Dec 2022 | Since 0.29.0 (#43 item 3), the fêtes légales: 1 Jan, 4 Apr, 1 May, Easter Monday, Ascension, Whit Monday, 15 Aug, 1 Nov, 25 Dec, Tamxarit, Maouloud, Korité and Tabaski (the Monday after a Sunday Korité or Tabaski, policy `:sn-loi-74-52-art-2`), and the Grand Magal de Touba on **18 Safar** from loi 2013-06 (no Monday after a Sunday Magal). `data/sn/holidays.sexp` holds the Magal date the Khalife général des mourides fixed (2012 one-off, 2015, 2017–2026; 2025–2026 `:primary` from Le Soleil, the rest `:secondary`) and the one-off days of 29 Oct 2018 and 26 Dec 2022; each block `:covers` only the Magal. Tamxarit, Maouloud, Korité and Tabaski are tabular estimates in every year (their declared dates are not transcribed). `(senegal-holidays-calendar :year N)` |
| `ZA` | [Public Holidays Act 36 of 1994](https://www.gov.za/sites/default/files/gcis_document/201409/act36of1994.pdf) (GG 16136, in force 1 Jan 1995) and Act 48 of 1995 (s. 2A); the President's s. 2A proclamations in the Government Gazette; the gov.za yearly lists | Since 0.30.0 (#45 item 5): Schedule 1 with s. 2(1), the Monday after a Sunday holiday and no further day when that Monday is taken (policy `:za-public-holidays-act-s-2-1`); `data/za/holidays.sexp` holds every s. 2A day 2000–2027 with its proclamation and Gazette number (Y2K, elections, 2008-05-02, 27 Dec 2011/2016/2022, 2023-12-15, 2026-11-04), `:primary`. `(south-africa-holidays-calendar :year N)` |
| `KE` | Public Holidays Act (Cap. 110) as amended (Act 2 of 1984 s. 4, Act 9 of 1990, Act 18 of 2018, Act 20 of 2020, Act 3 of 2024); Constitution 2010 art. 9; Kenya Gazette notices (gazettes.africa copies) | Since 0.30.0 (#45 items 5–6): Part I by era (Moi Day 1990–2009 and 2018–2020, Utamaduni Day 2021–2023, Mazingira Day from 2024, Mashujaa Day from 2010) with s. 4 from 18 May 1984 (`:ke-cap-110-s-4`); `data/ke/holidays.sexp` holds the gazetted Idd-ul-Fitr dates, Idd-ul-Azha in the years it was gazetted for everyone (none in 2013–2015, 2017), election, swearing-in and one-off days: 2005, 2007, 2009, 2010, 2012–2025 `:primary`, 2000–2004, 2006, 2008, 2011, 2026 `:secondary`. `(kenya-holidays-calendar :year N)` |
| `NG` | Public Holidays Act (Decree 3 of 1979 as amended; Democracy Day 2000 and 2019); the Federal Ministry of Interior's yearly declarations (interior.gov.ng) | Since 0.30.0 (#45 items 4–5): no statutory in-lieu (s. 5(b)), so every next-working-day declaration is a row; Democracy Day 29 May 2000–2019, 12 June from 2019. `data/ng/holidays.sexp`: 2016–2026 `:primary`, 2015 `:secondary`; 2010–2014 are estimated (the Eid declarations were not found). `(nigeria-holidays-calendar :year N)` |
| `ZW` | Public Holidays and Prohibition of Business Act [Ch. 10:21], Act 17 of 2001, SI 143/2017, SI 148/2026; the Minister's yearly General Notices and SIs (Veritas, gazettes.africa) | Since 0.30.0 (#45 items 2, 5): Heroes' Day the second Monday of August and Defence Forces Day the Tuesday; s. 2(1) (`:zw-cap-10-21-s-2-1`); Youth Day 21 Feb from 2018, Munhumutapa Day 15 Sep from 2026. `data/zw/holidays.sexp`: 2004–2006, 2009, 2010, 2013–2027 `:primary`, 2008 and 2012 `:secondary`. `(zimbabwe-holidays-calendar :year N)` |
| `ZM` | Public Holidays Act (Cap. 272) as amended (Acts 12/1983, 23/1987), SIs 33/2007, 78/2015, 72/2021, 73/2026, Constitution art. 56; the Cabinet Office notices and SIs (ZambiaLII) | Since 0.30.0 (#45 item 5): s. 2(2) (`:zm-cap-272-s-2-2`); Women's Day from 2008, Prayer Day 2016–2025, Kenneth Kaunda Day from 2022, 29 December from 2026, Holy Saturday and Easter Sunday, general election day. `data/zm/holidays.sexp`: 2013–2025 `:primary`, 2026 `:secondary`. Whether NAB 76/2026 (deleting s. 2(2)) was enacted is open. `(zambia-holidays-calendar :year N)` |
| `MW` | [Public Holidays Act (Cap. 18:05)](https://malawilii.org/akn/mw/act/1967/11/eng@2014-12-31) and GN 41/2007; Government statements on Eid and one-off days (news reports) | Since 0.30.0 (#45 item 3): Kamuzu Day 14 May, Mother's Day 15 October, Boxing Day, Easter Saturday; s. 4 (`:mw-cap-18-05-s-4`): a weekend holiday moves to the next free weekday. No Eid al-Adha. `data/mw/holidays.sexp`: 2013, 2016, 2017, 2019, 2020, 2023, 2024, 2026, all `:secondary`. `(malawi-holidays-calendar :year N)` |
| `MG` | The yearly décrets fixant la liste des jours fériés, chômés et payés (CNLEGIS) and the additional decrees; Code du travail (Loi 2003-044 art. 81, Loi 2024-014 art. 115) | Since 0.30.0 (#45 item 7): 1 Jan, 8 Mar (for women only from 2007), 29 Mar, Easter Sunday and Monday, 1 May, Ascension, Pentecost Sunday and Monday, 26 Jun, 15 Aug, 1 Nov, 25 Dec, 11 Dec 2010–2014, 14 Oct 2013; Eid al-Fitr and Eid al-Adha from 2013 (for Muslims only 2013, 2014, 2016–2018, kept); no 25 May; no Sunday rule. `data/mg/holidays.sexp`: 2006, 2007, 2009, 2011–2022, 2024–2026 `:primary`, 2001, 2004, 2005, 2010, 2023 `:secondary`; a year whose list dates no Eid `:covers` only the dated one. `(madagascar-holidays-calendar :year N)` |
| `ET` | — | Since 0.30.0 (#45 item 1): Timkat (11 Ter), Enkutatash (1 Meskerem) and Meskel (17 Meskerem) on datetime-protocol's Ethiopian calendar (≥ 0.4.0): Enkutatash and Meskel are 12 and 28 September in the Gregorian year before a leap year (2023, 2027), Timkat 20 January in a leap year. The rest of the starter is not reviewed. |
| `NP` | MoHA Nepal Gazette | Dashain/Tihar block in `data/np/gazette-holidays.sexp` (**2020–2026**). `(nepal-holidays-calendar :year N)` |
| `LK` | Gazette / MOE circulars | Poya/Vesak/Deepavali in `data/lk/poya-days.sexp` (corpus 2000–2040). `(sri-lanka-holidays-calendar :year N)` |
| `KH` | Royal government gazette | Buddhist holidays in `data/kh/gazette-holidays.sexp` (**2020–2026**). `(cambodia-holidays-calendar :year N)` |
| `SG` | [Holidays Act 1998](https://sso.agc.gov.sg/Act/HA1998) ss. 4–5 and the Schedule; MOM yearly press releases 2000–2027 ([mom.gov.sg](https://www.mom.gov.sg/newsroom/press-releases/2026/0618-public-holidays-for-2027), web.archive.org copies to 2019; 2000–2007 from the [old MOM press room](https://web.archive.org/web/20071020124933/http://www.mom.gov.sg/publish/momportal/en/press_room/press_releases/1999/19990520-SingaporePublicHolidays.html), #154) | Since 0.51.0 (#128): the Schedule days with s. 4(2) (`:sg-holidays-act-s-4-2`): a Schedule day on a Sunday gives the next day that is not a holiday (CNY day 1 on a Sunday → the Tuesday). `data/sg/holidays.sexp` holds every MOM list 2000–2027 with the releases that moved or confirmed a date (Deepavali 2002, 2003, 2006, 2007, 2008, 2009, 2013, 2014; Hari Raya 2022; Vesak 2023), Polling Days (2001, 2006, 2011, 2015, 2020, 2023, 2025) and SG50; 2000 has two Hari Raya Puasa days and 2006 two Hari Raya Haji days. 2028 on are estimates: lunar 1/1 and 4/15 (they match every list), tabular Islamic dates, the MY Deepavali estimate. The earlier corpus extract had no s. 4(2) days and its Islamic dates from tabular arithmetic, a day off in many years. `(singapore-holidays-calendar :year N)` |
| `VN` | [BLLĐ 1994 Điều 73](https://caselaw.vn/van-ban-phap-luat/116183-bo-luat-lao-dong-1994), Luật 84/2007/QH11, [BLLĐ 2012 Điều 115](https://moit.gov.vn/upload/2005517/20210623/_CB99Ad01.pdf), [BLLĐ 2019 Điều 111-112](https://vanban.chinhphu.vn/?pageid=27160&docid=198540), [NQ 28/2026/QH16](https://image.sggp.org.vn/Uploaded/2026/evesfnbfjpy/2026_05_06/nq28-phat-trien-van-hoa-7155.pdf), the 2026 amending law (27/7, from 2027-03-01); yearly VPCP / Bộ LĐTBXH / Bộ Nội vụ notices | Since 0.23.0 (#40), days off of government offices (Saturday and Sunday weekly rest, QĐ 188/1999/QĐ-TTg). Tết four days to 2013, five from 2014; Giỗ Tổ from 2007; Quốc khánh 2/9 plus one adjacent day from 2021; 24/11 from 2026; 27/7 from 2027. Nghỉ bù is a rule (`vn-nghi-bu-pass`). `data/vn/notices.sexp` (**2000–2027**) holds each notice's Tết and Quốc khánh placement, hoán đổi days and làm bù Saturdays (working days). Later years are provisional (`vn-provisional-year-p`). `(vietnam-holidays-calendar :year N)` |
| `PH` | [EO 292](https://lawphil.net/executive/execord/eo1987/eo_292_1987.html) Book I s. 26 as amended by RA 9177, [RA 9256](https://lawphil.net/statutes/repacts/ra2004/ra_9256_2004.html), [RA 9492](https://lawphil.net/statutes/repacts/ra2007/ra_9492_2007.html), [RA 9849](https://lawphil.net/statutes/repacts/ra2009/ra_9849_2009.html), RA 10966; yearly proclamations ([lawphil](https://lawphil.net/executive/proc/proc2026/proc2026.html)) | Since 0.21.0 (#41), regular holidays and nationwide special (non-working) days. Statutory days are rules (National Heroes Day last Sunday of August to 2006, last Monday from 2007; Ninoy Aquino Day from 2004; 8 December from 2018); `data/ph/proclamations.sexp` (**2000–2027**) holds each year's proclaimed extra days, Eid'l Fitr / Adha, ad-hoc nationwide days and the statutory dates not kept (`:suppressed`: RA 9492 Monday moves, 2003 working days, Ninoy Aquino Day 2024 on 23 August). EDSA is a holiday only in the years a proclamation made it one; a special working day is not a holiday. Eid days from 2027 are tabular estimates (`ph-provisional-year-p`). `(philippines-holidays-calendar :year N)` |
| `HK` | [General Holidays Ordinance (Cap. 149)](https://www.elegislation.gov.hk/hk/cap149) Schedule (35 of 1998, 23 of 2011) and s. 6(2); HKO lunar tables | Since 0.21.0 (#41), the 17 general holidays with their Sunday substitutes: Lunar New Year Sunday → the day preceding (to 2011) or the fourth day (from 2012); day following Mid-Autumn on a Sunday → the festival (to 2011) or the second day following (from 2012); Christmas on a Sunday → second weekday after; s. 6(2) for two holidays on one day; one-off 1999-12-31 and 2015-09-03. |
| `TW` | [紀念日及節日實施條例](https://law.moj.gov.tw/LawClass/LawAll.aspx?pcode=D0020095) (2025-05-28); [紀念日及節日實施辦法](https://law.moj.gov.tw/LawClass/LawAll.aspx?pcode=D0020033); [公務人員週休二日實施辦法](https://law.moj.gov.tw/LawClass/LawAll.aspx?pcode=A0030127); DGPA 政府行政機關辦公日曆表 | Since 0.21.0 (#41), 行政機關放假日: 國父誕辰 and 行憲紀念日 to 2000; 兒童節 from 2011 with the 清明 rule from 2013; 補假 for 春節 from 2003 and every day off from 2015 (`tw-bujia-pass`); 孔子誕辰, 光復節, 行憲紀念日 from 2025-05-28, 小年夜 and 勞動節 from 2026. 調整放假 and 補行上班 (and the 2000 隔週休二日 working Saturdays) in `data/tw/adjustments.sexp` (**2000–2027**); later years are provisional (`tw-provisional-year-p`). `(taiwan-holidays-calendar :year N)` |
| `TH` | Government offices (วันหยุดราชการ): ประกาศสำนักนายกรัฐมนตรี เรื่อง กำหนดเวลาทำงานและวันหยุดราชการ; the Cabinet's yearly overview (ภาพรวมวันหยุดราชการประจำปี) and special days, from the resolutions and สลค. circulars ([soc.go.th](https://www.soc.go.th/), copies on [infocenter.oic.go.th](https://infocenter.oic.go.th/)); substitute rule: มติ ครม. 26 ธ.ค. 2538 (ว 274), [1 พ.ค. 2544 (ว 83)](https://www.soc.go.th/wp-content/uploads//slkupload/44v83.pdf), [3 ก.พ. 2547 (ว 38)](https://www.soc.go.th/wp-content/uploads/slkupload/47v38.pdf) | Since 0.25.0 (#40). Annual days are rules (Coronation Day 5 May to 2016 and 4 May from 2020, 3 June from 2019, 28 July and 13 October from 2017; Labour Day is not a government-office day). วันหยุดชดเชย is a rule by era (`*th-substitute-eras*`, `th-government-substitute-pass`): none before 26 Dec 1995; each weekend holiday gives the next working day under ว 274; from 1 July 2001 the holidays of one weekend give one day (ว 83: "ให้หยุดชดเชยได้ไม่เกิน ๑ วัน"); from 2004 the Cabinet may cancel or move one (ว 38). `data/th/government.sexp` (**2000–2026**): each year's special days and Royal Ploughing Day (`:holidays`) and the cancelled or moved rule days (`:suppressed`: Songkran 2020, 7 Dec 2020 moved to 11 Dec by ว 454/2563). 2019–2026 are `:primary`, except the Royal Ploughing Days of 2019, 2021, 2022, 2024 and 2026: the Royal Household's หมายกำหนดการ in the Royal Gazette was not reachable, so those five rows rest on news reports and carry `:confidence :secondary` (2020, 2023 and 2025 are in the Cabinet overviews); **2000–2018 are `:secondary`** (Cabinet releases mirrored by ryt9.com, news, and the rule where no document gives a substitute; some Royal Ploughing Days are missing), checked by their own test against `data/tests/th-secondary-holiday-gold.sexp` (`th-confidence`). Years after 2026 are provisional (`th-provisional-year-p`): annual days and substitutes, no Royal Ploughing Day. Regional days are left out. Buddhist days: see the Thai lunar row below. `(thailand-holidays-calendar :year N)` |
| `TH-BANK` | Bank of Thailand, วันหยุดตามประเพณีของสถาบันการเงิน ([bot.or.th](https://www.bot.or.th/th/financial-institutions-holiday.html); yearly ประกาศ ธปท. in the Royal Gazette) | Since 0.25.0 (#40), the financial-institution calendar, and the one Thai exchanges attach (XBKK). Annual days as for `TH` plus Labour Day and the mid-year closing day 1 July (to 2018, no substitute: BOT 2555 หมายเหตุ 3/); Khao Phansa to 2006, Asalha Bucha from 2007 (BOT 2550 หมายเหตุ); no Royal Ploughing Day. The substitute rule is the Cabinet's (BOT 2555 หมายเหตุ 1/ cites ว 38), except that Songkran gives one only when two of its days fall on a weekend (every BOT list 2000–2027; `th-bank-substitute-pass`). `data/th/bank.sexp` (**2000–2027**), cited from the BOT announcements in its FIPCS archive with their Royal Gazette dates: each list's special days, moved substitutes (31 Dec 2003 → 2 Jan 2004, 25 → 22 Oct 2021, 2 Jan 2024 → 29 Dec 2023) and the Bangkok-only rows of 2006 and 2026 as published, and cancelled days (Songkran 2020). Gold: `data/tests/th-bank-holiday-gold.sexp`, every BOT list 2000–2027; later years are provisional (`th-bank-provisional-year-p`). `(thailand-bank-holidays-calendar :year N)` |
| Thai lunar | J. C. Eade, ["Rules for interpolation in the Thai calendar"](https://thesiamsociety.org/wp-content/uploads/2000/03/JSS_088_0r_Eade_RulesForInterpolationInThaiCalendar.pdf), JSS 88 (2000); Saelee et al., [Chiang Mai J. Sci. 45(6) (2018)](https://web.archive.org/web/20251211231231id_/https://www.thaiscience.info/Journals/Article/CMJS/10990401.pdf); BOT 2555 หมายเหตุ 2/ | Makha Bucha 3/15 (4/15 in an athikamat year), Visakha Bucha 6/15 (7/15), Asalha Bucha 8/15 (8/8 15), Khao Phansa 1 waning of month 8: the Thai lunar calendar, never the Chinese one. 2000–2027: the dates the BOT and Cabinet lists print (`data/th/lunar.sexp`). Other years: `thai-lunar-year-type` — athikamat by the 19-year cycle of the listed years (the New Year tithi rule misses 2012), athikawan by Eade's Suriyayatra rule (kammacubala ≤ 207 a solar leap year; avoman below 126 / 137; an athikamat year passes its extra day on), with the bound strict because 2014 (avoman 137) was a normal year. The rule reproduces every listed date 2000–2027 and Eade's year types 1958–1978. **Provisional after 2027**: athikawan years cannot be read off the cycle, and `*thai-lunar-uncertain-years*` (2030–2032) are where the rule and other tables disagree (2031 has tithi 24, as 2012 had; the rule puts the athikawan in 2030, the myhora table python-holidays copies in 2032). `thai-buddhist-day`, `thai-lunar-rule-day` |
| `MY` | [Holidays Act 1951 (Act 369)](https://www.kabinet.gov.my/bkpp/pdf/akta_warta/1951_12_31_act369.pdf) First Schedule, ss. 3 and 8; JPM / BKPP Jadual Hari Kelepasan Am Persekutuan ([kabinet.gov.my](https://www.kabinet.gov.my/storage/2026/08/HKA_2027.pdf)) and the Warta Kerajaan tables | Since 0.22.0 (#40), federal public holidays (Peninsular Malaysia and the Federal Territories). Fixed days are rules (Labour Day from 1973, Malaysia Day from 2010); the listed dates of the moveable days 2008–2027 (CNY, Wesak, the Agong's birthday, Hari Raya Puasa, Hari Raya Haji, Awal Muharam, Maulidur Rasul, Deepavali) and the s. 8 additional days are in `data/my/holidays.sexp`; the s. 3 Sunday replacements are a rule (`my-cuti-ganti-pass`). State days are out of scope: 1 January, Thaipusam, Nuzul Al-Quran (an FT day from 2014, P.U.(B) 474/2013), Hari Raya Haji day 2, the Friday-weekend states. Years with no list estimate the moveable days (`my-estimated-year-p`; provisional from 2028). `(malaysia-holidays-calendar :year N)` |
| `CO` | [Ley 51/1983](https://www.funcionpublica.gov.co/eva/gestornormativo/norma.php?i=4954) art. 1 (Emiliani); [Ley 2578/2026](http://www.secretariasenado.gov.co/senado/basedoc/ley_2578_2026.html) art. 6 | Since 0.15.0 (#15): inciso 2 moves 6 Jan, 19 Mar, 29 Jun, 15 Aug, 12 Oct, 1 Nov, 11 Nov, Ascensión (Easter+43), Corpus Christi (+64) and Sagrado Corazón (+71) to the following Monday; 1 Jan, 1 May, 20 Jul, 7 Aug, 8 Dec, 25 Dec and Holy Thursday/Friday stay fixed. Chiquinquirá (9 Jul, Monday-moved) from 2026. Gold: `data/tests/co-holiday-gold.sexp` (statute-derived: Colombia publishes no machine-readable list), 0 differences 2000–2040. `country-calendar "CO"` defers to the starter (the corpus lists Easter Sunday). `data/co/transfers.sexp` is empty: the "puentes" it held had no legal basis |
| `CL` | [Ley 2.977](https://www.bcn.cl/leychile/navegar?idLey=2977), [Ley 19.668](https://www.bcn.cl/leychile/navegar?idLey=19668), [Ley 20.148](https://www.bcn.cl/leychile/navegar?idLey=20148), [Ley 20.215](https://www.bcn.cl/leychile/navegar?idLey=20215), [Ley 20.299](https://www.bcn.cl/leychile/navegar?idLey=20299), [Ley 20.983](https://www.bcn.cl/leychile/navegar?idLey=20983), [Ley 21.357](https://www.bcn.cl/leychile/navegar?idLey=21357) | Since 0.16.0 (#16) every recurring feriado legal is a rule: Sábado Santo; Corpus Christi 2000–2006 then Virgen del Carmen; Ley 19.668 moves of 29 Jun / 12 Oct (Tue–Thu → that Monday, Fri → next Monday); Ley 20.299 moves of 31 Oct; the winter-solstice day (civil date at UTC−4); the Ley 20.215 / 20.983 Fiestas Patrias days and 2 January; Unidad Nacional 2000–2001. `data/cl/transfers.sexp` holds only one-off laws (2002 and 2017 census, 2004, 2010, 2022). Gold: `data/tests/cl-holiday-gold.sexp`, checked against the official Gobierno Digital API 2013–2024 and feriados.cl 2026–2028; 0 differences 2000–2040. Out of scope: election days (Ley 18.700 art. 169, always on a weekend), the bank-only 31 December, regional days. `country-calendar "CL"` defers to the starter |
| `MX` | [Ley Federal del Trabajo](https://www.diputados.gob.mx/LeyesBiblio/pdf/LFT.pdf) art. 74; DOF 17-01-2006; [DOF 30-09-2024](https://gaceta.diputados.gob.mx/PDF/66/2024/sep/DOF30sep2024-Art74LeyFedTrabajo.pdf); Constitución art. 83 (DOF 10-02-2014) | Since 0.18.0 (#19), the días de descanso obligatorio. From 2006 the 5 Feb and 20 Nov days are the first and third Mondays; the 21 Mar day is the third Monday from 2007, since the 2006 decree's transitorio segundo kept 21 March 2006 for the Juárez bicentennial. Fr. VII inauguration day every six years: 1 December 2000–2018, 1 October from 2024. Not here: fr. IX election days (always a Sunday), CNBV bank-only days. Gold: `data/tests/mx-holiday-gold.sexp` (LFT text; no machine-readable list exists). The corpus `country-calendar "MX"` keeps its public+bank scope; its 2024/2030/2036 inauguration rows are corrected to 1 October |
| `BR` | [Lei 662/1949](https://www.planalto.gov.br/ccivil_03/leis/l0662.htm) art. 1 ([Lei 10.607/2002](https://www.planalto.gov.br/ccivil_03/leis/2002/l10607.htm)); [Lei 6.802/1980](https://www.planalto.gov.br/ccivil_03/leis/l6802.htm); [Lei 9.093/1995](https://www.planalto.gov.br/ccivil_03/leis/l9093.htm); [Lei 14.759/2023](https://www.planalto.gov.br/ccivil_03/_ato2023-2026/2023/lei/l14759.htm) | Since 0.18.0 (#19), feriados nacionais only: 1 Jan, Paixão de Cristo, 21 Apr, 1 May, 7 Sep, 12 Oct, 2 Nov, 15 Nov, 25 Dec, and 20 Nov from 2024. Corpus Christi, Carnaval, Quarta-feira de Cinzas, Dia do Servidor and the 24/31 Dec afternoons are federal **pontos facultativos** (optional days off for federal staff, Lei 662 art. 3), not holidays, and are not exposed as a rule set: they are a federal-staff schedule with half days, a Dia do Servidor the portaria moves each year, and yearly bridge days, so a data-driven calendar from the portarias is the follow-up (#79). Paixão de Cristo is a religious holiday under Lei 9.093 art. 2, but every federal portaria lists it as a feriado nacional. Election days (Código Eleitoral art. 380) are always on a Sunday. Gold: `data/tests/br-holiday-gold.sexp`, checked against 19 yearly federal portarias 2005–2026 (they class Paixão de Cristo as ponto facultativo in 2008, 2011 and 2012 only). The corpus `country-calendar "BR"` keeps Carnaval and Corpus Christi as bank days |
| `PE` | [DL 713](https://leyes.congreso.gob.pe/Documentos/DecretosLegislativos/00713.pdf) art. 6; [Ley 31381](https://leyes.congreso.gob.pe/Documentos/2021_2026/ADLP/Texto_Consolidado/31381-TXM.pdf), [31530](https://leyes.congreso.gob.pe/Documentos/2021_2026/ADLP/Texto_Consolidado/31530-TXM.pdf), [31822](https://leyes.congreso.gob.pe/Documentos/2021_2026/ADLP/Texto_Consolidado/31822-TXM.pdf), [31788](https://leyes.congreso.gob.pe/Documentos/2021_2026/ADLP/Texto_Consolidado/31788-TXM.pdf) | Since 0.18.0 (#19), the feriados of every worker, on their own dates (Ley 26331): Batalla de Ayacucho (9 Dec) and Junín (6 Aug) from 2022, Día de la Fuerza Aérea (23 Jul) from 2023, Batalla de Arica y Día de la Bandera (7 Jun) from 2024 (Ley 31788 was published on 15 June 2023). Not here: días no laborables by Decreto Supremo (public sector; private sector by agreement), Easter Sunday, regional days. Gold: `data/tests/pe-holiday-gold.sexp`, checked against the official gob.pe lists 2018–2025. `country-calendar "PE"` defers to the starter |
| `AR` | [Ley 21.329](https://servicios.infoleg.gob.ar/infolegInternet/anexos/65000-69999/65453/norma.htm), [Ley 23.555](https://servicios.infoleg.gob.ar/infolegInternet/anexos/20000-24999/20986/norma.htm), [Ley 24.445](https://servicios.infoleg.gob.ar/infolegInternet/anexos/0-4999/782/norma.htm), [Ley 25.370](https://servicios.infoleg.gob.ar/infolegInternet/anexos/65000-69999/65442/norma.htm), [Ley 26.085](https://servicios.infoleg.gob.ar/infolegInternet/anexos/110000-114999/114811/norma.htm), [Ley 26.416](https://servicios.infoleg.gob.ar/infolegInternet/anexos/145000-149999/145231/norma.htm), [Decreto 1584/2010](https://servicios.infoleg.gob.ar/infolegInternet/anexos/170000-174999/174389/norma.htm), [Ley 27.258](https://servicios.infoleg.gob.ar/infolegInternet/anexos/260000-264999/262574/norma.htm), [Ley 27.399](https://servicios.infoleg.gob.ar/infolegInternet/anexos/280000-284999/281835/norma.htm), [Decreto 789/2021](https://servicios.infoleg.gob.ar/infolegInternet/anexos/355000-359999/356678/norma.htm) | Since 0.19.0 (#18). Inamovibles: 1 Jan, Carnaval (from 2011), 24 Mar (from 2006), Viernes Santo, 2 Apr (inamovible from Ley 26.110; trasladable 2001–2006; 10 Jun in 2000), 1 May, 25 May, 20 Jun (third Monday until 2010), 9 Jul, 8 Dec, 25 Dec. Trasladables: 17 Aug (third Monday 1995–2016), 12 Oct (Ley 23.555, then Ley 26.416, then the second Monday 2011–2016), 20 Nov (fourth Monday 2010–2016), 17 Jun (from 2016) — from 2017 Ley 27.399 art. 6 (Tue/Wed → previous Monday, Thu/Fri → next Monday), not onto an inamovible (Decreto 789/2021 art. 1). One-year decree moves in `*ar-decree-moves*` (DNU 750/2001, 1932/2002, 810/2003, 521/2011, 2226/2015, Res. JGM 139/2025); 2 Apr 2020 on 31 Mar (DNU 297/2020). `data/ar/transfers.sexp`: the feriados con fines turísticos 2011–2026 (Decretos 1585/2010 … Res. JGM 164/2025) and one-off feriados. **Días no laborables** (Jueves Santo; Ley 27.399 arts. 2–3; Ley 26.199) are optional for each employer and are not holidays here; the turísticos are, though the 2018–2019 and 2025–2026 decrees call them días no laborables, because the official list types them "turístico" and the public administration and banks close. Gold: `data/tests/ar-holiday-gold.sexp`, checked against argentina.gob.ar 2017–2026; `country-calendar "AR"` defers to the starter. From 2026 a weekend trasladable may be moved by resolution (Dto. 614/2025); later years keep art. 6 until one is issued |
| `CA` | [Canada Labour Code](https://laws-lois.justice.gc.ca/eng/acts/L-2/) s. 166; [Holidays Act](https://laws-lois.justice.gc.ca/eng/acts/H-5/) ss. 2–4; S.C. 2021, c. 11 | Since 0.17.0 (#17), **federal** scope: the ten general holidays for federally regulated employers. Victoria Day is the Monday before 25 May; Canada Day is 2 July when 1 July is a Sunday; the National Day for Truth and Reconciliation counts from 2021. CLC s. 193(2) (the working day before or after a weekend holiday) is no fixed day, so there is no substitute rule. Provincial days are not here (#76). Gold: `data/tests/ca-holiday-gold.sexp` (statute texts; canada.ca lists the same ten days) |
| `AU` | [Fair Work Act 2009](https://www.legislation.gov.au/C2009A00028/latest/text) s. 115; state and territory acts | Since 0.17.0 (#17), the **national subset**: the s. 115 days every State and Territory keeps, with `:au-substitute-day` (the Monday after a weekend New Year's Day or Australia Day; Christmas and Boxing Day to the next free weekdays) and the 2022-09-22 Day of Mourning. No King's Birthday (a state day; WA and QLD differ), no Easter Saturday/Sunday. State calendars: #77. Gold: `data/tests/au-holiday-gold.sexp`, checked against the PM&C machine-readable data set 2014–2025 on every weekday |
| `SD` `IQ` `AF` `AO` `UZ` | National statutes (starter-mena/africa/asia.lisp) | ≥35M fill: Sudan Coptic+Islamic; Iraq National Day/Victory/Ghadir; AF Independence + Nowruz to 2020; AO Liberation/Peace eras; UZ Navro'z/Independence |
| `MZ` `MG` `CM` `CI` `NE` `BF` `ML` `MW` `ZM` `YE` `SY` `KP` `NP` `LK` `VE` `KZ` | National statutes (starter-africa/mena/asia/americas.lisp) | ≥20M normative fill with `:from`/`:to` eras |
| `DE` | Feiertagsgesetze der Länder; [Einigungsvertrag Art. 2 Abs. 2](https://www.gesetze-im-internet.de/einigvtr/art_2.html) | Since 0.31.0 (#24), the **bundeseinheitliche** days only (in all 16 Feiertagsgesetze): Neujahr, Karfreitag, Ostermontag, 1. Mai, Christi Himmelfahrt, Pfingstmontag, 3. Oktober (17. Juni 1954–1990), 25./26. Dezember, and Reformationstag 31 Oct 2017, made a holiday in every Land for the 500th anniversary (`data/de/holidays.sexp`, each Land's act in `data/de/statutes.sexp`). Days of some Länder only (Heilige Drei Könige, Fronleichnam, Reformationstag from 2018, Buß- und Bettag, Frauentag, Weltkindertag …) are not in `"DE"`; `"DE-BY"` adds Bavaria's (Mariä Himmelfahrt there only in Gemeinden with a Catholic majority, not modelled). Other Länder: follow-up issue. No Heiliger Abend / Silvester (not Feiertage) |
| `FR` | Code du travail L.3133-1 | Jours fériés; 1er mai from 1919; Armistice from 1922; Victoire 8 mai 1953–58 then from 1982 |
| `IT` | [L. 260/1949](https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:legge:1949-05-27;260) art. 1–2; [L. 54/1977](https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:legge:1977-03-05;54); [D.P.R. 792/1985](https://www.normattiva.it/uri-res/N2Ls?urn:nir:presidente.repubblica:decreto:1985-12-28;792); [L. 336/2000](https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:legge:2000-11-20;336); [D.L. 5/2011](https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:decreto.legge:2011-02-22;5); [L. 27/2024](https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:legge:2024-03-01;27); [L. 151/2025](https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:legge:2025-10-08;151) | Since 0.31.0 (#24): Epifania suppressed 1977–1985 (back from 1986); Festa della Repubblica on the first Sunday of June 1977–2000 and on 2 June from 2001 (2000-06-02 was a working day); the festa dell'Unità nazionale on the first Sunday of November (4 November has no civil effects, L. 27/2024); 17 March 2011; San Francesco d'Assisi 4 October from 2026. Easter Sunday is not listed: the law names "tutte le domeniche", not Easter (#25 item 2) |
| `ES` | Estatuto / BOE fiestas nacionales | Constitución 1978; Fiesta Nacional Ley 18/1987 |
| `NL` | [Algemene termijnenwet](https://wetten.overheid.nl/BWBR0002448/2010-10-10) art. 3; KB 24 april 1980 nr. 11; [Besluit van 30 januari 2013](https://zoek.officielebekendmakingen.nl/stcrt-2013-4075.html) (Stcrt. 2013, 4075) | Since 0.31.0 (#24): art. 3(1) days; Koninginnedag 30 April, on a Sunday the Saturday before (2000-04-29, 2006-04-29), to 2013; Koningsdag 27 April, on a Sunday 26 April, from 2014. Bevrijdingsdag (5 May) is listed every year, as art. 3(1) does; whether it is a paid day off is for each CAO. Goede Vrijdag is equated only for time limits (art. 3(2)) and is not listed; Easter and Whit Sunday are not named (#25 items 2, 4) |
| `BE` `AT` | National statutes (starter-eu.lisp) | Federal/national common sets |
| `SE` | [Lag (1989:253) om allmänna helgdagar](https://www.riksdagen.se/sv/dokument-och-lagar/dokument/svensk-forfattningssamling/lag-1989253-om-allmanna-helgdagar_sfs-1989-253/) 1–2 §; [SFS 2004:1320](https://rkrattsdb.gov.se/SFSdoc/04/041320.PDF) | Since 0.35.0 (#20): annandag pingst to 2004, nationaldagen from 2005 (in force 1 Apr 2005); påskdagen and pingstdagen listed (named), other Sundays not; midsommarafton, julafton and nyårsafton are no allmänna helgdagar (semesterlagen 3 § equates them with Sundays for leave only) |
| `PL` | [Ustawa z 18 stycznia 1951 r. o dniach wolnych od pracy](https://isap.sejm.gov.pl/isap.nsf/DocDetails.xsp?id=WDU19510040028) art. 1 pkt 1; [Dz.U. 2010 nr 224 poz. 1459](https://isap.sejm.gov.pl/isap.nsf/DocDetails.xsp?id=WDU20102241459); [Dz.U. 2018 poz. 2117](https://isap.sejm.gov.pl/isap.nsf/DocDetails.xsp?id=WDU20180002117); [Dz.U. 2024 poz. 1965](https://isap.sejm.gov.pl/isap.nsf/DocDetails.xsp?id=WDU20240001965) | Since 0.32.0 (#23): Trzech Króli from 2011, Wigilia from 2025, the one-off 12 Nov 2018 (`data/pl/holidays.sexp`); Easter Sunday (lit. c) and **Pentecost Sunday** (lit. g) are named, so both are listed |
| `PT` | Código do Trabalho ([Lei 7/2009](https://diariodarepublica.pt/dr/detalhe/lei/7-2009-602073)) art. 234.º(1); [Lei 23/2012](https://diariodarepublica.pt/dr/detalhe/lei/23-2012-178501) art. 10.º; [Lei 8/2016](https://diariodarepublica.pt/dr/detalhe/lei/8-2016-74007209) | Feriados obrigatórios with Domingo de Páscoa (named by art. 234.º); Corpo de Deus, 5 Oct, 1 Nov and 1 Dec not in 2013–2015, restored 2016. Carnaval and the feriado municipal are left out. Since 0.31.0 (#24) corpus `"PT"` (which kept the four days in 2013–2015) defers to the starter; 2000–2008 gold is `:secondary` (the 2003 Code was not read) |
| `RO` | Legea 75/1996; Codul muncii (Legea 53/2003) art. 134/139 and Legea 202/2008, 147/2012, 176/2016, 220/2016, 64/2018, 52/2023 ([cdep.ro](https://www.cdep.ro/ords/pls/legis/legis_pck.htp_act?ida=41525) database, signed forms on senat.ro; legislatie.just.ro unreachable) | Since 0.33.0 (#22), Orthodox Easter: Rusalii (both days) and 15 Aug from 2009, 30 Nov from 2012, 24 Jan and 1 Jun from 2017, Vinerea Mare from 2018, 6–7 Jan from 2024; 2 Jan every year. Each law in force 3 days after the M.Of. (Constituția art. 78). Days for members of other faiths and the public-sector bridge days (alin. (4)) are left out |
| `BG` | [Кодекс на труда](https://lex.bg/laws/ldoc/1594373121) чл. 154; ДВ [15/2010](https://dv.parliament.bg/DVWeb/showMaterialDV.jsp?idMat=29936), [105/2016](https://dv.parliament.bg/DVWeb/showMaterialDV.jsp?idMat=110584); every Council of Ministers decision 2004–2016 and 2025 (ДВ) | Since 0.33.0 (#22): no 1 November (a day off for schools only); Велики петък and Велика събота from 2010 (one act, ДВ 15/2010; not 2008); the чл. 154(2) weekend rule from 2017 for every day but the Easter ones (policy `:bg-kt-154-2`, atom `:substitute-next`); `data/bg/holidays.sexp` holds the 2004–2016 transfers (rest days and working Saturdays), 2004-04-02, 2007-01-02, 2025-12-31 and 2026-01-02. 2000–2003 gold is `:secondary` (transfers not researched) |
| `GR` | ΠΝΠ 1980 / Ν. 1157/1981 (public sector); Ν. 4808/2021 art. 60 (ΦΕΚ Α' 101); ministerial decisions moving 1 May | Since 0.33.0 (#22), `:secondary`: the public-sector list; 1 May moved in 2013 (7 May), 2016 (3 May), 2021 (4 May), 2022 (2 May), 2024 (7 May), from secondary copies of the decisions (the ΦΕΚ store could not be fetched); future moves are not projected |
| `CY` | Central Bank of Cyprus yearly holiday lists 2015–2028 | Since 0.33.0 (#22), `:secondary`: no holiday statute could be read; the CBC days less the bank-only Easter Tuesday. Corpus `"CY"` (Clean Monday on the Tuesday, Pentecost Sunday) defers to the starter |
| `CZ` | [Zákon 245/2000 Sb.](https://www.e-sbirka.cz/sb/2000/245) § 1–3 (in force 9 Aug 2000; before it 93/1951 Sb., 204/1990 Sb.); [359/2015 Sb.](https://www.e-sbirka.cz/eli/cz/sb/2015/359/2015-12-21) | Since 0.32.0 (#23): Velký pátek from 2016; 28 Sep and 17 Nov from 245/2000. Corpus `"CZ"` (Good Friday 2000–2015) defers to the starter |
| `SK` | [Zákon 241/1993 Z. z.](https://static.slov-lex.sk/static/SK/ZZ/1993/241/) § 2 as amended by 442/2001, 281/2018, 326/2020, 530/2023, 261/2025 | Since 0.32.0 (#23): 17 Nov a day of rest 15 Nov 2001 – 31 Oct 2025; 1 Sep to 2023; 28 Oct a state holiday but no day of rest; 30 Oct 2018 (§ 4a); no 8 May / 15 Sep in 2026 (§ 4b), back from 2027 |
| `HU` | 1992. évi XXII. tv. § 125 (3); [Mt. 2012](https://njt.jog.gov.hu/jogszabaly/2012-1-00-00) § 102 (1); [2017. évi XIII. tv.](https://njt.jog.gov.hu/jogszabaly/2017-13-00-00); [2026. évi LXXII. tv.](https://njt.jog.gov.hu/jogszabaly/2026-72-00-00); every yearly munkarend decree 2001–2026 (njt, Magyar Közlöny) | Since 0.32.0 (#23): Nagypéntek from 2017, **Szenteste (24 Dec) from 14 Nov 2026**, so 2026-12-24 is already one. `data/hu/holidays.sexp` holds every munkarend transfer 2001–2026: the rest day (a holiday) and the working Saturday (a working day, `business-day-p` T); 2009 with the 1/2009 SZMM change (28 March), 2026 without the repealed December pair (4/2026 SZCSM). No decree for 2000, 2006, 2017, 2023; none yet for 2027. Easter and Whit Sunday are not munkaszüneti napok and are not listed |
| `DK` | Danske helligdage | Store bededag abolished from 2024 |
| `IE` | [Organisation of Working Time Act 1997](https://www.irishstatutebook.ie/eli/1997/act/20/schedule/2/enacted/en/html) Sched. 2 (in force 30 Sep 1997, S.I. 392/1997); S.I. [10/1999](https://www.irishstatutebook.ie/eli/1999/si/10/made/en/html), [419/2001](https://www.irishstatutebook.ie/eli/2001/si/419/made/en/html), [50/2022](https://www.irishstatutebook.ie/eli/2022/si/50/made/en/html) | Since 0.31.0 (#24): the para. 1 days, St Brigid's Day from 2023 (first Monday of February, or 1 February when a Friday), and the prescribed one-off days 31 Dec 1999, 14 Sep 2001 (National Day of Mourning; python-holidays has 2011) and 18 Mar 2022. No Good Friday or Easter Sunday. **No weekend substitutes**: s. 21 gives an employee whose holiday falls on a day off a paid day, extra leave or pay, not a fixed date; the Monday after a Sunday St Patrick's Day is a bank holiday only (#25 item 9) |
| `HR` | Zakon o blagdanima: [NN 33/1996](https://narodne-novine.nn.hr/clanci/sluzbeni/1996_04_33_674.html), [96/2001](https://narodne-novine.nn.hr/clanci/sluzbeni/2001_11_96_1614.html), [13/2002](https://narodne-novine.nn.hr/clanci/sluzbeni/2002_02_13_318.html), [55/2008](https://narodne-novine.nn.hr/clanci/sluzbeni/2008_05_55_1911.html), [110/2019](https://narodne-novine.nn.hr/clanci/sluzbeni/2019_11_110_2212.html) | Since 0.32.0 (#23): 30 May Dan državnosti to 2001 and from 2020; 25 June, 8 October and Tijelovo from 2002 (NN 96/2001, in force 15 Nov 2001); **6 January 2002 was not a holiday** (NN 96/2001 dropped it, NN 13/2002 restored it from 16 Feb 2002); Uskrs named from NN 55/2008; 18 November from 2020. No Sunday move |
| `SI` | Zakon o praznikih in dela prostih dnevih ([UPB1, Ur. l. RS 112/2005](https://pisrs.si/api/uradni-list/objava/u2005112.pdf)); [ZUJF 82. člen](https://pisrs.si/api/uradni-list/objava/u2012040.pdf); [ZPDPD-D](https://pisrs.si/api/uradni-list/objava/u2016083.pdf); [ZOPNN-F 15. člen](https://pisrs.si/api/uradni-list/objava/u2023088.pdf) | Since 0.32.0 (#23): the dela prosti dnevi only (Easter Sunday and Whit Sunday named in čl. 2); no 2 January in 2013–2016; 14 August 2023. Prazniki that are not days off are left out |
| `LV` | [Likums "Par svētku, atceres un atzīmējamām dienām"](https://likumi.lv/ta/id/72608) and its amendments; [Darba likums](https://likumi.lv/ta/id/26019) art. 133(4); every Cabinet order "Par darba dienas pārcelšanu" 2001–2026 (likumi.lv) | Since 0.34.0 (#21): 4 May a holiday from 23 Apr 2002, 24 December from 2007; from 26 Jun 2007 a 4 May or 18 November on a Saturday or Sunday gives the next working day off (policy `:lv-holidays-law-art-1`); Mother's Day (second Sunday of May), Easter Sunday and Pentecost are named and listed. `data/lv/holidays.sexp` holds every Cabinet transfer (rest days; the Saturdays are working days), the festival closing days 2018 and 2023 (`:secondary`), 24 Sep 2018 and 29 May 2023 |
| `EE` | Pühade ja tähtpäevade seadus § 2 ([Riigi Teataja](https://www.riigiteataja.ee/akt/PTS), not readable by script) | Since 0.34.0 (#21), `:secondary`: jõululaupäev from 2005 (RT I 2005, 24, 185) |
| `LT` | Darbo kodeksas art. 162 / 123 (e-seimas, e-tar: not readable by script) | Since 0.34.0 (#21), `:secondary`: Joninės from 2003, Vėlinės from 2020, Mother's and Father's Day Sundays. Open: the 2003 act's reported in-force date (16 Jul 2003) and the 2002 Code's art. 162¹ rest-day transfer |
| `FI` | Kirkkolaki [1054/1993](http://data.finlex.fi/eli/sd/1993/1054/alkup) 4:3 and [652/2023](http://data.finlex.fi/eli/sd/2023/652/ajantasa) 1:6; [laki 388/1937](http://data.finlex.fi/eli/sd/1937/388/ajantasa); [vuosilomalaki 162/2005](http://data.finlex.fi/eli/sd/2005/162/alkup) 4 § 3 kohta | Since 0.35.0 (#20, #25 item 5): the church holidays (pyhäinpäivä the Saturday 31 Oct–6 Nov, juhannuspäivä the Saturday 20–26 Jun), itsenäisyyspäivä, and the days vuosilomalaki § 4(3) counts with them: vapunpäivä, **jouluaatto, juhannusaatto, pääsiäislauantai**. Uudenvuodenaatto is in none of these acts and is left out. 2000–2004 gold `:secondary` (the 1973 annual-leave act not read) |
| `TT` | [Public Holidays and Festivals Act Chap. 19:05](https://laws.gov.tt/ttdll-web2/revision/download/78757?type=act) s. 3 and Schedule (unofficial consolidation to 2014), [LN 68/2024](https://www.printery.gov.tt/e-gazette/2024/Legal%20Notices/Legal%20Notice%20No.%2068%20of%202024-Public%20Holidays%20and%20Festivals%20(Amendment%20to%20Schedule)%20Order.pdf) (African Emancipation Day); the Notifications appointing Eid-ul-Fitr and Divali and the s. 4(1) Orders ([printery.gov.tt](https://www.printery.gov.tt/e-gazette/) Legal Notices 2008–2026) | Since 0.57.0 (#166): the Schedule with s. 3(2) (`:tt-chap-19-05-s-3-2`): a holiday on a Sunday, or the second of two holidays on one day, gives the next day that is no holiday (a Saturday counts: 2018-03-31; 2025-04-01 after Spiritual Baptist Sunday and Eid Monday). Eid-ul-Fitr and Divali are rules whose dates are the Notifications (`:appointed` rows of `data/tt/proclaimed.sexp`, 2008–2026), so s. 3(2) applies to them (Divali Sunday 2019-10-27 → 10-28). 2000–2007 (gazettes are image scans, not read) and 2027 on: tabular Eid and the MY Deepavali estimate, named "(estimated)", `tt-confidence` `:provisional`. One-off s. 4(1) days 2012-08-13 and 2017-10-13. Carnival Monday and Tuesday are s. 5 public festivals, not public holidays: left out. Open: LN 104/2002; s. 4(1) orders 2000–2007 and 2024–2025 (partial scan). No official yearly list was found, so no gold; spot tests. |
| `BB` | [Public Holidays Act Cap. 352](https://www.barbadoslawcourts.gov.bb/assets/content/pdfs/statutes/PublicHolidaysCAP352.pdf), First Schedule and proviso (L.R.O. 1998); Ministry of Labour yearly lists ([labour.gov.bb](https://labour.gov.bb/), 2012, 2013, 2017, 2018, 2020, 2021, 2024–2026) | Since 0.57.0 (#166): the First Schedule; items 1, 2, 5, 6, 8, 10 and 12 hold only "if a week day", so a Sunday one moves (`:bb-cap-352-proviso-a`: the next Monday; `:bb-cap-352-proviso-b`: 1 August on a Sunday or Monday gives the Tuesday; `:bb-cap-352-proviso-c`: Christmas on a Sunday gives the Tuesday). `data/bb/proclaimed.sexp`: 2023-07-31 (CARICOM 50th, s. 3(2)(a), GIS report; the order not found). Conflict: the 2025 list prints Sunday 30 November as Independence Day besides the Monday; the Schedule leaves a Sunday 30 November out. The list wins as data (a 2025 row). Not used: 2021-01-04/05 (only python-holidays lists them). Gold: the nine lists, 0 differences. |
| `BS` | [Public Holidays Act Ch. 36](http://laws.bahamas.gov.bs/cms/images/LEGISLATION/PRINCIPAL/1938/1938-0015/1938-0015_2.pdf) s. 3 and First Schedule (LRO 1/2017); Acts [9 of 2013](http://laws.bahamas.gov.bs/cms/images/LEGISLATION/PRINCIPAL/2013/2013-0009/2013-0009_1.pdf) (Randol Fawkes Labour Day), [40 of 2013](http://laws.bahamas.gov.bs/cms/images/LEGISLATION/PRINCIPAL/2013/2013-0040/2013-0040_1.pdf) (Majority Rule Day from 2014); [National Honours Act 2016](http://laws.bahamas.gov.bs/cms/images/LEGISLATION/PRINCIPAL/2016/2016-0001/2016-0001_1.pdf) s. 10; S.I. 1/2015 | Since 0.57.0 (#166): s. 3 proviso (`:bs-ch-36-s-3`): a Sunday holiday adds the following day when that day is free (Christmas on a Sunday adds nothing: the Act is silent and the following day is Boxing Day; open). No Saturday substitute except by s. 4 Order (S.I. 1/2015: 2015-01-12, `:suppressed` 01-10). Discovery Day 12 October to 2012; National Heroes Day the second Monday of October from 2013 (2013–2015 `bs-confidence` `:secondary`: the 2007 Act's text was not found). The s. 6 shop-opening notices (2018–2026) confirm rule dates and are spot tests. No official yearly list found: no gold. |
| `GD` | [Bank Holidays Act Cap. 25](https://grenadaparliament.gd/wp-content/uploads/2021/08/Cap25-BANK-HOLIDAYS-ACT.pdf) Schedule (to Act 19 of 1999) and ss. 6–7; Acts 2/2017, 3/2020, 6/2021, 9/2023, 11/2025 and the 2024 amendment (National Heroes' Day; passed 10 Dec 2024, Act number not found); s. 7 S.R.O.s ([laws.gov.gd](https://laws.gov.gd/index.php/s-r-o/)); gov.gd and Cabinet Office lists | Since 0.57.0 (#166): the Schedule with its closing note (`:gd-cap-25-schedule`: a Sunday day gives the Monday when that Monday is free). Christmas on a Sunday: 27 December only by s. 7 proclamation (2011, 2016, 2022 rows). Carnival Tuesday is modelled whole-day throughout: from noon by the Schedule until Act 9/2023, the morning by a yearly S.R.O. (2011–2023 found; 2000–2010 assumed). Carnival 2020 and 2021 cancelled (`:suppressed`). Emancipation Day: the first Monday in August to 2024, 1 August from Act 11/2025. National Heroes' Day 19 October by S.R.O. 2023 and 2024, by Act from 2025 (`gd-confidence` `:secondary` from 2027, the Act number missing). Left out: part days (2012-08-07 p.m.), Carriacou and Petite Martinique carnival days (island only). Gold: 13 lists 2007–2026; the gov.gd pages print no Sunday substitutes and predate some S.R.O.s, so the fixture's `:statute-added` adds those days with their section. |
| `KN` | [Public Holidays Act Cap. 23.23](https://lawcommission.gov.kn/wp-content/documents/Revised-Acts-of-St-Kitts-and-Nevis/Revised-Acts-of-St-Kitts-and-Nevis-2009/Ch-23_23-Public-Holidays-Act.pdf) Schedule and s. 5 (Revised Edition 2002, still attached by SKNIS to the 2027 list); s. 5(a) proclamations and Government lists ([sknis.gov.kn](https://www.sknis.gov.kn/), [gov.kn](https://www.gov.kn/in-skn-national-public-holidays/)) | Since 0.57.0 (#166): the Schedule (`:kn-cap-23-23-schedule`: a Sunday day moves to the Monday; the lists name only the Monday; `:kn-cap-23-23-boxing-day`: Christmas on a Saturday puts Boxing Day on the Monday, Christmas on a Sunday adds the Tuesday). Carnival Day (Last Lap) and Culturama Day are proclaimed each year: `:appointed` rows (2017–2021, 2023, 2026, 2027), else estimates named "(estimated)" (2 January, 3 January after a Sunday New Year; the Tuesday after Emancipation Day), so `kn-confidence` is `:provisional` in years with no proclamation. Buckley's Uprising Day 28 January from 2027 (Cabinet decision; instrument not found). The Sovereign's Birthday (Schedule item 1) has had no appointed day found; left out. Left out: Nevis-only days, half days. Gold: the 2021, 2026 and 2027 lists. |
| `MS` | Public Holidays Act Cap. 6.09: Schedule of [Act 14 of 1999](https://web.archive.org/web/20160815182016/http://agc.gov.ms/wp-content/uploads/2011/10/Public-Holidays-Act1.pdf), [Act 3 of 2017](https://web.archive.org/web/20240619074948/http://agc.gov.ms/wp-content/uploads/2011/10/Act-No.-3-of-2017-Public-Holidays-Amendment-Act-20171.pdf), S.R.O.s 15 and 18 of 2023; [Public Holidays Act 2024](https://parliament.ms/wp-content/uploads/2026/05/Act-No.-13-of-2024-Public-Holidays-Act-2024-For-Assent-01.05.2024.pdf) (Act 13 of 2024) s. 9; proclamations and lists on [gov.ms](https://www.gov.ms/) | Since 0.57.0 (#166): one module for the three texts (`:ms-public-holidays-schedule`): a Saturday or Sunday holiday moves to the next free weekday, two on one day give the next weekday. Festival Day 31 December in the Schedule from 2017-05-08 (proclaimed 2013–2016; 2000–2012 unknown), National Day of Prayer and Thanksgiving the second Wednesday of July from 2023. `data/ms/proclaimed.sexp`: the Sovereign's birthday (2013, 2016, 2020–2026), one-off and special days. Conflict: the Sovereign's birthday 2026 was proclaimed for Saturday 13 June and the list names only that day; Schedule para 2 would add Monday 15 June. The list wins as data; open. Gold: lists 2020, 2022–2026; the 2020 list prints Saturday 26 December, the fixture keeps Monday 28 (para 3), and days proclaimed after a list was published are `:statute-added`. `ms-confidence` `:provisional` in years with no proclamation of the birthday found. Left out: part days (2021-03-04), Saturday bank closures. |
| `LU` `MT` | National statutes (starter-eu.lisp) | LU Europe Day 2019 |
| `country-calendar` | [date-holidays](https://github.com/commenthol/date-holidays) CC BY-SA 3.0 | 206 jurisdictions + 6 empty stubs; years 2000–2040 public/bank; outside them (and for stubs) `holiday-p` signals `calendar-out-of-range` unless `:strict nil` |

Hand-maintained starters beat `country-calendar` when both exist (prefer `japan-holidays-calendar` / `china-holidays-calendar` / `russian-holidays-calendar` / `us-federal-holidays-calendar` over corpus `"JP"` / `"CN"` / `"RU"` / `"US"`). `country-calendar "RU"`, `"CO"` and `"CL"` (and, since 0.31.0, `"IT"`, `"NL"`, `"DE"`, `"IE"`, `"PT"`, since 0.32.0 `"HR"`, `"SI"`, `"SK"`, `"CZ"`, `"HU"`, `"PL"`, since 0.33.0 `"RO"`, `"BG"`, `"GR"`, `"CY"`, since 0.34.0 `"EE"`, `"LV"`, `"LT"`, since 0.35.0 `"SE"`, `"FI"`) defer to `russian-holidays-calendar` (#13), `colombia-holidays-calendar` (#15) and `chile-holidays-calendar` (#16).

### Decree dates: `:issued` and `:published` (#93, step 1)

Every row added from a decree, a Cabinet resolution or a BOT announcement carries two dates, with the same names in every data file:

| Field | Meaning |
|---|---|
| `:issued` `(Y M D)` | the date of the act: the resolution, the signature of the announcement or decree |
| `:issued-uri` | the source that shows `:issued` |
| `:published` `(Y M D)` | the date it was made public: the Royal Gazette (or official gazette) issue, else the circular or official news release, as `:published-in` says |
| `:published-uri` | the source that shows `:published` |
| `:dates-note` | why `:issued` or `:published` is NIL, when one is not found |
| `:in-force` `(Y M D)` | for a rule era (`*th-substitute-eras*`): the stated start |

Neither date is the holiday's date. They are what a bitemporal query will need ("which days off were known on date T?"); the query API is not built yet. First in `data/th/government.sexp`, `data/th/bank.sexp` and `*th-substitute-eras*`; `th-decree-rows` lists them, and a test checks that each row has both, cited or explained. Then in `data/in/dopt-holidays.sexp` (#42; `in-decree-rows`): `:issued` is the O.M. date; `:published` is the dated Department of Posts circular that forwarded it where one was found (2025 and 2027 lists, the 2024 and 2026 14 April O.M.s), otherwise NIL with a `:dates-note`, since DoPT posts O.M.s on its website without a publication date. Then in `data/bd/holidays.sexp` and `data/pk/holidays.sexp` (#47; `bd-decree-rows`, `pk-decree-rows`): `:issued` is the date of the list, notice or circular each row cites, `:published` the date the MoPA site shows (BD) or NIL with a `:dates-note` where the Cabinet Division gives none (PK).

### Subnational composites

| Code | Base | Regional | Notes |
|------|------|----------|-------|
| `US-CA` | `USFED` | California state days | César Chávez + day after Thanksgiving |
| `DE-BY` | `DE` | Bavaria (`Bayern`) | Heilige Drei Könige, Fronleichnam, Mariä Himmelfahrt, Allerheiligen |
| `ES-CT` | `ES` | Catalonia | Sant Jordi, Diada, La Mercè |

Registered via `register-subnational-calendars` as `COMPOSITE-CALENDAR` union mode.

`MY-KUL` (since 0.51.0, #129) is a calendar of its own: the federal rules of `MY` plus the Federal Territory days of Holidays Act 1951 (Act 369) s. 9(2) in the WP Kuala Lumpur column of each JPM table: New Year's Day, Hari Wilayah Persekutuan (1 Feb), Thaipusam (from 2008; the Prime Minister's declaration of 20 Jan 2008, the tables from 2009) and Nuzul Al-Quran (from 2014; the tables from 2015), and the one-off s. 9(2) days (P.U.(B) 471/2013: 3 Feb 2014; P.U.(B) 618/2021: 3 Dec 2021). One s. 3 pass runs over both sets of days, so two holidays on one Sunday give one replacement day (FT Day and Thaipusam on 1 Feb 2026 → 2 Feb), which a composite could not do. `data/my/kul.sexp` cites each year's table; without a list, Thaipusam is `my-thaipusam-estimate` (the first day of Thai with the Moon in Pusam at Tamil Nadu sunrise, Lahiri; 17 of 20 listed years exact, the others a day late) and Nuzul Al-Quran tabular 17 Ramadan. XKLS uses it for its years with no Bursa list.

### Corpus-only codes: corpus-derived or corpus

There are 87 codes in `data/countries/` that have corpus days but no hand starter (for example `AD`, `BH` and `XK`). `register-corpus-inferred-territory-starters` registers each one, and the calendar is built on first lookup by `corpus-derived-calendar`. Since 0.13.0 (#33), `find-calendar` never returns a calendar that drops corpus days:

- Fixed and Western-Easter rules are inferred by recurrence in the corpus (`make-corpus-inferred-calendar`). The code gets that `rule-calendar` only when it reproduces the corpus: at least `*corpus-inference-min-agreement*` (99%) of the corpus public days, and 99% precision, over 2000–2040 (`calendar-corpus-agreement`). `calendar-provenance` is then **`:corpus-derived`**. Each rule's `:authority` starts "Corpus-derived, not normative" and also says so when the corpus types the day `:bank` only.
- Otherwise the code gets the corpus itself, `(country-calendar CODE)`, with `calendar-provenance` **`:corpus`**. Inference finds no Hijri, nth-weekday, Orthodox Easter or substitute days, so most codes land here.

| Provenance | Codes |
|---|---|
| `:corpus-derived` (22) | AD AM BL CG CV FO GF GL GP HN LS MF MQ NC PM RE SC SJ SM VU WF YT |
| `:corpus` (65) | AG AI AL AS AW AX BA BH BI BM BN BQ BW BZ CC CF CK CW CX DJ DM EH ER FJ GA GG GI GM GQ GU GW GY IC IM IS JE JM KM KY LC LI LR MC MD ME MK MR MU NA NF PF PR PY SH SR ST SX SZ TC TO VA VC VG VI XK |

Neither kind is normative. `normative-coverage-by-population` reports them as `:corpus-derived` / `:corpus`, and `normative-calendar-codes` leaves them out. Every `define-calendar` starter reports `calendar-provenance` `:normative`. Either way the days are only as good as date-holidays; #37 compares the corpus with Python `holidays`.

Since 0.55.0 a corpus day's `explain-holiday` is `:listed` and cites its corpus row ("date-holidays corpus, not normative: …"), never a statute.

### Aliases for renamed states

Since 0.55.0 (`src/aliases.lisp`, `register-calendar-alias`). An alias gives its target's own calendar object from `find-calendar` and `country-calendar`, so it answers exactly as the target and reports the target's code and provenance. The ISO 3166-3 four-letter code is always registered; the old alpha-2 code only where it is not a current code. The target is looked up on each call, so a target with no calendar (KI, TL today) gives the normal `calendar-not-found`.

| Aliases | Target | Renamed | What |
|---|---|---|---|
| BU, BUMM | MM | 1989-06-18 | Burma → Myanmar |
| ZR, ZRCD | CD | 1997-05-17 | Zaire → Democratic Republic of the Congo |
| HV, HVBF | BF | 1984-08-04 | Upper Volta → Burkina Faso |
| DY, DYBJ | BJ | 1975-11-30 | Dahomey → Benin |
| RH, RHZW | ZW | 1980-04-18 | Southern Rhodesia → Zimbabwe |
| NH, NHVU | VU | 1980-07-30 | New Hebrides → Vanuatu |
| AIDJ | DJ | 1977-06-27 | French Afars and Issas → Djibouti (AI is Anguilla) |
| GEHH | KI | 1979-07-12 | Gilbert and Ellice Islands → Kiribati (GE is Georgia; no KI calendar yet) |
| TP, TPTL | TL | 2002-05-20 | East Timor → Timor-Leste (no TL calendar yet) |

Reused withdrawn codes stay with their current holders: AI (Anguilla), GE (Georgia), and likewise BQ, SK and CS are never aliases. `register-calendar-alias` refuses a current code (`calendar-error`, `continue` registers it anyway).

The six **stubs** (`ABH`, `NCY`, `OST`, `PMR`, `PS`, `SOL`) have `:days ()`. They are not registered, so `(find-calendar "PS" :errorp nil)` is NIL. `(country-calendar "PS")` has `country-calendar-stub-p` true and `calendar-coverage` `:none`, and its `holiday-p` signals `calendar-out-of-range`. `(country-calendar "PS" :strict nil)` answers NIL instead.

## Coverage per calendar

[`COVERAGE.md`](COVERAGE.md) is the table of every normative starter and every gold fixture. `scripts/generate-coverage-table.lisp` writes it from the code and `data/tests/`, so it stays true: rerun it after changing a starter, a data file or a fixture.

```
cl-repo run -- ros -l scripts/generate-coverage-table.lisp -q
```

| Column | Read from |
|---|---|
| Provenance | `calendar-provenance` of `find-calendar` (`:normative` for every `define-calendar` starter) |
| Corpus defers | the code is in `*country-calendar-normative*`, so `country-calendar` answers from the starter |
| Scope | the parenthesis in the primary gold fixture's header (`federal`, `government offices`, `national`, …); `nationwide` when it has none. The prose is [below](#scope-per-calendar) |
| Gold primary / secondary | `:from`–`:to` of `data/tests/<cc>-holiday-gold.sexp` and `<cc>-secondary-holiday-gold.sexp`. A test compares every day of those years: 0 differences in holiday and business status |
| Other checks | the `data/tests/external-gold.sexp` blocks (gov.uk, 内閣府, the Python `holidays` dump), the RU production calendar, the XNYS sessions |
| Provisional from | the first year `<cc>-provisional-year-p` (or `mena-provisional-year-p`) is true |
| Confidence | the runs of years 2000–2040 whose `<cc>-confidence` (`mena-confidence`, `cn-notice-confidence`) is not `:primary` |
| Gold sources | how many sources the primary fixture cites, and the first of them |

A row with only dashes is a starter without a gold fixture: its rules cite their authority (`:authority`), but no test has compared it day by day with an official list.

## Scope per calendar

A calendar holds the days off of one population. Where the population is narrower than "everyone in the country", the starter says so, and the corpus code defers to it.

| Population | Calendars |
|---|---|
| **Government offices / public sector** | `TH` (วันหยุดราชการ), `IN` (Central Government offices at Delhi/New Delhi), `BD` (government offices), `VN` (cán bộ, công chức, viên chức), `TW` (行政機關放假日), `KR` (관공서의 공휴일), `KW` (government sector), `EG` (government), `MA` (public administrations), `GR` (public sector) |
| **Federal** (not state or provincial) | `USFED` (5 U.S.C. 6103 legal public holidays only), `CA` (Canada Labour Code), `PK`, `NG`, `IQ` (federal holidays), `MY` (Holidays Act 1951: Peninsular Malaysia and the Federal Territories; state days are left out), `BR` (feriados nacionais; the federal pontos facultativos are left out), `MX` (LFT art. 74) |
| **National subset** (the days every region keeps) | `AU` (the Fair Work Act s. 115 days every State and Territory keeps; no King's Birthday), `DE` (bundeseinheitlich; Länder through composites such as `DE-BY`), `ES` (fiestas nacionales; no Jueves Santo, no regional Monday substitutes), `GB` / `GBLO` (England and Wales) |
| **Banks and settlement** | `TH-BANK` (Bank of Thailand list; XBKK attaches it), `CY` (Central Bank of Cyprus list), `TARGET` (euro RTGS closing days), and the corpus `:bank` rows (`country-calendar … :types '(:bank)`, #35) |
| **Exchanges** | `NYSE` (Rule 7.2 closures; XNYS / XNAS) |
| **Everyone** (statutory days for all employers) | the other starters, such as `FR`, `IT`, `NL`, `PL`, `SE`, `FI`, `KZ`, `ZA` |

Days that bind only part of the population are left out, or come in only on request:

- **Optional and restricted days.** IN Annexure-II comes in only with `(india-holidays-calendar :restricted t)`. ID cuti bersama come in only with `(indonesia-holidays-calendar :cuti-bersama t)`.
- **Days for one group only.** TW 勞動節 counts only from 2026: before the 2025 條例 it was a day off for labourers, not for offices. MG 8 March has been for women only since 2007.
- **Corpus partial days.** The corpus CN half-day and group days (妇女节, 青年节, 六一儿童节, 建军节) no longer count: `country-calendar "CN"` defers to the starter.
- **SA.** `SA` holds the statutory days with tabular Eid blocks. The royal decrees set different Eid blocks for government and private-sector staff, and neither block is modelled.

## Sunday and weekend holidays

**A Sunday is listed only when the statute names that day** (#25 item 2). Easter Sunday, Pentecost Sunday and similar days are rules where the law lists them:

- Europe: PT Domingo de Páscoa, the IT first Sundays of L. 54/1977, PL, SE, FI, EE, LV, LT, HR, SI, RO, BG, NO (påskedag);
- outside Europe: ID Kebangkitan Isa Almasih, ET Fasika, UA, MG.

They are not rules where the law does not name them: DE, FR, IT (Easter), NL, BE, IE, ES, CO, PE, HU (since 0.32.0).

**When a holiday falls on a weekend**, each calendar follows its own statute (README, "Weekend holidays and substitute-day names"):

- **The holiday moves.** Only the observed day is a holiday:
  - `USFED`: Saturday → Friday, Sunday → Monday (5 U.S.C. 6103(b), EO 11582);
  - `GB`: the next free weekday, exclusive across rules (BFDA 1971);
  - `MW`: Cap. 18:05 s. 4;
  - `KE`: a Sunday holiday moves (Cap. 110 s. 4);
  - `NYSE`: Rule 7.2;
  - `BB`: the Schedule days held "if a week day" (Cap. 352 proviso);
  - `KN`: Sunday → Monday (Cap. 23.23 Schedule; the lists name only the Monday);
  - `MS`: Saturday or Sunday → the next free weekday (Cap. 6.09 Schedule, Act 13 of 2024 s. 9).
- **The holiday stays and a substitute is added:**
  - `AU`: s. 115 and the state acts;
  - `JP`: 振替休日, Sunday only, chained from 2007;
  - `KR`: 대체공휴일, by era;
  - `RU`: ТК ст. 112 ч. 2, except 1–8 January; a decree cancels it;
  - `KZ`: art. 5;
  - `BG`: чл. 154(2), from 2017;
  - `LV`: 4 May and 18 November;
  - `ZA`: s. 2(1), Sunday → Monday;
  - `ZW`, `ZM`: Sunday → Monday;
  - `HK`: Cap. 149 Schedule;
  - `TH`: วันหยุดชดเชย, by era;
  - `MY`: s. 3;
  - `TT`: Sunday, or two holidays on one day → the next day that is no holiday, a Saturday included (Chap. 19:05 s. 3(2));
  - `BS`, `GD`: Sunday → the following day when it is free (Ch. 36 s. 3; Cap. 25 Schedule).
- **No weekend rule.** `IE` has none (OWTA s. 21 gives an entitlement, not a date). `NG` has none: the next working days are declared each year and are rows. `MG`, `ES` and the EU starters other than BG and LV have none.

**Window days (调休 / перенос).** CN and RU list every day of a notice's window as a holiday, its Saturdays and Sundays too. The notices count them that way ("共7天"). So `holiday-p` is true on 2026-10-03 (CN) and 2026-01-03 (RU). Python `holidays` lists only the weekdays. Business days are the same either way, but holiday counts differ. The notices' make-up working days are working days (`business-day-p` true on a Saturday or Sunday).

## Islamic dates

- **Calendars with lists.** Where a country publishes the dates (MENA lists, the BD/PK circulars, the DoPT O.M.s, the SKB 3 Menteri, the JPM lists, the PH proclamations, the KE/NG/MW/MG/SN/KZ gazettes and declarations), the starter holds the listed dates for those years (`data/<cc>/…`). The gold fixtures check them day by day. For years with no list, the Islamic days are the **tabular** (arithmetic civil) Hijri dates from `datetime-protocol` (`eid-al-fitr`, `eid-al-adha`, …), and a starter with lists names them **"(estimated)"**: an earlier year without a list has `mena-confidence` / `<cc>-confidence` `:estimated`, and a year after the last list is `:provisional`.
- **Calendars without lists.** `SA`, `AE`, `TR`, `JO`, `SY`, `YE` and the other starters with no Islamic data use the tabular dates in every year, unlabelled.
- **Accuracy.** Umm al-Qura, Diyanet, MABIMS, Dar al-Ifta and local sighting all differ from the tabular calendar by up to a day, and the sign depends on the country. [`COVERAGE.md`](COVERAGE.md#islamic-dates-listed-eid-al-fitr-against-tabular-1-shawwal) measures it from the fixtures: the first listed Eid al-Fitr day against tabular 1 Shawwal, for every list year.
  - On the listed days the tabular date is exact in about 40–75% of years.
  - Otherwise it is off by a day. In the Gulf (KW, IQ), North Africa (DZ, EG), NG, MY and ID the tabular date is usually a day **late** (offset −1). In IN, BD, KE and MW it is usually a day **early** (offset +1). MA and PH go both ways.
  - The #46 review (python-holidays 0.109) found the same: SA 4 of 8 years exact for 2019–2026; TR (Diyanet) about 62%.
- **Second occurrence.** A Gregorian year with two occurrences of a Hijri date gets both (#28, #43).

## Provisional years

A calendar built from yearly lists, decrees or notices is complete only for the years whose list is published. `COVERAGE.md` shows the first provisional year of each.

- **From that year on**, the calendar applies the statute and estimates the moveable days: tabular Islamic dates, the CN 第二条 days without 补休 / 调休, the RU ст. 112 transfers without a decree (2028-11-06 is projected, and the Government usually rearranges it), no TH Royal Ploughing Day, no IN Hindu days. The predicates are `cn-`, `ru-`, `kr-`, `tw-`, `ph-`, `id-`, `my-`, `vn-`, `in-`, `bd-`, `pk-`, `th-`, `th-bank-provisional-year-p` and `mena-provisional-year-p`.
- **Estimated earlier years.** Some codes also have earlier years with no list. `…-confidence` answers `:estimated` there.
- **Data in the registry.** `find-calendar` by code carries every year of its data files; #25 item 15 is fixed. The `:year` constructors keep only that year's rows.
- **Equinoxes.** JP 春分 / 秋分 are astronomical (Tokyo). They match 内閣府 1955–2027 (`cao-jp` block). 国立天文台 fixes each year's date only in the February before, so later years are predictions.
- **Non-Gregorian civil dates fixed to a Gregorian day** drift by a day against their source calendar:
  - NP Martyrs' Day (Magh 16 ≈ 30 Jan), Democracy Day (Falgun 7 ≈ 19 Feb), Republic Day (Jestha 15 ≈ 28 May) and Constitution Day (Asoj 3 ≈ 20 Sep);
  - MM Thingyan (13–16 Apr) and National Day;
  - LK Thai Pongal (15 Jan).
  
  BD Pohela Boishakh is exact on 14 April under the revised Bangla calendar. IR is astronomical Solar Hijri since 0.28.0.

## Confidence: primary and secondary

Every list-based starter tags each year by its sources, through `cn-notice-confidence`, `th-confidence`, `th-bank-confidence`, `in-confidence`, `bd-confidence`, `pk-confidence`, `mena-confidence CODE` and the `<cc>-confidence` of each `define-proclaimed-days` code (a year's block, else its `:years` range: the Caribbean codes of #166):

| Value | Meaning |
|---|---|
| `:primary` | the official text was read: the gazette, the ministry list or the decree |
| `:secondary` | only a copy was found: a news report, a central-bank or press republication, a wikisource transcription |
| `:estimated` | no list was found for the year; moveable days are estimated |
| `:provisional` | the year is after the last list |

Data rows carry the same `:confidence`. A secondary year gets its own fixture, `data/tests/<cc>-secondary-holiday-gold.sexp` with `:confidence :secondary`, and a separate test, so a primary fixture never rests on secondary sources. `COVERAGE.md` lists the non-primary runs of each code. Decree rows also carry `:issued` / `:published` (#93).

## Deliberate differences from Python `holidays`

These are scope choices, not wrong dates. Each was checked against the statute.

| Where | cl-stack-calendars | Python `holidays` | Why |
|---|---|---|---|
| USFED, GB, MW, KE, NYSE weekend holidays | the observed day only, named per its authority | both dates, "(observed)" | the authority moves the day off (above) |
| Unnamed Easter / Pentecost Sundays | not listed | listed for most countries | a Sunday is listed only when the statute names it |
| FR Lundi de Pentecôte 2005–2007 | a jour férié | dropped | Code du travail L3133-1 never removed it; the journée de solidarité made it a working day by default only |
| NL | Bevrijdingsdag every year; no Goede Vrijdag | differs | Algemene termijnenwet art. 3(1); Good Friday counts only for time limits (art. 3(2)) |
| FI | jouluaatto, juhannusaatto, pääsiäislauantai; no uudenvuodenaatto | no pääsiäislauantai | vuosilomalaki 162/2005 § 4(3) |
| CA | federal (Canada Labour Code): Thanksgiving, Remembrance Day, Boxing Day | national days only | the federal general holidays |
| ES | fiestas nacionales only | Jueves Santo, regional "día sustituto" | regional days belong to the comunidades |
| AR | no Jueves Santo | listed | a día no laborable, at each employer's choice (Ley 27.399) |
| IE | no weekend substitutes | substitutes | OWTA s. 21: an entitlement, not a fixed date |
| Bank-only corpus days (DE/AT eves, MX, BR Carnaval, CL 31 Dec, …) | starters leave them out; `country-calendar … :types '(:bank)` gives them | mixed | not public holidays (#35) |
| USFED | 5 U.S.C. 6103 only: no executive-order closures (2018-12-05, 2025-01-09, 24 Dec 2019/2020/2024, 24 and 26 Dec 2025) | some included | those are closures, not legal public holidays |
| RU after the last decree | ст. 112 transfers projected (`ru-provisional-year-p`) | not projected | the statute applies until a decree changes it |
| BR Paixão de Cristo | every year | listed | Lei 9.093/1995 names it; the federal portarias keep it |
| GB | England and Wales | per subdivision | the `GB` registry key is the BFDA E&W list |
| CN / RU window weekends | every window day | weekdays only | the notices count them |
| Islamic days | listed dates, tabular "(estimated)" elsewhere | each country's own method | above |
| TW 勞動節 before 2026, IN restricted days, ID cuti bersama | not in the default calendar | category-dependent | not days off for that calendar's population |

## Sunrise / sunset–bound rules (lat/lon)

Jewish and Muslim ritual intervals are **not** civil midnight calendars — they need an `astro-location`:

| Tradition | Bound | API (`datetime-protocol`) |
|-----------|--------|---------------------------|
| Jewish day / Shabbat / yom tov start | Sunset | `jewish-day-begins`, `jewish-sunset` |
| Melacha permitted again | Nightfall (tzeit) | `jewish-nightfall`, `jewish-shabbat-interval`, `jewish-melacha-forbidden-p` |
| Islamic fast (Ramadan) | Fajr → Maghrib | `islamic-fasting-interval`, `islamic-fasting-p`, `islamic-fajr`, `islamic-maghrib` |
| Hindu “at sunrise” festivals | Sunrise at Delhi/Ujjain | `sunrise` + `+delhi+` / `+ujjain+` (gazetted dates still from DoPT) |

Reference loci: `+jerusalem+`, `+mecca+`, `+tokyo+`, `+beijing+`, `+delhi+`, `+ujjain+`.

## Statute-named `:observed` policies

| Keyword | Law | Effect |
|---------|-----|--------|
| `:us-federal-in-lieu` | 5 U.S.C. § 6103(b) + EO 11582 § 3(a) | Sat→Fri, Sun→Mon (Mon–Fri workweek) |
| `:uk-proclamation-substitute` | BFDA 1971 + Royal Proclamations | next free weekday; exclusive across rules |
| `:jp-furikae` | [祝日法](https://www8.cao.go.jp/chosei/shukujitsu/gaiyou.html) Art. 3(2) | **Sunday only** → 翌日 from 1973-04-12; chain over consecutive 祝日 from 2007-01-01 (平成19年法律第5号) |
| `:ru-tk-112-transfer` | ТК РФ ст. 112 ч. 2, ч. 5 | weekend∩holiday → next workday; **not** for 1–8 Jan from 2013; cancelled when a decree transfer's FROM is the holiday or that workday |
| `:nyse-rule-7-2` | NYSE Rule 7.2 | Sat→Fri, Sun→Mon, unless the Friday is the last weekday of its month (monthly / yearly accounting period) |

Calendar flag `:sandwich-holidays-p` + `:sandwich-authority` implements 祝日法 Art. 3(3) (国民の休日).

Russian long NY/May blocks = ТК fixed holidays + `:ru-tk-112-transfer` + annual decree transfers via `(russian-holidays-calendar :year 2026)` (FROM weekend → compensatory working day; TO → extra day off).

ID cuti bersama / KR 임시공휴일 / GB special proclamations attach the same way (`:year` → TO-only transfers; GB also sets `:suppressed-dates` when Spring/Early May BH is relocated).

## Not law by default

- `:bridge :adjacent` (Tue→Mon / Thu→Fri “puente”) — only when a rule’s `:authority` cites a bridge statute or binding instrument.
- Mechanical primitives (`:nearest-weekday`, `:next-weekday`, `:sunday-to-monday`, `:substitute-next`, …) — implementation atoms; starters must use statute-named policies + `:authority`.

## Exchange cash-session hours

Major-exchange RTH live in `data/exchanges/<MIC>.sexp` (eras + early-close rules).
Hours are exchange notices, not statutes. Full source table:
[`data/exchanges/ATTRIBUTION.md`](../data/exchanges/ATTRIBUTION.md).

Holidays come from the MIC's `:calendar` (XNYS / XNAS: `NYSE`). All exchange
queries (`exchange-trading-day-p`, `exchange-sessions-for-date`,
`exchange-session-bounds`, `exchange-open-p`) honour it. Eras end on the last
trading day; a day between two eras is closed.

### Exchange trading-holiday calendars (#49)

Since 0.39.0 (Western Europe; 0.40.0 the Nordics; 0.41.0 CEE, Athens and Istanbul; 0.43.0 XTKS, XOSE, XKRX and XTAI; 0.44.0 XHKG, XSHG, XSHE, XSGE, XINE, XDCE and XZCE; 0.45.0 XNSE, XBOM, XIMC and XASX; 0.46.0 XSES, XKLS, XIDX, XPHS, XBKK and XSTC; 0.47.0 BVMF, XTSE, XSAU and XTAE; 0.49.0 the CME family XCME, XCBT, XCEC and XNYM) a MIC can use the exchange's own holiday calendar instead of the
national civil one: `data/exchanges/calendars/<NAME>.sexp`, an
`exchange-holiday-calendar` whose `calendar-provenance` is `:exchange`. Each file
holds the exchange's recurring rules (`define-calendar` clause syntax, each with
`:authority`), the civil calendars it follows in an era (`:bases`, with `:except`
for holidays it trades), the family files it shares (`:include`, e.g. `EURONEXT`
for Amsterdam, Brussels, Lisbon and Paris), and its **notices**: yearly holiday
lists and one-off circulars, each with the days it closes, the holidays it opens,
its early closes and late opens. A notice closure wins over an opening in the same or an earlier notice; an opening
in a later notice revokes it (0.45.0: a partial-modification circular moving a
holiday, NSE/CMTR/57285). Notices win over the rules and bases. A family file's `:clock` (Euronext: CET) is
the zone its notice times are written in; exchange queries convert them to the
MIC's zone (Lisbon closes at 13:05 local on a Euronext 14:05 CET half day).
Years for which no exchange list was found are listed under `:gaps`.

Since 0.42.0 a notice can also
- open a **weekend day** (`:open` on a Saturday: TWSE make-up Saturdays, SHFE
  2002-09-28): the day trades with the hours era's weekday sessions, and
  `business-day-p` on the calendar is true;
- give one day **its own hours** (`:sessions (((Y M D) ((:open (H M) :close (H M)) …)
  "note"))`: KRX CSAT day 10:00–16:30, NSE Saturday sessions). The row opens the
  day and its hours are that day's regular hours, not an early close;
- hold **special sessions** apart from regular trading (`:special-sessions`, same
  shape: NSE/BSE Muhurat). They do not make a trading day;
  `exchange-special-sessions-for-date` lists them.

An hours era can give one weekday its own sessions with `:sunday` (like
`:friday` / `:saturday`) or `:days ((ISO-WEEKDAY session …) …)` (TASE Sunday
closes). A late-open rule with `:regular t` shapes the day's regular hours instead
of overlaying them (0.43.0: the KRX first trading day opens at 10:00,
`krx-first-trading-day`); with `:overnight nil` it also drops the night leg, and the
kinds `:every-day` (each day of `:from`–`:to`) and `:after-weekday-closure` (the
first trading day after a weekday holiday) express the SHFE/INE rule of no night
session on the evening before a statutory holiday (0.44.0). Rule functions named by data files live in
`src/exchange-date-functions.lisp`: `last-weekday-of-year`,
`krx-year-end-closing-day`, `hk-lunar-new-year-eve` and the TASE Hebrew-calendar
days (`il-purim`, `il-erev-pesach`, `il-erev-pesach-seventh`,
`il-memorial-day-observed`, `il-independence-day-observed`, `il-erev-shavuot`,
`il-tisha-bav-observed`, `il-erev-rosh-hashanah`, `il-erev-yom-kippur`,
`il-erev-sukkot`, `il-erev-simchat-torah`) on datetime-protocol's Hebrew
calendar. They are checked against every date of the TASE yearly Vacation
Schedules 2013–2028 (`scripts/generate_tase_hebrew_gold.py` →
`data/tests/exchanges/XTAE-hebrew-dates.sexp`).

Every notice records `:issued` / `:issued-uri`, `:published` / `:published-uri`
and `:published-in` as decree rows do (#93), or a `:dates-note` saying why a date
is NIL (many exchange calendar pages carry no date). Notices known only from a
copy carry `:confidence :secondary`.

The cross-check is Python `exchange_calendars`
(`scripts/generate_exchange_gold.py` → `data/tests/exchanges/<MIC>-gold.sexp`):
every session, the regular hours, every early close and late open, from the
first year with an exchange list to 2028 (2026 where its tables stop). Where the
exchange's notice differs, the notice wins and the day is a row of
`data/tests/exchanges/differences.sexp` with the reason and the notice's URL;
`tests/exchange-gold-test.lisp` fails on any other difference, and on a row that
no longer differs. Before the gold's first year the rules are applied unverified.
`docs/COVERAGE.md` lists each MIC's calendar, notices, gold range and recorded
differences.

### CME Globex (#48, 0.49.0)

`CME` (family) holds CME Group's Globex holidays: closures (New Year's Day
Sunday→Monday, Good Friday, Christmas nearest weekday) as `:rules`, the Globex
holidays that trade without a settlement as `:no-settlement-rules` (MLK,
Presidents, Memorial, Juneteenth from 2022 with a Saturday moving to no weekday,
Independence nearest weekday, Labor, Thanksgiving), and one notice per yearly
CME Globex holiday schedule 2009–2022 (cmegroup.com holiday calendar; Wayback
copies, since cmegroup.com refuses automated fetches), each with a `:groups`
section per product group: closures, openings (Good Friday sessions 2010, 2012,
2015, 2021), no-settlement and settlement days, early closes and halts, per-day
hours (05:00 CT opens after New Year's / Christmas 2009–2013, grains 08:30 opens
with no night session). 2018-12-05 and 2025-01-09 (National Days of Mourning)
are CME press-release / trading-schedule notices; 2023–2027 are CME Clearing
holiday advisories and the trading-hours page (Good Friday 2023 and 2026
abbreviated equity sessions without a settlement). The product-group calendars
`CME-EQUITY`, `CME-INTEREST-RATE`, `CME-FX`, `CME-ENERGY`, `CME-METALS` and
`CME-GRAINS` include it; `CME-GRAINS` also closes the no-settlement holidays.
The hours files give each group's regular close by era as the schedules print
it (equity 15:15 → 16:15 at the end of 2012 → 16:00 after Labor Day 2015;
energy/metals 16:15 → 16:00; grains 13:15 / 14:00 / 13:15 / 13:20) and, from
2023, the 2021–2022 halt and early-close pattern as rules (unverified: CME
publishes no schedule files after 2022). Each extracted schedule day is gold
(`data/tests/exchanges/CME-notices.sexp`, `tests/cme-calendar-test.lisp`).

| MIC | Current RTH | Last hour-change |
|-----|-------------|------------------|
| XNYS / XNAS | 09:30–16:00 ET | 1985-09-30 open 09:30 (NYSE timeline) |
| XCME / XNYM / XCEC | 17:00–16:00 CT (Globex, labelled by close) | equity, energy, metals close 16:15 → 16:00 after Labor Day 2015 |
| XCBT (grains) | 19:00–07:45 / 08:30–13:20 CT | 13:15 → 13:20 in 2015 |
| XLON | 08:00–16:30 | SETS 1997-10-20 |
| XTKS | 09:00–11:30 / 12:30–15:30 | JPX arrowhead 4.0 2024-11-05 |
| XHKG | 09:30–12:00 / 13:00–16:00 | HKEX phase 2 2012-03-05 |
| XSHG / XSHE | 09:30–11:30 / 13:00–15:00 | 1990/1991 |
| XETR | 09:00–17:30 | Xetra to 20:00 2000-06-02 – 2003-10-31 |
| XPAR | 09:00–17:30 | Euronext 2007-02-19 (continuous to 17:30) |
| XASX | 10:00–16:00 | SEATS 1987-10-19 |
| XTSE | 09:30–16:00 | TSX market hours (16:00 close in 2000 per TSE notice 2000-011) |
| XNSE | 09:15–15:30 | SEBI pre-open 2010-10-18 |
| BVMF | 10:00–17:00 / 18:00 | B3 OCs: 18:00 on US standard time from 2019-11-04 |
| XKRX | 09:00–15:30 | KRX 2016-08-01 |
| XSES | 09:00–12:00 / 13:00–17:00 | lunch restored 2017-11-13 |
| XAMS XBRU XMIL XMAD | 09:00–17:30 | Euronext / Borsa Italiana / BME cash |
| XLIS | 08:00–16:30 Lisbon | Euronext CET clock |
| XDUB | 08:00–16:28 | Euronext Dublin local (closing auction to 16:28–16:30) |
| XSWX | 09:00–17:30 | SIX shares |
| XSTO / XCSE / XHEL / XICE | 09:00–17:30 / 09:00–17:00 / 10:00–18:30 / 09:30–15:30 | SAXESS 2004-09-27; Iceland 2010-01-04 |
| XOSL / XWAR | 09:00–16:20 / 09:00–16:50 | Oslo 2012-08-06 / GPW UTP 2013-04-15 |
| XIST | 10:00–18:00 | lunch break removed 2019-10-04 |
| XTAI | 09:00–13:30 | TWSE 2001-01-02 |
| XBKK | 10:00–12:30 / 14:00–16:30 | SET 2024-03-25; holidays `TH-BANK` (#40) |
| XIDX | 09:00–12:00 / 13:30–15:50 | 2013-01-02; Friday shorter |
| XPHS | 09:30–12:00 / 13:30–15:30 | PSE 2012-01-02 |
| XSAU | 10:00–15:00 Sun–Thu | Tadawul 2016-04-03; weekend flip 2013-06-29 |
| XCME / XNYM / XCEC | 17:00–16:00 CT overnight | CME Globex |
| IFEU | 01:00–23:00 London | ICE Brent |
| XLME | 01:00–19:00 | LMEselect |
| XSGE | night 21:00–01:00 + day breaks | SHFE metals |
| XIMC | 09:00–23:30 | MCX non-agri |

`(find-exchange "XNYS")`, `(exchange-sessions-for-date ex date)`,
`(exchange-session-bounds "XTKS" date)`, `(exchange-open-p "XHKG" instant)`.
Reload after editing sexp: `(load-all-exchange-hours t)`.
