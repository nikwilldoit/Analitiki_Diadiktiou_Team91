# ROAM V3 — Synthetic recommender dataset (Step 1)

This package implements Step 1 of the final coursework: data generation for a
content-based destination recommender. It uses the 50 city IDs, 20 countries,
descriptions, coordinates, activity names, primary vibes, and indicative
travel/daily costs from the archived ROAM V2 Flutter code (`lib/core.dart`,
`lib/v2_data.dart`, and `lib/planner.dart`). It is a synthetic experiment, not
a survey, live travel search, or real booking dataset. No personal data is used.
The MLP is **not trained yet**.

## Files
- `setup_env.py`: one-command local environment creation and CPU ML package installation.
- `requirements.txt`: helper libraries for the upcoming training stage.
- `destinations.json`: all 50 original cities, with mock activity, seasonal,
  companion, local transport, ideal-duration and accessibility priors.
- `build_catalog.py`: reproducible extraction from the V2 Dart sources and additional
  explicitly declared synthetic priors. Already run; no source files are needed
  to regenerate the dataset unless the Flutter catalogue changes.
- `generate_data.py`: reproducible profile generation, hard constraints, feature
  extraction and synthetic score generation.
- `data/profiles.jsonl`: one complete preference/history record per profile.
- `data/candidate_pairs.csv`: one row for every profile-city pair, including
  individual constraint flags. Ineligible pairs have an empty suitability score.
  This is the audit table, not a training input.
- `data/train.csv`, `data/validation.csv`, `data/test.csv`: only eligible pairs,
  assigned by user profile (70% / 15% / 15%). The cities deliberately occur in
  every split because future users rank the same catalogue.
- `feature_manifest.json`: exact ordered input columns and target.
- `data/summary.json`: generated statistics.
- `validate_data.py`, `validation_report.json`: consistency checks and their results.
- `inference_fixtures.json`: known Python cost, constraint and feature vectors
  for future Flutter parity tests.

## Setup (Windows, macOS or Linux)

Install 64-bit Python 3.10 or later (3.11 or 3.12 recommended). Open a terminal
in the extracted ZIP folder and run:

```powershell
python setup_env.py
```

This creates a local `.venv`, installs NumPy, pandas, scikit-learn and CPU-only
PyTorch, verifies imports and runs a CPU tensor smoke test. The ML libraries
are preparation for the upcoming training step; Step 1 alone requires no
third-party packages. Internet access is needed for full setup.

If you only want the data generation environment without downloading ML
libraries, run `python setup_env.py --data-only`.

The virtual environment is ignored by Git and should not be committed.
There is no need to activate it or change PowerShell execution policy.

## Reproduce locally

Windows (PowerShell):

```powershell
.\.venv\Scripts\python.exe generate_data.py --profiles 2000 --seed 42
.\.venv\Scripts\python.exe validate_data.py
```

macOS/Linux:

```bash
./.venv/bin/python generate_data.py --profiles 2000 --seed 42
./.venv/bin/python validate_data.py
```

The dataset is already generated; these commands reproduce and validate it.
If Python is not found on Windows, try `py -3 setup_env.py` instead.

The optional catalogue extraction command is:
```bash
python build_catalog.py --lib path/to/roam/lib
```
Run it only when the V2 catalogue needs to be rebuilt; the annotations must be
reviewed if new cities are added. To modify the generator, review the data
contract before integrating the model.

## Dataset (seed 42)
| Split | Profiles | Candidate pairs | Eligible pairs |
|---|---:|---:|---:|
| Train | 1400 | 70000 | 20546 |
| Validation | 300 | 15000 | 4184 |
| Test | 300 | 15000 | 5157 |
| Total | 2000 | 100000 | 29887 |

70,113 pairs are ineligible under at least one hard constraint; 276 profiles
have no eligible destinations. This is intentional: the UI must handle empty
results instead of silently exceeding a budget. A total of 1,314 profiles
have five or more eligible options. All 50 cities occur among eligible pairs
in each split. The generator samples groups/preferences, date ranges,
passport stamps and feedback, includes cold-start profiles, and samples
budgets around plausible V2 estimates plus a broad background distribution.
The synthetic profile distribution is an assumption, not a population estimate.

## Hard constraints (applied before ML)
A candidate must pass **all** six checks:
1. Search region matches the destination. Preserve the V2 `Americas` labels,
   where Canadian/US cities have region Americas, but treat the search value
   Americas as both North and South America.
2. If a target city is selected via Discover, only that city is eligible.
3. Travel mode is supported by the mock catalogue. Flight means an air-based
   itinerary; land modes are conservatively supported only for mainland
   European destinations (not Iceland, UK or Chania).
