(in-package #:cl-stack-calendars)

;;;; Paraguay and Puerto Rico (#166): statute days as rules, decrees as
;;;; data/<cc>/proclaimed.sexp (tests/americas-small-holiday-gold-test.lisp).
;;;; docs/NEW-COUNTRY.md.

;;; --- Paraguay ------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +py-ley-8+
    "Ley N° 8/90 art. 1 (to 2025-09-02), https://www.bacn.gov.py/leyes-paraguayas/2358/ley-n-8-por-la-cual-se-determinan-los-feriados-de-la-republica-br; Ley N° 7544/2025 art. 1 (from 2025-09-03), https://www.bacn.gov.py/leyes-paraguayas/12908/ley-n-7544-2025")
  (defparameter +py-movable+
    "Ley N° 8/90 art. 1; Ley N° 7544/2025 arts. 1-3. Moved to a Monday only by decree (Ley 1723/2001, then Ley 7544/2025 art. 3): data/py/proclaimed.sexp"))

(define-calendar paraguay-holidays-calendar
    (:register "PY" :constructor paraguay-holidays-calendar :coverage (2000))
  ;; No weekend substitute: a holiday moves only by decree (rows). Asuetos
  ;; (civil-service days off) are working days (Ley 7544/2025 art. 7), out of
  ;; scope.
  (:fixed "Año Nuevo" 1 1 :authority #.+py-ley-8+)
  (:fixed "Día de los Héroes de la Patria" 3 1 :authority #.+py-movable+)
  (:easter "Jueves Santo" -3 :authority #.+py-ley-8+)
  (:easter "Viernes Santo" -2 :authority #.+py-ley-8+)
  (:fixed "Día de los Trabajadores" 5 1 :authority #.+py-ley-8+)
  (:fixed "Día de la Independencia Nacional (14 de mayo)" 5 14 :from 2012
   :authority "Ley N° 4531/2011 art. 1 (from 2012), https://www.bacn.gov.py/leyes-paraguayas/3831/ley-n-4531-restablece-el-dia-14-de-mayo-de-cada-a-o-como-feriado-nacional-br; Ley N° 7544/2025 art. 1")
  (:fixed "Día de la Independencia Nacional" 5 15 :authority #.+py-ley-8+)
  (:fixed "Día de la Paz del Chaco" 6 12 :authority #.+py-movable+)
  (:fixed "Día de la Jura de la Constitución Nacional" 6 20 :from 2026
   :authority "Ley N° 7544/2025 arts. 1-3 (in force 2025-09-03; first kept 2026); moved by decree (data/py/proclaimed.sexp)")
  (:fixed "Día de la Fundación de Asunción" 8 15
   :authority "Ley N° 8/90 art. 1 (movable by decree under Ley 1723/2001); Ley N° 7544/2025 arts. 1-2 (not movable)")
  (:fixed "Día de la Victoria de Boquerón" 9 29
   :authority "Ley N° 715/95 and Ley N° 1601/2000 (permanent from 2000-09-28); Ley N° 7544/2025 arts. 1-3; moved by decree (data/py/proclaimed.sexp)")
  (:fixed "Día de la Virgen de Caacupé" 12 8 :authority #.+py-ley-8+)
  (:fixed "Día de la Navidad" 12 25 :authority #.+py-ley-8+))

(define-proclaimed-days "PY" paraguay-holidays-calendar "py/proclaimed.sexp"
  ;; Moves need the decree: years with moves known only from aggregators are
  ;; :provisional; years with no move found are :secondary (Ley 1723/2001
  ;; allowed one).
  :years ((2000 2000 :primary) (2001 2012 :secondary)
          (2014 2016 :provisional) (2018 2019 :provisional) (2020 2020 :secondary)
          (2021 2021 :provisional) (2023 2024 :provisional) (2027 nil :provisional)))

;;; --- Puerto Rico -----------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +pr-art-387+
    "Código Político de 1902 art. 387 (1 L.P.R.A. § 71) and Ley 88-1969 § 1, as amended by Ley 111-2014 (29 Jul 2014); text from LexJuris (unofficial), https://www.lexjuris.com/lexlex/Leyes2014/lexl2014111.htm"))

(define-calendar puerto-rico-holidays-calendar
    (:register "PR" :constructor puerto-rico-holidays-calendar :coverage (2015))
  ;; From 2015, the first full year under Ley 111-2014 (the earlier text was
  ;; not read). The Sunday rule of art. 387 on the fixed days; no Saturday
  ;; rule. Election days (art. 387) and Christmas Eve from noon (Ley 305-2002,
  ;; a half day) are left out; Governor's proclamations were not found.
  (:fixed "Año Nuevo" 1 1 :observed :pr-cp-art-387 :authority #.+pr-art-387+)
  (:fixed "Día de Reyes" 1 6 :observed :pr-cp-art-387 :authority #.+pr-art-387+)
  (:nth-weekday "Natalicio de Martin Luther King, Jr." 1 :monday 3 :authority #.+pr-art-387+)
  (:nth-weekday "Día de los Presidentes y de los Próceres de Puerto Rico" 2 :monday 3
   :authority "Ley 88-1969 § 1(2) as amended by Ley 111-2014, Ley 40-2015 and Ley 152-2018 (names), https://www.lexjuris.com/lexlex/Leyes2018/lexl2018152.htm")
  (:fixed "Día de la Abolición de la Esclavitud" 3 22 :observed :pr-cp-art-387 :authority #.+pr-art-387+)
  (:easter "Viernes Santo" -2 :authority #.+pr-art-387+)
  (:nth-weekday "Día de la Conmemoración de los Muertos en la Guerra" 5 :monday -1 :authority #.+pr-art-387+)
  (:fixed "Día de la Independencia de los Estados Unidos" 7 4 :observed :pr-cp-art-387 :authority #.+pr-art-387+)
  (:fixed "Día de la Constitución del Estado Libre Asociado" 7 25 :observed :pr-cp-art-387 :authority #.+pr-art-387+)
  (:nth-weekday "Día del Trabajo" 9 :monday 1 :authority #.+pr-art-387+)
  (:nth-weekday "Día de la Raza" 10 :monday 2 :authority "Ley 88-1969 § 1(7) as amended by Ley 111-2014: the second Monday of October")
  (:fixed "Día del Veterano" 11 11 :observed :pr-cp-art-387 :authority #.+pr-art-387+)
  (:fixed "Día de la Cultura Puertorriqueña y del Descubrimiento de Puerto Rico" 11 19 :observed :pr-cp-art-387
   :authority "Ley 91 de 6 de mayo de 1938 § 1 as amended by Ley 111-2014 art. 4; art. 387")
  (:nth-weekday "Día de Acción de Gracias" 11 :thursday 4 :authority #.+pr-art-387+)
  (:fixed "Navidad" 12 25 :observed :pr-cp-art-387 :authority #.+pr-art-387+))

(define-proclaimed-days "PR" puerto-rico-holidays-calendar "pr/proclaimed.sexp"
  ;; The statute text is an unofficial copy (LexJuris).
  :years ((2015 nil :secondary)))
