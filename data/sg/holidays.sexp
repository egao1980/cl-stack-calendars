;;;; Singapore: the gazetted public holidays of each year, as the Ministry of
;;;; Manpower lists them in its yearly press release, with the later releases
;;;; that confirm or change a date (Deepavali after the Hindu almanac, the Hari
;;;; Raya days after Muis, Vesak after the Singapore Buddhist Federation).
;;;; :moveable gives the listed date of each moveable day of the Holidays Act
;;;; 1998 Schedule; the fixed days (New Year's Day, Good Friday, Labour Day,
;;;; National Day, Christmas Day) and the s. 4(2) Monday after a Sunday holiday
;;;; are rules (singapore-holidays-calendar).
;;;; :holidays are the other public holidays of the year: Polling Day
;;;; (Parliamentary Elections Act s. 35, Presidential Elections Act s. 17) and
;;;; days the President declares under Holidays Act s. 5 (SG50, 2015).
;;;; Coverage: 2000-2027. 2000-2007 are the MOM releases of 1999-2006 as the
;;;; old MOM site served them (web.archive.org copies of mom.gov.sg/publish/
;;;; momportal/en/press_room and /general), with the National Archives ids
;;;; where they exist (#154); Polling Day 2001 is from the Elections
;;;; Department's statement.
;;;; Before 0.51.0 this directory held gazette-holidays.sexp: an extract of the
;;;; date-holidays corpus (data/countries/SG.sexp) labelled as MOM, with
;;;; computed Hari Raya days a day off the Muis dates and Deepavali dates taken
;;;; before the almanac confirmed them (#128).

(
 (:year 2000
  :authority "MOM press release, Singapore Public Holidays Year 2000 (20 May 1999): Hari Raya Puasa twice, 8 January and 27 December 2000; Deepavali 26 October by the calculated formula, no later change released (MOM press release index 1999-2000). Same text in the National Archives copy (NAS 1999200502): https://web.archive.org/web/20220419171910/https://www.nas.gov.sg/archivesonline/data/pdfdoc/1999200502.htm"
  :uri "https://web.archive.org/web/20071020124933/http://www.mom.gov.sg/publish/momportal/en/press_room/press_releases/1999/19990520-SingaporePublicHolidays.html"
  :issued (1999 5 20)
  :moveable ((:hari-raya-puasa (2000 1 8) (2000 12 27))
             (:cny (2000 2 5) (2000 2 6))
             (:hari-raya-haji (2000 3 16))
             (:vesak (2000 5 18))
             (:deepavali (2000 10 26)))
  :holidays ())
 (:year 2001
  :authority "MOM press release, Singapore Public Holidays for the Year 2001 (3 May 2000; NAS 2000050303); Deepavali 14 November by calculation, no later change released (MOM press release index 2000-2001); Polling Day Saturday 3 November 2001 (Parliamentary Elections Act s. 35): Singapore Government Statement, General Election (Elections Department), https://www.eld.gov.sg/press/2001/General%20Election.pdf"
  :uri "https://web.archive.org/web/20071020081541/http://www.mom.gov.sg/publish/momportal/en/press_room/press_releases/2000/20000503-SingaporePublicHolidaysForTheYear2001.html"
  :issued (2000 5 3)
  :moveable ((:cny (2001 1 24) (2001 1 25))
             (:hari-raya-haji (2001 3 6))
             (:vesak (2001 5 7))
             (:deepavali (2001 11 14))
             (:hari-raya-puasa (2001 12 16)))
  :holidays (((2001 11 3) "Polling Day")))
 (:year 2002
  :authority "MOM press release, Singapore Public Holidays for the Year 2002 (29 December 2000); MOM, Change of Date for Deepavali in Year 2002 (4 March 2002): 4 November (Monday), not 3 November (Sunday)"
  :uri "https://web.archive.org/web/20071020090742/http://www.mom.gov.sg/publish/momportal/en/press_room/press_releases/2000/20001229-SingaporePublicHolidaysForTheYear2002.html"
  :revision-uri "https://web.archive.org/web/20071020095123/http://www.mom.gov.sg/publish/momportal/en/press_room/press_releases/2002/20020304-ChangeOfDateForDeepavali.html"
  :issued (2000 12 29)
  :moveable ((:cny (2002 2 12) (2002 2 13))
             (:hari-raya-haji (2002 2 23))
             (:vesak (2002 5 26))
             (:deepavali (2002 11 4))
             (:hari-raya-puasa (2002 12 6)))
  :holidays ())
 (:year 2003
  :authority "MOM press release, Singapore Public Holidays for the Year 2003 (4 March 2002); MOM, Change of Date for Deepavali in Year 2003 (11 April 2003; NAS 2003041101): 24 October (Friday), not 23 October (Thursday). Hari Raya Puasa 25 November as listed"
  :uri "https://web.archive.org/web/20071020101126/http://www.mom.gov.sg/publish/momportal/en/press_room/press_releases/2002/20020304-SingaporePublicHolidays.html"
  :revision-uri "https://web.archive.org/web/20071021003901/http://www.mom.gov.sg/publish/momportal/en/press_room/press_releases/2003/20030411-ChangeOfDateForDeepavaliInYear2003.html"
  :issued (2002 3 4)
  :moveable ((:cny (2003 2 1) (2003 2 2))
             (:hari-raya-haji (2003 2 12))
             (:vesak (2003 5 15))
             (:deepavali (2003 10 24))
             (:hari-raya-puasa (2003 11 25)))
  :holidays ())
 (:year 2004
  :authority "MOM press release, Singapore Public Holidays for the Year 2004 (11 April 2003; NAS 2003041102); no later change released (MOM press release index 2003-2004)"
  :uri "https://web.archive.org/web/20071021003741/http://www.mom.gov.sg/publish/momportal/en/press_room/press_releases/2003/20030411-SingaporePublicHolidaysForTheYear2004.html"
  :issued (2003 4 11)
  :moveable ((:cny (2004 1 22) (2004 1 23))
             (:hari-raya-haji (2004 2 1))
             (:vesak (2004 6 2))
             (:deepavali (2004 11 11))
             (:hari-raya-puasa (2004 11 14)))
  :holidays ())
 (:year 2005
  :authority "MOM press release, Singapore Public Holidays for the Year 2005 (16 April 2004; NAS 2004041601, https://web.archive.org/web/20160616083501/http://www.nas.gov.sg:80/archivesonline/data/pdfdoc/2004041601-MOM.pdf); Deepavali 1 November unchanged on the MOM Public Holidays page of 13 October 2005"
  :uri "https://web.archive.org/web/20071020153621/http://www.mom.gov.sg/publish/momportal/en/press_room/press_releases/2004/20040416-SingaorePublicHolidaysForTheYear2005.html"
  :revision-uri "https://web.archive.org/web/20051013071127/http://www.mom.gov.sg:80/PublicHolidays/"
  :issued (2004 4 16)
  :moveable ((:hari-raya-haji (2005 1 21))
             (:cny (2005 2 9) (2005 2 10))
             (:vesak (2005 5 22))
             (:deepavali (2005 11 1))
             (:hari-raya-puasa (2005 11 3)))
  :holidays ())
 (:year 2006
  :authority "MOM press release, Singapore Public Holidays for the Year 2006 (1 April 2005): Hari Raya Haji twice, 10 January and 31 December 2006 (the Tuesday 2 January 2007 a public holiday); MOM, 2006 Public Holidays page: Deepavali 21 October confirmed by the Hindu Endowments Board; MOM, Polling Day - 6 May 2006 (27 April 2006): Saturday 6 May 2006 a public holiday (Parliamentary Elections Act s. 35), https://web.archive.org/web/20070104180355/http://www.mom.gov.sg:80/publish/momportal/en/press_room/press_releases/2006/20060427-PollingDay6May2006.html"
  :uri "https://web.archive.org/web/20061022172508/http://www.mom.gov.sg:80/publish/momportal/en/press_room/press_releases/2005/20050401-SingaporePublicHolidaysfortheYear2006.html"
  :revision-uri "https://web.archive.org/web/20061215054844/http://www.mom.gov.sg:80/publish/momportal/en/general/Public_holidays_2006.html"
  :issued (2005 4 1)
  :moveable ((:hari-raya-haji (2006 1 10) (2006 12 31))
             (:cny (2006 1 29) (2006 1 30))
             (:vesak (2006 5 12))
             (:deepavali (2006 10 21))
             (:hari-raya-puasa (2006 10 24)))
  :holidays (((2006 5 6) "Polling Day")))
 (:year 2007
  :authority "MOM press release, Singapore Public Holidays 2007 (15 March 2006); MOM, 2007 Public Holidays page (and its iCalendar file): Deepavali 8 November confirmed by the Hindu Endowments Board"
  :uri "https://web.archive.org/web/20061025062241/http://www.mom.gov.sg:80/publish/momportal/en/press_room/press_releases/2006/20060315_Singaporepublicholidays2007.html"
  :revision-uri "https://web.archive.org/web/20071110134537/http://www.mom.gov.sg:80/publish/momportal/en/general/Public_holidays_2007.htm"
  :issued (2006 3 15)
  :moveable ((:cny (2007 2 18) (2007 2 19))
             (:vesak (2007 5 31))
             (:hari-raya-puasa (2007 10 13))
             (:deepavali (2007 11 8))
             (:hari-raya-haji (2007 12 20)))
  :holidays ())
 (:year 2008
  :authority "MOM press release, Singapore Public Holidays for the Year 2008 (29 March 2007); MOM, Change of Date of Deepavali for 2008 (26 April 2008): 27 October, not 28 October"
  :uri "https://web.archive.org/web/20170519043500/http://www.mom.gov.sg:80/newsroom/press-releases/2007/singapore-public-holidays-for-the-year-2008"
  :revision-uri "https://web.archive.org/web/20160608133043/http://www.mom.gov.sg:80/newsroom/press-releases/2008/change-of-date-of-deepavali-for-2008"
  :issued (2007 3 29)
  :moveable ((:cny (2008 2 7) (2008 2 8))
             (:vesak (2008 5 19))
             (:hari-raya-puasa (2008 10 1))
             (:deepavali (2008 10 27))
             (:hari-raya-haji (2008 12 8)))
  :holidays ())
 (:year 2009
  :authority "MOM press release, Singapore Public Holidays For The Year 2009 (21 February 2008); MOM, Change of 2009 Deepavali Date (10 February 2009): 17 October, not 15 November (HEB)"
  :uri "https://web.archive.org/web/20220125210032/https://www.mom.gov.sg/newsroom/press-releases/2008/singapore-public-holidays-for-the-year-2009"
  :revision-uri "https://web.archive.org/web/20160608121336/http://www.mom.gov.sg:80/newsroom/press-releases/2009/change-of-2009-deepavali-date"
  :issued (2008 2 21)
  :moveable ((:cny (2009 1 26) (2009 1 27))
             (:vesak (2009 5 9))
             (:hari-raya-puasa (2009 9 20))
             (:deepavali (2009 10 17))
             (:hari-raya-haji (2009 11 27)))
  :holidays ())
 (:year 2010
  :authority "MOM press release, Singapore Public Holidays For The Year 2010 (8 June 2009); Deepavali 5 November unchanged (MOM release of 21 April 2010)"
  :uri "https://web.archive.org/web/20160608133106/http://www.mom.gov.sg:80/newsroom/press-releases/2009/singapore-public-holidays-for-the-year-2010"
  :issued (2009 6 8)
  :moveable ((:cny (2010 2 14) (2010 2 15))
             (:vesak (2010 5 28))
             (:hari-raya-puasa (2010 9 10))
             (:deepavali (2010 11 5))
             (:hari-raya-haji (2010 11 17)))
  :holidays ())
 (:year 2011
  :authority "MOM press release, Singapore Public Holidays for the Year 2011 (21 April 2010); Deepavali 26 October unchanged (MOM release of 4 April 2011); Polling Day 7 May 2011 (Parliamentary Elections Act s. 35) and 27 August 2011 (Presidential Elections Act s. 17), both Saturdays: dates from the Elections Department records (eld.gov.sg), no MOM release archived"
  :uri "https://web.archive.org/web/20180215025924/http://www.mom.gov.sg:80/newsroom/press-releases/2010/singapore-public-holidays-for-the-year-2011"
  :issued (2010 4 21)
  :moveable ((:cny (2011 2 3) (2011 2 4))
             (:vesak (2011 5 17))
             (:hari-raya-puasa (2011 8 30))
             (:deepavali (2011 10 26))
             (:hari-raya-haji (2011 11 6)))
  :holidays (((2011 5 7) "Polling Day")
             ((2011 8 27) "Polling Day")))
 (:year 2012
  :authority "MOM press release, Singapore Public Holidays 2012 (4 April 2011); Deepavali 13 November unchanged (MOM release of 9 April 2012)"
  :uri "https://web.archive.org/web/20180210030322/http://www.mom.gov.sg:80/newsroom/press-releases/2011/singapore-public-holidays-2012"
  :issued (2011 4 4)
  :moveable ((:cny (2012 1 23) (2012 1 24))
             (:vesak (2012 5 5))
             (:hari-raya-puasa (2012 8 19))
             (:hari-raya-haji (2012 10 26))
             (:deepavali (2012 11 13)))
  :holidays ())
 (:year 2013
  :authority "MOM press release, Singapore Public Holidays 2013 (9 April 2012); Deepavali 2 November, not 3 November (HAB; MOM release of 10 April 2013), so 4 November is no public holiday"
  :uri "https://web.archive.org/web/20160406070730/http://www.mom.gov.sg:80/newsroom/press-releases/2012/singapore-public-holidays-2013"
  :revision-uri "https://web.archive.org/web/20160505120503/http://www.mom.gov.sg:80/newsroom/press-releases/2013/singapore-public-holidays-2014"
  :issued (2012 4 9)
  :moveable ((:cny (2013 2 10) (2013 2 11))
             (:vesak (2013 5 24))
             (:hari-raya-puasa (2013 8 8))
             (:hari-raya-haji (2013 10 15))
             (:deepavali (2013 11 2)))
  :holidays ())
 (:year 2014
  :authority "MOM press release, Singapore Public Holidays 2014 (10 April 2013); Deepavali 22 October, not 23 October (HAB; MOM release of 8 April 2014)"
  :uri "https://web.archive.org/web/20160505120503/http://www.mom.gov.sg:80/newsroom/press-releases/2013/singapore-public-holidays-2014"
  :revision-uri "https://web.archive.org/web/20150630221707/http://www.mom.gov.sg:80/newsroom/press-releases/2014/singapore-public-holidays-2015"
  :issued (2013 4 10)
  :moveable ((:cny (2014 1 31) (2014 2 1))
             (:vesak (2014 5 13))
             (:hari-raya-puasa (2014 7 28))
             (:hari-raya-haji (2014 10 5))
             (:deepavali (2014 10 22)))
  :holidays ())
 (:year 2015
  :authority "MOM press release, Singapore Public Holidays 2015 (8 April 2014); SG50 Public Holiday on 7 August 2015 (President's declaration, MOM release of 14 March 2015); Polling Day 11 September 2015 (Parliamentary Elections Act s. 35, MOM release of 25 August 2015)"
  :uri "https://web.archive.org/web/20150630221707/http://www.mom.gov.sg:80/newsroom/press-releases/2014/singapore-public-holidays-2015"
  :issued (2014 4 8)
  :moveable ((:cny (2015 2 19) (2015 2 20))
             (:vesak (2015 6 1))
             (:hari-raya-puasa (2015 7 17))
             (:hari-raya-haji (2015 9 24))
             (:deepavali (2015 11 10)))
  :holidays (((2015 8 7) "SG50 Public Holiday")
             ((2015 9 11) "Polling Day")))
 (:year 2016
  :authority "MOM, Public holidays page, list for 2016 (the 2016 press release is not archived); Deepavali confirmed 29 October"
  :uri "https://web.archive.org/web/20151201175559/https://www.mom.gov.sg/employment-practices/public-holidays"
  :issued nil
  :moveable ((:cny (2016 2 8) (2016 2 9))
             (:vesak (2016 5 21))
             (:hari-raya-puasa (2016 7 6))
             (:hari-raya-haji (2016 9 12))
             (:deepavali (2016 10 29)))
  :holidays ())
 (:year 2017
  :authority "MOM press release, Singapore Public Holidays 2017 (5 April 2016)"
  :uri "https://web.archive.org/web/20160408063635/http://www.mom.gov.sg:80/newsroom/press-releases/2016/0405-singapore-public-holidays-2017"
  :issued (2016 4 5)
  :moveable ((:cny (2017 1 28) (2017 1 29))
             (:vesak (2017 5 10))
             (:hari-raya-puasa (2017 6 25))
             (:hari-raya-haji (2017 9 1))
             (:deepavali (2017 10 18)))
  :holidays ())
 (:year 2018
  :authority "MOM press release, Singapore Public Holidays 2018 (5 April 2017)"
  :uri "https://web.archive.org/web/20170406221045/http://www.mom.gov.sg/newsroom/press-releases/2017/0405-singapore-public-holidays-2018"
  :issued (2017 4 5)
  :moveable ((:cny (2018 2 16) (2018 2 17))
             (:vesak (2018 5 29))
             (:hari-raya-puasa (2018 6 15))
             (:hari-raya-haji (2018 8 22))
             (:deepavali (2018 11 6)))
  :holidays ())
 (:year 2019
  :authority "MOM press release, Public Holidays for 2019 (4 April 2018)"
  :uri "https://web.archive.org/web/20180409051229/http://www.mom.gov.sg:80/newsroom/press-releases/2018/0404-public-holidays-for-2019"
  :issued (2018 4 4)
  :moveable ((:cny (2019 2 5) (2019 2 6))
             (:vesak (2019 5 19))
             (:hari-raya-puasa (2019 6 5))
             (:hari-raya-haji (2019 8 11))
             (:deepavali (2019 10 27)))
  :holidays ())
 (:year 2020
  :authority "MOM press release, Public Holidays for 2020 (8 April 2019); Polling Day 10 July 2020 (Parliamentary Elections Act s. 35, MOM release of 24 June 2020)"
  :uri "https://www.mom.gov.sg/newsroom/press-releases/2019/0408-public-holidays-for-2020"
  :issued (2019 4 8)
  :moveable ((:cny (2020 1 25) (2020 1 26))
             (:vesak (2020 5 7))
             (:hari-raya-puasa (2020 5 24))
             (:hari-raya-haji (2020 7 31))
             (:deepavali (2020 11 14)))
  :holidays (((2020 7 10) "Polling Day")))
 (:year 2021
  :authority "MOM press release, Public Holidays for 2021 (24 June 2020)"
  :uri "https://www.mom.gov.sg/newsroom/press-releases/2020/0624-public-holidays-for-2021"
  :issued (2020 6 24)
  :moveable ((:cny (2021 2 12) (2021 2 13))
             (:hari-raya-puasa (2021 5 13))
             (:vesak (2021 5 26))
             (:hari-raya-haji (2021 7 20))
             (:deepavali (2021 11 4)))
  :holidays ())
 (:year 2022
  :authority "MOM press release, Public Holidays 2022 (6 April 2021); MOM, Revised dates for Hari Raya Puasa and Hari Raya Haji public holidays in 2022 (21 October 2021, after Muis): 3 May and 10 July"
  :uri "https://www.mom.gov.sg/newsroom/press-releases/2021/1021-revised-dates-for-hari-raya-puasa-and--hari-raya-haji-public-holidays-in-2022"
  :issued (2021 10 21)
  :moveable ((:cny (2022 2 1) (2022 2 2))
             (:hari-raya-puasa (2022 5 3))
             (:vesak (2022 5 15))
             (:hari-raya-haji (2022 7 10))
             (:deepavali (2022 10 24)))
  :holidays ())
 (:year 2023
  :authority "MOM press release, Public Holidays for 2023 (8 April 2022); MOM, Revised Date for Vesak Day in 2023 (29 September 2022, after the Singapore Buddhist Federation): 2 June; Polling Day 1 September 2023 (Presidential Elections Act s. 17, MOM release of 22 August 2023)"
  :uri "https://www.mom.gov.sg/newsroom/press-releases/2022/0929-revised-date-for-vesak-day-2023"
  :issued (2022 9 29)
  :moveable ((:cny (2023 1 22) (2023 1 23))
             (:hari-raya-puasa (2023 4 22))
             (:vesak (2023 6 2))
             (:hari-raya-haji (2023 6 29))
             (:deepavali (2023 11 12)))
  :holidays (((2023 9 1) "Polling Day")))
 (:year 2024
  :authority "MOM press release, Public Holidays for 2024 (24 May 2023)"
  :uri "https://www.mom.gov.sg/newsroom/press-releases/2023/0524-public-holidays-for-2024"
  :issued (2023 5 24)
  :moveable ((:cny (2024 2 10) (2024 2 11))
             (:hari-raya-puasa (2024 4 10))
             (:vesak (2024 5 22))
             (:hari-raya-haji (2024 6 17))
             (:deepavali (2024 10 31)))
  :holidays ())
 (:year 2025
  :authority "MOM press release, Public Holidays for 2025 (5 August 2024); Polling Day 3 May 2025 (Parliamentary Elections Act s. 35, MOM release of 15 April 2025)"
  :uri "https://www.mom.gov.sg/newsroom/press-releases/2024/0805-public-holidays-for-2025"
  :issued (2024 8 5)
  :moveable ((:cny (2025 1 29) (2025 1 30))
             (:hari-raya-puasa (2025 3 31))
             (:vesak (2025 5 12))
             (:hari-raya-haji (2025 6 7))
             (:deepavali (2025 10 20)))
  :holidays (((2025 5 3) "Polling Day")))
 (:year 2026
  :authority "MOM press release, Public Holidays for 2026 (16 June 2025)"
  :uri "https://www.mom.gov.sg/newsroom/press-releases/2025/0616-public-holidays-for-2026"
  :issued (2025 6 16)
  :moveable ((:cny (2026 2 17) (2026 2 18))
             (:hari-raya-puasa (2026 3 21))
             (:hari-raya-haji (2026 5 27))
             (:vesak (2026 5 31))
             (:deepavali (2026 11 8)))
  :holidays ())
 (:year 2027
  :authority "MOM press release, Public Holidays for 2027 (18 June 2026)"
  :uri "https://www.mom.gov.sg/newsroom/press-releases/2026/0618-public-holidays-for-2027"
  :issued (2026 6 18)
  :moveable ((:cny (2027 2 6) (2027 2 7))
             (:hari-raya-puasa (2027 3 10))
             (:hari-raya-haji (2027 5 17))
             (:vesak (2027 5 20))
             (:deepavali (2027 10 28)))
  :holidays ())
)
