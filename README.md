# ROAM - Your World, Your Story, Final Version HW3

> **Previous versions:** The original V1 (HW1) source code is available under [Releases](https://github.com/nikwilldoit/Analitiki_Diadiktiou_Team91/releases) and [Tags](https://github.com/nikwilldoit/Analitiki_Diadiktiou_Team91/tags). The [V2 report](https://github.com/nikwilldoit/Analitiki_Diadiktiou_Team91/blob/main/version_two_report.pdf) describes the improvements made based on user feedback (HW2).

ROAM is a Flutter travel application that combines a personal travel passport, destination discovery, personalized trip planning and a travel community. The final version (V3) integrates a trained machine learning recommender, replacing the previous rule-based destination ranking.

## Features

- **Travel Passport:** Interactive world map with visited, wishlist and planned countries.
- **Discover:** Explore 50 cities across 20 countries, with photos, attractions and travel tips.
- **Plan Trip:** Personalized destination recommendations based on budget, travel dates, preferences and travel history.
- **AI Copilot:** Interactive assistance with destination discovery and trip planning.
- **Community:** Share travel experiences, review destinations and find potential travel companions.
- **Profile:** Manage travel preferences, personal information and saved trips.

## Synthetic dataset

We generated 2,000 synthetic traveler profiles and combined them with the 50 destinations, producing 100,000 profile–destination pairs. Each eligible pair contains 80 input features and a synthetic suitability score between 0 and 1.

The features represent budget, trip duration, season, travel interests, companions, accommodation, transport, destination characteristics, travel history and feedback. Suitability labels are generated using simulated preference weights, interactions and noise.

After constraint filtering, 29,887 eligible pairs remained. The data were split by traveler profile to prevent data leakage between sets.

| Dataset | Profiles | Eligible pairs |
|---|---:|---:|
| Training (70%) | 1,400 | 20,546 |
| Validation (15%) | 300 | 4,184 |
| Test (15%) | 300 | 5,157 |

## Recommendation model

The recommender is a supervised Multi-Layer Perceptron (MLP) trained in PyTorch to predict the suitability of each eligible destination.

- **Architecture:** 80 → 128 → 64 → 32 → 1
- **Activations:** ReLU hidden layers and sigmoid output
- **Regularization:** Batch normalization and dropout (0.2)
- **Training:** MSE loss, AdamW, learning rate 0.001, batch size 256, up to 60 epochs with early stopping (patience 10)
- **Preprocessing:** StandardScaler fitted only on the training set

### Evaluation results

| Metric | Mean baseline | MLP |
|---|---:|---:|
| RMSE | 0.16919 | **0.06514** |
| MAE | 0.13947 | **0.04851** |
| R² | - | **0.85082** |
| NDCG@5 | - | **0.99329** |
| Top-1 agreement | - | **61.13%** |

The model reduces RMSE by 61.5% and MAE by 65.2% compared with the training-mean baseline. Ranking metrics are calculated over 247 test profiles with at least two eligible destinations. These results measure performance against synthetic suitability labels.

## Model integration

ROAM uses a hybrid approach combining hard constraint filtering and learned destination ranking.

```text
Travel preferences and history
    → Constraint filtering
    → Feature encoding and scaling
    → Trained MLP
    → Top 5 recommended destinations
```

The system excludes cities that violate the user's budget, selected region or target city, transport compatibility, minimum trip duration or negative feedback. The remaining cities are ranked by the MLP's predicted suitability score.

The trained weights, biases and scaler parameters are stored in `roam_app/assets/roam_mlp_weights.json`. Batch normalization is folded into the exported dense layers, allowing the model to run directly in Dart without a server or Python installation. The app uses the same destination catalogue and feature definitions as the training pipeline.

## Changes in V3

| File | Changes |
|---|---|
| `roam_mlp.dart` | Model loading, input scaling and neural network inference. |
| `roam_features.dart` | Shared feature definitions, destination metadata and hard constraint checks. |
| `core.dart` | Replaced the previous ranking with MLP inference; integrated travel history, feedback and date-based season handling. |
| `planner.dart` | Updated recommendation cards, match explanations, loading and error states, and no-result handling. |
| `pubspec.yaml` | Registered the trained model and destination catalogue as assets. |

The passport, Discover, Community, Profile and Copilot features remain available.

## Testing and fixes

The dataset was validated across all 100,000 candidate pairs. The trained JSON model was evaluated on 5,157 held-out samples and 18 travel scenarios covering budget, region, preferences, seasonal travel, feedback and empty results. All 205 eligible reference predictions from PyTorch were reproduced with identical rankings and a maximum numerical difference below 0.000001.

The following issues were addressed during integration:

- Inconsistent feature encoding was replaced with the exact training specification.
- Invalid or over-budget recommendations were eliminated by applying hard constraints before ranking.
- Manual score adjustments and rule-based fallback ranking were removed.
- The effective season is now derived from selected travel dates.
- Loading, retry and empty-result states were added so that the app does not silently bypass its constraints.

An automated Flutter parity test is included at `test/roam_mlp_parity_test.dart`. It compares feature vectors, estimated costs, eligibility, model predictions and rankings against Python reference data. Both Python validation and the automated Flutter parity test passed successfully. All 83 hard constraint checks and 5 soft expectation checks were satisfied, confirming consistency between the trained PyTorch model and its on-device Dart implementation. Detailed evaluation results are available in validation_results.

### Known limitations

- Travel costs and transport availability are estimates, not live booking data. A consistent catalogue and constraint checks are used to prevent recommendations that violate the estimated budget or travel requirements.
- External destination photos can fail to load. Offline illustrations are provided as a fallback.
- Authentication and community interactions remain session-based prototypes. The recommender is trained on synthetic preferences rather than real traveler interactions.

## Getting started

**Requirements:** Flutter SDK and Google Chrome.

```bash
git clone https://github.com/nikwilldoit/Analitiki_Diadiktiou_Team91.git
cd Analitiki_Diadiktiou_Team91/roam_app
flutter pub get
flutter run -d chrome
```

The trained model is already bundled with the application. No retraining, Python server or API keys are required.

## Project structure

- `roam_app/` - Flutter application, trained model assets and automated tests.
- `machine_learning/` - Synthetic datasets, data generation, training, export and evaluation scripts, and validation results. See the [ML documentation](machine_learning/README.md) for reproduction instructions.

## Project information

**Course:** Analitiki Diadiktiou - Athens University of Economics and Business (AUEB)  
**Team:** 91  
**Technologies:** Flutter, Dart, Python, PyTorch, scikit-learn  
**Version:** V3 (Final Homework)

Map data: Natural Earth. Destination photos: Wikimedia where available.
