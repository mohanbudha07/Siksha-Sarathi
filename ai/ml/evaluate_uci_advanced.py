"""Leakage-aware real-data grade prediction study (external research only).

Run from the project root: python -m ai.ml.evaluate_uci_advanced [--plots]
No database connection, application changes, or production model artifacts.
"""
from __future__ import annotations

import argparse
import csv
from datetime import datetime, timezone
import hashlib
import json
from pathlib import Path
import platform

import numpy as np
import pandas as pd
import sklearn
from sklearn.compose import ColumnTransformer
from sklearn.dummy import DummyRegressor
from sklearn.ensemble import GradientBoostingRegressor, RandomForestRegressor
from sklearn.inspection import permutation_importance
from sklearn.linear_model import QuantileRegressor, Ridge
from sklearn.metrics import make_scorer, mean_absolute_error
from sklearn.model_selection import GridSearchCV, GroupKFold, LeaveOneGroupOut
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import OneHotEncoder, StandardScaler

from ai.ml.evaluate_uci_research import (
    DATA_DIR, TARGET, aggregate_split_metrics, calculate_metrics,
    identity_group_summary, load_subject_records,
)

RESULTS_DIR = DATA_DIR / "research" / "advanced_results"
SEED = 42
SCENARIOS = {
    "early_g1": {"features": ("G1", "failures", "subject"), "persistence": "G1"},
    "later_g1_g2": {"features": ("G1", "G2", "failures", "subject"), "persistence": "G2"},
}
# Each grid is searched exclusively within the outer training data.
GRIDS = {
    "Ridge": {"estimator__alpha": [0.1, 1.0, 10.0, 50.0]},
    "RandomForest": {"estimator__max_depth": [4, 8], "estimator__min_samples_leaf": [2, 5]},
    "GradientBoosting": {"estimator__max_depth": [1, 2], "estimator__learning_rate": [0.05, 0.1]},
    "MedianRegression": {"estimator__alpha": [0.001, 0.01, 0.1]},
}
MODEL_NAMES = ("MeanBaseline", "PreviousGrade", "FixedGradientBoosting", *GRIDS, "SelectedML", "SelectedForecast")
STRATEGY_NAMES = ("grouped_five_fold", "school_transfer")


def validate_records(records, groups):
    required = {"G1", "G2", "G3", "failures", "subject", "school"}
    if required - set(records.columns):
        raise ValueError(f"Missing required columns: {sorted(required - set(records.columns))}")
    if len(records) != len(groups) or not len(records):
        raise ValueError("Records and proxy identity groups must have the same nonzero length")
    if records[list(required)].isna().any().any():
        raise ValueError("Missing required values")
    for name in ("G1", "G2", "G3"):
        numeric = pd.to_numeric(records[name], errors="raise")
        if not numeric.between(0, 20).all():
            raise ValueError(f"{name} must be on the original 0–20 grade scale")
    if not pd.to_numeric(records["failures"], errors="raise").ge(0).all():
        raise ValueError("Past failures cannot be negative")
    if records["school"].nunique() != 2:
        raise ValueError("The experiment expects the two schools in the UCI release")


def bounded_predictions(values):
    """The target is a grade from 0 to 20, so enforce its domain at scoring."""
    return np.clip(np.asarray(values, dtype=float), 0.0, 20.0)


def clipped_mae(y_true, y_pred):
    return float(mean_absolute_error(y_true, bounded_predictions(y_pred)))


MAE_SCORER = make_scorer(clipped_mae, greater_is_better=False)


def build_outer_splits(records, groups, strategy, grouped_folds=5):
    groups = np.asarray(groups)
    if strategy == "grouped_five_fold":
        iterator = GroupKFold(n_splits=grouped_folds).split(records, groups=groups)
    elif strategy == "school_transfer":
        iterator = LeaveOneGroupOut().split(records, groups=records["school"])
    else:
        raise ValueError(f"Unknown validation strategy: {strategy}")
    splits = []
    test_counts = np.zeros(len(records), dtype=int)
    for fold, (train, test) in enumerate(iterator, start=1):
        if set(groups[train]) & set(groups[test]):
            raise AssertionError("A proxy identity group crossed the outer split")
        train_schools = sorted(records.iloc[train]["school"].unique().tolist())
        test_schools = sorted(records.iloc[test]["school"].unique().tolist())
        if strategy == "school_transfer" and set(train_schools) & set(test_schools):
            raise AssertionError("A school crossed the transfer split")
        test_counts[test] += 1
        splits.append({
            "fold": fold, "train": train, "test": test,
            "train_schools": train_schools, "test_schools": test_schools,
            "train_groups": int(len(np.unique(groups[train]))),
            "test_groups": int(len(np.unique(groups[test]))),
        })
    if not np.all(test_counts == 1):
        raise AssertionError("Each record must appear exactly once in outer testing")
    return splits


