(in-package #:cl-stack-calendars)

;;;; Codes of renamed states (ISO 3166-3, "formerly used names"): each names
;;;; its successor's calendar (REGISTER-CALENDAR-ALIAS). The four-letter
;;;; ISO 3166-3 code always; the old alpha-2 code only where it is not a
;;;; current code: AI is Anguilla and GE is Georgia today, so French Afars
;;;; and Issas and the Gilbert and Ellice Islands have their four-letter
;;;; codes only. Rename dates: the day the state took its new name.
;;;; docs/AUTHORITIES.md, "Aliases for renamed states".

(defparameter *renamed-state-aliases*
  '((("BU" "BUMM") "MM" (1989 6 18) "Burma renamed Myanmar (Adaptation of Expressions Law, 18 June 1989)")
    (("ZR" "ZRCD") "CD" (1997 5 17) "Zaire renamed Democratic Republic of the Congo (17 May 1997)")
    (("HV" "HVBF") "BF" (1984 8 4) "Upper Volta renamed Burkina Faso (4 August 1984)")
    (("DY" "DYBJ") "BJ" (1975 11 30) "Dahomey renamed People's Republic of Benin (30 November 1975)")
    (("RH" "RHZW") "ZW" (1980 4 18) "Southern Rhodesia independent as Zimbabwe (18 April 1980)")
    (("NH" "NHVU") "VU" (1980 7 30) "New Hebrides independent as Vanuatu (30 July 1980)")
    (("AIDJ") "DJ" (1977 6 27) "French Territory of the Afars and the Issas independent as Djibouti (27 June 1977); AI is Anguilla today")
    (("GEHH") "KI" (1979 7 12) "Gilbert and Ellice Islands: the Gilbert Islands independent as Kiribati (12 July 1979; the Ellice Islands became Tuvalu); GE is Georgia today")
    (("TP" "TPTL") "TL" (2002 5 20) "East Timor independent as Timor-Leste (20 May 2002)"))
  "((ALIAS…) TARGET (Y M D) NOTE): renamed states and their successors.")

(loop for (aliases target renamed note) in *renamed-state-aliases*
      do (dolist (alias aliases)
           (register-calendar-alias alias target :renamed renamed :note note)))
