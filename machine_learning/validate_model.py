"""ROAM V3: test the trained recommender using held-out data and hand-written trips.

Copy this file beside generate_data.py, destinations.json, feature_manifest.json,
best_roam_mlp.pt and scaler.pkl. Run:
    python validate_model.py
Optional:
    python validate_model.py --constraints-only
    python validate_model.py --model path/to/best_roam_mlp.pt --scaler path/to/scaler.pkl
    python validate_model.py --skip-heldout

Use only your own trusted scaler.pkl (joblib/pickle files can execute code).
No training is performed. Real-life-style scenarios are hypothetical, not real
user ratings. Prices, routing and durations follow the ROAM V3 mock catalogue.
"""
from __future__ import annotations

import argparse
import csv
import json
import math
from collections import Counter
from datetime import date, timedelta
from pathlib import Path

from generate_data import constraints, effective_season, features, history, trip_cost

ROOT = Path(__file__).resolve().parent


def profile(name, **changes):
    """Same field names and categorical values as the Flutter/data contract."""
    p = {
        "profile_id": name, "split": "scenario",
        "budget": 1100, "days": 5, "companions": "Solo",
        "region": "Europe", "vibe": "culture", "season": "Anytime",
        "start_date": "", "end_date": "", "accommodation": "Hotel",
        "hotel": "Comfort", "transport": "Flight",
        "local_transport": "Public transit", "activities": [],
        "travel_categories": [], "stamps": {}, "feedback": {},
        "target_id": None,
    }
    p.update(changes)
    if p["start_date"]:
        start = date.fromisoformat(p["start_date"])
        p["end_date"] = (start + timedelta(days=p["days"] - 1)).isoformat()
    return p


def scenarios():
    """Manually specified test cases, not sampled from training/test CSVs."""
    student = profile("student", budget=500, days=4, vibe="adventure",
                      season="Spring", accommodation="Hostel", hotel="Budget",
                      local_transport="Walking", activities=["Hiking", "Nature"],
                      travel_categories=["Backpackers"])
    foodie = profile("foodie", budget=1000, days=5, companions="Couple",
                     vibe="food", season="Autumn", activities=["Local food", "Museums"],
                     travel_categories=["Food Lovers"], stamps={"it": "wishlist"})
    japan = profile("japan", budget=2800, days=9, region="Asia", companions="Couple",
                    vibe="culture", season="Spring", activities=["Museums", "Local food"],
                    travel_categories=["Culture Lovers"], stamps={"jp": "wishlist"})
    return [
        ("student", "Student: budget hostel and outdoor weekend", student),
        ("student_more_budget", "Same student, larger budget",
         dict(student, profile_id="student_more_budget", budget=1000)),
        ("foodie", "Couple: autumn food and culture, Italy on wishlist", foodie),
        ("foodie_like_rome", "Same couple taps More like this on Rome",
         dict(foodie, profile_id="foodie_like_rome", feedback={"it": 1})),
        ("foodie_dislike_rome", "Same couple taps Not for me on Rome",
         dict(foodie, profile_id="foodie_dislike_rome", feedback={"it": -1})),
        ("culture_switch", "Same couple switches interest to culture",
         dict(foodie, profile_id="culture_switch", vibe="culture",
              activities=["Museums"], travel_categories=["Culture Lovers"])),
        ("friends_summer", "Friends: beach, nightlife and summer dates",
         profile("friends_summer", budget=1000, days=5, companions="Friends",
                 vibe="relaxing", season="Winter", start_date="2027-07-14",
                 activities=["Beach", "Nightlife"], accommodation="Apartment",
                 travel_categories=["Nature Lovers"])),
        ("family", "Family: European cultural holiday",
         profile("family", budget=1500, days=7, companions="Family",
                 activities=["Museums", "Nature"], accommodation="Apartment",
                 travel_categories=["Culture Lovers"])),
        ("northern_adventure", "Adventure holiday: winter nature and rental car",
         profile("northern_adventure", budget=2200, days=6, companions="Friends",
                 vibe="adventure", season="Winter", local_transport="Rental car",
                 activities=["Hiking", "Nature"], travel_categories=["Adventure Travelers"])),
        ("japan", "Asia: cherry-blossom season, Japan on wishlist", japan),
        ("kyoto_only", "Same Asia trip: Kyoto chosen explicitly",
         dict(japan, profile_id="kyoto_only", target_id="jp")),
        ("kyoto_rejected", "Kyoto chosen but also excluded via negative feedback",
         dict(japan, profile_id="kyoto_rejected", target_id="jp", feedback={"jp": -1})),
        ("asia_relax", "Asia: resort holiday, beach and wellness",
         profile("asia_relax", budget=3000, days=9, region="Asia", companions="Couple",
                 vibe="relaxing", season="Winter", accommodation="Resort", hotel="Luxury",
                 activities=["Beach", "Wellness"], travel_categories=["Luxury Travelers"])),
        ("roadtrip", "European road trip: no flight, six days",
         profile("roadtrip", budget=1000, days=6, companions="Friends",
                 transport="Road trip", local_transport="Rental car",
                 activities=["Museums", "Local food"])),
        ("north_america", "North America only: eight days",
         profile("north_america", budget=3000, days=8, region="North America",
                 vibe="culture", activities=["Museums", "Shopping"])),
        ("americas", "Same trip, both North and South America allowed",
         profile("americas", budget=3000, days=8, region="Americas",
                 vibe="culture", activities=["Museums", "Shopping"])),
        ("impossible_budget", "No matches: Australia on EUR 300",
         profile("impossible_budget", budget=300, days=8, region="Oceania",
                 hotel="Budget", accommodation="Hostel")),
        ("impossible_duration", "No matches: one-day trip to Australia",
         profile("impossible_duration", budget=6000, days=1, region="Oceania")),
    ]


