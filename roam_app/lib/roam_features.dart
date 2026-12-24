import 'roam_mlp.dart';
import 'main.dart'; // Για RoamStore, Destination, TravelVibe, κ.λπ.

class RoamFeatureBuilder {
  /// Επιστρέφει vector 80 doubles στην ΑΚΡΙΒΗ σειρά του model.features.
  static List<double> build({
    required RoamMlpModel model,
    required RoamStore store,
    required Destination place,
  }) {
    final estCost = store.travelCost(place) +
        store.stayCost(place) +
        store.otherCost(place);
    final budgetRatio =
        store.budget > 0 ? estCost / store.budget : 1.0;

    final regionLower = place.region.toLowerCase();
    final vibeName = place.vibe.name.toLowerCase();
    final userVibe = store.vibe.name.toLowerCase();
    final seasonLower = store.season.toLowerCase();
    final companionsLower = store.companions.toLowerCase();
    final hotelLower = store.hotel.toLowerCase();
    final accLower = store.accommodation.toLowerCase();
    final transportLower = store.transport.toLowerCase();

    final raw = <String, double>{
      // --- Numeric user & trip features ---
      'budget': store.budget.toDouble(),
      'user_budget': store.budget.toDouble(),
      'days': store.days.toDouble(),
      'trip_days': store.days.toDouble(),
      'duration': store.days.toDouble(),
      'flight_estimate': place.flightEstimate.toDouble(),
      'daily_estimate': place.dailyEstimate.toDouble(),
      'estimated_cost': estCost.toDouble(),
      'budget_ratio': budgetRatio.clamp(0.0, 3.0),
      'within_budget': estCost <= store.budget ? 1.0 : 0.0,
      'lon': place.lon,
      'lat': place.lat,
      'visited_count': store.visitedCount.toDouble(),
      'wished_count': store.wishedCount.toDouble(),

      // --- Exact match signals ---
      'vibe_match': place.vibe == store.vibe ? 1.0 : 0.0,
      'region_match':
          (store.region == 'Anywhere' || store.region == place.region)
              ? 1.0
              : 0.0,
      'is_wishlisted': store.status(place.id) == Stamp.wishlist ? 1.0 : 0.0,
      'is_visited': store.status(place.id) == Stamp.visited ? 1.0 : 0.0,
      'user_feedback': (store.tripFeedback[place.id] ?? 0).toDouble(),

      // --- One-hot examples (προσάρμοσέ τα στα ακριβή ονόματα του feature_manifest.json) ---
      'vibe_$userVibe': 1.0,
      'dest_vibe_$vibeName': 1.0,
      'region_$regionLower': 1.0,
      'season_$seasonLower': 1.0,
      'companions_$companionsLower': 1.0,
      'hotel_$hotelLower': 1.0,
      'accommodation_$accLower': 1.0,
      'transport_$transportLower': 1.0,
    };

    // Activities one-hot (από το activityOptions του v2_data.dart)
    for (final act in activityOptions) {
      final key = act.toLowerCase().replaceAll(' ', '_');
      raw['activity_$key'] = store.activities.contains(act) ? 1.0 : 0.0;
    }

    // Εξαγωγή στην ΑΚΡΙΒΗ σειρά του model.features (80 στοιχεία)
    return model.features.map((name) => raw[name] ?? 0.0).toList();
  }
}