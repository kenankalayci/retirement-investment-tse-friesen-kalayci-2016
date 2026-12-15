********************************************************************************
* Project:  Complexity and Asset Legitimacy in Retirement Investment (JBEE 2016)
* File:     code/02_tables_summary.do
* Purpose:  Reproduce Tables 1, 2, 3, 4, 6, 7, 8 and in-text sample/quiz/
*           earnings/encryption statistics.
* Input:    data/processed/analysis_data.dta
* Outputs:  output/tables/table1_aggregate_error_rates.csv
*           output/tables/table2_error_rates_by_treatment.csv
*           output/tables/table3_average_account_choices.csv
*           output/tables/table4_account_choices_by_treatment.csv
*           output/tables/table6_students_vs_workers.csv
*           output/tables/table7_worker_error_rates.csv
*           output/tables/table8_worker_account_choices.csv
********************************************************************************

clear all
set more off

use "data/processed/analysis_data.dta", clear

*===============================================================================
* A. In-Text Descriptive Statistics (Sections 2.1, 2.2, 3.1, 4.1, Footnotes 9, 13)
*===============================================================================
display _newline "=== SECTION 2.1 & 3.1: STUDENT SAMPLE DEMOGRAPHICS, ENCRYPTION, QUIZ ==="
preserve
keep if subjecttype == 1 & round == 1
summarize male australian asiaborn economics
summarize encoded if earnedmoney == 1
tabulate quizerrI
tabulate quiz_e1 quiz_e2 if complex == 1
tabulate quiz_e3 if complex == 1
restore

preserve
keep if subjecttype == 1
display _newline "--- Student take-home earnings across 6 rounds (AUD) ---"
summarize return_take_home
display _newline "--- Footnote 9: Active (3) vs. Passive (4) default choices by round ---"
tabulate error round if error >= 3
tabulate error if error >= 3
restore

display _newline "=== SECTION 4.1: WORKER SAMPLE, OCCUPATION/INDUSTRY, ENCRYPTION, EARNINGS ==="
preserve
keep if subjecttype == 2 & round == 1
tabulate industry, sort
tabulate occup, sort
summarize encoded if earnedmoney == 1
tabulate encoded if earnedmoney == 1 & encoded < 30
restore

preserve
keep if subjecttype == 2
summarize return_take_home
restore

*===============================================================================
* B. Table 1: Aggregate Error Rates (Students, N = 720)
*===============================================================================
display _newline "=== TABLE 1: AGGREGATE ERROR RATES (STUDENTS) ==="
preserve
keep if subjecttype == 1

file open fh using "output/tables/table1_aggregate_error_rates.csv", write replace
file write fh "Type_of_error,All_treatments_pct,Complex_pct,Simple_pct,Unearned_money_pct,Earned_money_pct" _n

local lbl0 "No error (lowest fee)"
local lbl1 "Second lowest fee"
local lbl2 "Highest fee"
local lbl3 "Default error"

forvalues k = 0/3 {
    qui count if err_cat == `k'
    local p_all = 100 * r(N) / _N
    qui count if err_cat == `k' & complex == 1
    local n1 = r(N)
    qui count if complex == 1
    local p_c = 100 * `n1' / r(N)
    qui count if err_cat == `k' & complex == 0
    local n2 = r(N)
    qui count if complex == 0
    local p_s = 100 * `n2' / r(N)
    qui count if err_cat == `k' & earnedmoney == 0
    local n3 = r(N)
    qui count if earnedmoney == 0
    local p_u = 100 * `n3' / r(N)
    qui count if err_cat == `k' & earnedmoney == 1
    local n4 = r(N)
    qui count if earnedmoney == 1
    local p_e = 100 * `n4' / r(N)

    file write fh `""`lbl`k''","' %5.2f (`p_all') "," %5.2f (`p_c') "," %5.2f (`p_s') "," %5.2f (`p_u') "," %5.2f (`p_e') _n
    display %-24s "`lbl`k''" " | All=" %5.2f `p_all' "% | Complex=" %5.2f `p_c' "% | Simple=" %5.2f `p_s' "% | Unearned=" %5.2f `p_u' "% | Earned=" %5.2f `p_e' "%"
}
file close fh
restore

*===============================================================================
* C. Table 2: Error Rates by Treatment (Students, N = 720)
*===============================================================================
display _newline "=== TABLE 2: ERROR RATES BY TREATMENT (STUDENTS) ==="
preserve
keep if subjecttype == 1

file open fh using "output/tables/table2_error_rates_by_treatment.csv", write replace
file write fh "Type_of_error,Simple_Unearned_pct,Simple_Earned_pct,Complex_Unearned_pct,Complex_Earned_pct" _n

local lbl0 "No error (lowest fee)"
local lbl1 "Second lowest fee"
local lbl2 "Highest fee"
local lbl3 "Default error"

