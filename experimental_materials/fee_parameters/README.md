# Reconstructing the six investment decisions

[Displayed fees](displayed_fees.csv) contains 18 screens with nine options each. Select a fee format, annual contribution and round. Use the displayed company as the row and the account as the column, as in the [original Round 1 Complex screen](../round1_complex.png). The instruction PDFs contain worked examples.

| Trial data | Format | Annual contribution in experimental dollars |
|---|---|---:|
| Treatments 1 and 2 | Simple | 5,000 |
| Treatments 3–6 except subjects 184 and 187 | Complex | 5,000 |
| Subjects 184 and 187 in treatment 6 | Complex | 3,500 |

Join the [trial data](../../data/raw/experiment_raw.csv) on the format and amount above and on period = round. Each trial has nine alternatives and a separate default. The six rounds were presented in fixed order with a 150-second decision limit. The return ranges were 6.23–7.31% for X and the default, 4.23–9.81% for Y and 2.13–14.51% for Z.

## Inputs and scoring

The input fields come from the eight original z-Tree subject exports. The extraction used the display variables after the program rotated company positions. It retained one copy of each distinct configuration represented in the analysis sample. The private exports are excluded.

| CSV field | z-Tree display field | Interpretation |
|---|---|---|
| contribution_E | contribution | Annual amount invested |
| contribution_pct | cfee_scaler | Percentage points, so 34.39 means 34.39% |
| weekly_admin_E | temp_weekly_fee or temp_afee | Weekly administration fee in Simple or Complex |
| annual_rebate_E | temp_rfee | Annual rebate in Complex |
| default_weekly_admin_E | temp_afee_default | Single weekly default fee, repeated across the nine rows for convenience |

All monetary input fields are in experimental dollars. Blank percentages and rebates in Simple mean those components were absent. The final two columns are calculated for researchers. Participants computed the costs themselves.

- Simple annual net fee = 52 × weekly administration fee.
- Complex annual net fee = contribution × percentage / 100 + 52 × weekly administration fee − annual rebate.
- Default annual fee = 52 × default weekly administration fee.
- The lowest net fee within each account earns correct = 1. Account choice itself is a preference. Both forms of default count as incorrect.

[Problem accuracy](problem_accuracy.csv) reports exposure counts, correct counts and percentages by treatment, contribution and round. The 36 treatment-round combinations yield 42 rows because treatment 6 has two contribution amounts. Add the counts before computing a combined percentage.

## Opportunity costs

[Costs by group](opportunity_costs_by_group.csv) covers all four combinations of subject pool, format and contribution. Each value is the 30-year closing balance of the option minus the best closing balance for that account, divided by the exchange rate. The default is compared with the best X option. A negative number is a loss in AUD. The trial field oppcost_take_home uses the opposite sign.

[Costs by round](opportunity_costs_by_round.csv) retains the original wide layout for Complex students investing 5,000. Its company numbers refer to internal fee ranks, with 1 highest and 3 lowest. Displayed numbers rotate. Rounding of Simple weekly fees can change the AUD amounts by a cent. Worker conversion uses 7,000 experimental dollars per AUD instead of 10,000.

From the repository root, run `python3 code/python/fee_tables.py --write` to rebuild both cost files and the accuracy table from the public trials. Omit `--write` to check them. The program validates displayed inputs against all 30-year fee totals and checks each trial’s answer. Re-extracting the individual displayed fee components requires the original session exports.