def load_predictor(model_path: Path, scaler_path: Path, columns: list[str]):
    """Recreate EXACTLY the network and StandardScaler in the supplied training script."""
    import joblib
    import numpy as np
    import torch
    from torch import nn

    class RoamMLP(nn.Module):
        def __init__(self, in_features: int):
            super().__init__()
            self.net = nn.Sequential(
                nn.Linear(in_features, 128),
                nn.BatchNorm1d(128),
                nn.ReLU(),
                nn.Dropout(0.2),
                nn.Linear(128, 64),
                nn.BatchNorm1d(64),
                nn.ReLU(),
                nn.Dropout(0.2),
                nn.Linear(64, 32),
                nn.ReLU(),
                nn.Linear(32, 1),
                nn.Sigmoid(),
            )

        def forward(self, x):
            return self.net(x)

    if not model_path.is_file() or not scaler_path.is_file():
        raise FileNotFoundError(f"Expected trained model and scaler: {model_path}, {scaler_path}")
    torch.set_num_threads(1)
    model = RoamMLP(len(columns)).cpu()
    model.load_state_dict(torch.load(model_path, map_location="cpu", weights_only=True), strict=True)
    model.eval()                         # disables dropout; BatchNorm uses learned running stats
    scaler = joblib.load(scaler_path)      # load only your own trusted artifact
    if scaler.n_features_in_ != len(columns):
        raise ValueError(f"Scaler expects {scaler.n_features_in_} features, expected {len(columns)}")
    if hasattr(scaler, "feature_names_in_") and list(scaler.feature_names_in_) != columns:
        raise ValueError("Scaler's feature order does not match feature_manifest.json")
    if not np.all(np.isfinite(scaler.mean_)) or not np.all(np.isfinite(scaler.scale_)):
        raise ValueError("Non-finite scaler parameters")
    if np.any(scaler.scale_ <= 0):
        raise ValueError("Invalid scaler scale")

    def predict(rows):
        if len(rows) == 0:
            return []
        x = np.asarray(rows, dtype=np.float32)
        if x.ndim != 2 or x.shape[1] != len(columns):
            raise ValueError(f"Invalid model input shape: {x.shape}")
        if not np.isfinite(x).all():
            raise ValueError("Non-finite input features")
        # Never fit the scaler again.
        x = np.asarray(scaler.transform(x), dtype=np.float32)
        with torch.inference_mode():
            result = model(torch.from_numpy(x)).numpy().ravel()
        if len(result) != len(rows) or not np.isfinite(result).all():
            raise ValueError("Non-finite or incorrectly shaped model output")
        if np.any(result < 0) or np.any(result > 1):
            raise ValueError("Scores must be in [0,1] after the sigmoid")
        return result.tolist()

    print(f"Loaded trained model: {model_path}")
    print(f"Loaded original StandardScaler: {scaler_path}")
    print(f"Architecture: 80 -> 128 -> 64 -> 32 -> 1 | CPU eval mode")
    print(f"Trainable parameters: {sum(p.numel() for p in model.parameters()):,}")
    return predict


