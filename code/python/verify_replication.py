#!/usr/bin/env python3
"""
Automated Verification Suite for the Replication Package

Verifies:
  1. All expected Stata and Python outputs exist and are non-empty.
  2. Numerical cross-language agreement between Stata and Python across Tables 1-8
     (including Table 5 coefficients, SEs, p-values, N_obs, N_subjects, and
     Log_pseudolikelihood).
  3. Mathematical consistency between every exported z-statistic and p-value in
     output/tables/nonparametric_tests_summary.csv, plus exact checks on key
     reported tests.
  4. Key benchmark values matching the published JBEE (2016) article.
  5. Privacy and hygiene checks (no free-text comment columns, no local user
     paths in tracked files).

Usage:
    python3 code/python/verify_replication.py
"""

from pathlib import Path
import sys
import json
import re
import numpy as np
import pandas as pd
from scipy import stats
from fee_tables import check_fees


if not __debug__:
    raise RuntimeError("Run verification without Python optimization so assertions are active")

LAYOUT = json.loads(Path(__file__).with_name("expected_layout.json").read_text())
ROOT = Path(__file__).resolve().parents[2]
STATA_TABLES = ROOT / "output" / "tables"
STATA_FIGS = ROOT / "output" / "figures"
PY_TABLES = ROOT / "output" / "python" / "tables"
PY_FIGS = ROOT / "output" / "python" / "figures"


def check_files_exist() -> None:
    expected_tables = [
        "table1_aggregate_error_rates.csv",
        "table2_error_rates_by_treatment.csv",
        "table3_average_account_choices.csv",
        "table4_account_choices_by_treatment.csv",
        "table5_probit_regressions.csv",
        "table6_students_vs_workers.csv",
        "table7_worker_error_rates.csv",
        "table8_worker_account_choices.csv",
    ]
    for fn in expected_tables:
        for d in (STATA_TABLES, PY_TABLES):
            p = d / fn
            assert p.exists() and p.stat().st_size > 0, f"Missing or empty: {p}"

    for fn in ["nonparametric_tests_summary.csv", "robustness_regressions.csv"]:
        p = STATA_TABLES / fn
        assert p.exists() and p.stat().st_size > 0, f"Missing or empty: {p}"

    expected_figs = [
        "Figure2_error_rate_simple_vs_complex",
        "Figure3_default_choice_simple_vs_complex",
        "Figure4_error_rate_unearned_vs_earned",
        "Figure5_accountZ_unearned_vs_earned",
        "Figure6_intended_accountZ_simple_only",
    ]
    for stem in expected_figs:
        for ext in (".png", ".pdf"):
            for d in (STATA_FIGS, PY_FIGS):
                p = d / f"{stem}{ext}"
                assert p.exists() and p.stat().st_size > 0, f"Missing or empty figure: {p}"
    robust = pd.read_csv(STATA_TABLES / "robustness_regressions.csv")
    spec = LAYOUT["robustness_regressions.csv"]
    assert list(robust.columns) == spec["columns"] and robust.iloc[:, :1].values.tolist() == spec["keys"]
    print("[PASS] All expected Stata and Python table and figure files exist.")


def check_stata_vs_python() -> None:
    tables = [
        ("table1_aggregate_error_rates.csv", 1e-6),
        ("table2_error_rates_by_treatment.csv", 1e-6),
        ("table3_average_account_choices.csv", 1e-6),
        ("table4_account_choices_by_treatment.csv", 1e-6),
        ("table5_probit_regressions.csv", 2e-4),
        ("table6_students_vs_workers.csv", 1e-6),
        ("table7_worker_error_rates.csv", 1e-6),
        ("table8_worker_account_choices.csv", 1e-6),
    ]
    for fn, tol in tables:
        a, b = [pd.read_csv(d / fn, skipinitialspace=True) for d in (STATA_TABLES, PY_TABLES)]
        spec = LAYOUT[fn]
        for frame in (a, b):
            assert list(frame.columns) == spec["columns"], f"Unexpected columns in {fn}"
            assert frame.iloc[:, :1].values.tolist() == spec["keys"], f"Unexpected rows in {fn}"
            for _, row in frame.iterrows():
                expected = spec.get("blanks", {}).get(row.iloc[0], [])
                assert list(row.index[row.isna()]) == expected, f"Wrong missing cells in {fn}, {row.iloc[0]}"
        numeric = [c for c in a.columns[1:] if c != "Description"]
        x, y = [frame[numeric].apply(pd.to_numeric, errors="raise").to_numpy(float) for frame in (a, b)]
        assert not (np.isinf(x).any() or np.isinf(y).any()), f"Infinite values in {fn}"
        max_diff = float(np.nanmax(np.abs(x - y)))
        assert max_diff <= tol, f"Stata vs Python mismatch in {fn}: max_diff={max_diff} > {tol}"
        print(f"[PASS] Stata vs Python {fn:42s} (rows={len(a):2d}, max_diff={max_diff:.6f})")