def checked_inner_splits(x, groups, inner_folds=3):
    groups = np.asarray(groups)
    splits = list(GroupKFold(n_splits=inner_folds).split(x, groups=groups))
    for train, validation in splits:
        if set(groups[train]) & set(groups[validation]):
            raise AssertionError("A proxy identity group crossed an inner split")
    return splits


def build_model(name, features):
    if "G3" in features or "school" in features or "subject" not in features:
        raise ValueError("Only specified pre-target learning features may enter the model")
    if set(features) - {"G1", "G2", "failures", "subject"}:
        raise ValueError("Unapproved feature requested")
    preprocessing = ColumnTransformer([
        ("numeric", StandardScaler(), [f for f in features if f != "subject"]),
        ("subject", OneHotEncoder(handle_unknown="ignore", sparse_output=False), ["subject"]),
    ])
    if name == "Ridge":
        estimator = Ridge()
    elif name == "MedianRegression":
        estimator = QuantileRegressor(quantile=0.5, solver="highs")
    elif name == "RandomForest":
        estimator = RandomForestRegressor(n_estimators=80, random_state=SEED, n_jobs=1)
    elif name == "GradientBoosting":
        estimator = GradientBoostingRegressor(n_estimators=100, random_state=SEED)
    elif name == "FixedGradientBoosting":
        # Same fixed boosting configuration used in the original UCI study;
        # refitted with this study's restricted inputs and split.
        estimator = GradientBoostingRegressor(
            n_estimators=100, learning_rate=0.05, max_depth=2, random_state=SEED,
        )
    else:
        raise ValueError(f"Unknown model: {name}")
    return Pipeline([("preprocessing", preprocessing), ("estimator", estimator)])


def evaluate_fold(records, groups, scenario, split, inner_folds=3, grids=None, importance_repeats=5):
    """Fit all candidates on outer training data; touch outer targets only for evaluation."""
    grids = GRIDS if grids is None else grids
    if set(grids) != set(GRIDS):
        raise ValueError("The grid must define all candidate families")
    features = list(scenario["features"])
    train = records.iloc[split["train"]]
    test = records.iloc[split["test"]]
    x_train, y_train = train[features], train[TARGET]
    x_test, y_test = test[features], test[TARGET]
    inner = checked_inner_splits(x_train, np.asarray(groups)[split["train"]], inner_folds)
    predictions = {
        "MeanBaseline": DummyRegressor(strategy="mean").fit(x_train, y_train).predict(x_test),
        "PreviousGrade": x_test[scenario["persistence"]].to_numpy(dtype=float),
        "FixedGradientBoosting": build_model("FixedGradientBoosting", features)
            .fit(x_train, y_train).predict(x_test),
    }
    # Persistence is assessed on the identical inner folds, not the outer test.
    previous_grade_inner_mae = float(np.mean([
        clipped_mae(y_train.iloc[validation],
                    x_train.iloc[validation][scenario["persistence"]])
        for _, validation in inner
    ]))
    tuning = {}
    fitted = {}
    for name in GRIDS:
        search = GridSearchCV(
            build_model(name, features), grids[name], scoring=MAE_SCORER,
            cv=inner, refit=True, n_jobs=1, error_score="raise",
        )
        search.fit(x_train, y_train)
        fitted[name] = search.best_estimator_
        tuning[name] = {
            "inner_cv_mae": float(-search.best_score_),
            "best_parameters": search.best_params_,
        }
        predictions[name] = search.predict(x_test)
    selected = min(GRIDS, key=lambda name: tuning[name]["inner_cv_mae"])
    predictions["SelectedML"] = predictions[selected].copy()
    selected_forecast = ("PreviousGrade" if previous_grade_inner_mae <= tuning[selected]["inner_cv_mae"]
                         else selected)
    predictions["SelectedForecast"] = predictions[selected_forecast].copy()
    predictions = {name: bounded_predictions(p) for name, p in predictions.items()}

    # Interpretation only: these outer-test permutations cannot change fit or selection.
    if importance_repeats:
        importance = permutation_importance(
            fitted[selected], x_test, y_test, scoring=MAE_SCORER,
            n_repeats=importance_repeats, random_state=SEED, n_jobs=1,
        )
        importance_by_feature = {
            name: float(value) for name, value in zip(features, importance.importances_mean)
        }
    else:
        importance_by_feature = {}
    summary = {
        "fold": split["fold"],
        "train_rows": int(len(train)), "test_rows": int(len(test)),
        "train_groups": split["train_groups"], "test_groups": split["test_groups"],
        "train_schools": split["train_schools"], "test_schools": split["test_schools"],
        "tuning": tuning, "selected_family": selected,
        "previous_grade_inner_cv_mae": previous_grade_inner_mae,
        "selected_forecast_family": selected_forecast,
        "metrics": {name: calculate_metrics(y_test, p) for name, p in predictions.items()},
        "selected_model_permutation_mae_increase": importance_by_feature,
    }
    return summary, predictions


