;;;; Adjudicated name differences between the old engine (to 0.55.x; its
;;;; answers frozen in legacy-oracle.sexp) and the logic engine (#150 phase 3):
;;;; days both call a holiday, under different names, 1990-2050, every
;;;; registered rule calendar and exchange rule set, every per-year constructor
;;;; on its own year. The sweep (CAL_LOGIC_SWEEP=1, test
;;;; sweep-against-frozen-oracle) fails on a name difference not listed here
;;;; and on a listed one that went away.
;;;;
;;;; :engine / :shadow   the name each side gives (HOLIDAY-P's second value)
;;;; :class              why they differ; the logic engine is right in every class:
;;;;
;;;;   :adjacent-year  The engine's HOLIDAY-P returns the first of the year maps
;;;;                   Y-1, Y, Y+1 that names the day, so a holiday a rule of
;;;;                   the year before puts on 1 January (Eid al-Adha day 2-4 of
;;;;                   2006 on 1 Jan 2007) hides New Year's Day. Both rules hold;
;;;;                   coinciding holidays keep every name (docs/LOGIC-MIGRATION.md
;;;;                   §1.1 item 6).
;;;;   :coinciding-rows  Two rows of the year's official list on one day (BD
;;;;                   Bangladesh Bank / Ministry lists, IN DoPT O.M.s); the
;;;;                   engine names a decree day after its first row only. :uri
;;;;                   is the list the rows come from.
;;;;   :th-weekend-substitute  Sat 31 Dec and Sun 1 Jan get one substitute
;;;;                   Monday (มติ ครม. 1 พ.ค. 2544, ว 83); the engine's pass of the
;;;;                   year before does not see 1 January. BOT's own name for
;;;;                   2006-01-02 covers both days: "ชดเชยวันขึ้นปีใหม่ (วันเสาร์ 31
;;;;                   ธันวาคม 2548 และ 1 มกราคม 2549)" (:uri, the BOT list).
;;;;   :jp-art-3-3     国民の祝日に関する法律 第3条第3項 as enacted by 昭和60年法律第103号
;;;;                   (in force to 2006-12-31): "その前日及び翌日が「国民の祝日」である日
;;;;                   （日曜日にあたる日及び前項に規定する休日にあたる日を除く。）は、休日とする".
;;;;                   A 振替休日 (第2項) is no 国民の休日: 4 May 1992 and 1998 (3 May a
;;;;                   Sunday) are 振替休日 only. The engine calls them 国民の休日.
;;;;   :issue-159      MY-KUL 2007-01-01 is New Year's Day; the engine puts the
;;;;                   s. 3 substitute for 31 Dec 2006 there (#159, see
;;;;                   adjudicated-differences.sexp).

