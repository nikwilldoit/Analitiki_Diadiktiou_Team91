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

The split is by traveler profile (70% / 15% / 15%), preventing the same user from appearing in multiple sets. All 50 cities are represented in each split. The remaining 70,113 pairs are ineligible, and 276 profiles have no eligible destinations.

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

Results are stored in `validation_report.json` and `validation_results/`.

## Files

| File / Directory | Purpose |
|---|---|
| `data/profiles.jsonl` | Synthetic traveler profiles. |
| `data/candidate_pairs.csv` | All candidate pairs, including eligibility flags. |
| `data/train.csv`, `validation.csv`, `test.csv` | Eligible samples for model training and evaluation. |
| `destinations.json` | Destination catalogue and synthetic attributes. |
| `build_catalog.py` | Rebuilds the catalogue from the original V2 source. |
| `feature_manifest.json` | Input feature order and target specification. |
| `generate_data.py` | Synthetic data generation and feature encoding. |
| `validate_data.py` | Data integrity and constraint checks. |
| `train_model.py` | MLP training, scaling and checkpoint saving. |
| `validate_model.py` | PyTorch held-out evaluation and scenario testing. |
| `export_model.py` | Exports a trained checkpoint and scaler to Flutter-compatible JSON. |
| `verify_export.py` | Validates the original JSON asset directly against test data and recorded predictions. |
| `inference_fixtures.json` | Reference feature, cost and constraint examples. |
| `validation_results/` | Recorded model evaluation and JSON verification results. |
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

To evaluate the exact model used by the app without retraining:

```powershell
.\.venv\Scripts\python.exe verify_export.py
```

This checks the existing Flutter JSON against the held-out synthetic dataset and the original scenario predictions.

### Training and export

A new CPU training run can be performed with:

```powershell
.\.venv\Scripts\python.exe train_model.py --device cpu
.\.venv\Scripts\python.exe validate_model.py --model retrained/best_roam_mlp.pt --scaler retrained/scaler.pkl --output retrained/validation_results
.\.venv\Scripts\python.exe export_model.py --model retrained/best_roam_mlp.pt --scaler retrained/scaler.pkl --output retrained/exported_model.json
```

The new checkpoint (`best_roam_mlp.pt`), fitted scaler (`scaler.pkl`) and exported JSON are saved in `retrained/`. Fresh training may produce slightly different parameters. It does not overwrite the original Flutter model.

On macOS/Linux replace `.\.venv\Scripts\python.exe` with `./.venv/bin/python`. CUDA training is optional and requires a compatible CUDA-enabled PyTorch installation.

The original trained checkpoint and scaler, if retained from the original training run, can also be used directly for export and validation. They are not required for Flutter inference.

## Flutter integration

The evaluated model is stored at `../roam_app/assets/roam_mlp_weights.json`, with the matching catalogue in `roam_destinations.json` in the same asset directory. The JSON contains the learned weights, biases and scaler parameters, with batch normalization folded into the corresponding dense layers.

The Dart application applies the same feature encoding and constraints, evaluates the network locally, and displays up to five eligible destinations ranked by predicted suitability. Positive feedback contributes to future feature vectors; negative feedback excludes the selected destination. Feedback does not retrain the MLP on-device.

## Limitations

The model learns simulated rather than real traveler preferences. Evaluation demonstrates generalization to held-out synthetic users within the same destination catalogue, not to unseen cities or real user satisfaction. Travel costs, route compatibility and activity priors are indicative assumptions. Recommendations do not provide live bookings, fares or verified transport routes.