def _subgroup_metrics(records, predicted, column):
    """Record-level metrics, only for groups with at least two records."""
    output = {}
    for value in sorted(records[column].unique()):
        mask = (records[column] == value).to_numpy()
        if mask.sum() >= 2:
            output[str(value)] = {"rows": int(mask.sum()), **calculate_metrics(
                records.loc[mask, TARGET], predicted[mask],
            )}
    return output


def evaluate_strategy(records, groups, scenario, strategy, outer_folds=5, inner_folds=3,
                      grids=None, importance_repeats=5):
    splits = build_outer_splits(records, groups, strategy, outer_folds)
    predicted = {name: np.full(len(records), np.nan) for name in MODEL_NAMES}
    fold_results = []
    for split in splits:
        summary, fold_predictions = evaluate_fold(
            records, groups, scenario, split, inner_folds, grids, importance_repeats,
        )
        fold_results.append(summary)
        for name, values in fold_predictions.items():
            predicted[name][split["test"]] = values
    models = {}
    for name in MODEL_NAMES:
        values = predicted[name]
        if not np.isfinite(values).all():
            raise AssertionError("Missing or invalid held-out predictions")
        models[name] = {
            "pooled": calculate_metrics(records[TARGET], values),
            "fold_summary": aggregate_split_metrics([fold["metrics"][name] for fold in fold_results]),
            "by_subject": _subgroup_metrics(records, values, "subject"),
            "by_school": _subgroup_metrics(records, values, "school"),
        }
    selected_mae = models["SelectedML"]["pooled"]["mae"]
    for name in MODEL_NAMES:
        models[name]["mae_difference_vs_mean"] = (
            models["MeanBaseline"]["pooled"]["mae"] - models[name]["pooled"]["mae"]
        )
        models[name]["mae_difference_vs_previous_grade"] = (
            models["PreviousGrade"]["pooled"]["mae"] - models[name]["pooled"]["mae"]
        )
    features = list(scenario["features"])
    importances = {}
    if importance_repeats:
        weights = [fold["test_rows"] for fold in fold_results]
        for feature in features:
            values = [fold["selected_model_permutation_mae_increase"][feature] for fold in fold_results]
            importances[feature] = float(np.average(values, weights=weights))
    return {
        "folds": fold_results, "models": models,
        "selected_family_counts": {
            name: sum(fold["selected_family"] == name for fold in fold_results) for name in GRIDS
        },
        "selected_forecast_family_counts": {
            name: sum(fold["selected_forecast_family"] == name for fold in fold_results)
            for name in ("PreviousGrade", *GRIDS)
        },
        "selected_ml_beats_previous_grade": bool(selected_mae < models["PreviousGrade"]["pooled"]["mae"]),
        "selected_model_permutation_mae_increase": importances,
    }, predicted


