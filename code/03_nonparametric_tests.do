********************************************************************************
* Project:  Complexity and Asset Legitimacy in Retirement Investment (JBEE 2016)
* File:     code/03_nonparametric_tests.do
* Purpose:  Reproduce all Wilcoxon rank-sum (Mann-Whitney) and Wilcoxon
*           matched-pairs signed-rank tests reported in Sections 2.1, 3.2, 3.3,
*           4.2, and Footnotes 5, 10, and 14.
* Input:    data/processed/analysis_data.dta
* Outputs:  output/tables/nonparametric_tests_summary.csv
********************************************************************************

clear all
set more off

use "data/processed/analysis_data.dta", clear

file open fh using "output/tables/nonparametric_tests_summary.csv", write replace
file write fh "Paper_Location,Test_Description,Unit_of_Analysis,Test_Type,Statistic_z,p_value" _n

*===============================================================================
* 1. Footnote 5: Earnings Comparisons (Students)
*===============================================================================
display _newline "=== FOOTNOTE 5: EARNINGS TESTS (STUDENTS) ==="
preserve
keep if subjecttype == 1
* Pooled across 6 rounds (matches exact Footnote 5 p-values: <0.001 and 0.05)
qui ranksum return_take_home, by(complex)
local p = 2*normal(-abs(r(z)))
file write fh `""Footnote 5","Earnings: Complex vs Simple","Pooled (N=720)","Wilcoxon ranksum","' %6.3f (r(z)) "," %6.4f (`p') _n
display "Fn 5 (Pooled) Earnings Complex vs Simple: p=" %6.4f `p'

qui ranksum return_take_home, by(earnedmoney)
local p = 2*normal(-abs(r(z)))
file write fh `""Footnote 5","Earnings: Earned vs Unearned","Pooled (N=720)","Wilcoxon ranksum","' %6.3f (r(z)) "," %6.4f (`p') _n
display "Fn 5 (Pooled) Earnings Earned vs Unearned: p=" %6.4f `p'

forvalues r = 1/6 {
    qui ranksum return_take_home if round == `r', by(complex)
    local zc = r(z)
    local pc = 2*normal(-abs(`zc'))
    file write fh `""Footnote 5","Earnings R`r': Complex vs Simple","Round `r' (N=120)","Wilcoxon ranksum","' %6.3f (`zc') "," %6.4f (`pc') _n

    qui ranksum return_take_home if round == `r', by(earnedmoney)
    local ze = r(z)
    local pe = 2*normal(-abs(`ze'))
    if `r' == 6 {
        file write fh `""Footnote 5","Earnings R6: Earned vs Unearned","Round 6 (N=120)","Wilcoxon ranksum","' %6.3f (`ze') "," %6.4f (`pe') _n
    }
    display "Fn 5 R`r' | Complex vs Simple z=" %6.3f `zc' " p=" %6.4f `pc' " | Earned vs Unearned z=" %6.3f `ze' " p=" %6.4f `pe'
}

* Subject-average earnings check (robustness)
collapse (mean) avg_ret=return_take_home, by(subject complex earnedmoney)
qui ranksum avg_ret, by(complex)
local pc = 2*normal(-abs(r(z)))
file write fh `""Footnote 5 (check)","Earnings: Complex vs Simple","Subject avg (N=120)","Wilcoxon ranksum","' %6.3f (r(z)) "," %6.4f (`pc') _n
qui ranksum avg_ret, by(earnedmoney)
local pe = 2*normal(-abs(r(z)))
file write fh `""Footnote 5 (check)","Earnings: Earned vs Unearned","Subject avg (N=120)","Wilcoxon ranksum","' %6.3f (r(z)) "," %6.4f (`pe') _n
display "Fn 5 (Subject avg) Complex p=" %6.4f `pc' " | Earned p=" %6.4f `pe'
restore

*===============================================================================
* 2. Section 3.2: Effect of Complexity (Students)
*===============================================================================
display _newline "=== SECTION 3.2: COMPLEXITY TESTS (STUDENTS) ==="
preserve
keep if subjecttype == 1
collapse (mean) erroris1 default_choice Acc_ChoseZ, by(subject complex)
foreach v in erroris1 default_choice Acc_ChoseZ {
    qui ranksum `v', by(complex)
    local p = 2*normal(-abs(r(z)))
    file write fh `""Section 3.2","`v': Complex vs Simple","Subject avg","Wilcoxon ranksum","' %6.3f (r(z)) "," %6.4f (`p') _n
    display "Sec 3.2 Overall `v' (Complex vs Simple): z=" %6.3f r(z) " p=" %6.4f `p'
}
restore

preserve
keep if subjecttype == 1
forvalues r = 1/6 {
    qui ranksum erroris1 if round == `r', by(complex)
    local ze = r(z)
    local pe = 2*normal(-abs(`ze'))
    file write fh `""Section 3.2","Error R`r': Complex vs Simple","Round `r' (N=120)","Wilcoxon ranksum","' %6.3f (`ze') "," %6.4f (`pe') _n

    qui ranksum default_choice if round == `r', by(complex)
    local zd = r(z)
    local pd = 2*normal(-abs(`zd'))
    file write fh `""Section 3.2","Default R`r': Complex vs Simple","Round `r' (N=120)","Wilcoxon ranksum","' %6.3f (`zd') "," %6.4f (`pd') _n

    qui ranksum Acc_ChoseZ if round == `r', by(complex)
    local zz = r(z)
    local pz = 2*normal(-abs(`zz'))
    file write fh `""Section 3.2","ChoseZ R`r': Complex vs Simple","Round `r' (active)","Wilcoxon ranksum","' %6.3f (`zz') "," %6.4f (`pz') _n

    display "Sec 3.2 R`r' Complex vs Simple | Error p=" %6.4f `pe' " | Default p=" %6.4f `pd' " | ChoseZ p=" %6.4f `pz'
}
restore

* Learning over time: Round 1 vs Round 6 (Wilcoxon matched-pairs signed-rank)
preserve
keep if subjecttype == 1 & inlist(round, 1, 6)
keep subject treatmenttype round erroris1 default_choice Acc_ChoseZ
reshape wide erroris1 default_choice Acc_ChoseZ, i(subject) j(round)

foreach v in erroris1 default_choice Acc_ChoseZ {
    qui signrank `v'1 = `v'6
    local p = 2*normal(-abs(r(z)))
    file write fh `""Section 3.2/3.3","`v' R1 vs R6: All Students","Paired subjects","Wilcoxon signrank","' %6.3f (r(z)) "," %6.4f (`p') _n
    display "R1 vs R6 All Students `v': z=" %6.3f r(z) " p=" %6.4f `p'
}

local tname1 "Simple-Unearned"
local tname2 "Simple-Earned"
local tname3 "Complex-Unearned"
local tname4 "Complex-Earned"
forvalues t = 1/4 {
    foreach v in erroris1 default_choice Acc_ChoseZ {
        qui signrank `v'1 = `v'6 if treatmenttype == `t'
        local p = 2*normal(-abs(r(z)))
        file write fh `""Section 3.2/3.3","`v' R1 vs R6: `tname`t''","Paired subjects","Wilcoxon signrank","' %6.3f (r(z)) "," %6.4f (`p') _n
        display "R1 vs R6 `tname`t'' `v': p=" %6.4f `p'
    }
}
restore

*===============================================================================
* 3. Section 3.3: Effect of Unearned vs. Earned Money (Students)
*===============================================================================
display _newline "=== SECTION 3.3: EARNED VS. UNEARNED TESTS (STUDENTS) ==="
preserve
keep if subjecttype == 1
collapse (mean) erroris1 default_choice Acc_ChoseZ Acc_ChoseY Acc_ChoseX, by(subject earnedmoney complex)
foreach v in erroris1 default_choice Acc_ChoseZ Acc_ChoseY Acc_ChoseX {
    qui ranksum `v', by(earnedmoney)
    local p = 2*normal(-abs(r(z)))
    file write fh `""Section 3.3","`v': Earned vs Unearned (All)","Subject avg","Wilcoxon ranksum","' %6.3f (r(z)) "," %6.4f (`p') _n
    display "Sec 3.3 All `v' (Subject avg): p=" %6.4f `p'
}
foreach v in erroris1 default_choice Acc_ChoseZ {
    qui ranksum `v' if complex == 0, by(earnedmoney)
    local ps = 2*normal(-abs(r(z)))
    file write fh `""Section 3.3","`v': Simple-Earned vs Simple-Unearned","Subject avg (N=60)","Wilcoxon ranksum","' %6.3f (r(z)) "," %6.4f (`ps') _n
    qui ranksum `v' if complex == 1, by(earnedmoney)
    local pc = 2*normal(-abs(r(z)))
    file write fh `""Section 3.3","`v': Complex-Earned vs Complex-Unearned","Subject avg (N=60)","Wilcoxon ranksum","' %6.3f (r(z)) "," %6.4f (`pc') _n
    display "Sec 3.3 `v' | Simple E vs U p=" %6.4f `ps' " | Complex E vs U p=" %6.4f `pc'
}
restore

* Pooled test for Account Y (matches p = 0.08 reported on p. 41 of published paper)
preserve
keep if subjecttype == 1 & active == 1
qui ranksum Acc_ChoseY, by(earnedmoney)
local p = 2*normal(-abs(r(z)))
file write fh `""Section 3.3 (p.41)","Acc_ChoseY: Earned vs Unearned","Pooled active (N=621)","Wilcoxon ranksum","' %6.3f (r(z)) "," %6.4f (`p') _n
display "Sec 3.3 Account Y (Pooled, matches p. 41): p=" %6.4f `p'
restore

* Round-by-round Earned vs Unearned (Footnote 10 & p. 42 Simple R6)
preserve
keep if subjecttype == 1
forvalues r = 1/6 {
    qui ranksum Acc_ChoseZ if round == `r', by(earnedmoney)
    local pa = 2*normal(-abs(r(z)))
    if `r' == 4 {
        file write fh `""Footnote 10","Acc_ChoseZ R4: Earned vs Unearned","Round 4 (active)","Wilcoxon ranksum","' %6.3f (r(z)) "," %6.4f (`pa') _n
    }
    qui ranksum Acc_ChoseZ if round == `r' & complex == 0, by(earnedmoney)
    local ps = 2*normal(-abs(r(z)))
    if `r' == 6 {
        file write fh `""Section 3.3 (p.42)","Acc_ChoseZ R6: Simple-Earned vs Simple-Unearned","Round 6 Simple (active)","Wilcoxon ranksum","' %6.3f (r(z)) "," %6.4f (`ps') _n
    }
    display "Sec 3.3 R`r' ChoseZ E vs U | All p=" %6.4f `pa' " | Simple p=" %6.4f `ps'
}
restore

*===============================================================================
* 4. Section 4.2: Workers vs. Students & Workers Earned vs. Unearned (Complex)
*===============================================================================
display _newline "=== SECTION 4.2: WORKER VS. STUDENT & WORKER E VS. U TESTS ==="
* Workers vs. Students (Complex only) - Both Pooled (matches text p. 44) and Subject-Avg
preserve
keep if complex == 1
foreach v in erroris1 default_choice Acc_ChoseZ {
    qui ranksum `v', by(subjecttype)
    local p = 2*normal(-abs(r(z)))
    file write fh `""Section 4.2","`v': Workers vs Students (Complex)","Pooled","Wilcoxon ranksum","' %6.3f (r(z)) "," %6.4f (`p') _n
    display "Sec 4.2 W vs S (Pooled) `v': p=" %6.4f `p'
}
forvalues r = 1/6 {
    qui ranksum erroris1 if round == `r', by(subjecttype)
    local p = 2*normal(-abs(r(z)))
    if `r' == 6 {
        file write fh `""Section 4.2 (p.44)","Error R6: Workers vs Students (Complex)","Round 6 (N=131)","Wilcoxon ranksum","' %6.3f (r(z)) "," %6.4f (`p') _n
    }
    display "Sec 4.2 R`r' Error W vs S: p=" %6.4f `p'
}
collapse (mean) erroris1 default_choice Acc_ChoseZ, by(subject subjecttype)
foreach v in erroris1 default_choice Acc_ChoseZ {
    qui ranksum `v', by(subjecttype)
    local p = 2*normal(-abs(r(z)))
    file write fh `""Section 4.2 (check)","`v': Workers vs Students (Complex)","Subject avg","Wilcoxon ranksum","' %6.3f (r(z)) "," %6.4f (`p') _n
    display "Sec 4.2 W vs S (Subject avg) `v': p=" %6.4f `p'
}
restore

* Workers Earned vs. Unearned - Pooled (matches p. 44: 0.18, 0.58, 0.49) and Subject-Avg
preserve
keep if subjecttype == 2
foreach v in erroris1 default_choice Acc_ChoseZ {
    qui ranksum `v', by(earnedmoney)
    local p = 2*normal(-abs(r(z)))
    file write fh `""Section 4.2 (p.44)","`v': Workers Earned vs Unearned","Pooled","Wilcoxon ranksum","' %6.3f (r(z)) "," %6.4f (`p') _n
    display "Sec 4.2 Workers E vs U (Pooled, matches p. 44) `v': p=" %6.4f `p'
}
* Footnote 14: Round 3 workers
qui ranksum erroris1 if round == 3, by(earnedmoney)
local pe3 = 2*normal(-abs(r(z)))
file write fh `""Footnote 14","Error R3: Workers Earned vs Unearned","Round 3 (N=71)","Wilcoxon ranksum","' %6.3f (r(z)) "," %6.4f (`pe3') _n
qui ranksum default_choice if round == 3, by(earnedmoney)
local pd3 = 2*normal(-abs(r(z)))
file write fh `""Footnote 14","Default R3: Workers Earned vs Unearned","Round 3 (N=71)","Wilcoxon ranksum","' %6.3f (r(z)) "," %6.4f (`pd3') _n
display "Fn 14 Workers R3 E vs U | Error p=" %6.4f `pe3' " | Default p=" %6.4f `pd3'

collapse (mean) erroris1 default_choice Acc_ChoseZ, by(subject earnedmoney)
foreach v in erroris1 default_choice Acc_ChoseZ {
    qui ranksum `v', by(earnedmoney)
    local p = 2*normal(-abs(r(z)))
    file write fh `""Section 4.2 (check)","`v': Workers Earned vs Unearned","Subject avg (N=71)","Wilcoxon ranksum","' %6.3f (r(z)) "," %6.4f (`p') _n
    display "Sec 4.2 Workers E vs U (Subject avg) `v': p=" %6.4f `p'
}
restore

* Worker R1 vs R6 signed-rank tests (p. 44)
preserve
keep if subjecttype == 2 & inlist(round, 1, 6)
keep subject earnedmoney round erroris1 default_choice Acc_ChoseZ
reshape wide erroris1 default_choice Acc_ChoseZ, i(subject) j(round)

qui signrank erroris11 = erroris16
local p = 2*normal(-abs(r(z)))
file write fh `""Section 4.2 (p.44)","Error R1 vs R6: All Workers","Paired subjects (N=71)","Wilcoxon signrank","' %6.3f (r(z)) "," %6.4f (`p') _n
display "Sec 4.2 Workers R1 vs R6 Error: p=" %6.4f `p'

qui signrank default_choice1 = default_choice6
local p = 2*normal(-abs(r(z)))
file write fh `""Section 4.2 (p.44)","Default R1 vs R6: All Workers","Paired subjects (N=71)","Wilcoxon signrank","' %6.3f (r(z)) "," %6.4f (`p') _n
display "Sec 4.2 Workers R1 vs R6 Default: p=" %6.4f `p'

qui signrank Acc_ChoseZ1 = Acc_ChoseZ6 if earnedmoney == 1
local p = 2*normal(-abs(r(z)))
file write fh `""Section 4.2 (p.44)","Acc_ChoseZ R1 vs R6: Complex-Earned Workers","Paired subjects","Wilcoxon signrank","' %6.3f (r(z)) "," %6.4f (`p') _n
display "Sec 4.2 Workers Complex-Earned R1 vs R6 ChoseZ: p=" %6.4f `p'

qui signrank Acc_ChoseZ1 = Acc_ChoseZ6 if earnedmoney == 0
local p = 2*normal(-abs(r(z)))
file write fh `""Section 4.2 (p.44)","Acc_ChoseZ R1 vs R6: Complex-Unearned Workers","Paired subjects","Wilcoxon signrank","' %6.3f (r(z)) "," %6.4f (`p') _n
display "Sec 4.2 Workers Complex-Unearned R1 vs R6 ChoseZ: p=" %6.4f `p'
restore

file close fh
display _newline "03_nonparametric_tests.do completed successfully."
