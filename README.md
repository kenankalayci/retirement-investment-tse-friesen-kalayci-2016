# Replication Package: Complexity and Asset Legitimacy in Retirement Investment

This repository contains disclosure-controlled data, analysis code (Stata and open-source Python), automated verification suite, and experimental materials to replicate:

> Tse, Alan, Lana Friesen, and Kenan Kalaycı (2016). "Complexity and asset legitimacy in retirement investment." *Journal of Behavioral and Experimental Economics*, 60, 35–48.  
> DOI: [https://doi.org/10.1016/j.socec.2015.12.001](https://doi.org/10.1016/j.socec.2015.12.001)

```bibtex
@article{tse2016complexity,
  title   = {Complexity and asset legitimacy in retirement investment},
  author  = {Tse, Alan and Friesen, Lana and Kalayc{\i}, Kenan},
  journal = {Journal of Behavioral and Experimental Economics},
  volume  = {60},
  pages   = {35--48},
  year    = {2016},
  doi     = {10.1016/j.socec.2015.12.001}
}
```

---

## Overview

Using a computerized laboratory experiment at the University of Queensland (120 student participants across 4 treatments + 71 worker participants across 2 complex treatments, each making 6 independent retirement investment decisions; `N = 1,146` subject–round observations), the paper examines how **fee structure complexity** and **asset legitimacy** (earned via a real-effort encryption task vs. unearned "house" money) affect fee-minimization errors, reliance on the dominated default option, and portfolio risk choice.

---

## Prominent Replication Note: Table 6 Worker Financial Literacy Coding

> **Important Substantive Audit Finding (Table 6 — Workers vs. Students):**  
> All 19 worker participants in **Session 8** (subjects 173–191, Complex-Earned) have missing responses (`.`) for the three pre-experiment financial literacy questions (`financial_e1`–`financial_e3`). In the original Stata analysis, evaluating `finq_numerrors > 0` without excluding missing values coded all 19 missing observations as `1` (error).
>
> | Worker Financial Literacy Error (Table 6) | Published Coding (`finq_errorI`) | Complete Cases (`finq_errorI_nonmissing`) |
> |---|---:|---:|
> | Workers mean (SD) | 0.44 (0.50) | 0.23 (0.43) |
> | Workers N | 71 | 52 |
> | Complex students mean (SD), N = 60 | 0.17 (0.38) | 0.17 (0.38) |
> | Wilcoxon rank-sum p-value | `0.0009` (`p < 0.05`) | `0.3966` (not significant) |
>
> - **Inference impact:** Excluding missing Session 8 responses eliminates the statistically significant difference in financial literacy errors between workers and students in Table 6. Note also that the complete-case estimate (`N = 52`) warrants caution because an entire worker session (one of two Complex-Earned worker sessions) is missing.
> - **No impact on Table 5:** All 120 student participants have complete financial literacy records, so all Table 5 regression estimates are completely unaffected.
> - Both `finq_errorI` (reproducing published Table 6) and `finq_errorI_nonmissing` (complete-case check) are exported in `output/tables/table6_students_vs_workers.csv`.

---

## Repository Structure

```text
retirement-investment-tse-friesen-kalayci-2016/
├── CITATION.cff                       # Citation metadata and preferred article citation
├── README.md                          # Documentation, citation, instructions, and replication notes
├── LICENSE                            # Dual license: MIT (code) + CC-BY-4.0 (data & materials)
├── master.do                          # Single entry-point Stata replication script
├── data/
│   ├── CODEBOOK.md                    # Variable dictionary (raw and processed datasets)
│   ├── raw/
│   │   ├── experiment_raw.dta         # Disclosure-controlled base dataset (Stata 13+ format)
│   │   ├── table6_age_summary.csv    # Aggregate inputs for the Table 6 age comparison
│   │   └── experiment_raw.csv         # Non-proprietary CSV mirror of experiment_raw.dta
│   └── processed/
│       ├── analysis_data.dta          # Created by code/01_clean_data.do
│       └── analysis_data.csv          # Created by code/01_clean_data.do
├── code/
│   ├── 01_clean_data.do               # Constructs all analysis variables from experiment_raw.dta
│   ├── 02_tables_summary.do           # Reproduces Tables 1, 2, 3, 4, 6, 7, 8 & sample statistics
│   ├── 03_nonparametric_tests.do      # Reproduces all Wilcoxon rank-sum & signed-rank tests
│   ├── 04_regressions.do              # Reproduces Table 5 (RE Probit) & Sec. 3.4 robustness checks
│   ├── 05_figures.do                  # Reproduces Figures 2–5 and intended Figure 6 (PNG & PDF)
│   └── python/
│       ├── replicate_tables_figures.py # Open-source Python companion (Tables 1–8 & Figures 2–6)
│       ├── expected_layout.json      # Expected columns, rows and Table 5 blanks
│       ├── verify_replication.py       # Automated consistency, cross-language & hygiene checks
│       └── requirements.txt            # Python package requirements
├── output/
│   ├── tables/                        # Stata-generated CSV tables (local .log files gitignored)
│   ├── figures/                       # Stata-generated PNG and PDF figures
│   └── python/                        # Python-generated CSV tables and PNG/PDF figures
└── experimental_materials/
    ├── instructions/                  # Experimental instructions (PDF) for all treatments
    ├── ztree/                         # z-Tree program (.ztt) and questionnaire (.ztq) files
    └── fee_parameters/
        └── opportunity_costs_by_round.csv  # Compounded opportunity costs (AUD) by round & option
```

---

## Data Availability, Privacy & Disclosure Control

- **Primary data:** Collected in laboratory sessions at the University of Queensland's Experimental Economics Laboratory using z-Tree (Fischbacher, 2007) and ORSEE (Greiner, 2015).
- **Disclosure control applied for public release:**
  - Records use integer participant IDs (`subject` = `1`–`191`). Raw z-Tree session payment sheets and `.sbj` files are excluded.
  - All three open-ended free-text comment fields (`general_comments`, `general_comments1`, `general_comments2`) and the unused `household` field were **removed** prior to public release.
  - Fine-grained categorical demographic variables (`birth`, `length`, `accom`, `degree`, `industry`, and `occup`) were **coarsened** to the minimum granularity required to reproduce every table, regression, and in-text statistic (including Section 4.1 industry and occupation shares), eliminating single-observation categories.
  - Exact student ages enter the Table 5 regressions. Worker ages are suppressed in both raw and processed records. Among 71 workers, 35 have unique combinations of gender, birth region, education, industry and occupation. Including exact age would raise that count to 67. Other fields can also distinguish individuals. These counts describe this sample and do not establish anonymity.
- **Table 6 age comparison.** Both pipelines calculate the worker mean, sample standard deviation and two-sided Wilcoxon p-value from [aggregate inputs](data/raw/table6_age_summary.csv). The [codebook](data/CODEBOOK.md#table-6-age-aggregates) describes the calculation. Reconstructing the pooled ranks from individual records requires the private data.
- **Availability and reuse.** This repository provides disclosure-controlled records, analysis code and experimental materials under the terms in [LICENSE](LICENSE). The original participant records and payment files are excluded. Please cite the [article](https://doi.org/10.1016/j.socec.2015.12.001) and identify the commit used for your analysis. See [CITATION.cff](CITATION.cff) for citation metadata.

---

## Fee tables, presentation order and scoring

The [trial data](data/raw/experiment_raw.csv) contain one row per participant (`subject`) and round (`period`). All 191 participants saw the six fee tables for their treatment in the same order. Table identity and practice therefore vary together. Differences in accuracy across rounds cannot isolate problem difficulty from learning.

Participants could choose any account (X, Y or Z) according to their risk preferences. The objectively correct decision was to select the lowest-fee company for that account. The same company minimized fees for all three accounts in a given round. Both deliberate defaults and timeouts count as errors.

| Round | Lowest-fee company on screen | Simple students (correct / 60) | Complex students (correct / 60) | Complex workers (correct / 71) |
|---|---:|---:|---:|---:|
| 1 | 3 | 34 | 15 | 13 |
| 2 | 1 | 44 | 22 | 24 |
| 3 | 2 | 48 | 24 | 33 |
| 4 | 3 | 51 | 42 | 41 |
| 5 | 1 | 46 | 45 | 51 |
| 6 | 2 | 51 | 48 | 47 |

Counts pool earned and unearned money within each column. To calculate accuracy separately by treatment, group by `treatmenttype` and `period` and take the proportion with `error == 0`. The [codebook](data/CODEBOOK.md) explains treatment codes and the distinction between displayed company numbers and internal fee ranks.

The [z-Tree programs](experimental_materials/ztree/) contain the fee parameters and display logic. The [opportunity cost file](experimental_materials/fee_parameters/opportunity_costs_by_round.csv) reports compounded losses and uses internal company numbers in fee order. Use the table above for the correct on-screen choices.

The [Complex–Unearned instructions](experimental_materials/instructions/instructions_complex_unearned.pdf) show the worker exchange rate of `$E7,000` per Australian dollar. Students received one Australian dollar per `$E10,000`. The trial field `conversion` records the applicable rate.

---

## Software Requirements & Instructions to Replicate

### Option A: Stata (Primary Replication)
- **Requirements:** Base Stata 13 or later (verified on **Stata 19.0 SE**, macOS). **No user-written Stata packages are required.**
- **Runtime:** ~5 seconds.
- **How to run:** Set your Stata working directory to the root of this repository and execute:
  ```stata
  do master.do
  ```
  Or from a terminal:
  ```bash
  stata-se -b do master.do
  ```
  This regenerates `data/processed/analysis_data.{dta,csv}`, all CSV tables in `output/tables/`, all PNG/PDF figures in `output/figures/`, and a local execution log (`output/tables/master_replication.log`, excluded from Git via `.gitignore` so local filesystem paths are not committed).

### Option B: Python (Open-Source Companion — no Stata license required)
- **Requirements:** Python 3.10+ with `numpy`, `pandas`, `scipy`, and `matplotlib` (see `code/python/requirements.txt`; verified on Python 3 with `pandas 2.3.3`, `scipy 1.13.1`, `matplotlib 3.9.4`).
- **Runtime:** ~5 seconds.
- **How to run:**
  ```bash
  pip install -r code/python/requirements.txt
  python3 code/python/replicate_tables_figures.py
  ```
  The script reads `data/raw/experiment_raw.csv` and `data/raw/table6_age_summary.csv`, reproduces Tables 1–4 and 6–8 identically (`max_abs_diff = 0.0000`), estimates Table 5 via 24-point Gauss–Hermite quadrature random-effects probit with subject-clustered sandwich standard errors and explicit optimizer convergence checks (`max_abs_diff <= 0.0001` vs. Stata `xtprobit`, including `N_obs`, `N_subjects`, and `Log_pseudolikelihood`), and generates Figures 2–6 into `output/python/`.

### Option C: Automated Verification Suite
After running both Stata and Python, run:
```bash
python3 code/python/verify_replication.py
```
The verifier checks table and figure presence, expected columns and row identifiers, missing cells, and numerical agreement across languages (tolerance 0.0002 for Table 5 and 0.000001 elsewhere). It checks the identities and z/p consistency of all 80 tests, six round-specific benchmarks, and selected table values. It also checks age suppression, excluded columns and common local path patterns. These checks cannot certify anonymity or permission to release the data. Figures are checked for presence only.

---

## Mapping of Paper Exhibits to Code & Outputs

Both pipelines produce Tables 1–8, Figures 2–5 and the reconstructed Figure 6. Stata also produces the supplementary nonparametric tests and robustness regressions.

| Paper Exhibit | Script | Output File(s) |
|---|---|---|
| **Sample stats, quiz, encryption, earnings** (Secs. 2.1, 2.2, 3.1, 4.1; Fns. 9, 13) | `code/02_tables_summary.do` | Console / local `master_replication.log` |
| **Table 1** (Aggregate error rates) | `code/02_tables_summary.do` | `output/tables/table1_aggregate_error_rates.csv` |
| **Table 2** (Error rates by treatment) | `code/02_tables_summary.do` | `output/tables/table2_error_rates_by_treatment.csv` |
| **Table 3** (Average account choices) | `code/02_tables_summary.do` | `output/tables/table3_average_account_choices.csv` |
| **Table 4** (Account choices by treatment) | `code/02_tables_summary.do` | `output/tables/table4_account_choices_by_treatment.csv` |
| **Table 5** (Random-effects probit regressions) | `code/04_regressions.do` | `output/tables/table5_probit_regressions.csv` |
| **Sec. 3.4 robustness** (Default RE probit; excluding Round 1) | `code/04_regressions.do` | `output/tables/robustness_regressions.csv` |
| **Table 6** (Students vs. workers demographics) | `code/02_tables_summary.do` | `output/tables/table6_students_vs_workers.csv` |
| **Table 7** (Aggregate error rates of workers) | `code/02_tables_summary.do` | `output/tables/table7_worker_error_rates.csv` |
| **Table 8** (Average account choices of workers) | `code/02_tables_summary.do` | `output/tables/table8_worker_account_choices.csv` |
| **All Wilcoxon rank-sum & signed-rank tests** (Secs. 3.2, 3.3, 4.2; Fns. 5, 10, 14) | `code/03_nonparametric_tests.do` | `output/tables/nonparametric_tests_summary.csv` |
| **Figure 1** (Screenshot of investment task) | Experimental interface | See `experimental_materials/instructions/` |
| **Figure 2** (Error rate: Simple vs. Complex) | `code/05_figures.do` | `output/figures/Figure2_error_rate_simple_vs_complex.{png,pdf}` |
| **Figure 3** (Default choices: Simple vs. Complex) | `code/05_figures.do` | `output/figures/Figure3_default_choice_simple_vs_complex.{png,pdf}` |
| **Figure 4** (Error rates: Unearned vs. Earned) | `code/05_figures.do` | `output/figures/Figure4_error_rate_unearned_vs_earned.{png,pdf}` |
| **Figure 5** (Account Z: Unearned vs. Earned) | `code/05_figures.do` | `output/figures/Figure5_accountZ_unearned_vs_earned.{png,pdf}` |
| **Reconstructed Figure 6** (Account Z: Simple-Unearned vs. Simple-Earned; see note below) | `code/05_figures.do` | `output/figures/Figure6_intended_accountZ_simple_only.{png,pdf}` |

---

## Additional Replication Notes

1. **Published Figure 6 typesetting discrepancy (p. 42):** On p. 42 of the published article, the text states *"Fig. 6 shows Account Z choices in Simple only, and reveals a similar pattern to Fig. 5,"* while the typeset image printed as Fig. 6 is the Appendix instruction screenshot (*Investment choice in Complex*). This package reconstructs the intended bar chart (`Figure6_intended_accountZ_simple_only.{png,pdf}`) matching the round-by-round figures discussed in Section 3.3 (e.g., Round 6: 71% Simple-Earned vs. 44% Simple-Unearned, `p = 0.04`).
2. **Table 6 — Standard deviations & expat rows:** The Table 6 footnote states "Standard errors in parentheses," whereas the values printed are **standard deviations**. Rows `Live long` (`liveausLONG`) and `Live short` (`liveausSHORT`) are computed conditional on non-Australian-born participants (`australian == 0`; `N = 33` complex students, `N = 36` workers).
3. **Pooled vs. subject-average Wilcoxon tests:** All primary Section 3.2 and 3.3 comparisons use subject-level averages (`N = 120` or `60`), while four secondary tests reported in the published text correspond to pooled observation-level Wilcoxon rank-sum tests: Footnote 5 (earnings: `p = 0.0001` Complex, `p = 0.0457` Earned), Section 3.3 p. 41 (Account Y: `p = 0.0787`), Section 4.2 p. 44 (Workers vs. Students overall error: `p = 0.1327`), and Section 4.2 p. 44 (Workers Earned vs. Unearned: `p = 0.1770`, `0.5825`, `0.4872`). Script `code/03_nonparametric_tests.do` exports **both** pooled and subject-average versions for all four comparisons.
4. **Minor rounding/transcription notes:**
   - **Table 2 & Table 7:** Complex-Unearned students "No error" is `56.67%` (printed as `56%`).
   - **Table 5:** Exact estimates match the authors' 2015 Stata estimation log to 7 significant digits; three printed cells differ by `0.01` due to manual rounding (`male` in Error Model 2: `0.0026` printed `0.01`; `1/Round` in Account Z Model 1: `-0.8347` printed `-0.84`; `Higher ed.` in Account Z Model 2: `-0.0019` printed `-0.01`).
   - **Table 6 (p. 44).** The worker age sample standard deviation is 7.0947596 years, which rounds to 7.09. The printed table reports 7.10. The age comparison has p < 0.0001, displayed as 0.0000 at four decimal places.
   - **Section 2.1 (p. 37):** Minimum student take-home earnings across rounds is `$28.326` (printed `$28.32`).

---

## License

- **Code** (`master.do`, `code/`): [MIT License](LICENSE).
- **Data and Experimental Materials** (`data/`, `experimental_materials/`): [Creative Commons Attribution 4.0 International (CC-BY-4.0)](LICENSE).
