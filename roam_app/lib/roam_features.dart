part of 'main.dart';

/// Metadata and priors used when generating the original training dataset.
class RoamModelCatalog {
  final Map<String, Map<String, dynamic>> _byId;
  RoamModelCatalog._(this._byId);

  static Future<RoamModelCatalog> loadFromAssets() async {
    final raw = jsonDecode(await rootBundle.loadString(
        'assets/roam_destinations.json')) as List<dynamic>;
    final data = raw.map((v) => Map<String, dynamic>.from(v as Map)).toList();
    final places = DemoData.places;
    if (data.length != places.length) {
      throw const FormatException('Different training and application catalogues');
    }
    for (var i = 0; i < places.length; i++) {
      final d = data[i];
      final p = places[i];
      if (d['id'] != p.id || d['country_id'] != p.countryId ||
          d['region'] != p.region || d['vibe'] != p.vibe.name ||
          d['flight_estimate'] != p.flightEstimate ||
          d['daily_estimate'] != p.dailyEstimate) {
        throw FormatException('Training catalogue mismatch at ${p.id}');
      }
    }
    return RoamModelCatalog._({for (final d in data) d['id'] as String: d});
  }

  Map<String, dynamic> forPlace(Destination p) =>
      _byId[p.id] ?? (throw StateError('Unknown model destination: ${p.id}'));
}

class RoamFeatureBuilder {
  static double _clip(num x, [double lo = 0, double hi = 1]) =>
      x.clamp(lo, hi).toDouble();
  static String _slug(String s) =>
      s.toLowerCase().replaceAll(' / ', '_').replaceAll(' ', '_');
  static const seasons = ['Anytime', 'Spring', 'Summer', 'Autumn', 'Winter'];
  static const companions = ['Solo', 'Couple', 'Friends', 'Family'];
  static const accommodations = ['Hotel', 'Hostel', 'Apartment', 'Resort'];
  static const comfort = ['Budget', 'Comfort', 'Luxury'];
  static const transport = ['Flight', 'Train / bus', 'Road trip'];
  static const localTransport = ['Public transit', 'Rental car', 'Walking'];

  static String seasonForMonth(int month) =>
      month == 12 || month <= 2 ? 'Winter' :
      month <= 5 ? 'Spring' : month <= 8 ? 'Summer' : 'Autumn';

  static bool regionMatches(String region, Destination p) =>
      region == 'Anywhere' || region == p.region ||
      (region == 'Americas' && p.region == 'South America') ||
      (region == 'North America' && p.region == 'Americas');

  static Map<String, bool> constraints(RoamStore store, Destination p,
      RoamModelCatalog catalog) {
    final meta = catalog.forPlace(p);
    final minDays = (meta['min_days'] as Map)[store.transport] as num?;
    return {
      'region_ok': regionMatches(store.region, p),
      'target_ok': store.targetId == null || store.targetId == p.id,
      'transport_ok': minDays != null,
      'duration_ok': minDays != null && store.days >= minDays,
      'budget_ok': store.tripCost(p) <= store.budget,
      'feedback_ok': store.tripFeedback[p.id] != -1,
    };
  }

  static Map<TravelVibe, double> normalizedHistory(RoamStore store) {
    final h = store.inferredInterests;
    final scale = h.values.fold<double>(1.0, (a, b) => math.max(a, b.abs()));
    return {for (final v in TravelVibe.values) v: h[v]! / scale};
  }