def check_nonparametric_consistency() -> None:
    np_df = pd.read_csv(STATA_TABLES / "nonparametric_tests_summary.csv")
    spec = LAYOUT["nonparametric_tests_summary.csv"]
    assert len(np_df) == 80, f"Expected 80 nonparametric tests, found {len(np_df)}"
    assert list(np_df.columns) == spec["columns"], "Unexpected nonparametric test columns"
    assert np_df.iloc[:, :4].values.tolist() == spec["keys"], "Unexpected test identities or order"

    # Verify every row's p_value matches 2 * norm.sf(|Statistic_z|)
    for idx, row in np_df.iterrows():
        z = float(row["Statistic_z"])
        p = float(row["p_value"])
        assert np.isfinite(z) and 0 <= p <= 1, f"Invalid test at row {idx}"
        p_calc = float(2.0 * stats.norm.sf(abs(z)))
        assert abs(p_calc - p) < 0.00046, (
            f"z/p inconsistency at row {idx} ({row['Test_Description']}): "
            f"z={z}, exported p={p}, 2*Phi(-|z|)={p_calc:.4f}"
        )

    # Spot-check Footnote 5 R1-R6 Complex vs Simple z-statistics (regression test for r(z) bug)
    expected_fn5 = {
        "Earnings R1: Complex vs Simple": (3.135, 0.0017),
        "Earnings R2: Complex vs Simple": (3.303, 0.0010),
        "Earnings R3: Complex vs Simple": (3.529, 0.0004),
        "Earnings R4: Complex vs Simple": (0.816, 0.4145),
        "Earnings R5: Complex vs Simple": (0.684, 0.4941),
        "Earnings R6: Complex vs Simple": (3.540, 0.0004),
    }
    for desc, (exp_z, exp_p) in expected_fn5.items():
        match = np_df[np_df["Test_Description"] == desc]
        assert len(match) == 1, f"Missing expected test: {desc}"
        got_z = float(match["Statistic_z"].iloc[0])
        got_p = float(match["p_value"].iloc[0])
        assert abs(got_z - exp_z) < 0.002 and abs(got_p - exp_p) < 0.0005, (
            f"Mismatch for {desc}: got z={got_z}, p={got_p}; expected z={exp_z}, p={exp_p}"
        )
    print(f"[PASS] All {len(np_df)} nonparametric tests pass z/p mathematical consistency and benchmark checks.")


def check_published_benchmarks() -> None:
    t1 = pd.read_csv(STATA_TABLES / "table1_aggregate_error_rates.csv").set_index("Type_of_error")
    assert round(t1.loc["No error (lowest fee)", "All_treatments_pct"]) == 65
    assert round(t1.loc["No error (lowest fee)", "Complex_pct"]) == 54
    assert round(t1.loc["No error (lowest fee)", "Simple_pct"]) == 76

    t5 = pd.read_csv(STATA_TABLES / "table5_probit_regressions.csv").set_index("Variable")
    assert abs(float(t5.loc["trend", "Err_M1_coef"]) - 1.6718) < 0.001
    assert abs(float(t5.loc["simple", "Err_M1_coef"]) - (-0.8521)) < 0.001
    assert abs(float(t5.loc["housemoney", "Z_M2_coef"]) - (-0.4214)) < 0.001
    assert int(float(t5.loc["N_obs", "Err_M1_coef"])) == 720
    assert int(float(t5.loc["N_obs", "Z_M1_coef"])) == 621
    assert int(float(t5.loc["N_subjects", "Z_M1_coef"])) == 119

    t6 = pd.read_csv(STATA_TABLES / "table6_students_vs_workers.csv").set_index("Variable")
    assert abs(float(t6.loc["finq_errorI", "Workers_mean"]) - 0.44) < 0.01
    assert abs(float(t6.loc["finq_errorI_nonmissing", "Workers_mean"]) - 0.23) < 0.01
    assert t6.loc["age", ["Workers_mean", "Workers_sd", "Workers_N"]].tolist() == [29.92, 7.09, 71]
    assert t6.loc["age", "Wilcoxon_p"] < 0.0001
    print("[PASS] Key published JBEE (2016) benchmark values verified.")


def check_privacy_and_hygiene() -> None:
    for stem in ("raw/experiment_raw", "processed/analysis_data"):
        base = ROOT / "data" / stem
        frames = [pd.read_csv(base.with_suffix(".csv"), dtype={"timeokreturnsummaryok": str}),
                  pd.read_stata(base.with_suffix(".dta"), convert_categoricals=False)]
        if stem.startswith("processed/"):
            frames[0]["subjecttype"] = frames[0]["subjecttype"].map({"Students": 1, "Workers": 2})
        for frame in frames:
            assert not any(c.startswith("general_comments") or c == "household" for c in frame), stem
            workers = frame["subjecttype"] == 2
            assert workers.sum() == 426 and len(frame) == 1146, stem
            assert frame["age"].isna().equals(workers), f"Wrong age suppression in {stem}"
            assert frame.groupby("subject").size().tolist() == [6] * 191, stem
            session8 = frame["sessionid"] == "Session 8"
            assert session8.sum() == 114
            assert frame.loc[session8, "timeoksimplecaseok"].eq("-").all()
            assert frame.loc[session8, "timeokfinalscreenok"].notna().sum() == 19
        for col in ("subject", "subjecttype", "age", "timeoksimplecaseok", "timeokcomplexcaseok",
                    "timeokreturnsummaryok", "timeokfinalscreenok"):
            pd.testing.assert_series_equal(frames[0][col], frames[1][col], check_dtype=False)

    # Look for common local home-directory patterns without embedding personal identifiers.
    local_path = re.compile(rb"(?:/(?:Users|home)/|[A-Z]:[\\/]Users[\\/]|OneDrive[-])[^/\\\s]+", re.I)
    for path in ROOT.rglob("*"):
        if not path.is_file() or path.suffix == ".log" or set(path.parts) & {".git", "__pycache__", ".venv", "venv"}:
            continue
        assert not local_path.search(path.read_bytes()), f"Possible local path in {path.relative_to(ROOT)}"
    print("[PASS] Restricted columns, age suppression and common local path patterns checked.")
    print("These checks cannot establish anonymity or redistribution permissions.")


def main() -> int:
    check_files_exist()
    check_fees()
    check_stata_vs_python()
    check_nonparametric_consistency()
    check_published_benchmarks()
    check_privacy_and_hygiene()
    print("\nALL AUTOMATED VERIFICATION CHECKS PASSED.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
