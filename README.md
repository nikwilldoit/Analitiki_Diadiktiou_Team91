# ROAM — Your World, Your Story (V3)

> **Previous versions:** Find the V1 (HW1) source code under [Releases](https://github.com/nikwilldoit/Analitiki_Diadiktiou_Team91/releases) and [Tags](https://github.com/nikwilldoit/Analitiki_Diadiktiou_Team91/tags). The [V2 report](https://github.com/nikwilldoit/Analitiki_Diadiktiou_Team91/blob/main/version_two_report.pdf) describes the changes based on user feedback (HW2).

ROAM is a Flutter travel app that combines an interactive travel passport, destination discovery, personalized trip planning, an AI copilot and a travel community. V3 replaces the mock destination ranking with a trained machine learning recommender.

## Final Homework

### Step 1 — Generate synthetic data

We generated 2,000 synthetic traveler profiles and 100,000 profile–destination pairs across 50 cities (20 countries). Each eligible pair has 80 features and a suitability score from 0 to 1. Features represent budget, duration, preferences, activities, accommodation, transport, season and travel history.

After constraint filtering, 29,887 pairs remained. Splitting by traveler profile prevents data leakage:

| Dataset | Profiles | Eligible pairs |
|---|---:|---:|
| Training (70%) | 1,400 | 20,546 |
| Validation (15%) | 300 | 4,184 |
| Test (15%) | 300 | 5,157 |

The data, generation script and feature specification are in `machine_learning/`.

### Step 2 — Train the model

We trained a supervised MLP in PyTorch to estimate how suitable each eligible city is for a particular traveler.

- Architecture: 80 → 128 → 64 → 32 → 1
- ReLU hidden layers, sigmoid output, batch normalization and dropout (0.2).
- StandardScaler fitted only on the training set.
- MSE loss, AdamW, learning rate 0.001, batch size 256, up to 60 epochs, early stopping (patience 10).

**Held-out test results:**

| Metric | Mean baseline | MLP |
|---|---:|---:|
| RMSE | 0.16919 | 0.06514 |
| MAE | 0.13947 | 0.04851 |
| R² | — | 0.85082 |
| NDCG@5 | — | 0.99329 |
| Top-1 agreement | — | 61.13% |

Ranking metrics are evaluated over 247 test profiles with at least two eligible destinations. These results measure performance against synthetic labels, not actual user satisfaction.

Training: `machine_learning/train_model.py`. Retain the original checkpoint (`best_roam_mlp.pt`) and scaler (`scaler.pkl`) in the same folder for reproducibility.

### Step 3 — Connect the model to the application

The user enters their travel preferences in **Plan Trip**. ROAM then:

1. Filters out destinations that violate the budget, region, selected city, transport, minimum duration or negative feedback constraints.
2. Builds the same 80 input features used during training and applies the fitted scaler.
3. Runs the trained MLP and ranks eligible cities by predicted suitability.
4. Displays up to five recommended destinations with estimated costs and match reasons.

The trained weights, biases and scaler parameters are exported to `roam_app/assets/roam_mlp_weights.json`. Inference runs directly in Dart, without a Python server or external API.

**Main changes to the existing code:**

| File | Changes |
|---|---|
| `roam_mlp.dart` | Added model loading, scaling and neural network inference. |
| `roam_features.dart` | Added the exact training feature encoding and constraint checks. |
| `core.dart` | Replaced rule-based ranking with the trained MLP; added model loading, trip feedback and date-based season handling. |
| `planner.dart` | Updated recommendations, loading/error states, empty results and match explanations. |
| `pubspec.yaml` | Registered the trained model and destination catalogue as Flutter assets. |

All V2 features are retained.

### Step 4 — Testing and bug fixes

We validated 100,000 candidate pairs, evaluated 5,157 held-out samples and tested 18 realistic scenarios (budget, season, feedback and no eligible cities). The JSON reproduced all 205 eligible PyTorch predictions with identical rankings and maximum error below 0.000001.

| Problem found | Fix |
|---|---|
| Features did not fully match the training inputs. | Unified the feature encoding with the 80-feature specification. |
| Invalid or over-budget recommendations could appear. | Applied all hard constraints before ranking. |
| Manual score adjustments changed the model output. | Removed artificial score adjustments and rule-based fallback ranking. |
| Selected dates could conflict with the preferred season. | Derive the effective season from the trip start date. |
| Model loading and empty results needed clearer handling. | Added loading, retry and no-match states without bypassing constraints. |

An automated Dart test compares the application's features, costs, filters and predictions against Python reference data:

```bash
flutter test test/roam_mlp_parity_test.dart
```

Python checks passed. Flutter test and final UI results must be verified locally; see the [submission checklist](SUBMISSION_CHECKLIST.md).

**Known limitations:**

- Travel costs and transport availability are estimates. We use a consistent mock catalogue and constraint filtering instead of live travel services.
- Remote destination photos may fail to load. Offline illustrations are provided as a fallback.
- Authentication and community features remain session-based prototypes, and the model is trained on synthetic preferences rather than real traveler interactions.

Any additional unresolved bugs identified during final device testing should be documented here together with attempted fixes.

### Step 5 — GitHub submission

Submit V3 on the private repository's `main` branch, including the code, data, model and validation results. Preserve V1 tags and the V2 report. See the [submission checklist](SUBMISSION_CHECKLIST.md) for push instructions.

## Run the application

Requirements: Flutter SDK and Google Chrome.

```bash
git clone https://github.com/nikwilldoit/Analitiki_Diadiktiou_Team91.git
cd Analitiki_Diadiktiou_Team91/roam_app
flutter pub get
flutter run -d chrome
```

No model retraining, Python server or API keys are required to run the application.

## Reproduce the ML pipeline

See the [ML instructions](machine_learning/README.md) for environment setup, data generation, training, model export and evaluation. The original model is already bundled with the app.

## Project information

**Course:** Analitiki Diadiktiou — Athens University of Economics and Business (AUEB)  
**Team:** 91  
**Technologies:** Flutter, Dart, Python, PyTorch, scikit-learn  
**Version:** V3 — Final Homework

Map data: Natural Earth. Destination photos: Wikimedia where available.