def rank(profile, catalogue, columns, predict=None):
    """Hard-filter before inference, reuse the generator's exact 80 features."""
    h = history(profile, catalogue)
    eligible, rejected, rows = [], {}, []
    for city in catalogue:
        flags = constraints(profile, city)
        failures = [flag for flag, passed in flags.items() if not passed]
        if failures:
            rejected[city["id"]] = failures
            continue
        f = features(profile, city, h)
        if list(f) != columns:
            raise ValueError("Feature order mismatch between the generator and manifest")
        rows.append([round(f[k], 8) for k in columns])  # same rounding as dataset CSV
        travel, stay, other = trip_cost(profile, city)
        eligible.append({
            "id": city["id"], "city": city["city"], "country": city["country"],
            "region": city["region"], "cost": travel + stay + other,
            "travel_cost": travel, "stay_cost": stay, "other_cost": other,
            "vibe": city["vibe"], "activity_fit": round(f["activity_fit"], 4),
            "season_fit": round(f["season_fit"], 4), "score": None,
        })
    if predict is not None and rows:
        for item, score in zip(eligible, predict(rows), strict=True):
            item["score"] = float(score)
        eligible.sort(key=lambda item: (-item["score"], item["city"], item["id"]))
    else:
        eligible.sort(key=lambda item: (item["cost"], item["city"], item["id"]))
    return {"profile": profile, "effective_season": effective_season(profile),
            "eligible_count": len(eligible), "ranked": eligible, "rejected": rejected}


def check_cases(results, *, model_available):
    """Hard conditions must pass; subjective ranking expectations are separate."""
    checks = []

    def check(name, passed, kind="HARD"):
        checks.append({"kind": kind, "name": name, "passed": bool(passed)})

    def ids(name):
        return {r["id"] for r in results[name]["ranked"]}

    def find_score(name, cid):
        return next((r["score"] for r in results[name]["ranked"] if r["id"] == cid), None)

    for name, result in results.items():
        p, ranked = result["profile"], result["ranked"]
        eligible = {r["id"] for r in ranked}
        rejected = set(result["rejected"])
        check(name + ": complete disjoint eligible/rejected catalogue",
              len(eligible) + len(rejected) == 50 and not eligible & rejected
              and len(eligible) == len(ranked))
        check(name + ": no over-budget recommendations",
              all(r["cost"] <= p["budget"] for r in ranked))
        check(name + ": all explicit targets and feedback respected",
              all((p["target_id"] is None or r["id"] == p["target_id"])
                  and p["feedback"].get(r["id"]) != -1 for r in ranked))
        if model_available:
            scores = [r["score"] for r in ranked]
            check(name + ": finite scores in range and sorted",
                  all(math.isfinite(s) and 0 <= s <= 1 for s in scores)
                  and all(a >= b for a, b in zip(scores, scores[1:])))

    check("Budget expansion never removes eligible cities",
          ids("student") < ids("student_more_budget"))
    check("Student can travel to Athens; cannot afford Paris on this request",
          "gr" in ids("student") and "fr" not in ids("student"))
    check("Rome excluded only after Not for me",
          "it" in ids("foodie") and ids("foodie_dislike_rome") == ids("foodie") - {"it"})
    check("More like this does not change hard eligibility",
          ids("foodie") == ids("foodie_like_rome"))
    check("Explicit Kyoto target returns Kyoto alone", ids("kyoto_only") == {"jp"})
    check("Rejected explicit target returns no alternatives", not ids("kyoto_rejected"))
    check("Road trip excludes islands/UK/long-distance land trips",
          "gr" in ids("roadtrip") and not ids("roadtrip") & {"is", "is-akureyri", "gr-chania", "gbr-london", "pt", "jp"})
    check("North America excludes Brazil; Americas includes North and South",
          "bra-rio" not in ids("north_america") and "bra-rio" in ids("americas")
          and "ca" in ids("north_america") and ids("north_america") < ids("americas"))
    check("Insufficient budget produces no matches", not ids("impossible_budget"))
    check("Insufficient duration produces no matches", not ids("impossible_duration"))
    check("Actual July dates override the selected Winter season",
          results["friends_summer"]["effective_season"] == "Summer")

    if model_available:
        before = find_score("foodie", "it")
        after = find_score("foodie_like_rome", "it")
        check("Positive feedback should generally increase Rome's score",
              before is not None and after is not None and after > before, "SOFT")
        check("Food-focused couple: at least one food-vibe city in top 3",
              any(r["vibe"] == "food" for r in results["foodie"]["ranked"][:3]), "SOFT")
        check("Adventure traveller: at least one adventure city in top 5",
              any(r["vibe"] == "adventure" for r in results["northern_adventure"]["ranked"][:5]), "SOFT")
        check("Asia relaxation: at least one relaxing city in top 5",
              any(r["vibe"] == "relaxing" for r in results["asia_relax"]["ranked"][:5]), "SOFT")
        check("Changed preferences alter the top-5 ranking",
              [r["id"] for r in results["foodie"]["ranked"][:5]] !=
              [r["id"] for r in results["culture_switch"]["ranked"][:5]], "SOFT")
        print(f"Rome score before/after positive feedback: {before:.4f} -> {after:.4f}")
    return checks


