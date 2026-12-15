# Data Codebook

This codebook describes the variables in `data/raw/experiment_raw.{dta,csv}` (89 disclosure-controlled base variables, `N = 1,146` observations) and the derived variables added in `data/processed/analysis_data.{dta,csv}` by `code/01_clean_data.do`.

## Panel Structure

- **Unit of observation:** Subject–round (`191` subjects × `6` rounds = `1,146` rows).
- **Students (`subjecttype == 1`):** `120` subjects (`subject` `1`–`120`), `720` observations across 4 treatments (`30` subjects per treatment).
- **Workers (`subjecttype == 2`):** `71` subjects (`subject` `121`–`191`), `426` observations across 2 complex treatments (`35` in Complex-Unearned, `36` in Complex-Earned).

---

## 1. Core Identifiers & Treatment Variables

| Variable | Dataset | Values / Description |
|---|---|---|
| `sessionid` | Raw & Processed | Experimental session label (`Session 1`–`Session 8`). |
| `subject` | Raw & Processed | Anonymous unique subject ID (`1`–`191`). |
| `period` / `round` | Raw (`period`) / Processed (`round`) | Investment round (`1`–`6`). |
| `subjecttype` | Raw & Processed | `1` = Students, `2` = Workers. |
| `treatmenttype` | Raw & Processed | `1` = Simple-Unearned (Students), `2` = Simple-Earned (Students), `3` = Complex-Unearned (Students), `4` = Complex-Earned (Students), `5` = Complex-Unearned (Workers), `6` = Complex-Earned (Workers). |
| `simple` | Processed | `1` = Simple fee treatment (`treatmenttype` 1–2), `0` = Complex (`3`–`6`). |
| `complex` | Processed | `1` = Complex fee treatment (`treatmenttype` 3–6), `0` = Simple (`1`–`2`). |
| `earnedmoney` | Processed | `1` = Earned endowment via encryption task (`2, 4, 6`), `0` = Unearned (`1, 3, 5`). |
| `housemoney` | Processed | `1` = Unearned/house money (`1, 3, 5`), `0` = Earned (`2, 4, 6`). |
| `worker` | Processed | `1` = Worker (`subjecttype == 2`), `0` = Student (`subjecttype == 1`). |
| `trend` | Processed | Nonlinear learning trend `1 / round` (used in Table 5). |

---

## 2. Investment Choice, Error, and Payoff Variables