((:calendar "AE" :date "2007-01-01"
  :engine "Eid al-Adha"
  :shadow "Eid al-Adha; New Year's Day"
  :class :adjacent-year)
 (:calendar "BD" :date "2003-05-14"
  :engine "Eid-e-Miladunnabi"
  :shadow "Buddha Purnima; Eid-e-Miladunnabi"
  :class :coinciding-rows :uri "https://web.archive.org/web/20190619202429id_/https://www.bb.org.bd/mediaroom/circulars/dos/jan0603dbod01.pdf")
 (:calendar "BD" :date "2004-05-03"
  :engine "Eid-e-Miladunnabi"
  :shadow "Buddha Purnima; Eid-e-Miladunnabi"
  :class :coinciding-rows :uri "https://web.archive.org/web/20190619202737id_/https://www.bb.org.bd/mediaroom/circulars/dos/dec2803os17.pdf")
 (:calendar "BD" :date "2010-09-10"
  :engine "Jumatul Bida"
  :shadow "Eid-ul-Fitr (day before); Jumatul Bida"
  :class :coinciding-rows :uri "https://web.archive.org/web/20190619223610id_/https://www.bb.org.bd/mediaroom/circulars/dos/dec072009dosl22e.pdf")
 (:calendar "BD" :date "2015-07-17"
  :engine "Jumatul Bida"
  :shadow "Eid-ul-Fitr (day before); Jumatul Bida"
  :class :coinciding-rows :uri "https://web.archive.org/web/20150326052116id_/http://www.mopa.gov.bd/uploads/2015/archive/file121/reg4-2014-246.PDF")
 (:calendar "BD" :date "2017-06-23"
  :engine "Shab-e-Qadr"
  :shadow "Jumatul Bida; Shab-e-Qadr"
  :class :coinciding-rows :uri "https://objectstorage.ap-dcc-gazipur-1.oraclecloud15.com/n/axvjbnqprylg/b/V2Ministry/o/office-mopa/2024/12/59e7a2cb75364014acc5862bf3164f98.PDF")
 (:calendar "BD" :date "2018-06-15"
  :engine "Eid-ul-Fitr (day before/after)"
  :shadow "Eid-ul-Fitr (day before/after); Jumatul Bida"
  :class :coinciding-rows :uri "https://objectstorage.ap-dcc-gazipur-1.oraclecloud15.com/n/axvjbnqprylg/b/V2Ministry/o/office-mopa/2024/12/224854f77483437c989f76ba8f63aec3.PDF")
 (:calendar "BD" :date "2022-04-29"
  :engine "Shab-e-Qadr"
  :shadow "Jumatul Bida; Shab-e-Qadr"
  :class :coinciding-rows :uri "https://objectstorage.ap-dcc-gazipur-1.oraclecloud15.com/n/axvjbnqprylg/b/V2Ministry/o/office-mopa/2024/12/78e441fd68d2412d9fe84bfa46a5b130.PDF")
 (:calendar "BD" :date "2023-04-21"
  :engine "Eid-ul-Fitr (day before/after)"
  :shadow "Eid-ul-Fitr (day before/after); Jumatul Bida"
  :class :coinciding-rows :uri "https://objectstorage.ap-dcc-gazipur-1.oraclecloud15.com/n/axvjbnqprylg/b/V2Ministry/o/office-mopa/2024/12/494fc5521c7c4e38aef7111ee1db5805.pdf")
 (:calendar "BD" :date "2025-03-28"
  :engine "Shab-e-Qadr"
  :shadow "Jumatul Bida; Shab-e-Qadr"
  :class :coinciding-rows :uri "https://objectstorage.ap-dcc-gazipur-1.oraclecloud15.com/n/axvjbnqprylg/b/V2Ministry/o/office-mopa/2024/12/d26ba76529fb4c449c71df7dd208f4c2.PDF")
 (:calendar "BD" :date "2026-03-20"
  :engine "Eid-ul-Fitr (2 days before/after)"
  :shadow "Eid-ul-Fitr (2 days before/after); Jumatul Bida"
  :class :coinciding-rows :uri "https://objectstorage.ap-dcc-gazipur-1.oraclecloud15.com/n/axvjbnqprylg/b/V2Ministry/o/office-mopa/2024/12/209c6283d9234a0fa8f1f30b90068b57.pdf")
 (:calendar "BD" :date "2027-05-20"
  :engine "Eid-ul-Adha (2 days before / 3 after)"
  :shadow "Buddha Purnima; Eid-ul-Adha (2 days before / 3 after)"
  :class :coinciding-rows :uri "https://objectstorage.ap-dcc-gazipur-1.oraclecloud15.com/n/axvjbnqprylg/b/V2Ministry/o/office-mopa/2026/10/03fc1c89-fd52-46a7-abca-d5d373663001.pdf")
 (:calendar "DZ" :date "2007-01-01"
  :engine "Aïd El Adha (estimated)"
  :shadow "Aïd El Adha (estimated); Premier janvier"
  :class :adjacent-year)
 (:calendar "IN" :date "2008-04-14"
  :engine "Ram Navami (Vaisnava)"
  :shadow "Birthday of Dr. B.R. Ambedkar; Ram Navami (Vaisnava)"
  :class :coinciding-rows :uri "https://web.archive.org/web/20101129151245id_/http://persmin.gov.in/HolidayList/2008_Eng.pdf")
 (:calendar "IN" :date "2022-04-14"
  :engine "Mahavir Jayanti"
  :shadow "Birthday of Dr. B.R. Ambedkar; Mahavir Jayanti"
  :class :coinciding-rows :uri "https://web.archive.org/web/20220218080122id_/https://dopt.gov.in/sites/default/files/holiday%20list%202022..pdf")
 (:calendar "IQ" :date "2007-01-01"
  :engine "عيد الأضحى (estimated)"
  :shadow "رأس السنة الميلادية; عيد الأضحى (estimated)"
  :class :adjacent-year)
 (:calendar "JO" :date "2007-01-01"
  :engine "Eid al-Adha"
  :shadow "Eid al-Adha; New Year's Day"
  :class :adjacent-year)
 (:calendar "JP" :date "1992-05-04"
  :engine "国民の休日"
  :shadow "振替休日"
  :class :jp-art-3-3 :uri "https://www.shugiin.go.jp/internet/itdb_housei.nsf/html/houritsu/10319851227103.htm")
 (:calendar "JP" :date "1998-05-04"
  :engine "国民の休日"
  :shadow "振替休日"
  :class :jp-art-3-3 :uri "https://www.shugiin.go.jp/internet/itdb_housei.nsf/html/houritsu/10319851227103.htm")
 (:calendar "KW" :date "2007-01-01"
  :engine "عيد الأضحى (estimated)"
  :shadow "رأس السنة الميلادية; عيد الأضحى (estimated)"
  :class :adjacent-year)
 (:calendar "MY-KUL" :date "2007-01-01"
  :engine "Cuti (Akta 369 s. 3)"
  :shadow "Tahun Baharu"
  :class :issue-159 :uri "https://lawplayer.com/my/act/act-369")
 (:calendar "NG" :date "2007-01-01"
  :engine "Id el Kabir (estimated)"
  :shadow "Id el Kabir (estimated); New Year's Day"
  :class :adjacent-year)
 (:calendar "SD" :date "2007-01-01"
  :engine "Eid al-Adha"
  :shadow "Eid al-Adha; Independence Day"
  :class :adjacent-year)
 (:calendar "TH" :date "2006-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "TH" :date "2012-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "TH" :date "2017-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "TH" :date "2023-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "TH" :date "2034-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "TH" :date "2040-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "TH" :date "2045-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "TH-BANK" :date "2006-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "TH-BANK" :date "2012-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "TH-BANK" :date "2017-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "TH-BANK" :date "2023-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "TH-BANK" :date "2034-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "TH-BANK" :date "2040-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "TH-BANK" :date "2045-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "TR" :date "2007-01-01"
  :engine "Kurban Bayramı"
  :shadow "Kurban Bayramı; Yılbaşı"
  :class :adjacent-year)
 (:calendar "india-holidays-calendar :year" :date "2008-04-14"
  :engine "Ram Navami (Vaisnava)"
  :shadow "Birthday of Dr. B.R. Ambedkar; Ram Navami (Vaisnava)"
  :class :coinciding-rows :uri "https://web.archive.org/web/20101129151245id_/http://persmin.gov.in/HolidayList/2008_Eng.pdf")
 (:calendar "india-holidays-calendar :year" :date "2022-04-14"
  :engine "Mahavir Jayanti"
  :shadow "Birthday of Dr. B.R. Ambedkar; Mahavir Jayanti"
  :class :coinciding-rows :uri "https://web.archive.org/web/20220218080122id_/https://dopt.gov.in/sites/default/files/holiday%20list%202022..pdf")
 (:calendar "thailand-holidays-calendar :year" :date "2006-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "thailand-holidays-calendar :year" :date "2012-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "thailand-holidays-calendar :year" :date "2017-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "thailand-holidays-calendar :year" :date "2023-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "thailand-holidays-calendar :year" :date "2034-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "thailand-holidays-calendar :year" :date "2040-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "thailand-holidays-calendar :year" :date "2045-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "thailand-bank-holidays-calendar :year" :date "2006-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "thailand-bank-holidays-calendar :year" :date "2012-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "thailand-bank-holidays-calendar :year" :date "2017-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "thailand-bank-holidays-calendar :year" :date "2023-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "thailand-bank-holidays-calendar :year" :date "2034-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "thailand-bank-holidays-calendar :year" :date "2040-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "thailand-bank-holidays-calendar :year" :date "2045-01-02"
  :engine "Substitute for New Year's Eve (วันสิ้นปี)"
  :shadow "Substitute for New Year's Eve (วันสิ้นปี) and New Year's Day (วันขึ้นปีใหม่)"
  :class :th-weekend-substitute :uri "https://web.archive.org/web/20210802id_/https://www.bot.or.th/Thai/FinancialInstitutions/FIholiday/Pages/2006.aspx")
 (:calendar "bangladesh-holidays-calendar :year" :date "2003-05-14"
  :engine "Eid-e-Miladunnabi"
  :shadow "Buddha Purnima; Eid-e-Miladunnabi"
  :class :coinciding-rows :uri "https://web.archive.org/web/20190619202429id_/https://www.bb.org.bd/mediaroom/circulars/dos/jan0603dbod01.pdf")
 (:calendar "bangladesh-holidays-calendar :year" :date "2004-05-03"
  :engine "Eid-e-Miladunnabi"
  :shadow "Buddha Purnima; Eid-e-Miladunnabi"
  :class :coinciding-rows :uri "https://web.archive.org/web/20190619202737id_/https://www.bb.org.bd/mediaroom/circulars/dos/dec2803os17.pdf")
 (:calendar "bangladesh-holidays-calendar :year" :date "2010-09-10"
  :engine "Jumatul Bida"
  :shadow "Eid-ul-Fitr (day before); Jumatul Bida"
  :class :coinciding-rows :uri "https://web.archive.org/web/20190619223610id_/https://www.bb.org.bd/mediaroom/circulars/dos/dec072009dosl22e.pdf")
 (:calendar "bangladesh-holidays-calendar :year" :date "2015-07-17"
  :engine "Jumatul Bida"
  :shadow "Eid-ul-Fitr (day before); Jumatul Bida"
  :class :coinciding-rows :uri "https://web.archive.org/web/20150326052116id_/http://www.mopa.gov.bd/uploads/2015/archive/file121/reg4-2014-246.PDF")
 (:calendar "bangladesh-holidays-calendar :year" :date "2017-06-23"
  :engine "Shab-e-Qadr"
  :shadow "Jumatul Bida; Shab-e-Qadr"
  :class :coinciding-rows :uri "https://objectstorage.ap-dcc-gazipur-1.oraclecloud15.com/n/axvjbnqprylg/b/V2Ministry/o/office-mopa/2024/12/59e7a2cb75364014acc5862bf3164f98.PDF")
 (:calendar "bangladesh-holidays-calendar :year" :date "2018-06-15"
  :engine "Eid-ul-Fitr (day before/after)"
  :shadow "Eid-ul-Fitr (day before/after); Jumatul Bida"
  :class :coinciding-rows :uri "https://objectstorage.ap-dcc-gazipur-1.oraclecloud15.com/n/axvjbnqprylg/b/V2Ministry/o/office-mopa/2024/12/224854f77483437c989f76ba8f63aec3.PDF")
 (:calendar "bangladesh-holidays-calendar :year" :date "2022-04-29"
  :engine "Shab-e-Qadr"
  :shadow "Jumatul Bida; Shab-e-Qadr"
  :class :coinciding-rows :uri "https://objectstorage.ap-dcc-gazipur-1.oraclecloud15.com/n/axvjbnqprylg/b/V2Ministry/o/office-mopa/2024/12/78e441fd68d2412d9fe84bfa46a5b130.PDF")
 (:calendar "bangladesh-holidays-calendar :year" :date "2023-04-21"
  :engine "Eid-ul-Fitr (day before/after)"
  :shadow "Eid-ul-Fitr (day before/after); Jumatul Bida"
  :class :coinciding-rows :uri "https://objectstorage.ap-dcc-gazipur-1.oraclecloud15.com/n/axvjbnqprylg/b/V2Ministry/o/office-mopa/2024/12/494fc5521c7c4e38aef7111ee1db5805.pdf")
 (:calendar "bangladesh-holidays-calendar :year" :date "2025-03-28"
  :engine "Shab-e-Qadr"
  :shadow "Jumatul Bida; Shab-e-Qadr"
  :class :coinciding-rows :uri "https://objectstorage.ap-dcc-gazipur-1.oraclecloud15.com/n/axvjbnqprylg/b/V2Ministry/o/office-mopa/2024/12/d26ba76529fb4c449c71df7dd208f4c2.PDF")
 (:calendar "bangladesh-holidays-calendar :year" :date "2026-03-20"
  :engine "Eid-ul-Fitr (2 days before/after)"
  :shadow "Eid-ul-Fitr (2 days before/after); Jumatul Bida"
  :class :coinciding-rows :uri "https://objectstorage.ap-dcc-gazipur-1.oraclecloud15.com/n/axvjbnqprylg/b/V2Ministry/o/office-mopa/2024/12/209c6283d9234a0fa8f1f30b90068b57.pdf")
 (:calendar "bangladesh-holidays-calendar :year" :date "2027-05-20"
  :engine "Eid-ul-Adha (2 days before / 3 after)"
  :shadow "Buddha Purnima; Eid-ul-Adha (2 days before / 3 after)"
  :class :coinciding-rows :uri "https://objectstorage.ap-dcc-gazipur-1.oraclecloud15.com/n/axvjbnqprylg/b/V2Ministry/o/office-mopa/2026/10/03fc1c89-fd52-46a7-abca-d5d373663001.pdf")
 (:calendar "kuala-lumpur-holidays-calendar :year" :date "2007-01-01"
  :engine "Cuti (Akta 369 s. 3)"
  :shadow "Tahun Baharu"
  :class :adjacent-year)
 (:calendar "algeria-holidays-calendar :year" :date "2007-01-01"
  :engine "Aïd El Adha (estimated)"
  :shadow "Aïd El Adha (estimated); Premier janvier"
  :class :adjacent-year)
 (:calendar "kuwait-holidays-calendar :year" :date "2007-01-01"
  :engine "عيد الأضحى (estimated)"
  :shadow "رأس السنة الميلادية; عيد الأضحى (estimated)"
  :class :adjacent-year)
 (:calendar "iraq-holidays-calendar :year" :date "2007-01-01"
  :engine "عيد الأضحى (estimated)"
  :shadow "رأس السنة الميلادية; عيد الأضحى (estimated)"
  :class :adjacent-year)
 (:calendar "nigeria-holidays-calendar :year" :date "2007-01-01"
  :engine "Id el Kabir (estimated)"
  :shadow "Id el Kabir (estimated); New Year's Day"
  :class :adjacent-year))
