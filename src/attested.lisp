(in-package #:cl-stack-calendars)

;;;; Attested facts over the corpus (#249). A code with no holiday law found
;;;; but with sources that put holidays on dates (ER: Ministry of Information
;;;; reports) gets no rules and no estimates. Its calendar is the corpus plus
;;;; one dated fact per attested (date, holiday), from data/<cc>/attested.sexp:
;;;;
;;;;   ((:date (2011 8 31) :name "Eid al-Fitr" :confidence :primary
;;;;     :authority "…" :uri "https://…" :published (2011 8 30)
;;;;     :corpus ((2011 8 30) "End of Ramadan (Eid al-Fitr)")  ; or NIL
;;;;     :note "…")
;;;;    …)
;;;;
;;;; :CORPUS names the corpus row the fact stands for (same holiday, same
;;;; year). The year model lists each fact as an :ATTESTED row with a
;;;; (STANDS-FOR A D NAME) fact; rule OVERRULED of module :LISTED-DAYS drops
;;;; that corpus row, on the fact's own date or on another. Every other day
;;;; answers from the corpus, which EXPLAIN-HOLIDAY says is not normative.

(defstruct (attested-fact (:constructor %make-attested-fact))
  "One attested holiday: DATE, NAME, the source (AUTHORITY, URI, PUBLISHED,
CONFIDENCE, NOTE) and CORPUS, the (DATE NAME) of the corpus row it stands
for, or NIL."
  date name authority uri published confidence corpus note)

(defun load-attested-facts (path)
  "The ATTESTED-FACTs of the file PATH (a data designator). Signals
INVALID-HOLIDAY-RULE for a row without a (Y M D) :DATE, a :NAME, an
:AUTHORITY, a :URI or a :CONFIDENCE of :PRIMARY / :SECONDARY, or whose
:CORPUS row is in another year."
  (let ((form (read-data-form path)))
    (unless (listp form) (%proclaimed-error path "the file must be a list of facts"))
    (loop for row in form
          for date = (%proclaimed-ymd (getf row :date) path)
          for corpus = (getf row :corpus)
          do (dolist (key '(:name :authority :uri))
               (unless (stringp (getf row key))
                 (%proclaimed-error path "fact ~s has no ~s" row key)))
             (unless (member (getf row :confidence) '(:primary :secondary))
               (%proclaimed-error path "fact ~s: :confidence must be :primary or :secondary" row))
             (when corpus
               (unless (and (consp corpus) (stringp (second corpus)))
                 (%proclaimed-error path "fact ~s: :corpus must be ((Y M D) NAME)" row))
               (unless (= (date-year (%proclaimed-ymd (first corpus) path)) (date-year date))
                 (%proclaimed-error path "fact ~s: its :corpus row is in another year" row)))
          collect (%make-attested-fact
                   :date date :name (getf row :name)
                   :authority (getf row :authority) :uri (getf row :uri)
                   :published (and (getf row :published) (%proclaimed-ymd (getf row :published) path))
                   :confidence (getf row :confidence) :note (getf row :note)
                   :corpus (and corpus (list (%proclaimed-ymd (first corpus) path) (second corpus)))))))

(defvar *attested-facts* (make-hash-table :test 'equal #+sbcl :synchronized #+sbcl t)
  "PATH → (GENERATION . FACTS).")

(defun attested-facts (path &optional year)
  "LOAD-ATTESTED-FACTS of PATH, cached until CLEAR-DATA-CACHES; only YEAR's
when YEAR is given."
  (let* ((hit (gethash path *attested-facts*))
         (facts (if (and hit (eql (car hit) *data-generation*))
                    (cdr hit)
                    (cdr (setf (gethash path *attested-facts*)
                               (cons *data-generation* (load-attested-facts (data-path path))))))))
    (if year
        (remove-if-not (lambda (f) (= year (date-year (attested-fact-date f)))) facts)
        facts)))

(defun attested-citation (fact)
  "What EXPLAIN-HOLIDAY cites for FACT."
  (format nil "attested, not normative: ~a ~a: ~a (~a)~@[; published ~a~]; ~(~a~)~@[; ~a~]"
          (date-iso-string (attested-fact-date fact)) (attested-fact-name fact)
          (attested-fact-authority fact) (attested-fact-uri fact)
          (let ((d (attested-fact-published fact))) (and d (date-iso-string d)))
          (attested-fact-confidence fact) (attested-fact-note fact)))

(defclass attested-country-calendar (country-holiday-calendar)
  ((facts-path :initarg :facts-path :reader country-calendar-facts-path
               :documentation "The data designator of the attested facts."))
  (:documentation "A COUNTRY-CALENDAR for a code in *COUNTRY-CALENDAR-ATTESTED*:
the corpus rows plus the attested facts of COUNTRY-CALENDAR-FACTS-PATH. A
fact answers its date and drops the corpus row it stands for in that year;
every other day is the corpus. No rule, no estimate. Provenance :ATTESTED."))

(defmethod calendar-provenance ((calendar attested-country-calendar))
  "Attested facts over the corpus: :ATTESTED."
  :attested)

(defun country-attested-facts (code &optional year)
  "The ATTESTED-FACTs of CODE (a code in *COUNTRY-CALENDAR-ATTESTED*), or YEAR's."
  (let ((path (cdr (assoc (string-upcase code) *country-calendar-attested* :test #'string=))))
    (unless path (error 'calendar-not-found :calendar-name (string-upcase code)))
    (attested-facts path year)))