def heldout_metrics(columns, predict, manifest):
    """Evaluate the pre-existing synthetic test set; no fitting or tuning."""
    import numpy as np
    import pandas as pd
    from sklearn.metrics import mean_absolute_error, mean_squared_error, r2_score, ndcg_score

    test = pd.read_csv(ROOT / "data/test.csv")
    train = pd.read_csv(ROOT / "data/train.csv", usecols=["profile_id", manifest["target"]])
    val = pd.read_csv(ROOT / "data/validation.csv", usecols=["profile_id"])
    if set(test.profile_id) & (set(train.profile_id) | set(val.profile_id)):
        raise ValueError("Profile leakage: test overlaps train/validation")
    y = test[manifest["target"]].to_numpy(dtype=np.float64)
    pred = np.asarray(predict(test[columns].to_numpy(dtype=np.float32)), dtype=np.float64)
    baseline = np.full(y.shape, train[manifest["target"]].mean())  # training mean only
    test = test.assign(prediction=pred)
    ndcg, top1 = [], []
    for _, group in test.groupby("profile_id"):
        if len(group) < 2:
            continue  # singleton rankings are trivial
        actual = group[manifest["target"]].to_numpy()
        predicted = group.prediction.to_numpy()
        ndcg.append(float(ndcg_score(actual.reshape(1, -1), predicted.reshape(1, -1), k=5)))
        top1.append(float(np.isclose(actual[np.argmax(predicted)], np.max(actual))))
    return {
        "samples": len(test), "profiles_with_test_candidates": int(test.profile_id.nunique()),
        "ranking_profiles_with_at_least_two_candidates": len(ndcg),
        "rmse": float(np.sqrt(mean_squared_error(y, pred))),
        "mae": float(mean_absolute_error(y, pred)),
        "r2": float(r2_score(y, pred)),
        "mean_ndcg_at_5": float(np.mean(ndcg)) if ndcg else None,
        "top1_agreement": float(np.mean(top1)) if top1 else None,
        "training_mean_baseline_rmse": float(np.sqrt(mean_squared_error(y, baseline))),
        "training_mean_baseline_mae": float(mean_absolute_error(y, baseline)),
        "ndcg_note": "Linear synthetic score relevance; average per profile with >=2 feasible cities.",
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--model", type=Path, default=ROOT / "best_roam_mlp.pt")
    parser.add_argument("--scaler", type=Path, default=ROOT / "scaler.pkl")
    parser.add_argument("--constraints-only", action="store_true",
                        help="Verify scenario constraints without PyTorch/model; NOT a model test.")
    parser.add_argument("--skip-heldout", action="store_true")
    parser.add_argument("--output", type=Path, default=ROOT / "validation_results")
    args = parser.parse_args()
    catalogue = json.loads((ROOT / "destinations.json").read_text(encoding="utf-8"))
    manifest = json.loads((ROOT / "feature_manifest.json").read_text(encoding="utf-8"))
    columns = manifest["features"]
    if len(catalogue) != 50 or len(columns) != manifest["feature_count"] or len(columns) != 80:
        raise ValueError("Expected the ROAM V3 50-city catalogue and 80-input manifest")
    predictor = None if args.constraints_only else load_predictor(args.model, args.scaler, columns)
    results = {}
    output_rows = []
    top_rows = []
    print("\n" + "=" * 78)
    print("ROAM: HAND-WRITTEN REAL-LIFE-STYLE SCENARIOS")
    if predictor is None:
        print("CONSTRAINTS ONLY: eligible candidates sorted by cost, no MLP rankings.")
    for key, description, u in scenarios():
        r = rank(u, catalogue, columns, predictor)
        r["description"] = description
        results[key] = r
        print(f"\n--- {description} ({key}) ---")
        print(f"EUR {u['budget']} | {u['days']} days | {u['region']} | {u['companions']} | "
              f"{u['vibe']} | {r['effective_season']} | {u['transport']}")
        print(f"{u['accommodation']} / {u['hotel']} / {u['local_transport']} | Activities: {', '.join(u['activities']) or 'Any'}")
        print(f"Eligible cities: {r['eligible_count']}/50")
        if not r["ranked"]:
            reasons = Counter(flag for flags in r["rejected"].values() for flag in flags)
            print("NO MATCHES (correct behavior when constraints cannot be met).")
            print("Failed constraint counts (may overlap):", dict(reasons))
        for index, row in enumerate(r["ranked"], 1):
            record = {"scenario": key, "rank": index, **row}
            output_rows.append(record)
            if index <= 5:
                top_rows.append(record)
                score = "-" if row["score"] is None else f"{100 * row['score']:.1f}%"
                print(f"{index}. {row['city']}, {row['country']} | EUR {row['cost']} | "
                      f"ML match {score} | {row['vibe']} | activity fit {row['activity_fit']:.2f}")
    print("\n--- CHECKS ---")
    checks = check_cases(results, model_available=predictor is not None)
    for c in checks:
        status = "PASS" if c["passed"] else ("REVIEW" if c["kind"] == "SOFT" else "FAIL")
        if not c["passed"] or c["name"].split(":")[0] not in results:
            print(f"[{status}] [{c['kind']}] {c['name']}")
    hard = [c for c in checks if c["kind"] == "HARD"]
    soft = [c for c in checks if c["kind"] == "SOFT"]
    print(f"Hard checks: {sum(c['passed'] for c in hard)}/{len(hard)} passed")
    if soft:
        print(f"Qualitative expectations: {sum(c['passed'] for c in soft)}/{len(soft)} met (review, not hard accuracy criteria)")
    metrics = None
    if predictor is not None and not args.skip_heldout:
        metrics = heldout_metrics(columns, predictor, manifest)
        print("\n--- HELD-OUT SYNTHETIC TEST SET ---")
        for key, value in metrics.items():
            print(f"{key}: {value:.5f}" if isinstance(value, float) else f"{key}: {value}")
    args.output.mkdir(parents=True, exist_ok=True)
    fields = ["scenario", "rank", "id", "city", "country", "region", "cost", "travel_cost",
              "stay_cost", "other_cost", "vibe", "activity_fit", "season_fit", "score"]
    for filename, rows in [("top5.csv", top_rows), ("all_rankings.csv", output_rows)]:
        with (args.output / filename).open("w", newline="", encoding="utf-8-sig") as file:
            writer = csv.DictWriter(file, fieldnames=fields)
            writer.writeheader()
            writer.writerows(rows)
    report = {
        "model_evaluated": predictor is not None,
        "model_path": str(args.model) if predictor is not None else None,
        "scaler_path": str(args.scaler) if predictor is not None else None,
        "hard_checks_passed": sum(c["passed"] for c in hard),
        "hard_checks_total": len(hard),
        "soft_expectations_met": sum(c["passed"] for c in soft),
        "soft_expectations_total": len(soft),
        "checks": checks, "heldout_synthetic_metrics": metrics, "scenarios": results,
        "disclaimer": "Hand-written hypothetical profiles, mock destination costs. Suitability is not a calibrated booking probability.",
    }
    (args.output / "report.json").write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Saved results to {args.output}")
    return 0 if all(c["passed"] for c in hard) else 1


if __name__ == "__main__":
    raise SystemExit(main())
