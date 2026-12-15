********************************************************************************
* Project:  Complexity and Asset Legitimacy in Retirement Investment
*           Tse, Friesen, and Kalayci (2016), JBEE 60, 35-48
* File:     code/01_clean_data.do
* Purpose:  Clean base experimental dataset and construct all analysis variables
* Input:    data/raw/experiment_raw.dta
* Output:   data/processed/analysis_data.dta
*           data/processed/analysis_data.csv
********************************************************************************

clear all
set more off

use "data/raw/experiment_raw.dta", clear

*-------------------------------------------------------------------------------
* 1. Rename core variables for clarity
*-------------------------------------------------------------------------------
rename period round
rename educ education
rename num number
rename competitive competitiveness

label variable round "Investment round (1-6)"

*-------------------------------------------------------------------------------
* 2. Treatment and subject-pool indicators
*-------------------------------------------------------------------------------
gen byte simple      = inlist(treatmenttype, 1, 2)
gen byte complex     = inlist(treatmenttype, 3, 4, 5, 6)
gen byte earnedmoney = inlist(treatmenttype, 2, 4, 6)
gen byte housemoney  = inlist(treatmenttype, 1, 3, 5)
gen byte worker      = (subjecttype == 2)

* Indicator for complex students vs. workers (missing for simple treatments)
gen byte student = .
replace student = 1 if inlist(treatmenttype, 3, 4)
replace student = 0 if inlist(treatmenttype, 5, 6)

* Individual treatment dummies
gen byte S_HM   = (treatmenttype == 1)
gen byte S_RW   = (treatmenttype == 2)
gen byte C_HM   = (treatmenttype == 3)
gen byte C_RW   = (treatmenttype == 4)
gen byte C_HM_w = (treatmenttype == 5)
gen byte C_RW_w = (treatmenttype == 6)

* Nonlinear learning time trend used in Table 5
gen double trend = 1 / round

label define simplel      0 "Complex" 1 "Simple"
label define complexl     0 "Simple" 1 "Complex"
label define earnedl      0 "Unearned Money" 1 "Earned Money"
label define housemoneyl  0 "Earned Money" 1 "Unearned Money"
label define subjecttypel 1 "Students" 2 "Workers"
label define treattype_l  1 "Simple-Unearned Money" ///
                          2 "Simple-Earned Money" ///
                          3 "Complex-Unearned Money (Students)" ///
                          4 "Complex-Earned Money (Students)" ///
                          5 "Complex-Unearned Money (Workers)" ///
                          6 "Complex-Earned Money (Workers)"

label values simple simplel
label values complex complexl
label values earnedmoney earnedl
label values housemoney housemoneyl
label values subjecttype subjecttypel
label values treatmenttype treattype_l

label variable simple      "Simple fee treatment (1=Simple, 0=Complex)"
label variable complex     "Complex fee treatment (1=Complex, 0=Simple)"
label variable earnedmoney "Earned money treatment (1=Earned, 0=Unearned)"
label variable housemoney  "Unearned/house money treatment (1=Unearned, 0=Earned)"
label variable worker      "Worker subject pool (1=Worker, 0=Student)"
label variable trend       "Nonlinear learning trend (1/round)"

*-------------------------------------------------------------------------------
* 3. Decision error and account choice outcomes
*-------------------------------------------------------------------------------
* Error categories:
*   0 = No error (lowest fee)
*   1 = Second lowest fee
*   2 = Highest fee
*   3 = Default - active choice (clicked OK on default)
*   4 = Default - passive (ran out of time)
gen byte erroris1       = (error != 0)
gen byte noerror        = (error == 0)
gen byte middleerror    = (error == 1)
gen byte higherror      = (error == 2)
gen byte defaulterror_ch = (error == 3)
gen byte defaulterror_t  = (error == 4)

* Collapsed 4-category error variable for Tables 1, 2, and 7
gen byte err_cat = error
replace err_cat = 3 if error == 4
label define errcatl 0 "No error (lowest fee)" ///
                     1 "Second lowest fee" ///
                     2 "Highest fee" ///
                     3 "Default error"
label values err_cat errcatl
label variable err_cat "Decision error category (combining active & passive defaults)"

* Account choices:
*   0 = Default (out of time / passive)
*   1 = Account X (defensive: 6.23%-7.31%)
*   2 = Account Y (balanced: 4.23%-9.81%)
*   3 = Account Z (high growth: 2.13%-14.51%)
*   4 = Default (active choice)
gen byte active         = inlist(account, 1, 2, 3)
gen byte default_choice = inlist(account, 0, 4)

gen byte Acc_ChoseX = (account == 1) if active == 1
gen byte Acc_ChoseY = (account == 2) if active == 1
gen byte Acc_ChoseZ = (account == 3) if active == 1

gen byte Acc_ComDefault = account
replace Acc_ComDefault = 4 if account == 0

label define accountl 0 "Default (passive)" 1 "Account X" 2 "Account Y" ///
                      3 "Account Z" 4 "Default (active)"
label values account accountl

label variable erroris1       "Any decision error (1=Error, 0=Lowest fee)"
label variable default_choice "Chose Default account (active or passive)"
label variable active         "Active non-default account choice (X, Y, or Z)"
label variable Acc_ChoseX     "Chose Account X (active choices only)"
label variable Acc_ChoseY     "Chose Account Y (active choices only)"
label variable Acc_ChoseZ     "Chose Account Z (active choices only)"

