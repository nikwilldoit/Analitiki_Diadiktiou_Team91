# ROAM V3 — Corrected on-device MLP integration

The user-provided trained model JSON is unchanged. The Python forward pass using
the JSON, its StandardScaler and the original 80 features reproduced all 205
previously recorded PyTorch scores (18 hypothetical user scenarios): mean
absolute numerical difference 1.3752e-7, maximum difference 7.6092e-7, and all
rankings identical. The metadata and catalogue were checked against the
training dataset and the current Flutter source.

## Installation

This is an overlay for the existing Flutter project, not a standalone Flutter
project. From this ZIP, copy `lib/`, `assets/`, `test/` and `pubspec.yaml`
to the existing Flutter project root (merge directories, replace matching
files; retain platform directories, unrelated assets and tests). If your current
pubspec has other changes, instead merge the two model assets into the existing
`flutter: assets:` section.

Run:

```powershell
flutter pub get
flutter test test/roam_mlp_parity_test.dart
flutter run -d chrome
```

The Flutter/Dart SDK was unavailable in the preparation environment. The
included Flutter parity test must be run on your machine before claiming
end-to-end parity. It checks all 900 profile/city pairs for feature vectors,
estimated costs and hard constraints, the 205 eligible PyTorch scores within
2e-6 and the complete and top-5 rankings. No retraining or backend is needed.

## Corrections

- Replaced both inconsistent feature builders with one exact 80-feature
  implementation. Missing or unexpected features fail instead of using zero.
- Added the original 50-city training catalogue as an asset, including activity,
  season, companion, transport and duration metadata. Catalogue order, IDs,
  expected costs, vibes and regions are checked on load.
- Applied all six original constraint flags before evaluating the model.
- Removed artificial feedback adjustments, score clipping, and untrained
  rule-based fallback. Feedback is an original model input; negative feedback
  filters cities. Rank by full-precision score and display one decimal place.
- Use explicit dates to determine season; preserve inclusive duration.
- Load model once per store, validate the architecture and scaler, and show
  loading/error information rather than pretend that the model is active.
- Replaced misleading rule-based explanation bars with factual match reasons.
- Model runs on-device using pure Dart math; remote destination photos may still
  require network connectivity. Costs and transport accessibility are synthetic,
  not live bookings or verified routing data.

## Source and model assets

- `assets/roam_mlp_weights.json`: user-provided trained MLP export
  (80 → 128 → 64 → 32 → 1; ReLU and sigmoid). The exported dense layers
  numerically reproduce the supplied original PyTorch predictions, consistent
  with BatchNorm being folded into the corresponding linear layers.
- `assets/roam_destinations.json`: original training destination catalogue.
- `test/fixtures/roam_parity.json`: exact Python feature/constraint references
  and previous PyTorch prediction CSV values, manually authored test profiles.
- Keep the original .pt, scaler.pkl, training and export scripts separately in
  the repository for reproducibility. Only the JSON assets are needed at
  Flutter runtime. The .pt/scaler and exporter were not uploaded for this check.
