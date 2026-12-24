# ROAM V3 - Dataset

| File | Description |
|---|---|
| `profiles.jsonl` | Contains 2,000 synthetic traveler profiles. |
| `candidate_pairs.csv` | Contains all 100,000 traveler–destination pairs, including features, estimated costs and constraint flags. |
| `train.csv` | Contains 20,546 samples used to train the MLP. |
| `validation.csv` | Contains 4,184 samples used for validation and early stopping. |
| `test.csv` | Contains 5,157 samples used for final model evaluation. |
| `summary.json` | Contains dataset statistics, split sizes and constraint failure counts. |


## Validation Results

| File | Description |
|---|---|
| `report.json` | Model evaluation metrics and results of all validation scenarios. |
| `all_rankings.csv` | Complete ranked recommendations for all eligible destinations across 18 travel scenarios. |
| `top5.csv` | Up to five highest-ranked recommendations per scenario. |

All 83 hard constraint checks and 5 soft expectation checks passed successfully.