| Variable | Dataset | Values / Description |
|---|---|---|
| `account` | Raw & Processed | Chosen account: `0` = Default (out of time / passive), `1` = Account X (defensive: 6.23%–7.31%), `2` = Account Y (balanced: 4.23%–9.81%), `3` = Account Z (high growth: 2.13%–14.51%), `4` = Default (active choice). |
| `company` | Raw & Processed | Displayed choice. `0` = timeout, `1`–`3` = company number on screen, `4` = explicitly selected default. The lowest-fee company in rounds 1–6 was respectively 3, 1, 2, 3, 1, 2. |
| `button` | Raw & Processed | On-screen response. 0 = timeout, 10 = explicit default. Buttons 1–3, 4–6 and 7–9 select displayed companies 1, 2 and 3 respectively, with X, Y, Z in order within each group. |
| `c_n_a` | Raw & Processed | Internal choice code. Within each group, codes follow account order X, Y, Z. Codes 1–3 denote the highest fee, 4–6 the middle fee and 7–9 the lowest fee. Code 0 denotes a timeout and 10 an explicit default. |
| `error` | Raw & Processed | Detailed error classification: `0` = No error (lowest fee), `1` = Second lowest fee, `2` = Highest fee, `3` = Default (active choice), `4` = Default (passive / out of time). |
| `err_cat` | Processed | 4-category error variable combining active & passive defaults (`0`–`3`, used in Tables 1, 2, 7). |
| `erroris1` | Processed | Binary decision error indicator (`1` if `error != 0`, `0` if lowest-fee company chosen). |
| `default_choice` | Processed | Binary default indicator (`1` if `account` is `0` or `4`, `0` otherwise). |
| `active` | Processed | `1` if active non-default choice (`account` in `{1, 2, 3}`), `0` if default (`0` or `4`). |
| `Acc_ChoseX`, `Acc_ChoseY`, `Acc_ChoseZ` | Processed | Binary indicator for choosing Account X, Y, or Z among active choices (`missing` when `active == 0`). |
| `return`, `return_take_home` | Raw & Processed | 30-year accumulated closing balance in experimental dollars (`$E`) and Australian dollars (`AUD`). |
| `total_fee`, `total_fee_take_home` | Raw & Processed | Total fees paid over 30 years in `$E` and `AUD`. |
| `oppcost`, `oppcost_take_home` | Raw & Processed | Opportunity cost (compounded closing-balance loss relative to lowest-fee option for chosen account type) in `$E` and `AUD`. |
| `return_perc` / `fee_perc` | Raw & Processed | Closing balance as a percentage of the best balance, and fees as a percentage of the lowest fees within the account. Defaults use X as the benchmark. |
| `oppcost_fee` / `oppcost_fee_take_home` | Raw & Processed | Excess fees relative to the cheapest option in the account, in experimental dollars and AUD. |
| `d_min_oppcost_fee` / `d_min_oppcost_fee_take_home` | Raw & Processed | Default fees minus fees of the most expensive X option, in experimental dollars and AUD. Zero for nondefaults. |
| `d_min_oppcost_return` / `d_min_oppcost_return_take_home` | Raw & Processed | Lowest X balance minus default balance, in experimental dollars and AUD. Zero for nondefaults. |
| `timeoksimplecaseok` / `timeokcomplexcaseok` | Raw & Processed | z-Tree OK timing fields for the Simple and Complex investment screens. A dash marks an unavailable screen. |
| `timeokreturnsummaryok` / `timeokfinalscreenok` | Raw & Processed | z-Tree OK timing fields for the return summary and final screen. The final field is numeric with missing values for unavailable observations. |
| `conversion` | Raw & Processed | Exchange rate (`10000` `$E/AUD` for students; `7000` `$E/AUD` for workers). |
| `return_default`, `return_x1`–`return_z3`, `total_fee_default`, `total_fee_x1`–`total_fee_z3` | Raw & Processed | Counterfactual 30-year closing balances and fees for all 10 available options in each round. For each account, suffixes 1, 2 and 3 denote highest, middle and lowest fees respectively. Displayed company numbers rotate across rounds. |

---

**Timing correction.** Session 8 omitted the Simple-screen column in its original export. This shifted four timing fields in the historical analysis file, including a closing balance in `timeokfinalscreenok`. The public files align all 114 affected records by screen name with the original export and mark the absent Simple screen with a dash. No reported analysis uses these fields. Do not interpret the raw OK values as elapsed decision times without checking the screen timer.

**Fee tables.** See the [fee guide](../experimental_materials/fee_parameters/README.md) for the mapping of identifiers, contribution amounts and displayed choices. The `oppcost` variables measure positive losses. The supplementary cost files express the same comparison as a signed difference.

## 3. Encryption Task, Comprehension Quiz, and Financial Literacy

| Variable | Dataset | Values / Description |
|---|---|---|
| `encoded` | Raw & Processed | Number of words encoded in the 10-minute real-effort encryption task (`Earned` treatments only; missing in `Unearned`). |
| `financial_a1`–`financial_a3` / `quiz_a1`–`quiz_a4` | Raw & Processed | Recorded response codes for the financial literacy and comprehension items. Zero indicates a correct answer. Positive values identify incorrect alternatives. Missing values indicate unavailable or inapplicable items. |
| `quiz_e1`–`quiz_e4` | Raw & Processed | Comprehension quiz error indicators (`1` = wrong, `0` = correct). `quiz_e1` (contribution fee) and `quiz_e3` (rebate definition) apply to Complex treatments only. |
| `quiz_NumError`, `quizerrI` | Processed | Count and binary indicator (`> 0`) of comprehension quiz errors. |
| `financial_e1`–`financial_e3` | Raw & Processed | Pre-experiment financial literacy error indicators (`1` = wrong, `0` = correct) for the 3 questions in the Appendix. Missing for Session 8 (19 workers, subjects 173–191). |
| `finq_numerrors` | Processed | Sum of `financial_e1 + financial_e2 + financial_e3` (`0`–`3`; missing for Session 8). |
| `finq_errorI` | Processed | Binary indicator (`finq_numerrors > 0`) as published in Table 6 (codes Session 8 missing values as `1`). |
| `finq_errorI_nonmissing` | Processed | Binary indicator (`finq_numerrors > 0`) restricted to non-missing observations (`missing` for Session 8). |

