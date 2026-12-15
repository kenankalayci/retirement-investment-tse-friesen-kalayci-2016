********************************************************************************
* Master Replication Script
*
* Paper:    Tse, Alan, Lana Friesen, and Kenan Kalayci (2016).
*           "Complexity and asset legitimacy in retirement investment."
*           Journal of Behavioral and Experimental Economics, 60, 35-48.
*           DOI: https://doi.org/10.1016/j.socec.2015.12.001
*
* Usage:    Set your working directory to the root of this replication package
*           and run:
*               do master.do
*
* Requirements: Base Stata (version 13 or later; verified on Stata 19.0 SE).
*               No user-written packages are required.
* Runtime:      ~5-10 seconds on a standard laptop.
********************************************************************************

clear all
set more off
version 13

* Ensure output directories exist
capture mkdir "data/processed"
capture mkdir "output"
capture mkdir "output/tables"
capture mkdir "output/figures"

capture log close
log using "output/tables/master_replication.log", text replace

display "======================================================================"
display "STARTING FULL REPLICATION: Tse, Friesen, and Kalayci (2016), JBEE"
display "Stata version: " c(stata_version) " | Date: " c(current_date)
display "======================================================================"

* Step 1: Clean raw de-identified data and construct all analysis variables
do "code/01_clean_data.do"

* Step 2: Summary statistics and Tables 1, 2, 3, 4, 6, 7, and 8
do "code/02_tables_summary.do"

* Step 3: Nonparametric tests (Sections 2.1, 3.2, 3.3, 4.2, and Footnotes)
do "code/03_nonparametric_tests.do"

* Step 4: Random-effects probit regressions (Table 5 & robustness checks)
do "code/04_regressions.do"

* Step 5: Figures 2-5 (and intended Figure 6 for Simple treatments)
do "code/05_figures.do"

display "======================================================================"
display "FULL REPLICATION COMPLETED SUCCESSFULLY."
display "Tables saved in:  output/tables/"
display "Figures saved in: output/figures/"
display "======================================================================"

log close