4. Duration meets the synthetic minimum for that city and travel mode.
   Approximate minimum days are based on great-circle distance from Athens.
   They are not verified travel times.
5. The estimated total cost is **at or below** the user's per-person budget.
6. A destination explicitly marked "Not for me" is excluded until reset.

The model is never asked to learn these constraints. An infeasible row has
no target (not zero); it must not be passed into training or ranked by the app.
The initial target or search area is never relaxed automatically.

### Costs
This generator reproduces the V2 cost formula:
- Travel = round(base travel × mode multiplier: 1.0 / 0.85 / 0.75).
- Stay = round(daily × 0.55 × days × accommodation × comfort).
  Accommodation: Hotel 1.0, Hostel 0.50, Apartment 0.85, Resort 1.50.
  Comfort: Budget 0.75, Comfort 1.0, Luxury 1.65.
- Other = round(daily × 0.45 × days × local transport multiplier) +
  12 × number of selected activities × days.
  Local transport: Public transit 1.0, Rental car 1.45, Walking 0.80.
- Total = travel + stay + other. Positive values are rounded half-up, as
  Dart .round() does. Cost is per person and assumes Athens as in V2.

These are deliberately illustrative costs, not observed prices. The optional
profile country of origin in V2 is a personal profile setting, not a departure
airport; it is not used to invent alternative fares. If departure-city
selection or live pricing is added later, revise the cost model, data and tests.

## Model inputs and target
All currently relevant V2 planner settings are represented either in the
hard filters, in model features, in costs, or in raw profile context.
`feature_manifest.json` contains 80 numeric inputs in fixed order. They are
already encoded (several categorical fields are one-hot). Feature generation
is in `features()`. Fit any additional scaler on training rows only and export
its parameters with the model.

The candidate-pair CSV does not repeat names, email, raw dates or arbitrary
IDs as model features; join on `profile_id` and `destination_id` for context.
Do not pass target, constraint flags, metadata/IDs or split columns as inputs.
Date ranges override the preferred season using the start month in standard
calendar seasons; city scores account for southern-hemisphere context
subjectively. Travel-DNA aggregation mirrors V2's first city per country,
visited/wishlist/planned weights, feedback and category-vibe mapping, with
normalization by max absolute score (minimum denominator 1).

The target `suitability_score` is a synthetic rating between 0 and 1, *only
defined for eligible pairs*. The generator simulates a traveler by combining
vibe, activity, category, history, season, companion, local transport,
duration and price headroom with profile-specific random preference weights,
nonlinear interactions, and Gaussian noise. It is not the previous V2
rule-based score. Hidden simulator coefficients and noise are not model
features. Activity/season priors are authored subjective scores, not verified
real-world measurements.

A small supervised regression MLP will learn the simulated rating, then rank
eligible cities. Suggested network: 80 → 64 → 32 → 1, ReLU hidden layers,
sigmoid output, MSE loss. Report test MAE/RMSE and user-grouped NDCG@5
(with the convention for empty/singleton groups documented). Consider a
simple mean and/or linear baseline. Good held-out synthetic scores do not
establish real-world recommendation quality. This package deliberately
does not include a trained model or claim predictive accuracy.

## Required V3 integration changes (not yet implemented)
1. Use the same cost/filter definitions in Dart and verify them against
   `inference_fixtures.json`. V2 previously returned some over-budget trips;
   V3 must not. The duration/transport checks are new conservative mock rules.
2. If explicit dates are supplied, display the effective season derived from
   their start date; avoid conflicting season selections.
3. Load the catalogue priors and trained model parameters, compute the exact
   feature vector, and rank eligible destinations by the model output. Use
   city name/ID only for deterministic ties and display.
4. Display up to five results. Offer budget/region/duration/transport edits,
   clear target or reset feedback when there are no eligible results. Do not
   silently lower constraints. More like this updates history and reranks;
   Not for me excludes a city. Neither interaction retrains the network locally.
5. Label match scores as model suitability, not probability of a real booking.
   Keep explanations factual (budget fit, wishlist, explicit activity etc.);
   don't claim exact neural feature attribution from heuristics.
6. Keep the existing design. The V2 curated attraction/activity names are
   preserved in the catalogue for a simple algorithmic itinerary; producing a
   full schedule or more detailed verified activity catalogue is a separate
   feature, not the current MLP target. Profile account, map passport and
   Community/buddy filters remain independent. They don't require fake
   personal data to be included in this city recommender.

## Limitations
Synthetic labels reflect assumptions, and the same catalogue appears in all
splits. Evaluation tests generalization to simulated new travelers, not to
unknown cities or real people. Dates represent the start season, not every
day of a cross-season trip. No booking, live weather, real transport routing,
or departure-specific pricing. The non-flight and duration policy is a
documented mock approximation, not an actual route-availability guarantee.