  static Map<String, double> raw({
    required RoamStore store,
    required Destination place,
    required RoamModelCatalog catalog,
    required Map<TravelVibe, double> history,
  }) {
    final d = catalog.forPlace(place);
    final a = Map<String, num>.from(d['activity_scores'] as Map);
    final c = Map<String, num>.from(d['companion_scores'] as Map);
    final s = Map<String, num>.from(d['season_scores'] as Map);
    final t = Map<String, num>.from(d['local_transport_scores'] as Map);
    final categoryFit = <String, double>{
      'Solo Travelers': c['Solo']!.toDouble(),
      'Adventure Travelers': (a['Hiking']! + a['Nature']!) / 2,
      'Food Lovers': a['Local food']!.toDouble(),
      'Backpackers': .5 * a['Nature']! + .5 * _clip(1 - place.dailyEstimate / 220),
      'Nature Lovers': a['Nature']!.toDouble(),
      'Culture Lovers': a['Museums']!.toDouble(),
      'Luxury Travelers': .6 * a['Wellness']! + .4 * a['Shopping']!,
    };
    final travel = store.travelCost(place);
    final stay = store.stayCost(place);
    final other = store.otherCost(place);
    final total = travel + stay + other;
    final idealDays = (d['ideal_days'] as num).toDouble();
    final season = store.effectiveSeason;
    final f = <String, double>{
      'budget_scaled': store.budget / 6000,
      'days_scaled': store.days / 30,
      'estimated_cost_ratio': _clip(total / store.budget, 0, 5) / 5,
      'budget_headroom': _clip((store.budget - total) / store.budget, -1, 1),
      'flight_estimate_scaled': place.flightEstimate / 1200,
      'daily_estimate_scaled': place.dailyEstimate / 220,
      'travel_cost_scaled': travel / 6000,
      'stay_cost_scaled': _clip(stay / 6000),
      'other_cost_scaled': _clip(other / 6000),
      'duration_fit': _clip(1 - (store.days - idealDays).abs() /
          math.max(store.days.toDouble(), idealDays)),
      'vibe_match': store.vibe == place.vibe ? 1.0 : 0.0,
      'season_fit': season == 'Anytime' ? .7 : s[season]!.toDouble(),
      'companion_fit': c[store.companions]!.toDouble(),
      'local_transport_fit': t[store.localTransport]!.toDouble(),
      'activity_fit': store.activities.isEmpty ? .7 :
          store.activities.fold<double>(0, (sum, k) => sum + a[k]!) / store.activities.length,
      'category_fit': store.travelCategories.isEmpty ? .7 :
          store.travelCategories.fold<double>(0, (sum, k) => sum + categoryFit[k]!) /
          store.travelCategories.length,
      'history_fit': history[place.vibe]!,
      'positive_feedback': store.tripFeedback[place.id] == 1 ? 1.0 : 0.0,
      'has_dates': store.tripDates != null ? 1.0 : 0.0,
    };
    void oneHot(String key, Iterable<String> values, String current) {
      for (final v in values) {
        f['${key}_${_slug(v)}'] = v == current ? 1.0 : 0.0;
      }
    }
    final vibes = TravelVibe.values.map((v) => v.name);
    oneHot('user_vibe', vibes, store.vibe.name);
    oneHot('city_vibe', vibes, place.vibe.name);
    oneHot('season', seasons, season);
    oneHot('companion', companions, store.companions);
    oneHot('accommodation', accommodations, store.accommodation);
    oneHot('comfort', comfort, store.hotel);
    oneHot('transport', transport, store.transport);
    oneHot('local_transport', localTransport, store.localTransport);
    oneHot('stamp', Stamp.values.map((v) => v.name), store.status(place.id).name);
    for (final k in activityOptions) {
      f['wants_${_slug(k)}'] = store.activities.contains(k) ? 1.0 : 0.0;
      f['city_${_slug(k)}'] = a[k]!.toDouble();
    }
    for (final k in travelCategories) {
      f['category_${_slug(k)}'] = store.travelCategories.contains(k) ? 1.0 : 0.0;
    }
    for (final v in TravelVibe.values) {
      f['history_${v.name}'] = history[v]!;
    }
    return f;
  }

  static List<double> vector(RoamMlpModel model, Map<String, double> raw) {
    if (raw.length != model.featureCount ||
        !model.features.every(raw.containsKey)) {
      throw StateError('Model feature contract mismatch. Missing: '
          '${model.features.where((key) => !raw.containsKey(key)).toList()}');
    }
    return model.features.map((key) {
      final value = raw[key]!;
      if (!value.isFinite) throw StateError('Invalid feature: $key');
      return (value * 1e8).round() / 1e8;
    }).toList(growable: false);
  }
}
