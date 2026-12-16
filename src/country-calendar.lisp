(in-package #:cl-stack-calendars)

;;;; Country / territory holiday calendars.
;;;;
;;;; Corpus: data/countries/<CC>.sexp — frozen dump of commenthol/date-holidays
;;;; (CC BY-SA 3.0). Rebuild index: scripts/generate-country-holidays.lisp.
;;;; See data/countries/ATTRIBUTION.md.
;;;; Hand-maintained starters (USFED, GBLO, RU, TARGET, …) remain the
;;;; normative source when both exist; COUNTRY-CALENDAR is the broad corpus.

(defvar *country-index* nil
  "Cached list of (CODE NAME DAY-COUNT) from index.sexp.")

(defvar *country-calendar-cache* (make-shared-table :test 'equal)
  "SHARED-TABLE: (CODE WEEKEND-DAYS STRICT TYPES) → COUNTRY-HOLIDAY-CALENDAR.
Safe for concurrent first use: when two loads race, the first one stored
wins and both callers get it.")

(defclass country-holiday-calendar (engine-cache-mixin weekend-spec-mixin holiday-calendar)
  ((code :initarg :code :reader country-calendar-code)
   (name :initarg :name :accessor calendar-name)
   (source :initarg :source :initform nil :reader country-calendar-source)
   (license :initarg :license :initform nil :reader country-calendar-license)
   (note :initarg :note :initform nil :reader country-calendar-note)
   (year-range :initarg :year-range :initform nil :reader country-calendar-year-range)
   (stub-p :initarg :stub-p :initform nil :reader country-calendar-stub-p
           :documentation "True for a placeholder file with no holiday data.")
   (strict :initarg :strict :initform t :reader calendar-strict-p
           :documentation "When true, HOLIDAY-P outside CALENDAR-COVERAGE signals.")
   (types :initarg :types :initform nil :reader %calendar-types
          :documentation "The holiday types counted, strongest first; NIL
counts every type in the corpus file.")
   (present-types :initarg :present-types :initform nil :reader %calendar-present-types
                  :documentation "The types that occur in the corpus file, strongest first.")
   (holidays :initarg :holidays :initform (make-hash-table :test #'eql)
             :accessor calendar-holidays-table
             :documentation "RD → list of (name . type), one per corpus row of
that date, strongest type first, then file order."))
  (:documentation "Precomputed public/bank holidays for an ISO country or
territory code. Provenance is COUNTRY-CALENDAR-SOURCE / LICENSE. The weekend
defaults to COUNTRY-WEEKEND-DAYS of the code (era-aware). HOLIDAY-P signals
CALENDAR-OUT-OF-RANGE outside COUNTRY-CALENDAR-YEAR-RANGE and for stubs,
unless the calendar was loaded with :STRICT NIL. Loaded with :TYPES, it counts
only the corpus rows of those types (see CALENDAR-HOLIDAY-TYPES). Each corpus
row is a (LISTED …) base fact of the logic year model; EXPLAIN-HOLIDAY cites
it as a corpus row, never as a statute (docs/LOGIC-MIGRATION.md §2.8)."))

(defun %countries-index-path ()
  (sp:join (countries-data-directory) "index.sexp"))

(defun %country-data-path (code)
  (sp:join (countries-data-directory)
           (format nil "~a.sexp" (string-upcase code))))

(defun list-country-calendars (&optional (force nil))
  "Return list of (CODE NAME DAY-COUNT) for every shipped country/territory."
  (when (or force (null *country-index*))
    (setf *country-index* (read-data-form (%countries-index-path))))
  *country-index*)

(defun country-calendar-codes ()
  (mapcar #'first (list-country-calendars)))

(defun %plist-get (plist key)
  (getf plist key))

(defun %load-country-plist (code)
  (let ((path (%country-data-path code)))
    (unless (data-file-exists-p path)
      (error 'calendar-not-found :calendar-name (string-upcase code)))
    (read-data-form path)))

(defun %holiday-type-rank (type)
  (or (position type *holiday-type-precedence*)
      (length *holiday-type-precedence*)))

(defun %ingest-country-days (table days)
  "Fill TABLE (RD → list of (name . type)) from the corpus DAYS rows. A date
with several rows keeps all of them, strongest type first, then file order,
so a later :BANK row never hides or demotes a :PUBLIC one. Returns the types
present, strongest first."
  (let ((present '()))
    (dolist (entry days)
      (destructuring-bind (y m d name &optional (type :public)) entry
        (pushnew type present)
        (let ((rd (date-rd (make-date y m d))))
          (setf (gethash rd table)
                (append (gethash rd table) (list (cons name type)))))))
    (maphash (lambda (rd entries)
               (when (rest entries)
                 (setf (gethash rd table)
                       (stable-sort entries #'< :key (lambda (e) (%holiday-type-rank (cdr e)))))))
             table)
    (sort present #'< :key #'%holiday-type-rank)))

(defun %normalize-holiday-types (types)
  "TYPES as a duplicate-free list, strongest first; NIL stays NIL. Signals
TYPE-ERROR (with a STORE-VALUE restart) for a non-list or an unknown type."
  (check-type types list)
  (let ((out '()))
    (dolist (type types)
      (check-type type holiday-type)
      (pushnew type out))
    (sort out #'< :key #'%holiday-type-rank)))

(defgeneric %holiday-entries (calendar date)
  (:documentation "The (name . type) holidays CALENDAR counts on DATE,
strongest first. No coverage check: callers ask HOLIDAY-P first."))

(defmethod %holiday-entries ((calendar country-holiday-calendar) date)
  (%check-engine)
  (cl-stack-calendars/logic:list-date-rows calendar date))

(defparameter *country-calendar-normative*
  '(("RU" . russian-holidays-calendar)
    ("CO" . colombia-holidays-calendar)
    ("CL" . chile-holidays-calendar)
    ("PE" . peru-holidays-calendar)
    ("AR" . argentina-holidays-calendar)
    ("KR" . south-korea-holidays-calendar)
    ("HK" . hong-kong-holidays-calendar)
    ("TW" . taiwan-holidays-calendar)
    ("PH" . philippines-holidays-calendar)
    ("ID" . indonesia-holidays-calendar)
    ("MY" . malaysia-holidays-calendar)
    ("VN" . vietnam-holidays-calendar)
    ("CN" . china-holidays-calendar)
    ("TH" . thailand-holidays-calendar)
    ("IN" . india-holidays-calendar)
    ("BD" . bangladesh-holidays-calendar)
    ("PK" . pakistan-holidays-calendar)
    ("IR" . iran-holidays-calendar)
    ("EG" . egypt-holidays-calendar)
    ("DZ" . algeria-holidays-calendar)
    ("MA" . morocco-holidays-calendar)
    ("KZ" . kazakhstan-holidays-calendar)
    ("SN" . senegal-holidays-calendar)
    ("ZA" . south-africa-holidays-calendar)
    ("KE" . kenya-holidays-calendar)
    ("NG" . nigeria-holidays-calendar)
    ("ZW" . zimbabwe-holidays-calendar)
    ("ZM" . zambia-holidays-calendar)
    ("MW" . malawi-holidays-calendar)
    ("MG" . madagascar-holidays-calendar)
    ("IT" . italy-holidays-calendar)
    ("NL" . netherlands-holidays-calendar)
    ("DE" . germany-holidays-calendar)
    ("IE" . ireland-holidays-calendar)
    ("PT" . portugal-holidays-calendar)
    ("HR" . croatia-holidays-calendar)
    ("SI" . slovenia-holidays-calendar)
    ("SK" . slovakia-holidays-calendar)
    ("CZ" . czechia-holidays-calendar)
    ("HU" . hungary-holidays-calendar)
    ("PL" . poland-holidays-calendar)
    ("RO" . romania-holidays-calendar)
    ("BG" . bulgaria-holidays-calendar)
    ("GR" . greece-holidays-calendar)
    ("CY" . cyprus-holidays-calendar)
    ("EE" . estonia-holidays-calendar)
    ("LV" . latvia-holidays-calendar)
    ("LT" . lithuania-holidays-calendar)
    ("SE" . sweden-holidays-calendar)
    ("FI" . finland-holidays-calendar)
    ("TT" . trinidad-and-tobago-holidays-calendar)
    ("BB" . barbados-holidays-calendar)
    ("BS" . bahamas-holidays-calendar)
    ("GD" . grenada-holidays-calendar)
    ("KN" . saint-kitts-and-nevis-holidays-calendar)
    ("MS" . montserrat-holidays-calendar)
    ("AG" . antigua-and-barbuda-holidays-calendar)
    ("BM" . bermuda-holidays-calendar)
    ("JM" . jamaica-holidays-calendar)
    ("KY" . cayman-islands-holidays-calendar)
    ("TC" . turks-and-caicos-islands-holidays-calendar)
    ("GY" . guyana-holidays-calendar)
    ("DM" . dominica-holidays-calendar)
    ("LC" . saint-lucia-holidays-calendar)
    ("AI" . anguilla-holidays-calendar)
    ("BZ" . belize-holidays-calendar)
    ("VC" . saint-vincent-and-the-grenadines-holidays-calendar)
    ("VG" . british-virgin-islands-holidays-calendar)
    ("GI" . gibraltar-holidays-calendar)
    ("JE" . jersey-holidays-calendar)
    ("GG" . guernsey-holidays-calendar)
    ("IC" . canary-islands-holidays-calendar)
    ("MC" . monaco-holidays-calendar)
    ("IS" . iceland-holidays-calendar)
    ("LI" . liechtenstein-holidays-calendar)
    ("AX" . aland-holidays-calendar)
    ("MK" . north-macedonia-holidays-calendar)
    ("ME" . montenegro-holidays-calendar)
    ("XK" . kosovo-holidays-calendar)
    ("MD" . moldova-holidays-calendar)
    ("AL" . albania-holidays-calendar)
    ("VA" . holy-see-holidays-calendar)
    ("IM" . isle-of-man-holidays-calendar)
    ("CC" . cocos-keeling-islands-holidays-calendar)
    ("CX" . christmas-island-holidays-calendar)
    ("SX" . sint-maarten-holidays-calendar)
    ("BQ" . bonaire-sint-eustatius-saba-holidays-calendar)
    ("PY" . paraguay-holidays-calendar)
    ("GU" . guam-holidays-calendar)
    ("PF" . french-polynesia-holidays-calendar)
    ("TO" . tonga-holidays-calendar)
    ("CK" . cook-islands-holidays-calendar)
    ("NF" . norfolk-island-holidays-calendar)
    ("AS" . american-samoa-holidays-calendar)
    ("SR" . suriname-holidays-calendar)
    ("BN" . brunei-holidays-calendar)
    ("FJ" . fiji-holidays-calendar)
    ("CW" . curacao-holidays-calendar)
    ("AW" . aruba-holidays-calendar)
    ("PR" . puerto-rico-holidays-calendar)
    ("BH" . bahrain-holidays-calendar)
    ("MU" . mauritius-holidays-calendar)
    ("NA" . namibia-holidays-calendar)
    ("SH" . saint-helena-holidays-calendar)
    ("GA" . gabon-holidays-calendar)
    ("BW" . botswana-holidays-calendar)
    ("MR" . mauritania-holidays-calendar)
    ("GQ" . equatorial-guinea-holidays-calendar)
    ("ST" . sao-tome-and-principe-holidays-calendar)
    ("BI" . burundi-holidays-calendar)
    ("GW" . guinea-bissau-holidays-calendar)
    ("KM" . comoros-holidays-calendar)
    ("GM" . gambia-holidays-calendar)
    ("SZ" . eswatini-holidays-calendar)
    ("WS" . samoa-holidays-calendar)
    ("MH" . marshall-islands-holidays-calendar)
    ("TV" . tuvalu-holidays-calendar)
    ("TL" . timor-leste-holidays-calendar)
    ("MO" . macao-holidays-calendar)
    ("KI" . kiribati-holidays-calendar)
    ("FM" . micronesia-holidays-calendar)
    ("SB" . solomon-islands-holidays-calendar)
    ("NR" . nauru-holidays-calendar)
    ("PW" . palau-holidays-calendar)
    ("MV" . maldives-holidays-calendar)
    ("BT" . bhutan-holidays-calendar))
  "Corpus codes whose COUNTRY-CALENDAR defers to a hand starter: alist CODE →
starter constructor. The date-holidays dump for these codes is known to be
wrong (RU: no 2–5 January from 2005, no ТК ст. 112 transfers or decrees,
4 November before 2005; egao1980/cl-stack-calendars#13. CO: lists Easter
Sunday, which Ley 51/1983 does not make a festivo; #15. CL: Virgen del Carmen
before 2007, 31 October before 2008, no Ley 19.668 moves; #16. PE: lists
Easter Sunday, which DL 713 art. 6 does not make a feriado; #19. AR: misses
the DNU 810/2003 and Res. JGM 139/2025 moves, Güemes kept on a Friday
(Decreto 789/2021), 17 June 2016 and the 2026 decree days; #18. KR: keeps
one day of each three-day 설날 and 추석, no 대체공휴일 rules and no election
days; #39. HK: the post-2011 fourth day of Lunar New Year in 2010 instead of
the day preceding, no Cap. 149 s. 6(2) day 2010-04-06; TW: misses 調整放假
days such as 2024-02-08 and has no 補行上班; PH: no Black Saturday or other
proclaimed special days, Ninoy Aquino Day 2024 not moved; ID: Islamic days
off the SKB (Idul Adha 2024-06-16, SKB 06-17), no election days; #41. MY:
counts the state day 1 January, has the Agong's birthday on the first Monday
of June before 2017 and Malaysia Day before 2010, and misses Wesak and
Deepavali in years such as 2008; VN: Giỗ Tổ before 2007, no nghỉ bù, no
five-day Tết, no hoán đổi or làm bù; #40. CN: no State Council 放假 windows
and no 上班 days, and the statutory days of the wrong era; #26. TH: Buddhist
days off the Thai lunar calendar (Asalha Bucha 2024-07-19 for 07-20), no
วันหยุดชดเชย and no Cabinet special days; #40. IN: no festival or Islamic
day at all, only Republic Day, Good Friday, 14 April, Independence Day,
Gandhi Jayanti and Christmas; #42. BD: 17 March and 15 August in 2025, one
Eid day, no executive-order days, Durga Puja 2025-10-08 for 10-02; PK:
Iqbal Day 2015–2021 and Youm-e-Takbeer every year, one-day Eids on the
tabular dates (Eid-ul-Adha 2024-06-16 for 06-17–19); #47. EG, DZ, MA: one
day for each Eid, on the estimated date (Eid al-Adha 2024-06-16; EG declared
15–20 June, DZ 16–18 June, MA 17–18 June), no moved days (EG 1 May 2024 kept
on 05-01, moved to 05-05), DZ without the 19 June of 2000–2004, MA without
14 January from 2024; IR: lunar days a day off the official calendar in
years such as 2024 (Eid al-Adha 06-16 for 06-17, Arbaeen 08-24 for 08-25);
#44. KZ: Kurban ait before 2006 (2000-03-16), weekend carry-overs before law
267 (2000-12-18), no transfer decrees; SN: the Grand Magal on 18 Rabi'
al-awwal (2000-05-22) instead of 18 Safar, and before loi 2013-06; #43. ZA:
no s. 2A days (2021-11-01, 2022-12-27); KE: Easter Sunday and the Sunday Eid
itself (2020-05-24 for the gazetted 05-25), no Idd-ul-Azha notices; NG:
estimated Eid days (2020-05-24 for the declared 05-25–26), no in-lieu
declarations; ZW: no Easter Saturday, Youth Day or polling days; ZM: Women's
Day on 2021-03-09 for 03-08, no Holy Saturday or Easter Sunday; MW: Saturday
holidays kept as well as moved (2021-05-01), no Easter Saturday; MG: Africa
Day (2020-05-25), no Pentecost Sunday, Eid days on estimated dates; #45.
IT: 2 June 2000 (the festa was Sunday 4 June, L. 336/2000), Easter Sunday,
no first Sundays of L. 54/1977; NL: Easter and Whit Sunday, Oudejaarsavond
(:bank); DE: Heiliger Abend and Silvester (:bank); IE: Good Friday, Easter
Sunday and weekend substitutes (:bank), none in the Act, no 2001-09-14 or
2022-03-18; PT: Corpo de Deus, 5 October, 1 November and 1 December in
2013-2015, suspended by Lei 23/2012; #24. HR: the 2002-2019 days in 2000-2001
(25 June, 8 October, Tijelovo) and 6 January 2002; SI: no 2 January
2000-2012, no 2023-08-14; SK: 17 November 2000, no 8 May / 15 September from
2027; CZ: Velký pátek 2000-2015; HU: Easter and Whit Sunday, no munkarend
transfers, no Szenteste 2026; PL: no 2018-11-12; #23. RO: 24 January, 1 June,
Vinerea Mare, 6-7 January, 30 November, Rusalii and 15 August back-dated to
2000, no 2 January; BG: no 26 December, Good Friday before 2010, no Holy
Saturday, no чл. 154(2) days or Council of Ministers transfers; GR: no 1 May
moves (2024-05-01 kept); CY: Clean Monday on the Tuesday and Pentecost Sunday
for Whit Monday; #22. EE: jõululaupäev before 2005; LV: 24 December before
2007 and 4 May before 2002, no Cabinet transfers; LT: Joninės before 2003;
#21. SE: no annandag pingst 2000-2004, the eves as :bank days; FI:
uudenvuodenaatto (:bank), no pääsiäislauantai; #20. TT: Easter Sunday for
Easter Monday, no Divali 2000-2011, no s. 3(2) days (2024-05-31, 2025-04-01),
Eid off the Notifications (2023-04-21 for 04-22), no 2012-08-13 or 2017-10-13;
BB: Whit Sunday, no Sunday-to-Monday days (2018-01-22, 2024-04-29) and no
Emancipation Tuesday (2021-08-03); BS: Majority Rule Day before 2014, 12
October after 2012, Saturday substitutes (2021-07-12), no 2021-12-27; GD: no
Sunday substitutes (2017-01-02), no 27 December proclamations, Emancipation
Day on the first Monday from 2025, Carnival 2020-2021 kept, no National
Heroes' Day; KN: no 3 January Carnival Day (2017, 2023), Culturama on 1 August
in some years, no Christmas Saturday/Sunday days (2021-12-27); MS: Emancipation
Day on 1 August, Festival Day before 2017, the Sovereign's birthday off the
proclamations, no Day of Prayer, no one-off days; AG: Labour Day on 1 May,
Carnival on 1-2 August, 9 December before 2004, no weekend Mondays for 9
December or Christmas from 2020, no 2005-01-03, no election or prayer days;
BM: Bermuda Day on the last Friday throughout, no Queen's Birthday 2000-2008,
National Heroes Day 2008 in June, Somers Day after 2020, no proclaimed days;
JM: 2004-12-27 with no order; KY: no Remembrance Day, Constitution Day on 2
July, no Emancipation Day from 2024, birthday dates, Boxing Day practice, no
one-off days; TC: Youth and Thanksgiving Days before 2014, no Human Rights
Day, Emancipation on the first Monday from 2001, Thanksgiving after 2025, no
Constitution Day, birthday dates; GY: no Phagwah or Deepavali from 2025, Eid
and Youman Nabi a day off, no Sunday substitutes; DM: Sunday Labour Day not
moved, no 2019-09-19, labels of 4-5 November shifted; LC: a Friday
Carnival with no source, no Sunday/clash substitutes, no 2003-05-21 or
2024-09-27; AI (from 2011): James Ronald Webster Day before 2010, no weekend
Mondays, August Thursday and Constitution Day on the first Thursday/Friday,
birthday dates, no weekend 19 December days, no one-off days; BZ (from
2020): George Price and Emancipation Days before 2021, no Sovereign's Day,
2021 12 October, the notices' moves; VC (from 2019): Carnival on the first
Monday of July, no one-off days; VG (from 2015): H. L. Stoutt birthday on
the first Monday of March, old Territory Day and St. Ursula's Day after
2021, no Great March days, no one-off days; GI: Workers' Memorial Day before
2012, weekend dates next to their substitutes, the Orders' moves and one-off
days, Commonwealth Day after 2020; JE: no one-off days or moved Spring Bank
Holidays, a Sunday Liberation Day, 2020-05-04 missing; GG: no Summer Bank
Holiday in any year, Liberation Day 2010 on the Sunday, 2002 and 2012 Spring
Bank Holidays; IC: Monday substitutes the decrees never chose, no Santiago
2002-2005, Jueves Santo 2007; MC: Sainte Dévote Mondays, no New Year,
Assumption or All Saints Mondays, no 2019 and 2024 Immaculate Conception
Mondays, no one-off days; IS: 24 and 31 December as full days; LI: no
15 August or 1 November, Karfreitag and the bridge days; AX: 9 June and 30
March, no All Saints' Day; MK: Orthodox Easter Sunday, Ramazan Bajram 2010
and 2016 a day late; ME: the religious days for all, Bajram one day, no
Njegošev dan, Independence Day before 2007; XK: 2008 days before the law, no
2 January, Easter on the Sunday, no substitutes; MD: no 8 January, 25
December before 2014; AL: 19 October after 2018, no 5 September or 22
November, substitutes; VA: no 24 December, election days as anniversaries;
IM: TT on the second Friday, no Tynwald Day substitutes; CC: Chinese New
Year and Labour Day, no Good Friday, Islamic New Year after 2019, computed
Islamic dates, no Monday substitutes; CX: Territory Day on 6 October, no
Chinese New Year Day 2, no substitutes, computed lunar and Islamic dates; SX:
Emancipation Day before 2012, 9 October as Constitution Day, King's Day
before 2014, no Kingdom Day 2008-2014; BQ: King's Day before 2014, 15
December, no Easter or Whit Sunday; PY: 14 May before 2011, no decree moves,
no 20 June; GU: Columbus Day and Juneteenth, MLK Day 2003-2008, Heritage Day
before 2015, substitutes in 2003-2004; PF: 29 June and no Matari'i in 2025;
TO: royal birthdays and Constitution / Tupou I Day without the s. 2 moves,
doubled Tupou I Days; CK: Ra o te Ui Ariki before 2012, kept weekend days;
NF: substitutes and Sovereign's Birthday as computed before 2017; AS: no Good
Friday or Manu'a Cession Day; SR: 25 February, Chinese New Year, Eid al-Adha,
Maroons and Indigenous Day outside their eras, no Holi before 2015; BN:
Armed Forces Day on 31 March, one-day Hari Raya, no in-lieu days; FJ:
Constitution Day after 2022, no Girmit or Sukuna Day, missing observed
days; CW: Koningsdag before 2014, 31 December, no Easter or Whit Sunday; AW:
Koningsdag before 2014, invented Flag Day substitutes; PR: the five days
repealed by Ley 111-2014, no Good Friday; BH: one-day Eids and Ashura, no
compensation days; MU: All Saints every year (no Assumption in even years),
no Hindu days before 2020, festival dates off by a day, no s. 3(3) Mondays;
NA: no Genocide Remembrance Day or proclaimed days; SH: Queen's Birthday in
April, government-office days as public; GA: no 17 August, Ascension or
Easter/Whit Sunday; BW: no 1 October, missing proviso (ii) Tuesdays; MR:
no decree compensated days, computed Eids; GQ: substitutes before 2007, no
8 March, Maundy Thursday or 25 May; ST: no 4 January, substitutes before
2019, no 2026 days; BI: no 8 June; GW: no 23 January, 14 November with no
source; KM: none of the 2026 decree's changes; GM: 22 July and Laylat al-Qadr
kept, no Boxing Day, one-day Eids; SZ: fixed Incwala and Umhlanga, no
Boxing Day Tuesday; #166). The corpus file stays
as shipped; its days are no longer consulted. Codes date-holidays lacks (WS,
MO, TL, MH, TV, FM, PW, SB, KI, NR, MV, BT; #166) have an empty file: their
years outside the starter's :COVERAGE signal CALENDAR-OUT-OF-RANGE. ER is
no starter: *COUNTRY-CALENDAR-ATTESTED* (#249).")

(defparameter *country-calendar-attested*
  '(("ER" . "er/attested.sexp"))
  "Corpus codes with no holiday law found but with dated sources: alist CODE
→ data designator of the attested facts. COUNTRY-CALENDAR gives an
ATTESTED-COUNTRY-CALENDAR: each fact answers its date and drops the corpus
row it stands for in that year, every other day is the corpus (ER: Ministry
of Information reports; #249). docs/NEW-COUNTRY.md §6.")

(defclass normative-country-calendar (country-holiday-calendar)
  ((normative :initarg :normative :reader country-calendar-normative
              :documentation "The hand starter calendar that answers every query.")
   (corpus :initarg :corpus :initform nil :reader country-calendar-corpus
           :documentation "The plain corpus calendar of the same code: it answers
the years outside the starter's :COVERAGE (#166 thin codes)."))
  (:documentation "A COUNTRY-CALENDAR for a code in *COUNTRY-CALENDAR-NORMATIVE*.
It keeps the corpus metadata (code, name, source, year range) but answers
HOLIDAY-P, BUSINESS-DAY-P, weekends and coverage from the normative starter,
and reports :NORMATIVE provenance. When the starter has a :COVERAGE, the
years outside it answer from the corpus (COUNTRY-CALENDAR-CORPUS), as a
corpus-only code would: the corpus is not normative, and EXPLAIN-HOLIDAY
says so there."))

(defun %starter-covers-p (calendar date)
  "True when the starter of CALENDAR answers DATE (no :COVERAGE, or DATE in it)."
  (let ((coverage (calendar-coverage (country-calendar-normative calendar))))
    (or (null coverage) (date-covered-p coverage date))))

(defmacro %outside-starter ((calendar date) corpus-form &body body)
  "CORPUS-FORM (with CORPUS bound to the corpus twin) outside the starter's
coverage, else BODY."
  `(if (%starter-covers-p ,calendar ,date)
       (progn ,@body)
       (let ((corpus (country-calendar-corpus ,calendar)))
         (declare (ignorable corpus))
         ,corpus-form)))

(defun %normative-country-starter (code constructor weekend-days)
  "The starter calendar for CODE: the registered one, or a fresh one from
CONSTRUCTOR when WEEKEND-DAYS overrides its weekend."
  (if weekend-days
      (let ((cal (funcall constructor)))
        (setf (calendar-weekend-days cal) weekend-days)
        cal)
      (find-calendar code)))

(defmethod %holiday-entries ((calendar normative-country-calendar) date)
  "The starter's holiday, typed :PUBLIC (the starter's own scope), when
:PUBLIC is counted; then, with :TYPES, the corpus rows of the other counted
types (DE :BANK Heiliger Abend). The corpus :PUBLIC rows never answer: the
starter replaces them (rule REPLACED of module :LISTED-DAYS)."
  (%outside-starter (calendar date) (%holiday-entries corpus date)
    (%check-engine)
    (cl-stack-calendars/logic:list-date-rows calendar date)))

(defun %corpus-twin-empty-p (calendar)
  "True when CALENDAR's corpus twin has no rows (a code date-holidays lacks,
#166): outside the starter's :COVERAGE nothing answers, so the years signal
CALENDAR-OUT-OF-RANGE with the starter's coverage."
  (let ((corpus (country-calendar-corpus calendar)))
    (or (null corpus) (country-calendar-stub-p corpus))))

(defmethod holiday-p ((calendar normative-country-calendar) date)
  "Without :TYPES, the starter's answer. With :TYPES, the starter's holiday
when :PUBLIC is counted, plus the corpus rows of the other counted types.
Outside the starter's coverage: the corpus, or with an empty corpus twin
CALENDAR-OUT-OF-RANGE (strict) or NIL."
  (%outside-starter (calendar date)
      (if (%corpus-twin-empty-p calendar)
          (call-with-coverage calendar date (calendar-strict-p calendar)
                              (lambda () (values nil nil)))
          (holiday-p corpus date))
   (if (null (%calendar-types calendar))
      (holiday-p (country-calendar-normative calendar) date)
      (call-with-coverage
       calendar date (calendar-strict-p calendar)
       (lambda ()
         (%check-engine)
         (cl-stack-calendars/logic:list-holiday-p calendar date))))))

(defmethod business-day-p ((calendar normative-country-calendar) date)
  (%outside-starter (calendar date)
      (if (%corpus-twin-empty-p calendar)
          ;; HOLIDAY-P signals (strict); CONTINUE leaves the weekend test.
          (and (not (holiday-p calendar date)) (not (weekend-day-p calendar date)))
          (business-day-p corpus date))
    (let ((starter (country-calendar-normative calendar))
          (types (%calendar-types calendar)))
      (cond ((null types) (business-day-p starter date))
            (t (%check-engine)
               (cl-stack-calendars/logic:list-business-day-p calendar date))))))

(defmethod weekend-day-p ((calendar normative-country-calendar) date)
  (%outside-starter (calendar date) (weekend-day-p corpus date)
    (weekend-day-p (country-calendar-normative calendar) date)))

(defmethod weekend-days-on ((calendar normative-country-calendar) date)
  (%outside-starter (calendar date) (weekend-days-on corpus date)
    (weekend-days-on (country-calendar-normative calendar) date)))

(defmethod calendar-weekend-days ((calendar normative-country-calendar))
  (calendar-weekend-days (country-calendar-normative calendar)))

(defun %outside-holidays (calendar corpus start end)
  "The holidays of [START, END], a span outside the starter's coverage: the
corpus's, or with an empty corpus twin HOLIDAY-P of CALENDAR day by day, so
a strict calendar signals CALENDAR-OUT-OF-RANGE with the starter's coverage."
  (if (%corpus-twin-empty-p calendar)
      (loop for d = start then (+ d 1)
            while (<= d end)
            for (holidayp name) = (multiple-value-list (holiday-p calendar d))
            when holidayp collect (make-holiday-observance d name :public))
      (holidays-between corpus start end)))

(defmethod holidays-between :around ((calendar normative-country-calendar) start end)
  "Outside the starter's coverage the corpus answers: the range is cut at the
coverage bounds."
  (let ((ranges (coverage-ranges
                 (calendar-coverage (country-calendar-normative calendar)))))
    (if (null ranges)
        (call-next-method)
        (let ((corpus (country-calendar-corpus calendar))
              (pos start)
              (out '()))
          ;; Walk the ranges in order: the corpus before each, the starter in it.
          (dolist (r (sort (copy-list ranges) #'< :key #'car))
            (let ((from (make-date (car r) 1 1))
                  (to (and (cdr r) (make-date (cdr r) 12 31))))
              (when (and pos (< pos from) (<= pos end))
                (push (%outside-holidays calendar corpus pos (min end (- from 1))) out))
              (when pos
                (let ((s (max pos from)) (e (if to (min end to) end)))
                  (when (<= s e) (push (call-next-method calendar s e) out))))
              (setf pos (and pos to (max pos (+ to 1))))))
          (when (and pos (<= pos end))
            (push (%outside-holidays calendar corpus pos end) out))
          (reduce #'append (nreverse out))))))

(defmethod holidays-between ((calendar normative-country-calendar) start end)
  (if (null (%calendar-types calendar))
      (mapcar (lambda (o)
                (make-holiday-observance (holiday-observance-date o)
                                         (holiday-observance-name o)
                                         (or (holiday-observance-type o) :public)))
              (holidays-between (country-calendar-normative calendar) start end))
      (call-next-method)))

(defmethod calendar-coverage ((calendar normative-country-calendar))
  "The starter's coverage; with a bounded starter, joined with the corpus years
that answer outside it."
  (let ((starter (coverage-span (calendar-coverage (country-calendar-normative calendar))))
        (corpus (and (country-calendar-corpus calendar)
                     (calendar-coverage (country-calendar-corpus calendar)))))
    (if (or (null starter) (not (consp corpus)))
        ;; No corpus years (#166 codes date-holidays lacks): the starter's
        ;; own ranges, gaps kept (FJ-style lists of years).
        (calendar-coverage (country-calendar-normative calendar))
        (cons (min (car starter) (car corpus))
              (and (cdr starter) (cdr corpus) (max (cdr starter) (cdr corpus)))))))

(defmethod calendar-provenance ((calendar normative-country-calendar))
  "The hand starter answers: its provenance (:NORMATIVE for RU)."
  (calendar-provenance (country-calendar-normative calendar)))

(defun load-country-calendar (code &key weekend-days (strict t) types)
  "Load (or return cached) COUNTRY-HOLIDAY-CALENDAR for CODE (e.g. \"DE\", \"TW\", \"XK\").
WEEKEND-DAYS (a weekday list or an era list) overrides the country's weekend
from COUNTRY-WEEKEND-DAYS. STRICT (default T) makes HOLIDAY-P signal
CALENDAR-OUT-OF-RANGE outside the corpus years and for stubs; STRICT NIL
answers NIL there instead.

TYPES (a list of HOLIDAY-TYPE, default NIL = every type of the file) counts
only the corpus rows of those types: (country-calendar \"GT\" :types
'(:public)) leaves out Día del Empleado Bancario. A code in
*COUNTRY-CALENDAR-NORMATIVE* gives a NORMATIVE-COUNTRY-CALENDAR, which answers
from the hand starter; there :PUBLIC means the starter's holidays and the
other types add the corpus rows of that type (DE :BANK Heiliger Abend).
An unknown type signals TYPE-ERROR.

The cache is keyed on CODE, WEEKEND-DAYS, STRICT and the normalized TYPES.
An alias code (REGISTER-CALENDAR-ALIAS: \"ZR\", \"ZRCD\") gives the
target's calendar (\"CD\")."
  (let* ((cc (let ((c (string-upcase code)))
               ;; A renamed state's code loads its successor's corpus.
               (or (calendar-alias-target c) c)))
         (types (%normalize-holiday-types types))
         (key (list cc weekend-days (and strict t) types))
         (cached (shared-get key *country-calendar-cache*)))
    (or cached
        (let* ((plist (%load-country-plist cc))
               (table (make-hash-table :test #'eql))
               (years (%plist-get plist :years))
               (days (%plist-get plist :days))
               (present (%ingest-country-days table days))
               (normative (cdr (assoc cc *country-calendar-normative* :test #'string=)))
               (attested (cdr (assoc cc *country-calendar-attested* :test #'string=)))
               (args (list :code cc
                           :name (or (%plist-get plist :name) cc)
                           :source (%plist-get plist :source)
                           :license (%plist-get plist :license)
                           :note (%plist-get plist :note)
                           :year-range years
                           :stub-p (null days)
                           :strict strict
                           :types types
                           :present-types present
                           :weekend-days (or weekend-days (country-weekend-days cc))
                           :holidays table))
               (cal (cond (normative
                           (apply #'make-instance 'normative-country-calendar
                                  :normative (%normative-country-starter cc normative weekend-days)
                                  :corpus (apply #'make-instance 'country-holiday-calendar args)
                                  args))
                          (attested
                           (apply #'make-instance 'attested-country-calendar
                                  :facts-path attested args))
                          (t (apply #'make-instance 'country-holiday-calendar args)))))
          (setf cal (shared-ensure key *country-calendar-cache* (lambda () cal)))
          cal))))

(defun country-calendar (code &rest args)
  (apply #'load-country-calendar code args))

(defmethod calendar-coverage ((calendar country-holiday-calendar))
  (if (country-calendar-stub-p calendar)
      :none
      (country-calendar-year-range calendar)))

(defmethod calendar-provenance ((calendar country-holiday-calendar))
  "The date-holidays corpus table: :CORPUS."
  :corpus)

(defmethod holiday-p ((calendar country-holiday-calendar) date)
  "True on a date with a counted corpus row; the second value joins every
counted name of the date with \"; \", strongest type first."
  (call-with-coverage
   calendar date (calendar-strict-p calendar)
   (lambda ()
     (%check-engine)
     (cl-stack-calendars/logic:list-holiday-p calendar date))))

(defun %country-range-covered-p (calendar start end)
  "True when HOLIDAY-P of CALENDAR cannot signal on any day of [START, END]."
  (or (not (calendar-strict-p calendar))
      (let ((coverage (calendar-coverage calendar)))
        (cond ((null coverage) t)
              ((eq coverage :none) nil)
              (t (let* ((y0 (date-year start)) (y1 (if (eq start end) y0 (date-year end))))
                   (and (<= (car coverage) y0)
                        (or (null (cdr coverage)) (<= y1 (cdr coverage))))))))))

(defmethod weekend-day-p ((calendar country-holiday-calendar) date)
  (%check-engine)
  (cl-stack-calendars/logic:list-weekend-day-p calendar date))

(defmethod business-day-p ((calendar country-holiday-calendar) date)
  "The year model's business days; a date HOLIDAY-P would refuse (outside a
strict calendar's coverage) goes through HOLIDAY-P, so it signals."
  (%check-engine)
  (if (%country-range-covered-p calendar date date)
      (cl-stack-calendars/logic:list-business-day-p calendar date)
      (call-next-method)))

(defmethod holiday-info ((calendar country-holiday-calendar) date)
  "One HOLIDAY-OBSERVANCE per counted holiday of DATE, with its type."
  (multiple-value-bind (holidayp name) (holiday-p calendar date)
    (when holidayp
      (or (mapcar (lambda (e) (make-holiday-observance date (car e) (cdr e)))
                  (%holiday-entries calendar date))
          ;; A USE-VALUE restart can make HOLIDAY-P true with no row.
          (list (make-holiday-observance date name))))))

(defmethod holidays-between ((calendar country-holiday-calendar) start end)
  "One observance per holiday date: every counted name joined, typed by the
strongest counted row."
  (%check-engine)
  (when (%country-range-covered-p calendar start end)
    (return-from holidays-between
      (cl-stack-calendars/logic:list-holidays-between calendar start end)))
  (loop for d = start then (+ d 1)
        while (<= d end)
        for (holidayp name) = (multiple-value-list (holiday-p calendar d))
        when holidayp
          collect (make-holiday-observance d name
                                           (cdr (first (%holiday-entries calendar d))))))

(defmethod calendar-holiday-types ((calendar country-holiday-calendar))
  "The :TYPES it was loaded with, else the types of its corpus file."
  (or (%calendar-types calendar) (%calendar-present-types calendar)))

(defmethod calendar-holiday-types ((calendar normative-country-calendar))
  "The :TYPES it was loaded with, else (:PUBLIC): the starter alone."
  (or (%calendar-types calendar) (list :public)))

(defun clear-country-calendar-cache ()
  (shared-clear *country-calendar-cache*)
  (setf *country-index* nil))
