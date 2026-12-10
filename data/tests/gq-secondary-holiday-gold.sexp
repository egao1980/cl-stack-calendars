;; Equatorial Guinea public holidays 2015-2024: secondary lists for GQ, issue #166.
;; Regenerate: uv run --no-project python -I scripts/generate_caribbean_holiday_gold.py GQ
;; :days lists every holiday as (YEAR MONTH DAY NAME); any other day is not one.
(
 :country "GQ"
 :generated "2026-12-10"
 :from 2015 :to 2024
 :confidence :secondary
 :gaps (2016 2017 2018 2019 2020 2021 2022 2023)
 :weekends ((nil 6 7))
 :sources
 (
  (:title "Decreto Núm. 9/2.007, de fecha 5 de Febrero, por el que se Fijan los Días Feriados en la República de Guinea Ecuatorial, Decreto 9/2007, arts. 1-5, Disposición Adicional/Derogatoria/Final" :uri "https://boe.gob.gq/files/Decreto%20de%20Fijaci%C3%B3n%20de%20los%20D%C3%ADas%20Feriados%20en%20Guinea%20Ecuatorial.pdf")
  (:title "Official list 2015" :uri "https://web.archive.org/web/20250421105147/https://www.guineainfomarket.com/gobierno/2015/01/01/calendario-laboral-de-guinea-ecuatorial-2015/")
  (:title "Official list 2024" :uri "https://web.archive.org/web/20250504175804/https://www.guineainfomarket.com/business/2024/03/29/calendario-laboral-de-guinea-ecuatorial-2024/")
 )
 :statute-added
 (
  ("2015-04-02" "Jueves Santo" "Easter 2015 was 5 April; the reprint prints Jueves Santo on 3 April")
  ("2015-06-04" "Corpus Christi" "Decreto 9/2007 art. 2 C; the reprint leaves it out")
  ("2024-12-09" "Inmaculada Concepción (Sunday 8 Dec)" "Decreto 9/2007 art. 4: the next working day; the reprint prints no substitutes")
 )
 :statute-removed
 (
  ("2015-04-04" "Easter 2015 was 5 April: Viernes Santo is 3 April (the reprint prints 4 April)")
 )
 :days
 (
  (2015 1 1 "Año Nuevo")
  (2015 3 8 "Día Internacional de la Mujer")
  (2015 4 2 "Jueves Santo")
  (2015 4 3 "Jueves Santo (as printed)")
  (2015 5 1 "Día Internacional del Trabajo")
  (2015 5 25 "Día de la liberación Africana")
  (2015 6 4 "Corpus Christi")
  (2015 6 5 "Natalicio de S.E. Obiang Nguema Mbasogo")
  (2015 8 3 "Día de las Fuerzas Armadas")
  (2015 8 15 "Día de la Constitución")
  (2015 10 12 "Día de la Independencia Nacional")
  (2015 12 8 "Inmaculada Concepción")
  (2015 12 25 "Día de Navidad")
  (2024 1 1 "Año Nuevo")
  (2024 3 8 "Día Internacional de la Mujer")
  (2024 3 28 "Jueves Santo")
  (2024 3 29 "Viernes Santo")
  (2024 5 1 "Día Internacional del Trabajo")
  (2024 5 25 "Día de la liberación Africana")
  (2024 5 30 "Día del Corpus Christi")
  (2024 6 5 "Natalicio de S.E. Obiang Nguema Mbasogo")
  (2024 8 3 "Día de las Fuerzas Armadas")
  (2024 8 15 "Día de la Constitución. Carta Magna de Akonibe")
  (2024 10 12 "Día de la Independencia Nacional")
  (2024 12 8 "Inmaculada Concepción")
  (2024 12 9 "Inmaculada Concepción (Sunday 8 Dec)")
  (2024 12 25 "Día de Navidad")
 ))
