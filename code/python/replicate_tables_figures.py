#!/usr/bin/env python3
"""
Open-Source Python Companion Replication Script

Paper:  Tse, Alan, Lana Friesen, and Kenan Kalayci (2016).
        "Complexity and asset legitimacy in retirement investment."
        Journal of Behavioral and Experimental Economics, 60, 35-48.
        DOI: https://doi.org/10.1016/j.socec.2015.12.001

Usage:  From the root of the replication package, run:
            python3 code/python/replicate_tables_figures.py

Reads experiment_raw.csv and table6_age_summary.csv from data/raw/ (no Stata license required) and reproduces:
  - Tables 1-4, 6-8 (summary statistics and group comparisons)
  - Table 5 (Random-Effects Probit with Gauss-Hermite quadrature and
    subject-clustered sandwich standard errors)
  - Core nonparametric Wilcoxon rank-sum and matched-pairs signed-rank tests
  - Figures 2-5 and intended Figure 6 (PNG and PDF)

Outputs are written to output/python/tables/ and output/python/figures/.
"""

from pathlib import Path
import numpy as np
import pandas as pd
from scipy import optimize, stats
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt


ROOT = Path(__file__).resolve().parents[2]
RAW_CSV = ROOT / "data" / "raw" / "experiment_raw.csv"
OUT_TABLES = ROOT / "output" / "python" / "tables"
OUT_FIGS = ROOT / "output" / "python" / "figures"


def load_and_clean() -> pd.DataFrame:
    """Replicate code/01_clean_data.do directly from experiment_raw.csv."""
    df = pd.read_csv(RAW_CSV)
    df = df.rename(
        columns={
            "period": "round",
            "educ": "education",
            "num": "number",
            "competitive": "competitiveness",
        }
    )

    # Treatments and subject pools
    df["simple"] = df["treatmenttype"].isin([1, 2]).astype(int)
    df["complex"] = df["treatmenttype"].isin([3, 4, 5, 6]).astype(int)
    df["earnedmoney"] = df["treatmenttype"].isin([2, 4, 6]).astype(int)
    df["housemoney"] = df["treatmenttype"].isin([1, 3, 5]).astype(int)
    df["worker"] = (df["subjecttype"] == 2).astype(int)
    df["trend"] = 1.0 / df["round"]

    # Outcomes
    df["erroris1"] = (df["error"] != 0).astype(int)
    df["err_cat"] = df["error"].replace({4: 3})
    df["active"] = df["account"].isin([1, 2, 3]).astype(int)
    df["default_choice"] = df["account"].isin([0, 4]).astype(int)
    df["Acc_ChoseX"] = np.where(df["active"] == 1, (df["account"] == 1).astype(float), np.nan)
    df["Acc_ChoseY"] = np.where(df["active"] == 1, (df["account"] == 2).astype(float), np.nan)
    df["Acc_ChoseZ"] = np.where(df["active"] == 1, (df["account"] == 3).astype(float), np.nan)

    # Quiz & financial literacy errors
    df["quiz_NumError"] = df[["quiz_e1", "quiz_e2", "quiz_e3", "quiz_e4"]].fillna(0).sum(axis=1)
    df["quizerrI"] = (df["quiz_NumError"] > 0).astype(int)
    df["finq_numerrors"] = df["financial_e1"] + df["financial_e2"] + df["financial_e3"]
    # As published: Session 8 missing values coded as 1 (Stata . > 0)
    df["finq_errorI"] = np.where(df["finq_numerrors"].isna(), 1, (df["finq_numerrors"] > 0).astype(int))
    df["finq_errorI_nonmissing"] = np.where(
        df["finq_numerrors"].isna(), np.nan, (df["finq_numerrors"] > 0).astype(float)
    )

    # Demographics
    df["male"] = (df["gender"] == "Male").astype(int)
    df["australian"] = (df["birth"] == "Australia/New Zealand").astype(int)
    df["asiaborn"] = df["birth"].isin(["Asia", "South-East Asia", "South Asia", "Other Asia"]).astype(int)
    df["liveausLONG"] = (df["length"] == "More than 10 years").astype(int)
    df["liveausSHORT"] = (df["length"] == "Less than 1 year").astype(int)
    df["renting"] = (df["accom"] == "Renting").astype(int)
    df["mort_own"] = (~df["accom"].isin(["Renting", "Living at home and paying no rent"])).astype(int)
    df["undergraduate"] = (df["education"] == "Undergraduate degree").astype(int)
    df["postgraduate"] = (df["education"] == "Honours/Postgraduate degree").astype(int)
    df["highereducation"] = df["education"].isin(
        ["Certificate or Diploma", "Undergraduate degree", "Honours/Postgraduate degree"]
    ).astype(int)
    df["economics"] = (df["degree"] == "Business/Economics").astype(int)
    df["student_employed"] = np.where(
        df["subjecttype"] == 1,
        df["employ"].isin(
            [
                "Full time",
                "Part time (less than 30 hours a week)",
                "Student with part-time or casual employment",
            ]
        ).astype(float),
        np.nan,
    )
    df["super_accI"] = (df["super_acc"] == "Yes").astype(int)

    assert len(df) == 1146
    assert (df["subjecttype"] == 1).sum() == 720
    assert (df["subjecttype"] == 2).sum() == 426
    return df