forvalues k = 0/3 {
    forvalues t = 1/4 {
        qui count if err_cat == `k' & treatmenttype == `t'
        local num = r(N)
        qui count if treatmenttype == `t'
        local p`t' = 100 * `num' / r(N)
    }
    file write fh `""`lbl`k''","' %5.2f (`p1') "," %5.2f (`p2') "," %5.2f (`p3') "," %5.2f (`p4') _n
    display %-24s "`lbl`k''" " | S-U=" %5.2f `p1' "% | S-E=" %5.2f `p2' "% | C-U=" %5.2f `p3' "% | C-E=" %5.2f `p4' "%"
}
file close fh
restore

*===============================================================================
* D. Table 3: Average Account Choices (Students, Active Choices Only, N = 621)
*===============================================================================
display _newline "=== TABLE 3: AVERAGE ACCOUNT CHOICES (STUDENTS, ACTIVE ONLY) ==="
preserve
keep if subjecttype == 1 & active == 1

file open fh using "output/tables/table3_average_account_choices.csv", write replace
file write fh "Account_choice,All_treatments_pct,Complex_pct,Simple_pct,Unearned_money_pct,Earned_money_pct" _n

local albl1 "Account X"
local albl2 "Account Y"
local albl3 "Account Z"

forvalues k = 1/3 {
    qui count if account == `k'
    local p_all = 100 * r(N) / _N
    qui count if account == `k' & complex == 1
    local n1 = r(N)
    qui count if complex == 1
    local p_c = 100 * `n1' / r(N)
    qui count if account == `k' & complex == 0
    local n2 = r(N)
    qui count if complex == 0
    local p_s = 100 * `n2' / r(N)
    qui count if account == `k' & earnedmoney == 0
    local n3 = r(N)
    qui count if earnedmoney == 0
    local p_u = 100 * `n3' / r(N)
    qui count if account == `k' & earnedmoney == 1
    local n4 = r(N)
    qui count if earnedmoney == 1
    local p_e = 100 * `n4' / r(N)

    file write fh `""`albl`k''","' %5.2f (`p_all') "," %5.2f (`p_c') "," %5.2f (`p_s') "," %5.2f (`p_u') "," %5.2f (`p_e') _n
    display %-12s "`albl`k''" " | All=" %5.2f `p_all' "% | Complex=" %5.2f `p_c' "% | Simple=" %5.2f `p_s' "% | Unearned=" %5.2f `p_u' "% | Earned=" %5.2f `p_e' "%"
}
file close fh
restore

*===============================================================================
* E. Table 4: Account Choices by Treatment (Students, Active Choices Only, N = 621)
*===============================================================================
display _newline "=== TABLE 4: ACCOUNT CHOICES BY TREATMENT (STUDENTS, ACTIVE ONLY) ==="
preserve
keep if subjecttype == 1 & active == 1

file open fh using "output/tables/table4_account_choices_by_treatment.csv", write replace
file write fh "Account_choice,Simple_Unearned_pct,Simple_Earned_pct,Complex_Unearned_pct,Complex_Earned_pct" _n

local albl1 "Account X"
local albl2 "Account Y"
local albl3 "Account Z"

