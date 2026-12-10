;;;; Paraguay: one-off laws and the Executive decrees that move a holiday to a
;;;; Monday (Ley 1723/2001, from 2025-09-03 Ley 7544/2025 art. 3) or add one
;;;; (Ley 7544/2025 art. 4). A decree whose text was read is :primary; a move
;;;; known from the press only is :secondary. Moves known only from python-holidays
;;;; are not rows (those years are :provisional). docs/NEW-COUNTRY.md,
;;;; egao1980/cl-stack-calendars#166.
(
 (:year 2011 :confidence :primary
  :authority "Ley N° 4316/2011 (Bicentenario de la Independencia), art. 1"
  :uri "https://www.bacn.gov.py/leyes-paraguayas/2778/ley-n-4316-declara-feriado-nacional-los-d-as-sabado-14-y-lunes-16-de-mayo-de-2011-con-motivo-de-la-celebraci-n-del-bicentenario-de-la-independencia-nacional-br"
  :issued (2011 5 9) :published (2011 6 11)
  :holidays
  ((:date (2011 5 14) :name "Bicentenario (Saturday)")
   (:date (2011 5 16) :name "Bicentenario (Monday)")))
 (:year 2013 :confidence :secondary
  :authority "Decreto N° 9393 (Ley 1723/2001), as reported by ABC Color, 26 Dec 2012"
  :uri "https://web.archive.org/web/20131212214628/https://www.abc.com.py/nacionales/feriados-de-2013-se-trasladaran-al-dia-lunes-494705.html"
  :issued nil :published (2012 12 26)
  :dates-note "issued / published dates as far as the notice shows them"
  :holidays
  ((:date (2013 3 4) :name "Día de los Héroes (moved from Fri 1 Mar)")
   (:date (2013 6 10) :name "Paz del Chaco (moved from Wed 12 Jun)"))
  :suppressed
  ((:date (2013 3 1) :name "Día de los Héroes (moved by decree)")
   (:date (2013 6 12) :name "Día de la Paz del Chaco (moved by decree)")))
 (:year 2017 :confidence :secondary
  :authority "Decreto N° 6292 (Ley 1723/2001), as reported by Última Hora, 23 Nov 2016"
  :uri "https://web.archive.org/web/20241207131557/https://www.ultimahora.com/establecen-traslados-feriados-el-2017-n1042098"
  :issued nil :published (2016 11 23)
  :dates-note "issued / published dates as far as the notice shows them"
  :holidays
  ((:date (2017 2 27) :name "Día de los Héroes (moved from Wed 1 Mar)")
   (:date (2017 8 14) :name "Fundación de Asunción (moved from Tue 15 Aug)")
   (:date (2017 10 2) :name "Boquerón (moved from Fri 29 Sep)"))
  :suppressed
  ((:date (2017 3 1) :name "Día de los Héroes (moved by decree)")
   (:date (2017 8 15) :name "Día de la Fundación de Asunción (moved by decree)")
   (:date (2017 9 29) :name "Día de la Victoria de Boquerón (moved by decree)")))
 (:year 2022 :confidence :secondary
  :authority "Decreto N° 6618 (Ley 1723/2001), as reported by Última Hora, 4 Feb 2022"
  :uri "https://www.ultimahora.com/ejecutivo-traslada-feriados-del-1-marzo-y-29-setiembre-n2985171"
  :issued nil :published (2022 2 4)
  :dates-note "issued / published dates as far as the notice shows them"
  :holidays
  ((:date (2022 2 28) :name "Día de los Héroes (moved from Tue 1 Mar)")
   (:date (2022 10 3) :name "Boquerón (moved from Thu 29 Sep)"))
  :suppressed
  ((:date (2022 3 1) :name "Día de los Héroes (moved by decree)")
   (:date (2022 9 29) :name "Día de la Victoria de Boquerón (moved by decree)")))
 (:year 2025 :confidence :secondary
  :authority "Decreto of December 2024 (Ley 1723/2001; number not given), as reported by Última Hora, 17 Dec 2024"
  :uri "https://www.ultimahora.com/ejecutivo-traslada-feriados-del-dia-de-los-heroes-y-paz-del-chaco"
  :issued nil :published (2024 12 17)
  :dates-note "issued / published dates as far as the notice shows them"
  :holidays
  ((:date (2025 3 3) :name "Día de los Héroes (moved from Sat 1 Mar)")
   (:date (2025 6 16) :name "Paz del Chaco (moved from Thu 12 Jun)")
   (:date (2025 12 26) :name "Feriado nacional adicional (Navidad)"
    :authority "Decreto N° 5040/2025 (Ley 7544/2025 art. 4)" :uri "https://grupovierci.brightspotcdn.com/23/0b/b887cf2b40b0ad71ec3245a1e6c5/decreto5040.PDF"
    :issued (2025 12 3) :published nil :confidence :primary))
  :suppressed
  ((:date (2025 3 1) :name "Día de los Héroes (moved by decree)")
   (:date (2025 6 12) :name "Día de la Paz del Chaco (moved by decree)")))
 (:year 2026 :confidence :secondary
  :authority "Decreto N° 6215/2026 (Ley 7544/2025 art. 3)"
  :uri "https://grupovierci.brightspotcdn.com/39/cd/808fd5cf4b2a91e60a5b066dcbd0/decreto-6215-traslado-feriado-20-al-22-de-junio.pdf"
  :issued (2026 6 9) :published nil
  :dates-note "issued / published dates as far as the notice shows them"
  :holidays
  ((:date (2026 6 22) :name "Jura de la Constitución (moved from Sat 20 Jun)" :confidence :primary)
   (:date (2026 6 30) :name "Reconocimiento al triunfo de la Selección frente a Alemania"
    :authority "Decreto N° 6280/2026 (Ley 7544/2025 art. 4; number as reported), as reported by minutouno.com, 29 Jun 2026" :uri "https://www.minutouno.com/deportes/que-dice-el-decreto-6280-del-presidente-las-razones-del-feriado-nacional-paraguay-n6294208"
    :issued (2026 6 29) :published nil)
   (:date (2026 9 28) :name "Boquerón (moved from Tue 29 Sep)"
    :authority "Decreto of 20 Aug 2026 (Ley 7544/2025 art. 3; number not given), as reported by Hoy, 21 Aug 2026" :uri "https://www.hoy.com.py/nacionales/2026/08/21/feriado-del-29-de-septiembre-se-adelanta-al-lunes-28"
    :issued nil :published (2026 8 21)))
  :suppressed
  ((:date (2026 6 20) :name "Día de la Jura de la Constitución (moved by decree)" :confidence :primary)
   (:date (2026 9 29) :name "Día de la Victoria de Boquerón (moved by decree)"
    :authority "Decreto of 20 Aug 2026 (Ley 7544/2025 art. 3; number not given), as reported by Hoy, 21 Aug 2026" :uri "https://www.hoy.com.py/nacionales/2026/08/21/feriado-del-29-de-septiembre-se-adelanta-al-lunes-28"
    :issued nil :published (2026 8 21))))
)
