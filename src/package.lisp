(defpackage #:cl-stack-calendars
  (:nicknames #:stack-calendars)
  (:use #:cl #:datetime-protocol)
  (:local-nicknames (#:sp #:cl-stack-pathlib))
  (:shadowing-import-from #:datetime-protocol
   #:+ #:- #:< #:<= #:> #:>= #:= #:/= #:min #:max)
  ;; Occurrence-aware Hijri helpers (src/rules.lisp): a computed rule that
  ;; calls them yields every occurrence in the Gregorian year (#28).
  (:shadow #:islamic-date-in-gregorian-year #:eid-al-fitr #:eid-al-adha
           #:islamic-new-year-date #:mawlid-date)
  (:export
   ;; conditions
   #:calendar-error
   #:calendar-error-message
   #:calendar-not-found
   #:calendar-not-found-calendar-name
   #:invalid-holiday-rule
   #:session-boundary-error
   #:session-boundary-error-session
   #:session-boundary-error-date
   #:session-boundary-error-boundary

   ;; core protocol
   #:holiday-calendar
   #:business-day-p
   #:holiday-p
   #:holidays-between
   #:event-schedule
   #:next-business-day
   #:previous-business-day
   #:add-business-days
   #:business-days-between
   #:adjust-date
   #:weekend-day-p
   #:calendar-weekend-days
   #:calendar-name
   #:calendar-as-of

   ;; engine choice and explanations (#150 phase 4)
   #:*calendar-engine*
   #:explain-holiday
   #:holiday-explanation
   #:holiday-explanation-status
   #:holiday-explanation-name
   #:holiday-explanation-authorities
   #:holiday-explanation-modules
   #:holiday-explanation-proof

   ;; holiday-observance value type
   #:holiday-observance
   #:holiday-observance-p
   #:make-holiday-observance
   #:holiday-observance-date
   #:holiday-observance-name

   ;; rule-calendar / DSL
   #:rule-calendar
   #:calendar-rules
   #:define-calendar
   #:make-fixed-holiday-rule
   #:make-nth-weekday-holiday-rule
   #:make-easter-holiday-rule
   #:make-computed-holiday-rule
   #:holiday-rule-authority
   #:holiday-rule-name
   #:holiday-rule-from
   #:holiday-rule-to

   ;; decree transfers / compensatory working days
   #:calendar-transfer
   #:make-calendar-transfer
   #:calendar-transfer-from
   #:calendar-transfer-to
   #:calendar-transfer-name
   #:calendar-transfer-authority
   #:calendar-working-day
   #:make-calendar-working-day
   #:calendar-working-day-date
   #:calendar-transfers
   #:calendar-working-days
   #:calendar-suppressed-dates
   #:make-extra-day-transfer

   ;; data-calendar
   #:data-calendar
   #:calendar-holidays-table
   #:make-data-calendar
   #:add-data-calendar-holiday
   #:load-data-calendar
   #:write-data-calendar-file
   #:data-calendar-source
   ;; proclaimed days of new country calendars (docs/NEW-COUNTRY.md)
   #:load-proclaimed-days #:proclaimed-days #:proclaimed-rows #:proclaimed-years
   #:proclaimed-confidence #:proclaimed-provisional-year-p #:make-proclaimed-calendar
   #:define-proclaimed-days #:proclaimed-row #:proclaimed-row-kind #:proclaimed-row-date
   #:proclaimed-row-name #:proclaimed-row-authority #:proclaimed-row-uri
   #:proclaimed-row-issued #:proclaimed-row-published #:proclaimed-row-confidence
   #:appointed-dates #:appointed-year-p #:unless-appointed
   ;; aliases for renamed states
   #:register-calendar-alias #:calendar-alias-target #:list-calendar-aliases

   ;; composite-calendar
   #:composite-calendar
   #:make-composite-calendar
   #:composite-calendar-calendars
   #:composite-calendar-mode

   ;; versioned-calendar
   #:versioned-calendar
   #:make-versioned-calendar
   #:versioned-calendar-snapshots
   #:calendar-snapshot
   #:make-calendar-snapshot
   #:snapshot-version-tag
   #:snapshot-recorded-at
   #:snapshot-calendar
   #:add-calendar-snapshot

   ;; trading / business hours
   #:trading-session
   #:trading-session-p
   #:make-trading-session
   #:trading-session-name
   #:trading-session-zone
   #:trading-session-open
   #:trading-session-close
   #:trading-session-overnight-p
   #:trading-session-labeled-by
   #:trading-session-calendar
   #:session-bounds
   #:session-open-p
   #:trading-day
   #:next-session-open
   #:session-duration

   ;; major-exchange hours (data/exchanges/<MIC>.sexp)
   #:exchange-hours
   #:exchange-hours-p
   #:exchange-hours-mic
   #:exchange-hours-name
   #:exchange-hours-zone
   #:exchange-hours-calendar-name
   #:exchange-hours-kind
   #:exchange-hours-eras
   #:exchange-era
   #:exchange-era-p
   #:exchange-era-from
   #:exchange-era-to
   #:exchange-era-sessions
   #:exchange-era-friday
   #:exchange-era-saturday
   #:exchange-era-authority
   #:exchange-session-spec
   #:exchange-session-spec-p
   #:exchange-session-spec-open
   #:exchange-session-spec-close
   #:exchange-session-spec-overnight
   #:exchange-session-spec-labeled-by
   #:load-all-exchange-hours
   #:find-exchange
   #:list-exchanges
   #:exchange-era-for-date
   #:exchange-sessions-for-date
   #:exchange-early-close
   #:exchange-trading-day-p
   #:make-exchange-session
   #:exchange-session-bounds
   #:exchange-open-p
   #:exchange-session-duration

   ;; named registry
   #:register-calendar
   #:find-calendar
   #:unregister-calendar
   #:list-registered-calendars

   ;; starter calendars
   #:weekend-only-calendar
   #:target-calendar
   #:us-federal-holidays-calendar
   #:uk-bank-holidays-calendar
   #:load-gb-proclamations
   #:gb-proclamations
   #:gb-proclamation-for-year
   #:gb-transfers-for-year
   #:gb-suppressed-for-year
   #:ussr-holidays-calendar
   #:russian-holidays-calendar
   #:make-russian-holidays-calendar
   #:load-ru-transfer-decrees
   #:ru-transfer-decrees
   #:ru-decree-for-year
   #:ru-transfers-for-year
   #:ru-working-days-for-year
   #:japan-holidays-calendar
   #:china-holidays-calendar
   #:load-cn-transfer-notices
   #:cn-transfer-notices
   #:cn-notice-for-year
   #:cn-transfers-for-year
   #:cn-working-days-for-year
   #:india-holidays-calendar
   #:in-dopt-holidays
   #:in-dopt-for-year
   #:in-dopt-transfers-for-year
   #:in-dopt-restricted-for-year
   #:in-decree-rows
   #:*in-last-om-year*
   #:in-estimated-year-p
   #:in-provisional-year-p
   #:in-confidence
   #:germany-holidays-calendar
   #:france-holidays-calendar
   #:italy-holidays-calendar
   #:spain-holidays-calendar
   #:netherlands-holidays-calendar
   #:belgium-holidays-calendar
   #:austria-holidays-calendar
   #:poland-holidays-calendar
   #:sweden-holidays-calendar
   #:romania-holidays-calendar
   #:czechia-holidays-calendar
   #:greece-holidays-calendar
   #:portugal-holidays-calendar
   #:hungary-holidays-calendar
   #:bulgaria-holidays-calendar
   #:denmark-holidays-calendar
   #:finland-holidays-calendar
   #:slovakia-holidays-calendar
   #:ireland-holidays-calendar
   #:croatia-holidays-calendar
   #:lithuania-holidays-calendar
   #:slovenia-holidays-calendar
   #:latvia-holidays-calendar
   #:estonia-holidays-calendar
   #:cyprus-holidays-calendar
   #:luxembourg-holidays-calendar
   #:malta-holidays-calendar
   #:indonesia-holidays-calendar
   #:load-id-cuti-bersama
   #:id-cuti-bersama
   #:id-notice-for-year
   #:id-transfers-for-year
   #:bangladesh-holidays-calendar
   #:philippines-holidays-calendar
   #:ph-proclamations
   #:ph-notice-for-year
   #:ph-transfers-for-year
   #:vietnam-holidays-calendar
   #:thailand-holidays-calendar
   #:thailand-bank-holidays-calendar
   #:th-decree-rows
   #:th-provisional-year-p
   #:south-korea-holidays-calendar
   #:load-kr-temporary-holidays
   #:kr-temporary-holidays
   #:kr-notice-for-year
   #:kr-transfers-for-year
   #:myanmar-holidays-calendar
   #:malaysia-holidays-calendar
   #:kuala-lumpur-holidays-calendar
   #:my-transfers
   #:my-notice-for-year
   #:my-transfers-for-year
   #:taiwan-holidays-calendar
   #:north-korea-holidays-calendar
   #:nepal-holidays-calendar
   #:sri-lanka-holidays-calendar
   #:kazakhstan-holidays-calendar
   #:uzbekistan-holidays-calendar
   #:brazil-holidays-calendar
   #:mexico-holidays-calendar
   #:colombia-holidays-calendar
   #:co-emiliani-monday
   #:co-transfers
   #:co-notice-for-year
   #:co-transfers-for-year
   #:argentina-holidays-calendar
   #:canada-holidays-calendar
   #:peru-holidays-calendar
   #:australia-holidays-calendar
   #:venezuela-holidays-calendar
   #:chile-holidays-calendar
   #:cl-transfers
   #:cl-notice-for-year
   #:cl-transfers-for-year
   #:nigeria-holidays-calendar
   #:ethiopia-holidays-calendar
   #:dr-congo-holidays-calendar
   #:tanzania-holidays-calendar
   #:south-africa-holidays-calendar
   #:kenya-holidays-calendar
   #:uganda-holidays-calendar
   #:ghana-holidays-calendar
   #:pakistan-holidays-calendar
   #:pk-estimated-year-p
   #:pk-provisional-year-p
   #:pk-confidence
   #:pk-decree-rows
   #:*pk-last-list-year*
   #:bd-estimated-year-p
   #:bd-provisional-year-p
   #:bd-confidence
   #:bd-decree-rows
   #:*bd-last-list-year*
   #:bd-jumatul-bida-estimates
   #:load-south-asia-blocks
   #:egypt-holidays-calendar
   #:turkey-holidays-calendar
   #:iran-holidays-calendar
   #:saudi-arabia-holidays-calendar
   #:algeria-holidays-calendar
   #:morocco-holidays-calendar
   #:ukraine-holidays-calendar
   #:sudan-holidays-calendar
   #:iraq-holidays-calendar
   #:afghanistan-holidays-calendar
   #:angola-holidays-calendar
   #:mozambique-holidays-calendar
   #:madagascar-holidays-calendar
   #:cameroon-holidays-calendar
   #:cote-divoire-holidays-calendar
   #:niger-holidays-calendar
   #:burkina-faso-holidays-calendar
   #:mali-holidays-calendar
   #:malawi-holidays-calendar
   #:zambia-holidays-calendar
   #:yemen-holidays-calendar
   #:syria-holidays-calendar
   #:guatemala-holidays-calendar
   #:ecuador-holidays-calendar
   #:bolivia-holidays-calendar
   #:haiti-holidays-calendar
   #:cuba-holidays-calendar
   #:dominican-republic-holidays-calendar
   #:nicaragua-holidays-calendar
   #:el-salvador-holidays-calendar
   #:costa-rica-holidays-calendar
   #:panama-holidays-calendar
   #:uruguay-holidays-calendar
   #:new-zealand-holidays-calendar
   #:senegal-holidays-calendar
   #:chad-holidays-calendar
   #:somalia-holidays-calendar
   #:zimbabwe-holidays-calendar
   #:guinea-holidays-calendar
   #:rwanda-holidays-calendar
   #:benin-holidays-calendar
   #:togo-holidays-calendar
   #:sierra-leone-holidays-calendar
   #:south-sudan-holidays-calendar
   #:cambodia-holidays-calendar
   #:laos-holidays-calendar
   #:tajikistan-holidays-calendar
   #:papua-new-guinea-holidays-calendar
   #:hong-kong-holidays-calendar
   #:kyrgyzstan-holidays-calendar
   #:singapore-holidays-calendar
   #:switzerland-holidays-calendar
   #:norway-holidays-calendar
   #:belarus-holidays-calendar
   #:serbia-holidays-calendar
   #:georgia-holidays-calendar
   #:tunisia-holidays-calendar
   #:jordan-holidays-calendar
   #:united-arab-emirates-holidays-calendar
   #:azerbaijan-holidays-calendar
   #:libya-holidays-calendar
   #:lebanon-holidays-calendar
   #:oman-holidays-calendar
   #:kuwait-holidays-calendar
   #:israel-holidays-calendar
   #:population-order
   #:formation-years
   #:country-formation-year
   #:civil-research-from-year
   #:civil-from-year
   #:normative-coverage-by-population
   #:next-normative-gaps
   #:normative-calendar-codes
   #:calendar-earliest-from-year
   #:major-history-gaps

   ;; gazette corpora
   #:load-gazette-corpus
   #:gazette-corpus-for-year
   #:gazette-transfers-for-year
   #:np-gazette
   #:np-gazette-for-year
   #:np-gazette-transfers-for-year
   #:lk-poya
   #:lk-poya-for-year
   #:lk-poya-transfers-for-year
   #:kh-gazette
   #:kh-gazette-for-year
   #:kh-gazette-transfers-for-year
   #:sg-lists
   #:sg-notice-for-year
   #:sg-transfers-for-year
   #:sg-estimated-year-p
   #:sg-provisional-year-p
   #:sg-vesak-estimate

   ;; corpus-inferred territory starters
   #:infer-rules-from-corpus
   #:make-corpus-inferred-calendar
   #:register-corpus-inferred-territory-starters

   ;; subnational composites
   #:california-state-holidays-calendar
   #:bavaria-state-holidays-calendar
   #:catalonia-regional-holidays-calendar
   #:register-subnational-calendars

   ;; country / territory corpus (date-holidays)
   #:country-holiday-calendar
   #:country-calendar
   #:load-country-calendar
   #:list-country-calendars
   #:country-calendar-codes
   #:country-calendar-code
   #:country-calendar-source
   #:country-calendar-license
   #:country-calendar-note
   #:country-calendar-year-range
   #:clear-country-calendar-cache

   ;; data root (directory / .zip / zip:// — client-app distribution)
   #:*data-root*
   #:*countries-data-directory*
   #:*exchanges-data-directory*
   #:data-root
   #:default-data-root
   #:set-data-root
   #:with-data-root
   #:data-path
   #:read-data-form
   #:data-file-exists-p
   #:countries-data-directory
   #:exchanges-data-directory
   #:clear-data-caches
   #:resolve-data-root
   #:write-data-zip
   #:nyse-holidays-calendar
   #:load-nyse-special-closures
   #:exchange-holiday-p
   #:weekend-days-on
   #:country-weekend-days
   #:weekend-era-codes
   #:weekend-era-source
   #:calendar-weekend-eras
   #:weekend-days-at
   #:clear-calendar-cache
   #:calendar-engine-removed
   #:calendar-engine-removed-engine
   #:calendar-out-of-range
   #:calendar-out-of-range-calendar
   #:calendar-out-of-range-date
   #:calendar-out-of-range-coverage
   #:calendar-coverage
   #:country-calendar-stub-p
   #:calendar-strict-p
   #:date-covered-p
   #:coverage-ranges
   #:coverage-span
   #:invalid-convention
   #:invalid-convention-convention
   #:no-business-day
   #:no-business-day-date
   #:no-business-day-calendar
   #:no-business-day-direction
   #:register-calendar-constructor
   #:calendar-registered-p
   #:all-block-transfers
   #:all-block-working-days
   #:calendar-provenance
   #:calendar-corpus-agreement
   #:corpus-derived-calendar
   #:*corpus-inference-min-agreement*
   #:ru-last-decree-year
   #:ru-provisional-year-p
   #:ar-transfers
   #:ar-notice-for-year
   #:ar-transfers-for-year
   #:kr-provisional-year-p
   #:kr-election-days
   #:calendar-observance-pass
   #:tw-provisional-year-p
   #:ph-provisional-year-p
   #:id-provisional-year-p
   #:my-provisional-year-p
   #:my-estimated-year-p
   #:my-deepavali-estimate
   #:my-wesak-estimate
   #:my-thaipusam-estimate
   #:my-kul-estimated-year-p
   #:my-kul-notice-for-year
   #:vn-provisional-year-p
   #:vn-notice-for-year
   #:vn-tet-days
   #:vn-notices
   #:cn-provisional-year-p
   #:cn-notice-confidence
   #:th-bank-provisional-year-p
   #:th-confidence
   #:th-bank-confidence
   #:thai-lunar-year-type
   #:thai-lunar-rule-day
   #:thai-buddhist-day
   #:*thai-lunar-uncertain-years*
   #:*th-substitute-eras*
   ;; Commonwealth Caribbean (#166)
   #:trinidad-and-tobago-holidays-calendar #:tt-confidence #:tt-provisional-year-p
   #:barbados-holidays-calendar #:bb-confidence #:bb-provisional-year-p
   #:bahamas-holidays-calendar #:bs-confidence #:bs-provisional-year-p
   #:grenada-holidays-calendar #:gd-confidence #:gd-provisional-year-p
   #:saint-kitts-and-nevis-holidays-calendar #:kn-confidence #:kn-provisional-year-p
   #:montserrat-holidays-calendar #:ms-confidence #:ms-provisional-year-p
   #:antigua-and-barbuda-holidays-calendar #:ag-confidence #:ag-provisional-year-p
   #:bermuda-holidays-calendar #:bm-confidence #:bm-provisional-year-p
   #:jamaica-holidays-calendar #:jm-confidence #:jm-provisional-year-p
   #:cayman-islands-holidays-calendar #:ky-confidence #:ky-provisional-year-p
   #:turks-and-caicos-islands-holidays-calendar #:tc-confidence #:tc-provisional-year-p
   #:guyana-holidays-calendar #:gy-confidence #:gy-provisional-year-p
   #:uk-birthday-monday-estimate #:gy-phagwah-estimate
   #:dominica-holidays-calendar #:dm-confidence #:dm-provisional-year-p
   #:saint-lucia-holidays-calendar #:lc-confidence #:lc-provisional-year-p
   #:anguilla-holidays-calendar #:ai-confidence #:ai-provisional-year-p
   #:belize-holidays-calendar #:bz-confidence #:bz-provisional-year-p
   #:saint-vincent-and-the-grenadines-holidays-calendar #:vc-confidence #:vc-provisional-year-p
   #:british-virgin-islands-holidays-calendar #:vg-confidence #:vg-provisional-year-p
   #:vc-carnival-monday-estimate #:vg-birthday-friday-estimate
   #:gibraltar-holidays-calendar #:gi-confidence #:gi-provisional-year-p
   #:jersey-holidays-calendar #:je-confidence #:je-provisional-year-p
   #:guernsey-holidays-calendar #:gg-confidence #:gg-provisional-year-p
   #:canary-islands-holidays-calendar #:ic-confidence #:ic-provisional-year-p
   #:monaco-holidays-calendar #:mc-confidence #:mc-provisional-year-p
   #:gi-sovereign-birthday-estimate
   #:iceland-holidays-calendar #:is-first-day-of-summer
   #:liechtenstein-holidays-calendar #:aland-holidays-calendar
   #:north-macedonia-holidays-calendar #:mk-confidence #:mk-provisional-year-p
   #:montenegro-holidays-calendar
   #:kosovo-holidays-calendar #:xk-confidence #:xk-provisional-year-p
   #:moldova-holidays-calendar #:md-confidence #:md-provisional-year-p
   #:albania-holidays-calendar #:al-confidence #:al-provisional-year-p
   #:holy-see-holidays-calendar #:va-confidence #:va-provisional-year-p
   #:isle-of-man-holidays-calendar #:im-confidence #:im-provisional-year-p
   #:al-orthodox-easter #:im-tt-bank-holiday-estimate
   #:cocos-keeling-islands-holidays-calendar #:cc-confidence #:cc-provisional-year-p
   #:christmas-island-holidays-calendar #:cx-confidence #:cx-provisional-year-p
   #:cx-chinese-new-year-estimate #:cx-labour-day-estimate
   #:guam-holidays-calendar
   #:sint-maarten-holidays-calendar #:sx-confidence #:sx-provisional-year-p
   #:sx-carnival-day-estimate #:nl-kb-queens-day #:nl-kb-kings-day
   #:bonaire-sint-eustatius-saba-holidays-calendar #:bq-confidence #:bq-provisional-year-p
   #:paraguay-holidays-calendar #:py-confidence #:py-provisional-year-p
   #:french-polynesia-holidays-calendar #:pf-confidence #:pf-provisional-year-p
   #:tonga-holidays-calendar #:to-confidence #:to-provisional-year-p
   #:cook-islands-holidays-calendar #:ck-confidence #:ck-provisional-year-p
   #:norfolk-island-holidays-calendar #:nf-confidence #:nf-provisional-year-p
   #:nf-sovereigns-birthday
   #:american-samoa-holidays-calendar #:as-confidence #:as-provisional-year-p
   #:suriname-holidays-calendar #:sr-confidence #:sr-provisional-year-p
   #:brunei-holidays-calendar #:bn-confidence #:bn-provisional-year-p
   #:fiji-holidays-calendar #:fj-confidence #:fj-provisional-year-p
   #:curacao-holidays-calendar #:cw-confidence #:cw-provisional-year-p
   #:aruba-holidays-calendar #:aw-confidence #:aw-provisional-year-p
   #:puerto-rico-holidays-calendar #:pr-confidence #:pr-provisional-year-p
   #:bahrain-holidays-calendar #:bh-confidence #:bh-provisional-year-p
   #:bh-islamic-estimate
   #:mauritius-holidays-calendar #:mu-confidence #:mu-provisional-year-p
   #:namibia-holidays-calendar #:na-confidence #:na-provisional-year-p
   #:saint-helena-holidays-calendar #:sh-confidence #:sh-provisional-year-p #:sh-kings-birthday
   #:gabon-holidays-calendar #:ga-confidence #:ga-provisional-year-p
   #:botswana-holidays-calendar #:bw-confidence #:bw-provisional-year-p
   #:mauritania-holidays-calendar #:mr-confidence #:mr-provisional-year-p
   #:equatorial-guinea-holidays-calendar #:gq-confidence #:gq-provisional-year-p
   #:sao-tome-and-principe-holidays-calendar #:st-confidence #:st-provisional-year-p
   #:burundi-holidays-calendar #:bi-confidence #:bi-provisional-year-p
   #:guinea-bissau-holidays-calendar #:gw-confidence #:gw-provisional-year-p
   #:comoros-holidays-calendar #:km-confidence #:km-provisional-year-p
   #:attested-country-calendar #:country-attested-facts #:attested-fact-date
   #:attested-fact-name
   #:attested-fact-uri
   #:attested-fact-confidence
   #:attested-fact-corpus
   #:country-calendar-facts-path
   #:*country-calendar-attested*
   #:gambia-holidays-calendar #:gm-confidence #:gm-provisional-year-p
   #:eswatini-holidays-calendar #:sz-confidence #:sz-provisional-year-p
   #:samoa-holidays-calendar #:ws-confidence #:ws-provisional-year-p
   #:marshall-islands-holidays-calendar #:mh-confidence #:mh-provisional-year-p
   #:tuvalu-holidays-calendar #:tv-confidence #:tv-provisional-year-p
   #:timor-leste-holidays-calendar #:tl-confidence #:tl-provisional-year-p
   #:macao-holidays-calendar #:mo-confidence #:mo-provisional-year-p
   #:kiribati-holidays-calendar #:ki-confidence #:ki-provisional-year-p
   #:micronesia-holidays-calendar #:fm-confidence #:fm-provisional-year-p
   #:solomon-islands-holidays-calendar #:sb-confidence #:sb-provisional-year-p
   #:nauru-holidays-calendar #:nr-confidence #:nr-provisional-year-p
   #:palau-holidays-calendar #:pw-confidence #:pw-provisional-year-p
   #:maldives-holidays-calendar #:mv-confidence #:mv-provisional-year-p
   #:bhutan-holidays-calendar #:bt-confidence #:bt-provisional-year-p
   #:czechoslovakia-holidays-calendar #:cshh-confidence #:cshh-provisional-year-p
   #:german-democratic-republic-holidays-calendar #:ddde-confidence #:ddde-provisional-year-p
   #:gdr-statute-working-saturdays
   #:yugoslavia-holidays-calendar #:yucs-confidence #:yucs-provisional-year-p
   #:serbia-and-montenegro-holidays-calendar #:csxx-confidence #:csxx-provisional-year-p
   #:netherlands-antilles-holidays-calendar #:anhh-confidence #:anhh-provisional-year-p
   #:viet-nam-democratic-republic-holidays-calendar #:vdvn-confidence #:vdvn-provisional-year-p
   #:byelorussian-ssr-holidays-calendar #:byaa-confidence #:byaa-provisional-year-p
   #:mena-confidence
   #:mena-provisional-year-p
   #:mena-estimated-year-p
   #:mena-decree-rows
   #:*mena-statute-eras*
   #:versioned-calendar-with-snapshot
   #:duplicate-snapshot-version
   #:duplicate-snapshot-version-tag
   #:duplicate-snapshot-version-calendar
   #:replace-snapshot
   #:holiday-info
   #:holiday-observance-type
   #:calendar-holiday-types
   #:holiday-type
   #:*holiday-type-precedence*
   #:calendar-substitute-name
   #:exchange-late-open
   #:exchange-regular-sessions-for-date
   #:exchange-holiday-calendar
   #:load-exchange-calendar
   #:exchange-calendar-names
   #:exchange-notice-rows
   #:exchange-calendar-title
   #:exchange-calendar-authority
   #:exchange-calendar-notices
   #:exchange-calendar-bases
   #:exchange-calendar-rules
   #:exchange-calendar
   #:make-exchange-calendar
   #:exchange-calendar-opened-p
   #:exchange-calendar-sessions
   #:exchange-calendar-special-sessions
   #:exchange-special-sessions-for-date
   #:exchange-era-days
   #:last-weekday-of-year
   #:krx-year-end-closing-day
   #:hk-lunar-new-year-eve
   #:il-purim
   #:il-erev-pesach
   #:il-erev-pesach-seventh
   #:il-independence-day-observed
   #:il-memorial-day-observed
   #:il-erev-shavuot
   #:il-tisha-bav-observed
   #:il-erev-rosh-hashanah
   #:il-erev-yom-kippur
   #:il-erev-sukkot
   #:il-erev-simchat-torah
   #:lunar-new-year-eve
   #:exchange-product-group-not-found
   #:exchange-product-group-not-found-mic
   #:exchange-product-group-not-found-product-group
   #:exchange-product-group-not-found-known
   #:exchange-product-groups
   #:exchange-hours-product-group
   #:exchange-no-settlement-p
   #:exchange-settlement-day-p
   #:exchange-trade-date
   #:exchange-calendar-no-settlement-p
   #:exchange-calendar-no-settlement-rules
   #:exchange-unsettled-p
   #:exchange-calendar-unsettled-p))

(in-package #:cl-stack-calendars)