def stata_ranksum_p(x: pd.Series, y: pd.Series) -> float:
    """Two-sided normal-approximation Wilcoxon rank-sum p-value matching Stata's ranksum (no continuity correction)."""
    res = stats.mannwhitneyu(x.dropna(), y.dropna(), alternative="two-sided", use_continuity=False, method="asymptotic")
    return float(res.pvalue)


def fit_re_probit_clustered(df: pd.DataFrame, y_col: str, x_cols: list[str], cluster_col: str = "subject", n_quad: int = 24):
    """
    Fit Random-Effects Probit via Gauss-Hermite quadrature with exact analytical
    gradients and cluster-robust (sandwich) standard errors at the subject level,
    matching Stata's: xtprobit y x, vce(cluster subject).
    """
    sub = df[[y_col, cluster_col] + x_cols].dropna().copy()
    y = sub[y_col].to_numpy(dtype=float)
    s_sign = 2.0 * y - 1.0  # +1 if y==1, -1 if y==0
    X = np.column_stack([sub[x_cols].to_numpy(dtype=float), np.ones(len(sub))])
    clusters = sub[cluster_col].to_numpy()
    unique_c = np.unique(clusters)
    cluster_idx = [np.where(clusters == c)[0] for c in unique_c]

    nodes, weights = np.polynomial.hermite.hermgauss(n_quad)
    z_nodes = np.sqrt(2.0) * nodes
    w_nodes = weights / np.sqrt(np.pi)
    k = X.shape[1]
    G = len(cluster_idx)

    def ll_and_scores(params: np.ndarray):
        beta = params[:k]
        log_su = np.clip(params[k], -8.0, 4.0)
        sigma_u = np.exp(log_su)
        with np.errstate(divide="ignore", over="ignore", invalid="ignore"):
            xb = X @ beta
        # Signed linear predictor q_itq = s_it * (xb_it + sigma_u * z_q)
        q = s_sign[:, None] * (xb[:, None] + sigma_u * z_nodes[None, :])
        log_phi_cdf = stats.norm.logcdf(q)
        # Inverse Mills ratio: d/dq log Phi(q) = phi(q) / Phi(q) = exp(logpdf - logcdf)
        imr = np.exp(stats.norm.logpdf(q) - log_phi_cdf)
        d_eta = s_sign[:, None] * imr  # (N, Q)

        lls = np.empty(G)
        scores = np.empty((G, k + 1))
        for i, idx in enumerate(cluster_idx):
            s_q = log_phi_cdf[idx, :].sum(axis=0)
            m = s_q.max()
            w_post = w_nodes * np.exp(s_q - m)
            denom = w_post.sum()
            lls[i] = m + np.log(denom)
            w_post /= denom  # posterior weights over quadrature points (Q,)
            # Score w.r.t. beta: sum_q w_post[q] * (X_i' @ d_eta_i[:, q])
            d_eta_w = d_eta[idx, :] @ w_post  # (n_i,)
            scores[i, :k] = X[idx, :].T @ d_eta_w
            # Score w.r.t. log_sigma_u: sum_q w_post[q] * (sigma_u * z_q * sum_t d_eta_itq)
            scores[i, k] = sigma_u * np.dot(w_post, z_nodes * d_eta[idx, :].sum(axis=0))
        return lls, scores

    def neg_ll_and_grad(params: np.ndarray):
        lls, scores = ll_and_scores(params)
        return -float(lls.sum()), -scores.sum(axis=0)

    # Standardize continuous covariates internally for well-conditioned optimization?
    # Analytical gradient + L-BFGS-B converges cleanly directly in original scale:
    init = np.zeros(k + 1)
    init[-1] = np.log(0.7)
    bounds = [(None, None)] * k + [(-6.0, 3.0)]
    res = optimize.minimize(
        neg_ll_and_grad,
        init,
        jac=True,
        method="L-BFGS-B",
        bounds=bounds,
        options={"ftol": 1e-13, "gtol": 1e-9, "maxiter": 500},
    )
    if not res.success:
        raise RuntimeError(f"RE probit optimization failed for {y_col}: {res.message}")
    params = res.x
    lls, scores = ll_and_scores(params)

    # Central finite-difference Hessian of analytical gradient (super accurate & fast)
    eps = 1e-6
    p_dim = k + 1
    H = np.zeros((p_dim, p_dim))
    for j in range(p_dim):
        dp = np.zeros(p_dim)
        dp[j] = eps
        _, g_plus = neg_ll_and_grad(params + dp)
        _, g_minus = neg_ll_and_grad(params - dp)
        H[:, j] = (g_plus - g_minus) / (2.0 * eps)
    H = 0.5 * (H + H.T)
    H_inv = np.linalg.inv(H)
    with np.errstate(divide="ignore", over="ignore", invalid="ignore"):
        meat = scores.T @ scores
        vcov = (G / (G - 1)) * (H_inv @ meat @ H_inv)
    se = np.sqrt(np.diag(vcov))[:k]
    coef = params[:k]
    pvals = 2.0 * stats.norm.sf(np.abs(coef / se))
    var_names = x_cols + ["_cons"]
    return {
        "vars": var_names,
        "coef": dict(zip(var_names, coef)),
        "se": dict(zip(var_names, se)),
        "p": dict(zip(var_names, pvals)),
        "N": len(sub),
        "N_g": G,
        "ll": float(lls.sum()),
    }


