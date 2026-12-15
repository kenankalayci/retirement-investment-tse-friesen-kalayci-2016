********************************************************************************
* Project:  Complexity and Asset Legitimacy in Retirement Investment (JBEE 2016)
* File:     code/04_regressions.do
* Purpose:  Reproduce Table 5 (Random-Effects Probit Regressions for Error Rate
*           and Account Z Choice) plus unreported robustness checks mentioned
*           in Section 3.4 (Default choice model and excluding Round 1).
* Input:    data/processed/analysis_data.dta
* Outputs:  output/tables/table5_probit_regressions.csv
*           output/tables/robustness_regressions.csv
********************************************************************************

clear all
set more off

use "data/processed/analysis_data.dta", clear
keep if subjecttype == 1
xtset subject round

local expvars "trend simple housemoney"
local demogs  "male age australian highereducation renting economics student_employed finq_errorI"

*===============================================================================
* 1. Main Table 5 Models (All 6 Rounds, Students)
*===============================================================================
display _newline "=== TABLE 5: ERROR RATE - MODEL 1 ==="
xtprobit erroris1 `expvars', vce(cluster subject)
estimates store err_m1

display _newline "=== TABLE 5: ERROR RATE - MODEL 2 ==="
xtprobit erroris1 `expvars' `demogs', vce(cluster subject)
estimates store err_m2

display _newline "=== TABLE 5: ACCOUNT Z CHOICE (ACTIVE ONLY) - MODEL 1 ==="
xtprobit Acc_ChoseZ `expvars', vce(cluster subject)
estimates store z_m1

display _newline "=== TABLE 5: ACCOUNT Z CHOICE (ACTIVE ONLY) - MODEL 2 ==="
xtprobit Acc_ChoseZ `expvars' `demogs', vce(cluster subject)
estimates store z_m2

* Export Table 5 coefficients, standard errors, and p-values to CSV (base Stata only)
file open fh using "output/tables/table5_probit_regressions.csv", write replace
file write fh "Variable,Err_M1_coef,Err_M1_se,Err_M1_p,Err_M2_coef,Err_M2_se,Err_M2_p,Z_M1_coef,Z_M1_se,Z_M1_p,Z_M2_coef,Z_M2_se,Z_M2_p" _n

local allvars "trend simple housemoney male age australian highereducation renting economics student_employed finq_errorI _cons"

foreach v of local allvars {
    local line `""`v'""'
    foreach m in err_m1 err_m2 z_m1 z_m2 {
        qui estimates restore `m'
        capture local b = _b[`v']
        if _rc == 0 {
            local se = _se[`v']
            local p  = 2 * normal(-abs(`b' / `se'))
            local line `"`line',`: di %7.4f `b'',`: di %7.4f `se'',`: di %6.4f `p''"'
        }
        else {
            local line `"`line',,,"'
        }
    }
    file write fh `"`line'"' _n
}

* Append N and log pseudolikelihood
local nline `""N_obs""'
local gline `""N_subjects""'
local lline `""Log_pseudolikelihood""'
foreach m in err_m1 err_m2 z_m1 z_m2 {
    qui estimates restore `m'
    local nline `"`nline',`=e(N)',,"'
    local gline `"`gline',`=e(N_g)',,"'
    local lline `"`lline',`: di %10.4f e(ll)',,"'
}
file write fh `"`nline'"' _n
file write fh `"`gline'"' _n
file write fh `"`lline'"' _n
file close fh

*===============================================================================
* 2. Unreported Robustness Checks Mentioned in Section 3.4 (p. 43)
*===============================================================================
display _newline "=== ROBUSTNESS 1: DEFAULT CHOICE RE PROBIT (ALL 6 ROUNDS) ==="
xtprobit default_choice `expvars' `demogs', vce(cluster subject)
estimates store def_m2

display _newline "=== ROBUSTNESS 2: ERROR RATE EXCLUDING ROUND 1 ==="
xtprobit erroris1 `expvars' `demogs' if round > 1, vce(cluster subject)
estimates store err_noR1

display _newline "=== ROBUSTNESS 3: ACCOUNT Z CHOICE EXCLUDING ROUND 1 ==="
xtprobit Acc_ChoseZ `expvars' `demogs' if round > 1, vce(cluster subject)
estimates store z_noR1

file open fh using "output/tables/robustness_regressions.csv", write replace
file write fh "Variable,Default_All_coef,Default_All_se,Default_All_p,Err_NoR1_coef,Err_NoR1_se,Err_NoR1_p,Z_NoR1_coef,Z_NoR1_se,Z_NoR1_p" _n

foreach v of local allvars {
    local line `""`v'""'
    foreach m in def_m2 err_noR1 z_noR1 {
        qui estimates restore `m'
        local b  = _b[`v']
        local se = _se[`v']
        local p  = 2 * normal(-abs(`b' / `se'))
        local line `"`line',`: di %7.4f `b'',`: di %7.4f `se'',`: di %6.4f `p''"'
    }
    file write fh `"`line'"' _n
}

local nline `""N_obs""'
foreach m in def_m2 err_noR1 z_noR1 {
    qui estimates restore `m'
    local nline `"`nline',`=e(N)',,"'
}
file write fh `"`nline'"' _n
file close fh

display _newline "04_regressions.do completed successfully."
