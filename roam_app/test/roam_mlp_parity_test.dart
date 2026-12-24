import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roam_app/main.dart';
import 'package:roam_app/roam_mlp.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('ROAM Python parity: 18 scenarios, 900 candidates, 205 PyTorch scores', () async {
    final catalog = await RoamModelCatalog.loadFromAssets();
    final model = await RoamMlpModel.loadFromAssets();
    final data = jsonDecode(File('test/fixtures/roam_parity.json').readAsStringSync()) as List<dynamic>;
    for (final scenario in data) {
      final p = scenario['profile'] as Map<String, dynamic>;
      final store = RoamStore(model: model, catalog: catalog);
      try {
        store.budget = p['budget'];
        store.days = p['days'];
        store.region = p['region'];
        store.companions = p['companions'];
        store.vibe = TravelVibe.values.byName(p['vibe']);
        store.season = p['season'];
        store.accommodation = p['accommodation'];
        store.hotel = p['hotel'];
        store.transport = p['transport'];
        store.localTransport = p['local_transport'];
        store.targetId = p['target_id'];
        store.activities..clear()..addAll((p['activities'] as List).cast<String>());
        store.travelCategories..clear()..addAll((p['travel_categories'] as List).cast<String>());
        store.stamps..clear()..addAll({
          for (final e in (p['stamps'] as Map).entries) e.key as String: Stamp.values.byName(e.value as String),
        });
        store.tripFeedback..clear()..addAll(Map<String,int>.from(p['feedback'] as Map));
        if (p['start_date'] != '') {
          store.tripDates = DateTimeRange(start: DateTime.parse(p['start_date']), end: DateTime.parse(p['end_date']));
        }
        final history = RoamFeatureBuilder.normalizedHistory(store);
        for (final row in scenario['rows'] as List) {
          final place = DemoData.places.firstWhere((d) => d.id == row['id']);
          final label = '${scenario['name']} / ${place.id}';
          expect(RoamFeatureBuilder.constraints(store, place, catalog), equals(row['flags']), reason: label);
          expect([store.travelCost(place), store.stayCost(place), store.otherCost(place)], equals(row['cost']), reason: label);
          final actual = RoamFeatureBuilder.vector(model, RoamFeatureBuilder.raw(
            store: store, place: place, catalog: catalog, history: history,
          ));
          final expected = row['features'] as List;
          for (int i = 0; i < actual.length; i++) {
            expect(actual[i], closeTo((expected[i] as num).toDouble(), 2e-8), reason: '$label / ${model.features[i]}');
          }
          if (row['score'] != null) {
            expect(model.predict(actual), closeTo((row['score'] as num).toDouble(), 2e-6), reason: label);
          }
        }
        expect(store.rankedRecommendations.map((r) => r.place.id).toList(),
            equals(scenario['ranked']), reason: scenario['name']);
        expect(store.recommendations.map((r) => r.place.id).toList(),
            equals((scenario['ranked'] as List).take(5).toList()));
      } finally {
        store.dispose();
      }
    }
  });
}