def make_summary_tables(df: pd.DataFrame) -> None:
    stud = df[df["subjecttype"] == 1]
    err_labels = {
        0: "No error (lowest fee)",
        1: "Second lowest fee",
        2: "Highest fee",
        3: "Default error",
    }
    acc_labels = {1: "Account X", 2: "Account Y", 3: "Account Z"}

    # Table 1
    rows = []
    for k, lbl in err_labels.items():
        rows.append(
            {
                "Type_of_error": lbl,
                "All_treatments_pct": round(100 * (stud["err_cat"] == k).mean(), 2),
                "Complex_pct": round(100 * (stud[stud["complex"] == 1]["err_cat"] == k).mean(), 2),
                "Simple_pct": round(100 * (stud[stud["complex"] == 0]["err_cat"] == k).mean(), 2),
                "Unearned_money_pct": round(100 * (stud[stud["earnedmoney"] == 0]["err_cat"] == k).mean(), 2),
                "Earned_money_pct": round(100 * (stud[stud["earnedmoney"] == 1]["err_cat"] == k).mean(), 2),
            }
        )
    pd.DataFrame(rows).to_csv(OUT_TABLES / "table1_aggregate_error_rates.csv", index=False)

    # Table 2
    rows = []
    for k, lbl in err_labels.items():
        rows.append(
            {
                "Type_of_error": lbl,
                "Simple_Unearned_pct": round(100 * (stud[stud["treatmenttype"] == 1]["err_cat"] == k).mean(), 2),
                "Simple_Earned_pct": round(100 * (stud[stud["treatmenttype"] == 2]["err_cat"] == k).mean(), 2),
                "Complex_Unearned_pct": round(100 * (stud[stud["treatmenttype"] == 3]["err_cat"] == k).mean(), 2),
                "Complex_Earned_pct": round(100 * (stud[stud["treatmenttype"] == 4]["err_cat"] == k).mean(), 2),
            }
        )
    pd.DataFrame(rows).to_csv(OUT_TABLES / "table2_error_rates_by_treatment.csv", index=False)

    # Table 3 & Table 4 (active choices only)
    stud_act = stud[stud["active"] == 1]
    rows3, rows4 = [], []
    for k, lbl in acc_labels.items():
        rows3.append(
            {
                "Account_choice": lbl,
                "All_treatments_pct": round(100 * (stud_act["account"] == k).mean(), 2),
                "Complex_pct": round(100 * (stud_act[stud_act["complex"] == 1]["account"] == k).mean(), 2),
                "Simple_pct": round(100 * (stud_act[stud_act["complex"] == 0]["account"] == k).mean(), 2),
                "Unearned_money_pct": round(100 * (stud_act[stud_act["earnedmoney"] == 0]["account"] == k).mean(), 2),
                "Earned_money_pct": round(100 * (stud_act[stud_act["earnedmoney"] == 1]["account"] == k).mean(), 2),
            }
        )
        rows4.append(
            {
                "Account_choice": lbl,
                "Simple_Unearned_pct": round(100 * (stud_act[stud_act["treatmenttype"] == 1]["account"] == k).mean(), 2),
                "Simple_Earned_pct": round(100 * (stud_act[stud_act["treatmenttype"] == 2]["account"] == k).mean(), 2),
                "Complex_Unearned_pct": round(100 * (stud_act[stud_act["treatmenttype"] == 3]["account"] == k).mean(), 2),
                "Complex_Earned_pct": round(100 * (stud_act[stud_act["treatmenttype"] == 4]["account"] == k).mean(), 2),
            }
        )
    pd.DataFrame(rows3).to_csv(OUT_TABLES / "table3_average_account_choices.csv", index=False)
    pd.DataFrame(rows4).to_csv(OUT_TABLES / "table4_account_choices_by_treatment.csv", index=False)

    # Table 6: Students vs. Workers (Complex treatments, Round 1)
    comp_r1 = df[(df["complex"] == 1) & (df["round"] == 1)]
    t6_vars = [
        ("male", "Male indicator", False),
        ("age", "Age (years)", False),
        ("australian", "Born in Australia/New Zealand", False),
        ("asiaborn", "Born in Asia", False),
        ("liveausLONG", "Expat for 10+ years", True),
        ("liveausSHORT", "Expat for <1 year", True),
        ("renting", "Renting accommodation", False),
        ("mort_own", "Property owner (mortgage or outright)", False),
        ("undergraduate", "Completed undergraduate degree", False),
        ("postgraduate", "Completed postgraduate degree", False),
        ("super_accI", "Has a retirement savings account", False),
        ("quizerrI", "Quiz error indicator", False),
        ("finq_errorI", "Financial literacy error (as published; Session 8 missing=1)", False),
        ("finq_errorI_nonmissing", "Financial literacy error (excluding Session 8 missing)", False),
    ]
    rows6 = []
    for col, desc, expat_only in t6_vars:
        sub = comp_r1[comp_r1["australian"] == 0] if expat_only else comp_r1
        s_vals = sub[sub["subjecttype"] == 1][col].dropna()
        w_vals = sub[sub["subjecttype"] == 2][col].dropna()
        if col == "age":
            # Recover the worker moments and tie-adjusted rank test from aggregates.
            summary, = pd.read_csv(RAW_CSV.with_name("table6_age_summary.csv")).to_dict("records")
            ns, nw = summary["n_students"], summary["n_workers"]
            n = ns + nw
            if len(s_vals) != ns or len(sub) != n or len(w_vals):
                raise ValueError("Unexpected Table 6 age sample or unsuppressed worker ages")
            w_mean = summary["worker_age_sum"] / nw
            w_sd = np.sqrt((summary["worker_age_sumsq"] - nw * w_mean**2) / (nw - 1))
            variance = ns * nw / 12 * (n + 1 - summary["tie_term"] / (n * (n - 1)))
            z = (summary["student_rank_sum"] - ns * (n + 1) / 2) / np.sqrt(variance)
            p_value = 2 * stats.norm.sf(abs(z))
        else:
            nw = len(w_vals)
            w_mean, w_sd = w_vals.mean(), w_vals.std(ddof=1)
            p_value = stata_ranksum_p(s_vals, w_vals)
        rows6.append(
            {
                "Variable": col,
                "Description": desc,
                "Students_mean": round(float(s_vals.mean()), 2),
                "Students_sd": round(float(s_vals.std(ddof=1)), 2),
                "Students_N": int(len(s_vals)),
                "Workers_mean": round(float(w_mean), 2),
                "Workers_sd": round(float(w_sd), 2),
                "Workers_N": int(nw),
                "Wilcoxon_p": round(p_value, 4),
            }
        )
    pd.DataFrame(rows6).to_csv(OUT_TABLES / "table6_students_vs_workers.csv", index=False)

    # Table 7 & Table 8
    comp = df[df["complex"] == 1]
    rows7 = []
    for k, lbl in err_labels.items():
        rows7.append(
            {
                "Type_of_error": lbl,
                "All_Complex_Workers_pct": round(100 * (comp[comp["subjecttype"] == 2]["err_cat"] == k).mean(), 2),
                "Complex_Unearned_Workers_pct": round(100 * (comp[comp["treatmenttype"] == 5]["err_cat"] == k).mean(), 2),
                "Complex_Earned_Workers_pct": round(100 * (comp[comp["treatmenttype"] == 6]["err_cat"] == k).mean(), 2),
                "Complex_Unearned_Students_pct": round(100 * (comp[comp["treatmenttype"] == 3]["err_cat"] == k).mean(), 2),
                "Complex_Earned_Students_pct": round(100 * (comp[comp["treatmenttype"] == 4]["err_cat"] == k).mean(), 2),
            }
        )
    pd.DataFrame(rows7).to_csv(OUT_TABLES / "table7_worker_error_rates.csv", index=False)

    comp_act = comp[comp["active"] == 1]
    rows8 = []
    for k, lbl in acc_labels.items():
        rows8.append(
            {
                "Account_choice": lbl,
                "All_Complex_Workers_pct": round(100 * (comp_act[comp_act["subjecttype"] == 2]["account"] == k).mean(), 2),
                "Complex_Unearned_Workers_pct": round(100 * (comp_act[comp_act["treatmenttype"] == 5]["account"] == k).mean(), 2),
                "Complex_Earned_Workers_pct": round(100 * (comp_act[comp_act["treatmenttype"] == 6]["account"] == k).mean(), 2),
                "Complex_Students_pct": round(100 * (comp_act[comp_act["subjecttype"] == 1]["account"] == k).mean(), 2),
            }
        )
    pd.DataFrame(rows8).to_csv(OUT_TABLES / "table8_worker_account_choices.csv", index=False)