---

## 4. Disclosure-Controlled Demographics & Post-Experiment Survey

To reduce re-identification risk in the public release, open-ended free-text comments (`general_comments`, `general_comments1`, `general_comments2`) and `household` were removed, and fine-grained categorical demographics were coarsened to the minimum granularity required for exact replication.

| Variable | Dataset | Values / Description |
|---|---|---|
| `gender` / `male` | Raw / Processed | Gender (`Male`/`Female`) and binary indicator `male`. |
| `age` | Raw & Processed | Exact age in years for students. Worker ages are intentionally missing in all rounds. See the Table 6 aggregates below. |
| `birth` / `australian`, `asiaborn` | Raw / Processed | Coarsened region of birth (`Australia/New Zealand`, `Asia`, `Other`) and corresponding binary indicators. |
| `length` / `liveausLONG`, `liveausSHORT` | Raw / Processed | Coarsened years lived in Australia (`Less than 1 year`, `1 - 10 years`, `More than 10 years`) and binary indicators (Table 6 evaluates these among non-Australian-born subjects, `australian == 0`). |
| `accom` / `renting`, `athome`, `mort_own` | Raw / Processed | Coarsened accommodation status (`Renting`, `Living at home and paying no rent`, `Property owner (mortgage or outright)`) and binary indicators. |
| `educ` (`education`) / `highschool`, `diploma`, `undergraduate`, `postgraduate`, `highereducation` | Raw / Processed | Highest completed education level and corresponding indicators (`highereducation = 1` for diploma, undergraduate, or postgraduate). |
| `degree` / `economics` | Raw / Processed | Coarsened university degree field (`Business/Economics`, `Other`) and binary indicator `economics`. |
| `employ` / `student_employed` | Raw / Processed | Employment status and indicator for currently employed student (`subjecttype == 1` only). |
| `occup` | Raw & Processed | Coarsened occupation category (`Professional or Manager`, `Administrator or clerical`, `Student`, `Other`). |
| `industry` | Raw & Processed | Coarsened industry sector (`Research and scientific services`, `Education and training`, `Government agency`, `Other`). |
| `super_acc` / `super_accI` | Raw / Processed | Whether the participant holds a retirement savings (superannuation) account (`Yes`/`No`; `1`/`0`). |
| `personality`, `laziness`, `selfcontrol`, `num` (`number`), `confid`, `confid_rel`, `competitive` (`competitiveness`), `awareness`, `super_returns`, `personality_default`, `difficulty_e`, `difficulty_comment`, `fee_comment`, `strategy_comment` | Raw & Processed | Post-experiment Likert and categorical survey items (with derived binary indicators `diligent`, `competitive`, `financial_confidence`, `rel_confid`, `goodatnum`, `lazy`, `procrastinating`, `easy_exp`, `optimizer` in `analysis_data`). |

## Table 6 age aggregates

`data/raw/table6_age_summary.csv` contains one row calculated from the original ages of participants in Complex treatments, using one record per participant. The aggregate inputs cannot be independently reconstructed from the public records.

| Field | Definition |
|---|---|
| `n_students`, `n_workers` | 60 students and 71 workers |
| `worker_age_sum`, `worker_age_sumsq` | Sum of worker ages and sum of squared worker ages |
| `student_rank_sum` | Sum of student ranks after pooling ages, ranking from youngest to oldest and averaging ties |
| `tie_term` | Sum of `t³ − t` across pooled age groups of size `t` |

Let `s` and `w` be the sample sizes and `N = s + w`. The worker mean is `worker_age_sum / w`. Sample variance is `(worker_age_sumsq − w × mean²) / (w − 1)`.

The expected student rank sum is `s × (N + 1) / 2`. Its variance is `s × w × (N + 1 − tie_term / (N × (N − 1))) / 12`. Both programs standardize the observed rank sum and compute a two-sided normal p-value without continuity correction. Student age moments come from individual records.
