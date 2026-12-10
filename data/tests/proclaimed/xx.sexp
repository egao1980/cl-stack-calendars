;;;; Test fixture for LOAD-PROCLAIMED-DAYS (tests/list-kinds-test.lisp): an
;;;; imaginary country "XX". Not a calendar; the format is docs/NEW-COUNTRY.md.
(
 (:year 2024
  :confidence :primary
  :authority "Decree No. 1/2023 (test fixture)" :uri "https://example.org/decree-1-2023"
  :issued (2023 11 2) :published (2023 11 3)
  :holidays ((:date (2024 4 10) :name "Election Day")
             (:date (2024 12 30) :name "Bridge day"
              :authority "Decree No. 9/2024 (test fixture)" :uri "https://example.org/decree-9-2024"
              :issued (2024 10 1) :published (2024 10 4)))
  :suppressed ((:date (2024 5 1) :name "Labour Day moved"))
  :working ((:date (2024 12 28) :name "Saturday worked for 30 December")))
 (:year 2025
  :confidence :secondary
  :authority "News report of Decree No. 4/2024 (test fixture)" :uri "https://example.org/news"
  :issued nil :published nil :dates-note "decree dates not found"
  :holidays ((:date (2025 1 2) :name "New Year bridge"))))