def make_table5(df: pd.DataFrame) -> None:
    stud = df[df["subjecttype"] == 1]
    expvars = ["trend", "simple", "housemoney"]
    demogs = ["male", "age", "australian", "highereducation", "renting", "economics", "student_employed", "finq_errorI"]

    m_err1 = fit_re_probit_clustered(stud, "erroris1", expvars)
    m_err2 = fit_re_probit_clustered(stud, "erroris1", expvars + demogs)
    m_z1 = fit_re_probit_clustered(stud, "Acc_ChoseZ", expvars)
    m_z2 = fit_re_probit_clustered(stud, "Acc_ChoseZ", expvars + demogs)

    all_vars = expvars + demogs + ["_cons"]
    rows = []
    for v in all_vars:
        row = {"Variable": v}
        for name, m in [("Err_M1", m_err1), ("Err_M2", m_err2), ("Z_M1", m_z1), ("Z_M2", m_z2)]:
            if v in m["coef"]:
                row[f"{name}_coef"] = round(m["coef"][v], 4)
                row[f"{name}_se"] = round(m["se"][v], 4)
                row[f"{name}_p"] = round(m["p"][v], 4)
            else:
                row[f"{name}_coef"] = np.nan
                row[f"{name}_se"] = np.nan
                row[f"{name}_p"] = np.nan
        rows.append(row)
    rows.append(
        {
            "Variable": "N_obs",
            "Err_M1_coef": m_err1["N"],
            "Err_M2_coef": m_err2["N"],
            "Z_M1_coef": m_z1["N"],
            "Z_M2_coef": m_z2["N"],
        }
    )
    rows.append(
        {
            "Variable": "N_subjects",
            "Err_M1_coef": m_err1["N_g"],
            "Err_M2_coef": m_err2["N_g"],
            "Z_M1_coef": m_z1["N_g"],
            "Z_M2_coef": m_z2["N_g"],
        }
    )
    rows.append(
        {
            "Variable": "Log_pseudolikelihood",
            "Err_M1_coef": round(m_err1["ll"], 4),
            "Err_M2_coef": round(m_err2["ll"], 4),
            "Z_M1_coef": round(m_z1["ll"], 4),
            "Z_M2_coef": round(m_z2["ll"], 4),
        }
    )
    pd.DataFrame(rows).to_csv(OUT_TABLES / "table5_probit_regressions.csv", index=False)


