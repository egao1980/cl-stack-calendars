;; Tonga public holidays 2021-2026: official lists for TO, issue #166.
;; Regenerate: uv run --no-project python -I scripts/generate_caribbean_holiday_gold.py TO
;; :days lists every holiday as (YEAR MONTH DAY NAME); any other day is not one.
(
 :country "TO"
 :generated "2026-12-10"
 :from 2021 :to 2026
 :gaps (2022 2023 2024 2025)
 :weekends ((nil 6 7))
 :sources
 (
  (:title "Public Holidays Act (Cap. 8.11, 2020 Revised Edition; formerly Cap. 51, 1988 Rev.), Cap. 8.11" :uri "https://ago.gov.to/cms/images/LEGISLATION/PRINCIPAL/1919/1919-0008/PublicHolidaysAct_3.pdf")
  (:title "Public Holidays (Amendment) Act 2010 (Act No. 10 of 2010), Act 10 of 2010" :uri "https://www.paclii.org/to/legis/num_act/pha2010243/")
  (:title "Public Holidays (Amendment) Act 2013 (Act No. 5 of 2013), Act 5 of 2013" :uri "https://www.paclii.org/to/legis/num_act/pha2013243/")
  (:title "Public Holidays Act, 1988 Revised Edition (Cap. 51), Cap. 51" :uri "https://archive.org/details/tonga-public-holidays-act-1")
  (:title "Official list 2021" :uri "http://web.archive.org/web/20201101134029/https://www.gov.to/press-release/tonga-public-holidays-for-2021/")
  (:title "Official list 2026" :uri "https://pmo.gov.to/wp-content/uploads/2025/11/Public-Holidays-for-2026.pdf")
 )
 :statute-added
 (
  ("2021-12-26" "Boxing Day (Sunday)" "Cap. 8.11 s. 2(a): the day immediately succeeding Christmas Day, not moved; the PMO list prints only the Monday Cabinet added")
  ("2026-06-26" "200th year of the arrival of Christianity" "Cabinet special day (s. 2(b)), after the November 2025 list (Matangi Tonga, secondary)")
 )
 :days
 (
  (2021 1 1 "New Year's Day")
  (2021 4 2 "Good Friday")
  (2021 4 5 "Easter Monday")
  (2021 4 25 "ANZAC Day")
  (2021 6 7 "Emancipation Day")
  (2021 7 5 "Official Birthday of His Majesty King Tupou VI")
  (2021 9 17 "Birthday of HRH The Crown Prince Tupoutoʻa-ʻUlukalala")
  (2021 11 8 "Constitutional Day")
  (2021 12 6 "King Tupou I Day")
  (2021 12 25 "Christmas Day")
  (2021 12 26 "Boxing Day (Sunday)")
  (2021 12 27 "Boxing Day")
  (2026 1 1 "New Year's Day")
  (2026 4 3 "Good Friday")
  (2026 4 6 "Easter Monday")
  (2026 4 25 "ANZAC Day")
  (2026 6 8 "Emancipation Day")
  (2026 6 26 "200th year of the arrival of Christianity")
  (2026 7 4 "Official Birthday of His Majesty King Tupou VI")
  (2026 9 17 "Birthday of HRH The Crown Prince Tupoutoʻa-ʻUlukalala")
  (2026 11 2 "Constitutional Day")
  (2026 12 7 "Anniversary of the Coronation of H.M King George Tupou I")
  (2026 12 25 "Christmas Day")
  (2026 12 26 "Boxing Day")
 ))
