(in-package #:cl-stack-calendars)

;;;; Weekend specs and per-country weekend eras (#31, #44).
;;;;
;;;; A WEEKEND SPEC is either a plain list of ISO weekdays (1=Mon .. 7=Sun),
;;;; e.g. (6 7), or a list of ERAS (FROM . DAYS) in date order: FROM is NIL
;;;; (open start), a year, a DATE or a (Y M D) list, and DAYS holds from FROM
;;;; until the next era. *COUNTRY-WEEKEND-ERAS* is the cited table both the
;;;; starters (DEFINE-CALENDAR :REGISTER) and the corpus (COUNTRY-CALENDAR)
;;;; read; codes it does not list keep (6 7).

(defun weekend-eras-spec-p (spec)
  "True when SPEC is an era list rather than a plain weekday list."
  (and (consp spec) (consp (first spec))))

(defun %era-start (from)
  (cond ((null from) nil)
        ((integerp from) (make-date from 1 1))
        ((typep from 'date) from)
        ((and (consp from) (= (length from) 3)) (apply #'make-date from))
        (t (error 'invalid-holiday-rule
                  :message (format nil "invalid weekend era start ~s" from)))))

(defun normalize-weekend-spec (spec)
  "SPEC with era starts as DATEs (sorted), or a plain weekday list unchanged.
Signals INVALID-HOLIDAY-RULE for a malformed spec."
  (flet ((check-days (days)
           (unless (and (listp days) (every (lambda (d) (and (integerp d) (<= 1 d 7))) days))
             (error 'invalid-holiday-rule
                    :message (format nil "invalid weekend days ~s (want ISO weekdays 1-7)" days)))
           days))
    (if (weekend-eras-spec-p spec)
        (sort (mapcar (lambda (era)
                        (cons (%era-start (car era)) (check-days (cdr era))))
                      spec)
              (lambda (a b)
                (cond ((null (car a)) (car b))
                      ((null (car b)) nil)
                      (t (< (car a) (car b))))))
        (check-days spec))))

(defun weekend-days-at (spec date)
  "The weekday list SPEC gives for DATE."
  (if (weekend-eras-spec-p spec)
      (let ((days '()))
        (dolist (era spec days)
          (if (or (null (car era)) (<= (car era) date))
              (setf days (cdr era))
              (return days))))
      spec))

(defun weekend-spec-current-days (spec)
  "The weekday list of SPEC's latest era (or SPEC itself)."
  (if (weekend-eras-spec-p spec)
      (cdr (car (last spec)))
      spec))

(defparameter *country-weekend-eras*
  '(("SA" ((nil 4 5) ((2013 6 29) 5 6))
     "Royal Order A/185 of 2013-06-23 (SPA): Fri–Sat from 2013-06-29 — https://www.arabnews.com/news/455923 ; https://www.crowell.com/en/insights/client-alerts/saudi-arabia-changes-weekend-to-friday-saturday-from-29-june-2013")
    ("AE" ((nil 4 5) ((2006 9 1) 5 6) ((2022 1 1) 6 7))
     "Federal Cabinet 2006 (Fri–Sat from 2006-09-01) — https://www.dawn.com/news/208523 ; WAM 2021-12-07 (Sat–Sun, Friday half day, from 2022-01-01) — https://wam.ae/en/article/hszrdpi4-uae-government-announces-four-and-half-day-working ; https://www.mediaoffice.ae/en/news/2021/December/07-12/The-changes-to-the-working-week-system (Sharjah government: Fri–Sun)")
    ("BH" ((nil 4 5) ((2006 9 1) 5 6))
     "Cabinet Decision No. 45 of 2006 (Fri–Sat from 2006-09-01) — https://www.lloc.gov.bh/Legislation/HTM/RCAB4506 ; https://www.dawn.com/news/208523")
    ("QA" ((nil 4 5) ((2003 8 1) 5 6))
     "Cabinet decision 2003-07-20 (QNA), Fri–Sat from 2003-08-01 — https://www.arabnews.com/node/234601")
    ("KW" ((nil 4 5) ((2007 9 1) 5 6))
     "Cabinet decision 2007 (KUNA), Fri–Sat from 2007-09-01 — https://en-archive.aawsat.com/2007/05/27/kuwait-switches-to-friday-saturday-weekend/ ; https://www.dawn.com/news/263128")
    ("OM" ((nil 4 5) ((2013 5 1) 5 6))
     "Royal Decree, April 2013 (ONA), Fri–Sat from 2013-05-01 — https://gulfnews.com/world/gulf/oman/oman-to-follow-uniform-friday-saturday-weekend-1.1167447")
    ("JO" ((nil 4 5) ((2000 1 1) 5 6))
     "Government decision effective January 2000 (month only; APD 2000-01-05) — http://archive.wfn.org/2000/01/msg00078.html")
    ("YE" ((nil 4 5) ((2013 8 15) 5 6))
     "Council of Ministers Resolution No. 179 of 2013 (Ministry of Civil Service): Thursday a working day from 2013-08-15 — Yemen Post, August 2013 (https://www.yemenpost.net/Detail123456789.aspx?ID=3&SubID=7132&MainCat=3)")
    ("DZ" ((nil 4 5) ((2009 8 14) 5 6))
     "Décret exécutif n° 09-244 du 22 juillet 2009 (JORA n° 44, 2009-07-26), Fri–Sat from 2009-08-14 — https://archive.gazettes.africa/archive/dz/2009/dz-government-gazette-dated-2009-07-26-no-44.pdf ; http://news.bbc.co.uk/2/hi/africa/8198365.stm")
    ("LY" ((nil 4 5) ((2012 1 15) 5) ((2012 8 3) 5 6))
     "Decree 1257/1990 (Thu–Fri); Cabinet Decree 10/2012 (Friday rest) — https://security-legislation.ly/latest-laws/decree-no-10-of-2012-on-adopting-certain-provisions-on-official-hours ; Cabinet Decision 356/2012 of 2012-08-03 (Fri–Sat) — https://anba.com.br/en/libyans-two-resting-days-a-week/")
    ("IQ" ((nil 5) ((2005 2 26) 5 6))
     "Order No. 18 of 2005 (PM Allawi, signed 2005-02-15), amending Law 110/1972 art. 1(1): Friday and Saturday — https://wiki.dorar-aliraq.net/iraqilaws/law/17148.html ; first Saturday off 2005-02-26 (AP, first-ever two-day weekend) — https://www.nbcnews.com/id/wbna7036528 ; Official Holidays Law No. 12 of 2024 art. 1 (Fri–Sat) — https://moj.gov.iq/upload/pdf/4777_453.pdf")
    ("SD" ((nil 5) ((2008 1 26) 5 6))
     "Council of Ministers, January 2008: Fri–Sat from 2008-01-26 — https://sudantribune.com/?p=25544")
    ("BD" ((nil 5) ((1997 6 1) 5 6) ((2001 11 10) 5) ((2005 9 9) 5 6))
     "Fri–Sat from June 1997 (month only); Cabinet 2001-11-05: Friday only (Thursday half day) from Saturday 2001-11-10 — https://web.archive.org/web/2001id_/http://www.dailystarnews.com:80/200111/06/n1110601.htm ; Cabinet 2005-09-05: Fri–Sat from 2005-09-09 — https://archive.thedailystar.net/2005/09/06/d5090601011.htm ; the MoPA lists 2013–2015 count exactly the Friday and Saturday holidays as on weekly holidays (#47)")
    ("PK" ((nil 5) ((1997 3 1) 7) ((2010 4 24) 6 7) ((2010 11 27) 7) ((2011 10 15) 6 7))
     "Friday from 1977, Sunday from 1997 (February 1997, day not found; federal offices worked Saturdays) — https://gulfnews.com/world/asia/pakistan/friday-or-sunday-what-will-be-the-new-weekend-in-pakistan-1.62207514 ; Interior Ministry notification of 2010-04-23: Saturday and Sunday off from 2010-04-24 (energy conservation) — https://pakistanlink.org/Headlines/April10/24/09.htm ; ended from 2010-11-27 — https://dunyanews.tv/en/Pakistan/35057-Notification-issued-to-end-twoweekly-offs ; notification No. 2/7/2011-Public: Saturday and Sunday from 2011-10-15 (SBP press release) (#47)")
    ("EG" (5 6)
     "Government Fri–Sat week (ministerial decree of 2006-01-04; start date unconfirmed, so no era) — https://www.thenationalnews.com/mena/2021/12/07/when-is-the-weekend-in-the-arab-world")
    ("SY" (5 6)
     "Fri–Sat (Ministry of Administrative Development, 2024; start year unconfirmed, so no era) — https://www.enabbaladi.net/730701")
    ("MV" (5 6)
     "Maldives Monetary Authority: 'Working days - Sunday to Thursday' (start date unconfirmed, so no era) — http://web.archive.org/web/20160502014410/http://www.mma.gov.mv/contact.php ; 'Working Hours 0800 to 1600 hrs (Sunday to Thursday)' — https://www.mma.gov.mv/partials/aboutmma/contact.html")
    ("IL" (5 6)
     "Hours of Work and Rest Law 5711-1951 (Saturday rest); public sector Sun–Thu since 1989 — https://www.jta.org/archive/cabinet-okays-in-principle-a-5-day-work-week-for-civil-servants")
    ("IR" (5)
     "Friday weekly rest; government Thursday half day (2025 Thu–Fri bill not in force) — https://www.dawn.com/news/1833771")
    ("AF" (5)
     "Government offices Sat–Wed full days, Thursday half day, Friday rest (Ministry of Labour, 2026) — https://atlaspress.news/en/2026/09/16/taliban-sets-government-office-hours-second-half-year/")
    ;; Former states (#166, src/starter-historic.lisp).
    ("CSHH" ((nil 7) ((1968 9 29) 6 7))
     "Six-day week (Act 45/1956 Zb. s. 2, from 1956-10-01; earlier 48 h over 6 days) — https://static.slov-lex.sk/static/SK/ZZ/1956/45/19561001.html ; alternate free Saturdays 1966-08-05 to 1968-09-28 per organisation only (vyhl. 62/1966 Zb. points 1-2, 29; state organs kept a six-day week), so Sunday only — https://static.slov-lex.sk/static/SK/ZZ/1966/62/19660805.html ; five-day week Sat-Sun from 1968-09-29, phased in per organisation (vyhl. 63/1968 Zb. points 7, 20, 35; the date it became general is not known) — https://static.slov-lex.sk/static/SK/ZZ/1968/63/19680610.html")
    ("DDDE" ((nil 7) ((1966 4 9) 6 7))
     "Six-day week (VO vom 29.6.1961 §2(2), GBl. II S. 263, per the 1982 commentary) to 1966-04-08; every second Saturday free from 9 April 1966 (VO vom 22.12.1965 §1(1), GBl. II Nr. 134 S. 897; the worked Saturdays are working-day overrides) — https://www.gvoon.de/art/dokumente/1965/gesetzblatt-gbl-ddr-teil-2-1965/pdf/gesetzblatt-gbl-ddr-teil-2-1965-seite_898.pdf ; continuous five-day week from 28 August 1967 (VO vom 3.5.1967 §1(1), §2, GBl. II Nr. 38 S. 237; AGB 1977 §161) — https://www.gvoon.de/art/dokumente/1967/gesetzblatt-gbl-ddr-teil-2-1967/pdf/gesetzblatt-gbl-ddr-teil-2-1967-seite_237.pdf")
    ("YUCS" ((nil 7))
     "Secondary, not confirmed: no statute on the working week was found (the five-day-week act and date are unknown). Sunday only because the holiday laws name only Sunday ('nedelja') as the rest day: Sl. list SFRJ 6/73 čl. 2, Sl. list SRJ 29/97 čl. 2 — https://portalfo2.pravosudje.ba/vstvfo-api/vijest/download/157981")
    ("CSXX" ((nil 6 7))
     "Secondary, not confirmed: Saturday-Sunday by labour practice in both republics (research note); the Zakon o radu RS (Sl. glasnik RS 70/2001, 24/2005) and RCG (Sl. list RCG 43/03) were not read; the holiday law names only Sunday — http://demo.paragraf.rs/demo/combined/Old/t/t2002_11/t11_0065.htm")
    ("ANHH" ((nil 7))
     "Sunday the only rest day: Arbeidsregeling 1952 (P.B. 1952 no. 93) art. 8 lid 1 sub a — https://archive.org/stream/KB-DIG-PB-1952-001574002/MMKB10_001574002_pdf_djvu.txt ; Arbeidsregeling 2000 (P.B. 2000 no. 67) art. 9 lid 1 sub b — https://lokaleregelgeving.overheid.nl/CVDR10375/1 ; Saturday a normal weekday (VBC, Amigoe 1993-03-26)")
    ("VDVN" ((nil 7))
     "Six-day week, Sunday the weekly rest day (or another weekday by the unit): Thông tư 05-LĐ/TT ngày 06/05/1971 Mục I, citing the 1955 weekly-rest circular 05-LĐ/TT; 1946 not verified — https://caselaw.vn/van-ban-phap-luat/275426-thong-tu-so-05-ld-tt-ngay-06-05-1971-huong-dan-ve-che-do-nghi-ngoi-cua-cong-nhan-vien-chuc-van-ban-het-hieu-luc")
    ("USSR" ((nil 7) ((1967 3 13) 6 7))
     "Secondary, union acts not fetched: Ukaz PVS SSSR 26.06.1940 (six-day week, Sunday rest); Postanovlenie TsK KPSS, SM SSSR, VTsSPS 07.03.1967 No. 199 (five-day week, rolled out through 1967; 13 March as for BYAA). Before 26.06.1940 the continuous and five/six-day 'nepreryvka' weeks (1929-1940) had no fixed weekday of rest and are not modelled (#282)")
    ("BYAA" ((nil 7) ((1967 3 13) 6 7))
     "Secondary, union acts not fetched: Ukaz PVS SSSR 26.06.1940 (six-day week, Sunday rest); Postanovlenie TsK KPSS, SM SSSR, VTsSPS 07.03.1967 No. 199 (five-day week, rolled out through 1967; the BSSR date unknown); KZoT BSSR 1972 art. 46 (five or six days) — https://etalonline.by/document/?regnum=V172_KZOT")
    ("NP" ((nil 6) ((2022 5 15) 6 7) ((2022 6 15) 6) ((2026 4 6) 6 7))
     "Saturday rest; Cabinet 2022-04-26 trial Sat–Sun 2022-05-15, rolled back from 2022-06-15 — https://kathmandupost.com/national/2022/04/27/government-decides-two-days-public-holiday-in-a-week ; https://kathmandupost.com/national/2022/06/06/government-rolls-back-sunday-holiday-rule ; Cabinet 2026-04-05: Sat–Sun from 2026-04-06 — https://kathmandupost.com/national/2026/04/05/government-announces-two-day-weekend-amid-fuel-crisis"))
  "Rows (CODE SPEC SOURCE): official weekend eras (government/banking week)
since 1990, and those of the former states (four-letter codes), with the decree or report each change rests on. Secondary
sources are named where no primary text was reachable.")

(defun %country-weekend-row (code)
  (assoc (string-upcase code) *country-weekend-eras* :test #'string=))

(defun country-weekend-days (code)
  "The weekend SPEC (normalized) for country CODE, or (6 7) when unlisted."
  (let ((row (%country-weekend-row code)))
    (if row (normalize-weekend-spec (second row)) (list 6 7))))

(defun weekend-era-codes ()
  "Country codes with a cited entry in *COUNTRY-WEEKEND-ERAS*."
  (mapcar #'first *country-weekend-eras*))

(defun weekend-era-source (code)
  "The citation string for CODE's weekend, or NIL."
  (third (%country-weekend-row code)))

(defclass weekend-spec-mixin ()
  ((weekend-spec :initarg :weekend-days :initform (list 6 7)
                 :reader calendar-weekend-spec
                 :documentation "Weekend SPEC: weekday list or eras."))
  (:documentation "A calendar whose weekend may change by era (see
NORMALIZE-WEEKEND-SPEC). :WEEKEND-DAYS takes a plain list or an era list."))

(defmethod initialize-instance :after ((calendar weekend-spec-mixin) &key)
  (setf (slot-value calendar 'weekend-spec)
        (normalize-weekend-spec (slot-value calendar 'weekend-spec))))

(defmethod calendar-weekend-days ((calendar weekend-spec-mixin))
  (weekend-spec-current-days (calendar-weekend-spec calendar)))

(defmethod (setf calendar-weekend-days) (spec (calendar weekend-spec-mixin))
  (setf (slot-value calendar 'weekend-spec) (normalize-weekend-spec spec)))

(defmethod weekend-days-on ((calendar weekend-spec-mixin) date)
  (weekend-days-at (calendar-weekend-spec calendar) date))

(defun calendar-weekend-eras (calendar)
  "CALENDAR's weekend eras as (FROM . DAYS), or NIL when it has one weekend."
  (let ((spec (and (typep calendar 'weekend-spec-mixin) (calendar-weekend-spec calendar))))
    (and (weekend-eras-spec-p spec) (copy-list spec))))