def _file_sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def run_study(data_dir=DATA_DIR, outer_folds=5, inner_folds=3, grids=None, importance_repeats=5):
    records, groups = load_subject_records(data_dir)
    validate_records(records, groups)
    manifest = {
        "study_version": "1.1",
        "study_design_history": (
            "Exploratory extension after inspecting the initial Ridge/RandomForest/GradientBoosting "
            "study: added MAE-aligned median regression and an inner-CV persistence selection policy. "
            "The same public data are reused; this is not an independent confirmatory test."
        ),
        "dataset": "UCI Student Performance",
        "dataset_doi": "10.24432/C5TG7T",
        "dataset_source": "https://archive.ics.uci.edu/dataset/320/student-performance",
        "role": "external research only; not Siksha Sarathi production validation",
        "rows": int(len(records)),
        "subject_counts": {str(k): int(v) for k, v in records["subject"].value_counts().items()},
        "school_counts": {str(k): int(v) for k, v in records["school"].value_counts().items()},
        "identity_group_summary": identity_group_summary(groups),
        "data_sha256": {name: _file_sha256(Path(data_dir) / name)
                        for name in ("student-mat.csv", "student-por.csv")},
        "target": TARGET, "target_scale": "original grade points (0–20)",
        "excluded": ["G3 as input", "school as input", "demographic/family fields as inputs",
                     "absences and studytime (timing relative to prediction not established)"],
        "grouped_outer_folds": outer_folds, "inner_folds": inner_folds,
        "inner_selection_metric": "MAE on predictions clipped to 0–20",
        "forecast_selection_policy": "Select learned family by inner CV; prefer previous grade on tie or lower inner MAE",
        "grid": GRIDS if grids is None else grids,
        "fixed_boosting": {"n_estimators": 100, "learning_rate": 0.05, "max_depth": 2},
        "random_seed": SEED, "permutation_repeats": importance_repeats,
        "python_version": platform.python_version(), "scikit_learn_version": sklearn.__version__,
        "numpy_version": np.__version__, "pandas_version": pd.__version__,
        "generated_at_utc": datetime.now(timezone.utc).isoformat(),
    }
    report = {"manifest": manifest, "scenarios": {}}
    in_memory_predictions = {}
    for scenario_name, scenario in SCENARIOS.items():
        report["scenarios"][scenario_name] = {
            "features": list(scenario["features"]), "previous_grade_baseline": scenario["persistence"],
            "strategies": {},
        }
        for strategy in STRATEGY_NAMES:
            result, predictions = evaluate_strategy(
                records, groups, scenario, strategy, outer_folds, inner_folds, grids, importance_repeats,
            )
            report["scenarios"][scenario_name]["strategies"][strategy] = result
            in_memory_predictions[(scenario_name, strategy)] = predictions["SelectedML"]
    return report, records[TARGET].to_numpy(dtype=float), in_memory_predictions


def write_results(report, results_dir=RESULTS_DIR):
    results_dir = Path(results_dir)
    results_dir.mkdir(parents=True, exist_ok=True)
    json_path = results_dir / "advanced_metrics.json"
    json_path.write_text(json.dumps(report, indent=2, sort_keys=True, allow_nan=False) + "\n", encoding="utf-8")
    csv_path = results_dir / "model_comparison.csv"
    with csv_path.open("w", newline="", encoding="utf-8") as stream:
        fields = ["scenario", "validation", "model", "pooled_mae", "pooled_rmse", "pooled_r2",
                  "mean_fold_mae", "sd_fold_mae", "mae_improvement_vs_previous_grade"]
        writer = csv.DictWriter(stream, fieldnames=fields)
        writer.writeheader()
        for scenario, entry in report["scenarios"].items():
            for strategy, result in entry["strategies"].items():
                for name, values in result["models"].items():
                    metrics = values["pooled"]
                    writer.writerow({
                        "scenario": scenario, "validation": strategy, "model": name,
                        "pooled_mae": metrics["mae"], "pooled_rmse": metrics["rmse"], "pooled_r2": metrics["r2"],
                        "mean_fold_mae": values["fold_summary"]["mae"]["mean"],
                        "sd_fold_mae": values["fold_summary"]["mae"]["std"],
                        "mae_improvement_vs_previous_grade": values["mae_difference_vs_previous_grade"],
                    })
    return json_path, csv_path