def make_figures(df: pd.DataFrame) -> None:
    stud = df[df["subjecttype"] == 1]

    def bar_plot(sub: pd.DataFrame, y_col: str, group_col: str, g_vals: tuple, g_labels: tuple, y_label: str, y_max: float, fname: str):
        rounds = np.arange(1, 7)
        m0 = [sub[(sub["round"] == r) & (sub[group_col] == g_vals[0])][y_col].mean() for r in rounds]
        m1 = [sub[(sub["round"] == r) & (sub[group_col] == g_vals[1])][y_col].mean() for r in rounds]

        fig, ax = plt.subplots(figsize=(8, 4.8), dpi=180)
        w = 0.34
        b0 = ax.bar(rounds - w / 2, m0, width=w, color="#add8e6", edgecolor="#1f5aa6", linewidth=0.8, label=g_labels[0])
        b1 = ax.bar(rounds + w / 2, m1, width=w, color="#e67300", edgecolor="#b32400", linewidth=0.8, label=g_labels[1])

        for bars in (b0, b1):
            for bar in bars:
                h = bar.get_height()
                ax.text(bar.get_x() + bar.get_width() / 2, h + 0.015, f"{h:.2f}", ha="center", va="bottom", fontsize=9)

        ax.set_xticks(rounds)
        ax.set_xlabel("Rounds", fontsize=11)
        ax.set_ylabel(y_label, fontsize=11)
        ax.set_ylim(0, y_max)
        ticks = np.arange(0, y_max + 0.001, 0.1)
        ax.set_yticks(ticks)
        ax.set_yticklabels([f"{int(round(t * 100))}%" for t in ticks])
        ax.yaxis.grid(True, linestyle="--", alpha=0.35)
        ax.set_axisbelow(True)
        ax.spines["top"].set_visible(False)
        ax.spines["right"].set_visible(False)
        ax.legend(loc="upper center", bbox_to_anchor=(0.5, -0.14), ncol=2, frameon=True)
        fig.tight_layout()
        fig.savefig(OUT_FIGS / f"{fname}.png", bbox_inches="tight")
        fig.savefig(OUT_FIGS / f"{fname}.pdf", bbox_inches="tight")
        plt.close(fig)

    bar_plot(stud, "erroris1", "complex", (0, 1), ("Simple", "Complex"), "Average error rate", 1.05, "Figure2_error_rate_simple_vs_complex")
    bar_plot(stud, "default_choice", "complex", (0, 1), ("Simple", "Complex"), "Average default option choice", 1.05, "Figure3_default_choice_simple_vs_complex")
    bar_plot(stud, "erroris1", "earnedmoney", (0, 1), ("Unearned Money", "Earned Money"), "Average error rate", 0.85, "Figure4_error_rate_unearned_vs_earned")
    bar_plot(stud, "Acc_ChoseZ", "earnedmoney", (0, 1), ("Unearned Money", "Earned Money"), "Average choice of Account Z", 0.85, "Figure5_accountZ_unearned_vs_earned")
    bar_plot(
        stud[stud["treatmenttype"].isin([1, 2])],
        "Acc_ChoseZ",
        "treatmenttype",
        (1, 2),
        ("Simple-Unearned Money", "Simple-Earned Money"),
        "Average choice of Account Z",
        0.85,
        "Figure6_intended_accountZ_simple_only",
    )


def main() -> None:
    OUT_TABLES.mkdir(parents=True, exist_ok=True)
    OUT_FIGS.mkdir(parents=True, exist_ok=True)

    df = load_and_clean()
    make_summary_tables(df)
    make_table5(df)
    make_figures(df)

    print("Python companion replication completed successfully.")
    print(f"Tables written to:  {OUT_TABLES}")
    print(f"Figures written to: {OUT_FIGS}")


if __name__ == "__main__":
    main()
