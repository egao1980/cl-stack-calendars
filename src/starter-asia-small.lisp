(in-package #:cl-stack-calendars)

;;;; Brunei and Bahrain (#166): the yearly government circulars as
;;;; data/<cc>/proclaimed.sexp, the in-lieu practice as rule modules, gold from
;;;; the circular lists (tests/pacific-holiday-gold-test.lisp). Coverage only for
;;;; the years with circulars; other years stay on the corpus.

;;; --- Brunei ------------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +bn-sk+
    "PMO circular on public holidays (Surat Keliling Jabatan Perdana Menteri: 11/2005, 8/2009, 8/2017, 11/2018, 6/2019, 10/2021, 4/2022, 4/2023), declared 'pada menjunjung titah' (no Act cited), http://web.archive.org/web/20250428091155/https://www.jpm.gov.bn/Circulars%20PDF%20Library/jpmsk04-2023.pdf")
  (defparameter +bn-appointed+
    "PMO circular on public holidays, the date the circular fixes (data/bn/proclaimed.sexp, each with its circular); in lieu per the circulars"))

(define-calendar brunei-holidays-calendar
    (:register "BN" :constructor brunei-holidays-calendar
     ;; Friday and Sunday: the circulars move Friday and Sunday holidays and
     ;; leave Saturday ones (2010-2024; 2006 has only Sunday cases).
     :weekend-days '(5 7)
     :coverage ((2006 . 2006) (2010 . 2010) (2018 . 2020) (2022 . 2024)))
  (:fixed "Awal Tahun Masihi" 1 1 :observed :bn-pmo-circular-in-lieu :authority #.+bn-sk+)
  (:computed "Tahun Baru Cina" (appointed-dates "bn/proclaimed.sexp" "Tahun Baru Cina")
   :observed :bn-pmo-circular-in-lieu :authority #.+bn-appointed+)
  (:fixed "Hari Kebangsaan" 2 23 :observed :bn-pmo-circular-in-lieu :authority #.+bn-sk+)
  (:computed "Isra' dan Mi'raj" (appointed-dates "bn/proclaimed.sexp" "Isra' dan Mi'raj")
   :observed :bn-pmo-circular-in-lieu :authority #.+bn-appointed+)
  (:computed "Awal Ramadhan" (appointed-dates "bn/proclaimed.sexp" "Awal Ramadhan")
   :observed :bn-pmo-circular-in-lieu :authority #.+bn-appointed+)
  (:computed "Nuzul Al-Qur'an" (appointed-dates "bn/proclaimed.sexp" "Nuzul Al-Qur'an")
   :observed :bn-pmo-circular-in-lieu :authority #.+bn-appointed+)
  (:computed "Hari Raya Aidil Fitri" (appointed-dates "bn/proclaimed.sexp" "Hari Raya Aidil Fitri")
   :observed :bn-pmo-circular-in-lieu :authority #.+bn-appointed+)
  (:fixed "Hari Ulang Tahun Angkatan Bersenjata Diraja Brunei" 5 31 :observed :bn-pmo-circular-in-lieu
   :authority #.+bn-sk+)
  (:fixed "Hari Keputeraan KDYMM Sultan" 7 15 :observed :bn-pmo-circular-in-lieu :authority #.+bn-sk+)
  (:computed "Hari Raya Aidil Adha" (appointed-dates "bn/proclaimed.sexp" "Hari Raya Aidil Adha")
   :observed :bn-pmo-circular-in-lieu :authority #.+bn-appointed+)
  (:computed "Awal Tahun Hijriah" (appointed-dates "bn/proclaimed.sexp" "Awal Tahun Hijriah")
   :observed :bn-pmo-circular-in-lieu :authority #.+bn-appointed+)
  (:computed "Maulud Nabi" (appointed-dates "bn/proclaimed.sexp" "Maulud Nabi")
   :observed :bn-pmo-circular-in-lieu :authority #.+bn-appointed+)
  (:fixed "Hari Krismas" 12 25 :observed :bn-pmo-circular-in-lieu :authority #.+bn-sk+))

(define-proclaimed-days "BN" brunei-holidays-calendar "bn/proclaimed.sexp"
  ;; Later Islamic-date adjustment circulars and one-off days were not read.
  :years ((2006 2006 :primary) (2010 2010 :primary) (2018 2020 :primary) (2022 2024 :primary)))

;;; --- Bahrain -----------------------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter +bh-circ+
    "Prime Minister's holiday circulars (pmo.gov.bh news items; the decree fixing the official holidays was not found)")
  (defparameter +bh-appointed+
    "Prime Minister's circular, the date it fixes (data/bh/proclaimed.sexp); compensation per the circulars"))

(defun bh-islamic-estimate (month day &optional (count 1))
  "A function of the year: COUNT days from tabular Islamic MONTH/DAY. An
ESTIMATE for a year with no circular found."
  (lambda (year)
    (let ((d (islamic-date-in-gregorian-year year month day)))
      (when d (loop for i below count collect (+ d i))))))

(define-calendar bahrain-holidays-calendar
    (:register "BH" :constructor bahrain-holidays-calendar :coverage (2022 . 2026))
  ;; Government sector. Weekend Friday-Saturday (weekends.lisp, from 2006-09-01).
  (:fixed "New Year's Day" 1 1 :observed :bh-pm-circular-compensation
   :authority "Prime Minister's New Year circulars 2022-2026, e.g. https://www.pmo.gov.bh/en/article/hrh-the-crown-prince-and-prime-minister-issues-new-year-holiday-circular-2026")
  (:fixed "Labour Day" 5 1 :observed :bh-pm-circular-compensation
   :authority "Labour Day: no circular seen (secondary, the corpus and the circulars' practice)")
  (:computed "Eid al-Fitr (estimated)" (bh-islamic-estimate 10 1 3) :observed :bh-pm-circular-compensation
   :authority "Prime Minister's Eid al-Fitr circulars (Eid day and the two days after); ESTIMATE (tabular 1-3 Shawwal), the dates were not found")
  (:computed "Arafah Day" (appointed-dates "bh/proclaimed.sexp" "Arafah Day")
   :observed :bh-pm-circular-compensation :authority #.+bh-appointed+)
  (:computed "Arafah Day (estimated)" (unless-appointed "bh/proclaimed.sexp" "Arafah Day" (bh-islamic-estimate 12 9))
   :observed :bh-pm-circular-compensation
   :authority "Prime Minister's Eid al-Adha circulars; ESTIMATE (tabular 9 Dhu al-Hijjah), only in a year with no circular found")
  (:computed "Eid al-Adha" (appointed-dates "bh/proclaimed.sexp" "Eid al-Adha")
   :observed :bh-pm-circular-compensation :authority #.+bh-appointed+)
  (:computed "Eid al-Adha (estimated)" (unless-appointed "bh/proclaimed.sexp" "Eid al-Adha" (bh-islamic-estimate 12 10 3))
   :observed :bh-pm-circular-compensation
   :authority "Prime Minister's Eid al-Adha circulars; ESTIMATE (tabular 10-12 Dhu al-Hijjah), only in a year with no circular found")
  (:computed "Hijri New Year" (appointed-dates "bh/proclaimed.sexp" "Hijri New Year")
   :observed :bh-pm-circular-compensation :authority #.+bh-appointed+)
  (:computed "Hijri New Year (estimated)" (unless-appointed "bh/proclaimed.sexp" "Hijri New Year" (bh-islamic-estimate 1 1))
   :observed :bh-pm-circular-compensation
   :authority "Prime Minister's Hijri New Year circulars; ESTIMATE (tabular 1 Muharram), only in a year with no circular found")
  (:computed "Ashura" (appointed-dates "bh/proclaimed.sexp" "Ashura")
   :observed :bh-pm-circular-compensation :authority #.+bh-appointed+)
  (:computed "Ashura (estimated)" (unless-appointed "bh/proclaimed.sexp" "Ashura" (bh-islamic-estimate 1 9 2))
   :observed :bh-pm-circular-compensation
   :authority "Prime Minister's Ashura circulars (two days); ESTIMATE (tabular 9-10 Muharram), only in a year with no circular found")
  (:computed "Prophet's Birthday (estimated)" (bh-islamic-estimate 3 12) :observed :bh-pm-circular-compensation
   :authority "Prophet's Birthday circular (not read); ESTIMATE (tabular 12 Rabi al-awwal)")
  (:fixed "National Day" 12 16 :observed :bh-pm-circular-compensation
   :authority "National Day 16-17 December: no circular seen (secondary, the corpus)")
  (:fixed "National Day (second day)" 12 17 :observed :bh-pm-circular-compensation
   :authority "National Day 16-17 December: no circular seen (secondary, the corpus)"))

(define-proclaimed-days "BH" bahrain-holidays-calendar "bh/proclaimed.sexp"
  ;; Circulars known only through the PMO news items; several days estimated.
  :years ((2022 2026 :secondary)))
