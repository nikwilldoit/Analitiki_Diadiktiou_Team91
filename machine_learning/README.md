# ROAM V3 - Machine Learning Recommender

ROAM uses a trained Multi-Layer Perceptron (MLP) to rank travel destinations according to a user's preferences, budget and travel history. This directory contains the synthetic dataset, model training, validation and export pipeline. The evaluated model is integrated into the Flutter application and does not require retraining to run.

## Dataset

The dataset was generated from the application's catalogue of 50 cities across 20 countries. A total of 2,000 synthetic traveler profiles were paired with every destination, producing 100,000 candidate pairs.

Each eligible pair has 80 numerical features and a target, `suitability_score`, between 0 and 1. The target simulates preferences using weighted interactions and random noise. It is not derived from real user data.

| Split | Profiles | Candidate pairs | Eligible pairs |
|---|---:|---:|---:|
| Training | 1,400 | 70,000 | 20,546 |
| Validation | 300 | 15,000 | 4,184 |
| Test | 300 | 15,000 | 5,157 |
| **Total** | **2,000** | **100,000** | **29,887** |

The split is by traveler profile (70% / 15% / 15%), preventing the same user from appearing in multiple sets. All 50 cities are represented in each split. The remaining 70,113 pairs are ineligible, and 276 profiles have no eligible destinations. You can find the data that we used in this [folder](https://github.com/nikwilldoit/Analitiki_Diadiktiou_Team91/tree/main/machine_learning/data). For the validation results click [here](https://github.com/nikwilldoit/Analitiki_Diadiktiou_Team91/tree/main/machine_learning/validation_results).
### Constraint filtering

Candidates must satisfy the following requirements before training or inference:

- Match the selected region and specific city, if one is selected.
- Support the chosen transport mode.
- Meet the minimum trip duration.
- Fit the estimated per-person budget.
- Not have been excluded through negative feedback.

The model ranks eligible cities rather than learning to enforce these rules. Ineligible pairs have no suitability label and are excluded from training.

Estimated trip costs combine transportation, accommodation, local transport and activities, assuming departure from Athens. These are illustrative estimates, not live travel prices.

### Feature encoding

The 80 ordered inputs are defined in `feature_manifest.json`. They represent user preferences, travel history, feedback, budget, trip duration, season, accommodation, transport, activities and destination characteristics. Categorical inputs are one-hot encoded. The StandardScaler is fitted only on the training set.

## Model

The MLP predicts one suitability score for each eligible city.

| Parameter | Value |
|---|---|
| Architecture | 80 → 128 → 64 → 32 → 1 |
| Activations | ReLU (hidden), sigmoid (output) |
| Regularization | Batch normalization, dropout (0.2), weight decay (0.0001) |
| Loss | Mean Squared Error |
| Optimizer | AdamW |
| Learning rate | 0.001 |
| Batch size | 256 |
| Maximum epochs | 60 |
| Early stopping patience | 10 |
| Random seed | 42 |

### Evaluation

| Metric | Mean baseline | MLP |
|---|---:|---:|
| RMSE | 0.16919 | **0.06514** |
| MAE | 0.13947 | **0.04851** |
| R² | - | **0.85082** |
| NDCG@5 | - | **0.99329** |
| Top-1 agreement | - | **61.13%** |

The test set contains 5,157 eligible pairs, with ranking metrics evaluated over 247 profiles having at least two eligible destinations. The data integrity check passed for all 100,000 pairs. The bundled JSON model also reproduced the original PyTorch predictions for 205 eligible candidates across 18 travel scenarios, with identical rankings and a maximum numerical difference below 0.000001.

The dataset integrity report is included as `validation_report.json`. Running `validate_model.py` evaluates the saved checkpoint and generates the ranking reports in `validation_results/`.

## Files

| File / Directory | Purpose |
|---|---|
| `data/profiles.jsonl` | Synthetic traveler profiles. |
| `data/candidate_pairs.csv` | All candidate pairs, including eligibility flags. |
| `data/summary.json` | Dataset generation statistics and split sizes. |
| `data/train.csv`, `validation.csv`, `test.csv` | Eligible samples for model training and evaluation. |
| `destinations.json` | Destination catalogue and synthetic attributes. |
| `build_catalog.py` | Rebuilds the catalogue from the original V2 source. |
| `feature_manifest.json` | Input feature order and target specification. |
| `generate_data.py` | Synthetic data generation and feature encoding. |
| `validate_data.py` | Data integrity and constraint checks. |
| `train_mlp.py` | MLP training, scaling and checkpoint saving. |
| `validate_model.py` | PyTorch held-out evaluation and scenario testing. |
| `export_mlp_to_json.py` | Exports a trained checkpoint and scaler to Flutter-compatible JSON. |
| `inference_fixtures.json` | Reference feature, cost and constraint examples. |
| `validation_report.json` | Recorded dataset integrity check results. |
| `best_roam_mlp.pt` | Original trained PyTorch model checkpoint. |
| `scaler.pkl` | Fitted StandardScaler from the original training run. |
| `roam_mlp_weights.json` | Exported model weights, biases and scaler parameters. |
| `setup_env.py`, `requirements.txt` | Environment and dependency setup. |

## Reproducing the ML pipeline

Run the following commands from `machine_learning/`. Python 3.10+ (64-bit) is required; Python 3.11 or 3.12 is recommended.

### Environment setup

```powershell
python setup_env.py
```

This creates a local virtual environment and installs NumPy, pandas, scikit-learn, joblib and CPU-only PyTorch. The virtual environment is not part of the repository.

### Data generation and verification

```powershell
.\.venv\Scripts\python.exe generate_data.py --profiles 2000 --seed 42
.\.venv\Scripts\python.exe validate_data.py
```

The generated data are already included. The commands above reproduce the dataset and its integrity checks.

### Model evaluation

Evaluate the supplied trained checkpoint and scaler without retraining:

```powershell
.\.venv\Scripts\python.exe validate_model.py
```

This evaluates the held-out synthetic test set and realistic travel scenarios using the original checkpoint. It creates `validation_results/` with evaluation and ranking reports.

### Training and export

The trained checkpoint, scaler and exported JSON are already included. To reproduce training and export, run:

```powershell
.\.venv\Scripts\python.exe train_mlp.py
.\.venv\Scripts\python.exe validate_model.py
.\.venv\Scripts\python.exe export_mlp_to_json.py
```

The training script automatically selects CUDA when available, otherwise CPU. It writes `best_roam_mlp.pt` and `scaler.pkl` to the current directory. The export script loads those files and writes `roam_mlp_weights.json`.

A fresh training run may produce slightly different parameters and overwrite these files. Back them up before retraining if the original evaluated model must be preserved. The export does not automatically overwrite the Flutter asset; both model copies must be kept synchronized if a new model is adopted.

On macOS/Linux replace `.\.venv\Scripts\python.exe` with `./.venv/bin/python`. CUDA training requires a compatible CUDA-enabled PyTorch installation; the provided environment setup installs CPU-only PyTorch.

## Flutter integration

The evaluated model is stored at `../roam_app/assets/roam_mlp_weights.json`, with the matching catalogue in `roam_destinations.json` in the same asset directory. The JSON contains the learned weights, biases and scaler parameters, with batch normalization folded into the corresponding dense layers.

The Dart application applies the same feature encoding and constraints, evaluates the network locally, and displays up to five eligible destinations ranked by predicted suitability. Positive feedback contributes to future feature vectors; negative feedback excludes the selected destination. Feedback does not retrain the MLP on-device.

The Flutter parity test verifies feature vectors, estimated costs, eligibility, neural network scores and rankings against Python reference fixtures. It passed successfully. Run it from the `roam_app/` directory:

```bash
flutter test test/roam_mlp_parity_test.dart
```

## Limitations

The model learns simulated rather than real traveler preferences. Evaluation demonstrates generalization to held-out synthetic users within the same destination catalogue, not to unseen cities or real user satisfaction. Travel costs, route compatibility and activity priors are indicative assumptions. Recommendations do not provide live bookings, fares or verified transport routes.
