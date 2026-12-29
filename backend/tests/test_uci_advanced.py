"""Regression tests for the external UCI research upgrade."""
import unittest

import numpy as np
import pandas as pd

from ai.ml.evaluate_uci_advanced import (
    GRIDS, SCENARIOS, MODEL_NAMES, build_model, build_outer_splits,
    bounded_predictions, checked_inner_splits, clipped_mae, evaluate_fold,
    validate_records,
)
from ai.ml.evaluate_uci_research import load_subject_records


class AdvancedUCIResearchTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.records, cls.groups = load_subject_records()

    def test_real_public_records_and_grade_ranges(self):
        validate_records(self.records, self.groups)
        self.assertEqual(len(self.records), 1044)
        self.assertEqual(len(set(self.groups)), 662)
        self.assertEqual(set(self.records["school"]), {"GP", "MS"})
        self.assertEqual(self.records["subject"].value_counts().to_dict(),
                         {"Portuguese": 649, "Mathematics": 395})

    def test_only_pre_target_grading_windows_and_no_sensitive_features(self):
        early = SCENARIOS["early_g1"]
        later = SCENARIOS["later_g1_g2"]
        self.assertEqual(early["features"], ("G1", "failures", "subject"))
        self.assertEqual(later["features"], ("G1", "G2", "failures", "subject"))
        self.assertEqual(early["persistence"], "G1")
        self.assertEqual(later["persistence"], "G2")
        for invalid in ("G3", "school", "sex", "absences", "studytime"):
            with self.assertRaises(ValueError):
                build_model("Ridge", ("G1", "subject", invalid))

    def test_grouped_outer_folds_cover_all_rows_without_overlapping_proxy_groups(self):
        splits = build_outer_splits(self.records, self.groups, "grouped_five_fold")
        self.assertEqual(len(splits), 5)
        seen = []
        for split in splits:
            self.assertFalse(set(self.groups[split["train"]]) & set(self.groups[split["test"]]))
            seen.extend(split["test"].tolist())
        self.assertEqual(sorted(seen), list(range(len(self.records))))

    def test_school_transfer_holds_out_a_complete_school(self):
        splits = build_outer_splits(self.records, self.groups, "school_transfer")
        self.assertEqual(len(splits), 2)
        self.assertEqual({tuple(s["test_schools"]) for s in splits}, {("GP",), ("MS",)})
        for split in splits:
            self.assertFalse(set(split["train_schools"]) & set(split["test_schools"]))
            self.assertFalse(set(self.groups[split["train"]]) & set(self.groups[split["test"]]))

    def test_inner_folds_remain_inside_outer_training_set(self):
        split = build_outer_splits(self.records, self.groups, "grouped_five_fold")[0]
        outer_training = split["train"]
        inner = checked_inner_splits(self.records.iloc[outer_training], self.groups[outer_training])
        for inner_train, inner_validation in inner:
            ti = outer_training[inner_train]
            vi = outer_training[inner_validation]
            self.assertFalse(set(ti) & set(split["test"]))
            self.assertFalse(set(vi) & set(split["test"]))
            self.assertFalse(set(self.groups[ti]) & set(self.groups[vi]))

    def test_predictions_and_scoring_use_the_same_bounded_domain(self):
        np.testing.assert_array_equal(bounded_predictions([-3, 8, 26]), [0, 8, 20])
        self.assertEqual(clipped_mae([0, 8, 20], [-3, 8, 26]), 0)

    def test_invalid_later_grade_rejected(self):
        bad = self.records.copy()
        bad.loc[0, "G2"] = 25
        with self.assertRaises(ValueError):
            validate_records(bad, self.groups)

    def test_outer_target_cannot_affect_training_or_model_selection(self):
        # A small controlled dataset makes this test independent of a full grid search.
        groups = np.repeat(np.arange(12), 2)
        g1 = np.tile(np.arange(6, 18), (2, 1)).T.flatten()
        records = pd.DataFrame({
            "G1": g1, "G2": np.minimum(g1 + 1, 20), "G3": np.minimum(g1 + 2, 20),
            "failures": np.zeros(24), "subject": ["Mathematics", "Portuguese"] * 12,
            "school": ["GP"] * 12 + ["MS"] * 12,
        })
        split = build_outer_splits(records, groups, "school_transfer")[0]
        tiny_grid = {
            "Ridge": {"estimator__alpha": [1.0]},
            "MedianRegression": {"estimator__alpha": [0.01]},
            "RandomForest": {"estimator__max_depth": [4], "estimator__min_samples_leaf": [2],
                             "estimator__n_estimators": [5]},
            "GradientBoosting": {"estimator__max_depth": [1], "estimator__learning_rate": [0.05],
                                 "estimator__n_estimators": [5]},
        }
        scenario = SCENARIOS["early_g1"]
        original, pred_original = evaluate_fold(records, groups, scenario, split,
                                               inner_folds=3, grids=tiny_grid, importance_repeats=0)
        changed = records.copy()
        changed.loc[split["test"], "G3"] = 0
        altered, pred_altered = evaluate_fold(changed, groups, scenario, split,
                                             inner_folds=3, grids=tiny_grid, importance_repeats=0)
        self.assertEqual(original["selected_family"], altered["selected_family"])
        self.assertEqual(original["tuning"], altered["tuning"])
        self.assertEqual(original["selected_forecast_family"], altered["selected_forecast_family"])
        self.assertEqual(original["previous_grade_inner_cv_mae"], altered["previous_grade_inner_cv_mae"])
        self.assertEqual(set(pred_original), set(MODEL_NAMES))
        for model in MODEL_NAMES:
            np.testing.assert_allclose(pred_original[model], pred_altered[model])
        np.testing.assert_allclose(pred_original["PreviousGrade"],
                                   records.iloc[split["test"]]["G1"])
        self.assertNotEqual(original["metrics"]["SelectedML"]["mae"],
                            altered["metrics"]["SelectedML"]["mae"])


if __name__ == "__main__":
    unittest.main()