forvalues k = 1/3 {
    forvalues t = 1/4 {
        qui count if account == `k' & treatmenttype == `t'
        local num = r(N)
        qui count if treatmenttype == `t'
        local p`t' = 100 * `num' / r(N)
    }
    file write fh `""`albl`k''","' %5.2f (`p1') "," %5.2f (`p2') "," %5.2f (`p3') "," %5.2f (`p4') _n
    display %-12s "`albl`k''" " | S-U=" %5.2f `p1' "% | S-E=" %5.2f `p2' "% | C-U=" %5.2f `p3' "% | C-E=" %5.2f `p4' "%"
}
file close fh
restore

*===============================================================================
* F. Table 6: Characteristics of Students vs. Workers (Complex Treatments Only)
*===============================================================================
display _newline "=== TABLE 6: CHARACTERISTICS OF STUDENTS VS. WORKERS (COMPLEX ONLY) ==="
* Recover the age comparison from aggregate inputs only (see CODEBOOK.md).
preserve
import delimited "data/raw/table6_age_summary.csv", clear varnames(1)
assert _N == 1
local ns = n_students[1]
local nw = n_workers[1]
local nt = `ns' + `nw'
local age_mean = worker_age_sum[1] / `nw'
local age_sd = sqrt((worker_age_sumsq[1] - worker_age_sum[1]^2 / `nw') / (`nw'-1))
local rank_var = `ns'*`nw'/12 * (`nt'+1 - tie_term[1]/(`nt'*(`nt'-1)))
local age_z = (student_rank_sum[1] - `ns'*(`nt'+1)/2) / sqrt(`rank_var')
restore
preserve
keep if complex == 1 & round == 1
assert missing(age) == (subjecttype == 2)
quietly count if subjecttype == 2
assert r(N) == `nw'
assert _N == `nt'

file open fh using "output/tables/table6_students_vs_workers.csv", write replace
file write fh "Variable,Description,Students_mean,Students_sd,Students_N,Workers_mean,Workers_sd,Workers_N,Wilcoxon_p" _n

local vars "male age australian asiaborn liveausLONG liveausSHORT renting mort_own undergraduate postgraduate super_accI quizerrI finq_errorI finq_errorI_nonmissing"

foreach v of local vars {
    local cond ""
    if inlist("`v'", "liveausLONG", "liveausSHORT") {
        local cond "& australian == 0"
    }
    qui sum `v' if subjecttype == 1 `cond'
    local m1 = r(mean)
    local s1 = r(sd)
    local n1 = r(N)
    if "`v'" == "age" {
        local m2 = `age_mean'
        local s2 = `age_sd'
        local n2 = `nw'
        local p = 2 * normal(-abs(`age_z'))
    }
    else {
        qui sum `v' if subjecttype == 2 `cond'
        local m2 = r(mean)
        local s2 = r(sd)
        local n2 = r(N)
        qui ranksum `v' if 1 `cond', by(subjecttype)
        local p = 2 * normal(-abs(r(z)))
    }

    local desc : variable label `v'
    file write fh `""`v'","`desc'","' %6.2f (`m1') "," %6.2f (`s1') "," (`n1') "," %6.2f (`m2') "," %6.2f (`s2') "," (`n2') "," %6.4f (`p') _n
    display %-24s "`v'" " | Stud=" %6.2f `m1' " (" %5.2f `s1' ", N=" `n1' ") | Work=" %6.2f `m2' " (" %5.2f `s2' ", N=" `n2' ") | p=" %6.4f `p'
}
file close fh
restore

*===============================================================================
* G. Table 7: Aggregate Error Rates of Workers (and Complex Students)
*===============================================================================
display _newline "=== TABLE 7: AGGREGATE ERROR RATES OF WORKERS (COMPLEX) ==="
preserve
keep if complex == 1

file open fh using "output/tables/table7_worker_error_rates.csv", write replace
file write fh "Type_of_error,All_Complex_Workers_pct,Complex_Unearned_Workers_pct,Complex_Earned_Workers_pct,Complex_Unearned_Students_pct,Complex_Earned_Students_pct" _n

local lbl0 "No error (lowest fee)"
local lbl1 "Second lowest fee"
local lbl2 "Highest fee"
local lbl3 "Default error"

forvalues k = 0/3 {
    qui count if err_cat == `k' & subjecttype == 2
    local num = r(N)
    qui count if subjecttype == 2
    local p_wa = 100 * `num' / r(N)

    foreach t in 5 6 3 4 {
        qui count if err_cat == `k' & treatmenttype == `t'
        local num = r(N)
        qui count if treatmenttype == `t'
        local p`t' = 100 * `num' / r(N)
    }
    file write fh `""`lbl`k''","' %5.2f (`p_wa') "," %5.2f (`p5') "," %5.2f (`p6') "," %5.2f (`p3') "," %5.2f (`p4') _n
    display %-24s "`lbl`k''" " | AllW=" %5.2f `p_wa' "% | CU-W=" %5.2f `p5' "% | CE-W=" %5.2f `p6' "% | CU-S=" %5.2f `p3' "% | CE-S=" %5.2f `p4' "%"
}
file close fh
restore

*===============================================================================
* H. Table 8: Average Account Choices of Workers (Active Choices Only)
*===============================================================================
display _newline "=== TABLE 8: AVERAGE ACCOUNT CHOICES OF WORKERS (ACTIVE ONLY) ==="
preserve
keep if complex == 1 & active == 1

file open fh using "output/tables/table8_worker_account_choices.csv", write replace
file write fh "Account_choice,All_Complex_Workers_pct,Complex_Unearned_Workers_pct,Complex_Earned_Workers_pct,Complex_Students_pct" _n

local albl1 "Account X"
local albl2 "Account Y"
local albl3 "Account Z"

forvalues k = 1/3 {
    qui count if account == `k' & subjecttype == 2
    local num = r(N)
    qui count if subjecttype == 2
    local p_wa = 100 * `num' / r(N)

    qui count if account == `k' & treatmenttype == 5
    local num = r(N)
    qui count if treatmenttype == 5
    local p5 = 100 * `num' / r(N)

    qui count if account == `k' & treatmenttype == 6
    local num = r(N)
    qui count if treatmenttype == 6
    local p6 = 100 * `num' / r(N)

    qui count if account == `k' & subjecttype == 1
    local num = r(N)
    qui count if subjecttype == 1
    local p_sa = 100 * `num' / r(N)

    file write fh `""`albl`k''","' %5.2f (`p_wa') "," %5.2f (`p5') "," %5.2f (`p6') "," %5.2f (`p_sa') _n
    display %-12s "`albl`k''" " | AllW=" %5.2f `p_wa' "% | CU-W=" %5.2f `p5' "% | CE-W=" %5.2f `p6' "% | AllS=" %5.2f `p_sa' "%"
}
file close fh
restore

display _newline "02_tables_summary.do completed successfully."
