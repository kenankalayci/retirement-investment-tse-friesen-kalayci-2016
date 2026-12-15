"""Check participant-facing fees and derive costs and accuracy. Use --write to regenerate CSVs."""
import csv
from collections import defaultdict
from decimal import Decimal as D
from pathlib import Path
import argparse

ROOT = Path(__file__).resolve().parents[2]
FEES = ROOT / "experimental_materials" / "fee_parameters"


def calculate():
    screens = defaultdict(dict)
    with (FEES / "displayed_fees.csv").open() as f:
        for row in csv.DictReader(f):
            form, amount, r = row["format"], int(row["contribution_E"]), int(row["round"])
            company, account = int(row["displayed_company"]), row["account"]
            key = form, amount, r
            assert (company, account) not in screens[key]
            pct, rebate = row["contribution_pct"], row["annual_rebate_E"]
            assert bool(pct) == bool(rebate) == (form == "Complex")
            fee = 52 * D(row["weekly_admin_E"]) + amount * D(pct or 0) / 100 - D(rebate or 0)
            assert fee == D(row["annual_net_fee_E"]), row
            screens[key][company, account] = fee, D(row["default_weekly_admin_E"]), int(row["correct"])
    assert len(screens) == 18
    costs, accuracy = {}, defaultdict(list)
    seen = set()
    with (ROOT / "data/raw/experiment_raw.csv").open() as f:
        for t in csv.DictReader(f):
            subject, r, treatment = map(int, (t["subject"], t["period"], t["treatmenttype"]))
            assert (subject, r) not in seen
            seen.add((subject, r))
            form = "Simple" if treatment <= 2 else "Complex"
            pool = "Workers" if treatment >= 5 else "Students"
            amount = 3500 if subject in (184, 187) else 5000
            conversion = int(t["conversion"])
            assert conversion == (7000 if pool == "Workers" else 10000)
            screen = screens[form, amount, r]
            assert len(screen) == 9
            correct = (3, 1, 2, 3, 1, 2)[r - 1]
            company = int(t["company"])
            assert (company == correct) == (int(t["error"]) == 0)
            accuracy[treatment, pool, form, amount, r, correct].append(company == correct)
            for c in range(1, 4):
                rank = (c - r) % 3 + 1  # rank 1 is the highest fee
                for a in "XYZ":
                    fee, default, flag = screen[c, a]
                    assert flag == (c == correct) == (fee == min(screen[j, a][0] for j in (1, 2, 3)))
                    option = a.lower() + str(rank)
                    assert abs(30 * fee - D(t["total_fee_" + option])) < D("0.01")
                    assert 30 * 52 * default == D(t["total_fee_default"])
                    value = (D(t["return_" + option]) - D(t["return_" + a.lower() + "3"])) / conversion
                    key = pool, form, amount, r, a, c, rank
                    assert costs.setdefault(key, value) == value
            value = (D(t["return_default"]) - D(t["return_x3"])) / conversion
            key = pool, form, amount, r, "Default", "", ""
            assert costs.setdefault(key, value) == value
    assert len(seen) == 1146 and len(costs) == 240 and len(accuracy) == 42

    long = [["pool", "format", "contribution_E", "round", "account", "displayed_company",
             "internal_company", "balance_difference_AUD"]]
    long.extend([*key, f"{val:.2f}"] for key, val in sorted(costs.items()))
    wide = [["Account", "Company"] + [f"Round{r}_AUD" for r in range(1, 7)]]
    for a in ["X", "Y", "Z", "Default"]:
        for rank, label in enumerate(["Highest fee", "Second lowest fee", "Lowest fee"], 1):
            if a == "Default" and rank != 1:
                continue
            row = (["Default", "Default (vs. lowest-fee Account X)"] if a == "Default"
                   else ["Account " + a, f"Company {rank} ({label})"])
            for r in range(1, 7):
                suffix = ("", "") if a == "Default" else ((rank + r - 2) % 3 + 1, rank)
                row.append(f"{costs[('Students', 'Complex', 5000, r, a) + suffix]:.2f}")
            wide.append(row)
    rates = [["treatmenttype", "pool", "format", "contribution_E", "round",
              "correct_company", "n_seen", "n_correct", "accuracy_pct"]]
    rates.extend([*key, len(v), sum(v), f"{100 * sum(v) / len(v):.2f}"] for key, v in sorted(accuracy.items()))
    return {"opportunity_costs_by_round.csv": wide, "opportunity_costs_by_group.csv": long,
            "problem_accuracy.csv": rates}


def check_fees(write=False):
    if not __debug__:
        raise RuntimeError("Run with assertions enabled")
    for name, rows in calculate().items():
        path = FEES / name
        if write:
            with path.open("w", newline="") as f:
                csv.writer(f, lineterminator="\n").writerows(rows)
        with path.open() as f:
            assert list(csv.reader(f)) == [list(map(str, row)) for row in rows], name
    print("[PASS] 18 fee screens, 1,146 trial outcomes, group costs and problem accuracy.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true")
    check_fees(parser.parse_args().write)
