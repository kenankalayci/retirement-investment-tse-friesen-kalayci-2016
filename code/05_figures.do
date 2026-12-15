********************************************************************************
* Project:  Complexity and Asset Legitimacy in Retirement Investment (JBEE 2016)
* File:     code/05_figures.do
* Purpose:  Reproduce Figures 2, 3, 4, and 5 from the published paper, plus the
*           intended Figure 6 (Simple-Unearned vs. Simple-Earned Account Z
*           choices discussed on p. 42) in both PNG and PDF formats.
* Input:    data/processed/analysis_data.dta
* Outputs:  output/figures/Figure2_error_rate_simple_vs_complex.{png,pdf}
*           output/figures/Figure3_default_choice_simple_vs_complex.{png,pdf}
*           output/figures/Figure4_error_rate_unearned_vs_earned.{png,pdf}
*           output/figures/Figure5_accountZ_unearned_vs_earned.{png,pdf}
*           output/figures/Figure6_intended_accountZ_simple_only.{png,pdf}
********************************************************************************

clear all
set more off

use "data/processed/analysis_data.dta", clear
keep if subjecttype == 1

local ylbl100 `"0 "0%" .1 "10%" .2 "20%" .3 "30%" .4 "40%" .5 "50%" .6 "60%" .7 "70%" .8 "80%" .9 "90%" 1 "100%""'
local ylbl80  `"0 "0%" .1 "10%" .2 "20%" .3 "30%" .4 "40%" .5 "50%" .6 "60%" .7 "70%" .8 "80%""'

* Figure 2: Average error rate - Simple versus Complex treatments
graph bar (mean) erroris1, over(complex) over(round) ///
    bar(1, bfcolor(ltblue) blcolor(blue)) ///
    bar(2, bfcolor(dkorange) blcolor(red)) ///
    subtitle("") ylabel(`ylbl100', angle(0)) ///
    ytitle("Average error rate", size(medlarge)) ///
    b1title("Rounds", size(medlarge)) ///
    asyvars bargap(15) blabel(bar, format(%4.2f)) ///
    graphregion(color(white))
graph export "output/figures/Figure2_error_rate_simple_vs_complex.png", replace width(1400)
graph export "output/figures/Figure2_error_rate_simple_vs_complex.pdf", replace

* Figure 3: Average default option choices - Simple versus Complex treatments
graph bar (mean) default_choice, over(complex) over(round) ///
    bar(1, bfcolor(ltblue) blcolor(blue)) ///
    bar(2, bfcolor(dkorange) blcolor(red)) ///
    subtitle("") ylabel(`ylbl100', angle(0)) ///
    ytitle("Average default option choice", size(medlarge)) ///
    b1title("Rounds", size(medlarge)) ///
    asyvars bargap(15) blabel(bar, format(%4.2f)) ///
    graphregion(color(white))
graph export "output/figures/Figure3_default_choice_simple_vs_complex.png", replace width(1400)
graph export "output/figures/Figure3_default_choice_simple_vs_complex.pdf", replace

* Figure 4: Average error rates - Unearned Money versus Earned Money treatments
graph bar (mean) erroris1, over(earnedmoney) over(round) ///
    bar(1, bfcolor(ltblue) blcolor(blue)) ///
    bar(2, bfcolor(dkorange) blcolor(red)) ///
    subtitle("") ylabel(`ylbl80', angle(0)) ///
    ytitle("Average error rate", size(medlarge)) ///
    b1title("Rounds", size(medlarge)) ///
    asyvars bargap(15) blabel(bar, format(%4.2f)) ///
    graphregion(color(white))
graph export "output/figures/Figure4_error_rate_unearned_vs_earned.png", replace width(1400)
graph export "output/figures/Figure4_error_rate_unearned_vs_earned.pdf", replace

* Figure 5: Average Account Z choices - Unearned versus Earned Money treatments
graph bar (mean) Acc_ChoseZ, over(earnedmoney) over(round) ///
    bar(1, bfcolor(ltblue) blcolor(blue)) ///
    bar(2, bfcolor(dkorange) blcolor(red)) ///
    subtitle("") ylabel(`ylbl80', angle(0)) ///
    ytitle("Average choice of Account Z", size(medlarge)) ///
    b1title("Rounds", size(medlarge)) ///
    asyvars bargap(15) blabel(bar, format(%4.2f)) ///
    graphregion(color(white))
graph export "output/figures/Figure5_accountZ_unearned_vs_earned.png", replace width(1400)
graph export "output/figures/Figure5_accountZ_unearned_vs_earned.pdf", replace

* Intended Figure 6 (discussed on p. 42 of published paper):
* Average Account Z choices - Simple-Unearned versus Simple-Earned Money
graph bar (mean) Acc_ChoseZ if inlist(treatmenttype, 1, 2), over(treatmenttype) over(round) ///
    bar(1, bfcolor(ltblue) blcolor(blue)) ///
    bar(2, bfcolor(dkorange) blcolor(red)) ///
    subtitle("") ylabel(`ylbl80', angle(0)) ///
    ytitle("Average choice of Account Z", size(medlarge)) ///
    b1title("Rounds", size(medlarge)) ///
    asyvars bargap(15) blabel(bar, format(%4.2f)) ///
    graphregion(color(white))
graph export "output/figures/Figure6_intended_accountZ_simple_only.png", replace width(1400)
graph export "output/figures/Figure6_intended_accountZ_simple_only.pdf", replace

display _newline "05_figures.do completed successfully."