def create_plots(report, actual, predictions, results_dir=RESULTS_DIR):
    """Optional visualization, never used in model selection. No raw rows are saved."""
    import matplotlib
    matplotlib.use("Agg")
    from matplotlib import pyplot as plt
    results_dir = Path(results_dir)
    results_dir.mkdir(parents=True, exist_ok=True)
    plt.rcParams.update({"font.size": 11, "axes.spines.top": False, "axes.spines.right": False})
    strategy_labels = {"grouped_five_fold": "Grouped 5-fold", "school_transfer": "Cross-school transfer"}
    window_labels = {"early_g1": "After first grading period", "later_g1_g2": "After second grading period"}
    model_labels = {"MeanBaseline": "Mean grade", "PreviousGrade": "Previous grade",
                    "FixedGradientBoosting": "Fixed boosting", "Ridge": "Tuned Ridge",
                    "RandomForest": "Tuned random forest", "GradientBoosting": "Tuned boosting",
                    "MedianRegression": "Tuned median regression",
                    "SelectedML": "Inner-selected ML", "SelectedForecast": "Inner-selected forecast"}
    fig, axes = plt.subplots(2, 2, figsize=(13, 10), sharex=True, sharey=True, layout="constrained")
    for row, (scenario, info) in enumerate(report["scenarios"].items()):
        for col, (strategy, result) in enumerate(info["strategies"].items()):
            ax = axes[row, col]
            mae = [result["models"][name]["pooled"]["mae"] for name in MODEL_NAMES]
            bars = ax.barh(range(len(mae)), mae, color=["#9CA3AF", "#D08B26", "#738BA6",
                            "#54779C", "#54779C", "#54779C", "#54779C", "#16806A", "#275747"])
            ax.bar_label(bars, fmt="%.2f", padding=3, fontsize=9)
            ax.set_yticks(range(len(mae)), [model_labels[m] for m in MODEL_NAMES])
            ax.set_title(f"{window_labels[scenario]}\n{strategy_labels[strategy]}")
            ax.set_xlim(0, max(3.5, max(mae) + 0.35))
            ax.set_xlabel("MAE (grade points, lower is better)")
            ax.grid(axis="x", alpha=.18)
    axes[0, 0].invert_yaxis()
    fig.suptitle("Real-data prediction error: UCI Student Performance", fontsize=15, fontweight="bold")
    fig.savefig(results_dir / "model_comparison.png", dpi=170)
    plt.close(fig)

    fig, axes = plt.subplots(2, 2, figsize=(10, 9), sharex=True, sharey=True, layout="constrained")
    for row, (scenario, info) in enumerate(report["scenarios"].items()):
        for col, (strategy, result) in enumerate(info["strategies"].items()):
            ax = axes[row, col]
            ax.scatter(actual, predictions[(scenario, strategy)], alpha=.30, s=12, color="#166C82")
            ax.plot([0, 20], [0, 20], "--", color="#B45309", lw=1.4)
            ax.set_xlim(0, 20); ax.set_ylim(0, 20); ax.set_aspect("equal")
            ax.set_xticks([0, 5, 10, 15, 20]); ax.set_yticks([0, 5, 10, 15, 20])
            ax.set_xlabel("Actual final grade"); ax.set_ylabel("Predicted final grade")
            ax.set_title(f"{window_labels[scenario]}\n{strategy_labels[strategy]}")
            ax.text(.03, .95, f"MAE {result['models']['SelectedML']['pooled']['mae']:.2f}",
                    transform=ax.transAxes, va="top", fontsize=10)
    fig.suptitle("Held-out predictions from training-only model selection", fontsize=15, fontweight="bold")
    fig.savefig(results_dir / "actual_vs_predicted.png", dpi=170)
    plt.close(fig)

    fig, axes = plt.subplots(1, 2, figsize=(10, 4.3), layout="constrained")
    for ax, (scenario, info) in zip(axes, report["scenarios"].items()):
        features = info["features"]
        if not info["strategies"]["grouped_five_fold"]["selected_model_permutation_mae_increase"]:
            continue
        x = np.arange(len(features))
        for offset, strategy in [(-.18, "grouped_five_fold"), (.18, "school_transfer")]:
            values = info["strategies"][strategy]["selected_model_permutation_mae_increase"]
            ax.bar(x + offset, [values[f] for f in features], .34,
                   label=strategy_labels[strategy], color="#16806A" if offset < 0 else "#738BA6")
        ax.axhline(0, color="#444444", lw=.8)
        ax.set_xticks(x, features)
        ax.set_ylabel("Increase in MAE after permutation")
        ax.set_title(window_labels[scenario])
        ax.legend(fontsize=9, frameon=False)
    fig.suptitle("Held-out permutation importance (not causal effects)", fontsize=14, fontweight="bold")
    fig.savefig(results_dir / "feature_importance.png", dpi=170)
    plt.close(fig)


def print_summary(report):
    manifest = report["manifest"]
    print(f"External real-data study: {manifest['rows']} subject records / "
          f"{manifest['identity_group_summary']['identity_groups']} proxy groups")
    print("Scenario | Validation | Model | Pooled MAE | RMSE | R2")
    for scenario, info in report["scenarios"].items():
        for strategy, result in info["strategies"].items():
            for name, values in result["models"].items():
                m = values["pooled"]
                print(f"{scenario} | {strategy} | {name} | {m['mae']:.4f} | {m['rmse']:.4f} | {m['r2']:.4f}")
            print("Selected ML families:", result["selected_family_counts"])
            print("Selected forecast families:", result["selected_forecast_family_counts"])
    print("External research only. No production model or database was changed.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--plots", action="store_true", help="Generate charts if matplotlib is installed")
    args = parser.parse_args()
    report, actual, predictions = run_study()
    paths = write_results(report)
    print_summary(report)
    print("Saved:", *paths)
    if args.plots:
        try:
            create_plots(report, actual, predictions)
        except ImportError:
            print("matplotlib is unavailable; metrics and CSV were saved successfully.")


if __name__ == "__main__":
    main()