*-------------------------------------------------------------------------------
* 4. Quiz and financial literacy error indicators
*-------------------------------------------------------------------------------
* Quiz errors (quiz_e1 and quiz_e3 only asked in Complex treatments)
egen byte quiz_NumError = rowtotal(quiz_e1 quiz_e2 quiz_e3 quiz_e4)
gen byte quizerrI = (quiz_NumError > 0)

* Financial literacy errors (3 questions before Task 1)
* NOTE: All 19 workers in Session 8 (subjects 173-191) have missing values for
* financial_e1-financial_e3. In the published Table 6, finq_errorI coded these
* missing observations as 1 (Stata's default evaluation of . > 0), yielding 0.44
* for workers. We retain finq_errorI to reproduce Table 6 as published and also
* construct finq_errorI_nonmissing (missing for Session 8), which yields 0.23
* (N=52 workers). Student regressions (Table 5) have zero missing values.
gen byte finq_numerrors = financial_e1 + financial_e2 + financial_e3
gen byte finq_errorI = (finq_numerrors > 0)
gen byte finq_errorI_nonmissing = (finq_numerrors > 0) if !missing(finq_numerrors)

label variable quiz_NumError          "Number of quiz errors"
label variable quizerrI               "Indicator for any quiz error"
label variable finq_numerrors         "Number of financial literacy errors (0-3)"
label variable finq_errorI            "Financial literacy error indicator (as published; Session 8 missing=1)"
label variable finq_errorI_nonmissing "Financial literacy error indicator (missing for Session 8)"

*-------------------------------------------------------------------------------
* 5. Demographic, socioeconomic, and attitude indicators
*-------------------------------------------------------------------------------
gen byte male       = (gender == "Male")
gen byte australian = (birth == "Australia/New Zealand")
gen byte asiaborn   = inlist(birth, "Asia", "South-East Asia", "South Asia", "Other Asia")

gen byte liveausLONG  = (length == "More than 10 years")
gen byte liveausSHORT = (length == "Less than 1 year")

gen byte renting  = (accom == "Renting")
gen byte athome   = (accom == "Living at home and paying no rent")
gen byte mort_own = !inlist(accom, "Renting", "Living at home and paying no rent")

gen byte highschool      = (education == "Completed High School")
gen byte diploma         = (education == "Certificate or Diploma")
gen byte undergraduate   = (education == "Undergraduate degree")
gen byte postgraduate    = (education == "Honours/Postgraduate degree")
gen byte highereducation = inlist(education, "Certificate or Diploma", ///
                                             "Undergraduate degree", ///
                                             "Honours/Postgraduate degree")

gen byte economics = (degree == "Business/Economics")

gen byte student_employed = .
replace student_employed = 1 if subjecttype == 1 & inlist(employ, ///
    "Full time", ///
    "Part time (less than 30 hours a week)", ///
    "Student with part-time or casual employment")
replace student_employed = 0 if subjecttype == 1 & ///
    employ == "Student without part-time employment"

gen byte super_accI = (super_acc == "Yes")

* Attitude / personality indicators (for robustness checks mentioned in Sec 3.4)
gen byte diligent             = (personality == "I always try to sort out all my financial matters as soon as possible.")
gen byte competitive          = inlist(competitiveness, "Agree", "Strongly Agree")
gen byte financial_confidence = inlist(confid, "Agree", "Strongly Agree")
gen byte rel_confid           = inlist(confid_rel, "Agree", "Strongly Agree")
gen byte goodatnum            = inlist(number, "Agree", "Strongly Agree")
gen byte lazy                 = inlist(laziness, "Agree", "Strongly Agree")
gen byte procrastinating      = inlist(selfcontrol, "Agree", "Strongly Agree")
gen byte easy_exp             = inlist(difficulty_e, "Easy", "Very easy")
gen byte optimizer            = (strategy_comment == "I did most of the calculations and found the cheapest company.")

label variable male             "Male indicator"
label variable age              "Age (years)"
label variable australian       "Born in Australia/New Zealand"
label variable asiaborn         "Born in Asia"
label variable liveausLONG      "Lived in Australia >10 years"
label variable liveausSHORT     "Lived in Australia <1 year"
label variable renting          "Renting accommodation"
label variable mort_own         "Property owner (mortgage or outright)"
label variable undergraduate    "Completed undergraduate degree"
label variable postgraduate     "Completed Honours/postgraduate degree"
label variable highereducation  "Completed tertiary qualification (diploma/undergrad/postgrad)"
label variable economics        "Business/Economics major"
label variable student_employed "Student currently employed (students only)"
label variable super_accI       "Has a retirement savings (superannuation) account"

*-------------------------------------------------------------------------------
* 6. Declare panel structure, run integrity assertions, and save
*-------------------------------------------------------------------------------
sort subject round
xtset subject round

assert _N == 1146
count if subjecttype == 1
assert r(N) == 720
count if subjecttype == 2
assert r(N) == 426
count if subjecttype == 1 & active == 1
assert r(N) == 621
count if subjecttype == 2 & active == 1
assert r(N) == 361

saveold "data/processed/analysis_data.dta", version(13) replace
export delimited using "data/processed/analysis_data.csv", replace

display "01_clean_data.do completed successfully."
