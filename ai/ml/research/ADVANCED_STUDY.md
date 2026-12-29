# Advanced UCI Student Performance research benchmark

This reproducible experiment is **external real-data research only**. It is a
separate investigation, not a replacement for the validated school-data
artifact and not proof of prediction accuracy for Nepalese students. It never
connects to MySQL, trains the portal's production predictor, promotes artifacts,
or changes a teacher or student's score.

## Run

After activating the existing virtual environment, from the repository root:

```bash
python -m unittest discover -s backend/tests -p 'test_uci_advanced.py' -v
python -m ai.ml.evaluate_uci_advanced
```

The tracked `student-mat.csv` and `student-por.csv` files are sufficient; no new
dataset download, GPU, or extra dependency is required for evaluation. The
small grids run sequentially on CPU. Allow time for fitting. If matplotlib is
already installed, add `--plots` to generate three PNG figures.

Results are written to `ai/ml/research/advanced_results/` (ignored by Git):
`advanced_metrics.json` and `model_comparison.csv`, plus optional
`model_comparison.png`, `actual_vs_predicted.png` and `feature_importance.png`.
The original UCI experiment/results and the production model remain unchanged.

## Real data and prediction task

Cortez, P. (2008). *Student Performance* [Dataset]. UCI Machine Learning
Repository. https://doi.org/10.24432/C5TG7T
(Source page and license: https://archive.ics.uci.edu/dataset/320/student-performance.)

The dataset contains subject records from two Portuguese secondary schools,
395 Mathematics and 649 Portuguese language records (1,044 total).
These represent 662 proxy identity groups, not 662 verified unique people:
the published files do not include student IDs. We use the archive's supplied
13-attribute matching rule to keep possible duplicate student identities in
one group. Collisions are grouped conservatively.

The target is final grade G3, on its original 0–20 scale. Two prediction
windows are assessed separately:

- **Early:** first-period grade G1, past failures and subject.
- **Later:** G1, second-period grade G2, past failures and subject.

G2 is never used in the early window. G3 is never a feature. Absences and
study time are omitted because their timing relative to the forecast cutoff
is not established. School and demographic/family attributes are not model
inputs. The school field is used for splitting and evaluation only. Earlier
grades are available before G3, but the archive cannot prove that every field
was recorded at a specified operational cutoff.

## Evaluation protocol

- **Nested grouped validation:** five outer GroupKFold splits with three inner
  GroupKFold splits for tuning. Every subject row receives one held-out
  prediction and no proxy group crosses a train/test or train/validation boundary.
- **School transfer:** train on GP, test on MS; then train on MS, test on GP.
  Hyperparameters and selected model family are chosen only from the training
  school's inner grouped splits. Every record receives one prediction in this
  protocol too. Two schools are not evidence of universal generalisability.
- **Baselines:** training-set mean, the most recent available grade (G1 for the
  early window and G2 for the later window), and the original fixed boosting
  settings evaluated on the same restricted inputs and outer folds.
- **Candidates:** Ridge, Random Forest, Gradient Boosting and regularised median regression (0.5 quantile). Preprocessing is
  inside each pipeline and is fitted on training data only. Each candidate's
  small grid is searched using inner validation MAE; hyperparameters are
  refitted only on the outer training partition. The selected ML model family
  is the one with lowest inner validation MAE (not the outer-test winner).
  A separate training-only forecast policy compares that learned candidate with
  the previous-grade baseline on the same inner splits, selecting the baseline
  on a tie or if its MAE is lower. Both choices are evaluated on outer tests.
- All model outputs and the MAE selection scorer are clipped to the valid
  0–20 range. Report pooled held-out MAE, RMSE and R² over subject records,
  fold summaries, and per-school and per-subject results. Lower MAE is better.
- Held-out permutation importance is calculated after selecting and fitting a
  model. It is descriptive, not causal. Outer test outcomes do not drive model
  selection, tuning, or deployment.

## Interpretation and limitations

The study was extended exploratorily after inspecting the initial three-family
benchmark: median regression and the persistence selection rule address the
strong previous-grade comparator. Reusing the same public dataset means the
extension is not an independent confirmatory experiment. Record this design
history when reporting results.

A later-window estimate using G2 is a different, easier task than an early
estimate: report the two separately. A persistence baseline can be stronger
than ML; do not claim improvement where it is not measured. Compare methods
only within the same evaluation protocol and feature window. Cross-school
transfer is more demanding than random row splitting, but is restricted to
two schools in one country. Neither this dataset nor the xAPI research data
contains Siksha Sarathi's complete time-indexed quiz, paper and attendance
features. The existing 16-feature school predictor remains separate.

This study improves the rigor and evidence of the FYP ML research. It does
not establish that the deployed model has improved, or that using predictions
improves educational outcomes. Authorised local longitudinal data and
independent prospective validation are needed for a production improvement.
