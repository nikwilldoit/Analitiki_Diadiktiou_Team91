import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/services.dart' show rootBundle;

class _DenseLayer {
  final String activation;
  final List<List<double>> weights; // [outDim][inDim]
  final List<double> bias;          // [outDim]

  _DenseLayer({
    required this.activation,
    required this.weights,
    required this.bias,
  });
}

class RoamMlpModel {
  final int featureCount;
  final List<String> features;
  final List<double> _scalerMean;
  final List<double> _scalerScale;
  final List<_DenseLayer> _layers;

  RoamMlpModel._({
    required this.featureCount,
    required this.features,
    required List<double> scalerMean,
    required List<double> scalerScale,
    required List<_DenseLayer> layers,
  })  : _scalerMean = scalerMean,
        _scalerScale = scalerScale,
        _layers = layers;

  /// Φορτώνει το μοντέλο από τα assets μία φορά στην εκκίνηση του app.
  static Future<RoamMlpModel> loadFromAssets([
    String assetPath = 'assets/roam_mlp_weights.json',
  ]) async {
    final raw = await rootBundle.loadString(assetPath);
    final data = jsonDecode(raw) as Map<String, dynamic>;

    final layers = (data['layers'] as List<dynamic>).map((layer) {
      final m = layer as Map<String, dynamic>;
      final w = (m['weights'] as List<dynamic>)
          .map((row) => (row as List<dynamic>)
              .map((v) => (v as num).toDouble())
              .toList())
          .toList();
      final b = (m['bias'] as List<dynamic>)
          .map((v) => (v as num).toDouble())
          .toList();
      return _DenseLayer(
        activation: m['activation'] as String,
        weights: w,
        bias: b,
      );
    }).toList();

    final count = data['feature_count'] as int;
    final features = (data['features'] as List<dynamic>).cast<String>();
    final means = (data['scaler_mean'] as List<dynamic>)
        .map((v) => (v as num).toDouble()).toList();
    final scales = (data['scaler_scale'] as List<dynamic>)
        .map((v) => (v as num).toDouble()).toList();
    if (data['version'] != 'roam-v3-data-1' || count != 80 ||
        features.length != count || features.toSet().length != count ||
        means.length != count || scales.length != count ||
        means.any((x) => !x.isFinite) ||
        scales.any((x) => !x.isFinite || x <= 0)) {
      throw const FormatException('Invalid model or scaler metadata');
    }
    const widths = [80,128,64,32,1];
    if (layers.length != 4) throw const FormatException('Invalid MLP layer count');
    for (var i = 0; i < layers.length; i++) {
      final l = layers[i];
      if (l.activation != (i == 3 ? 'sigmoid' : 'relu') ||
          l.bias.length != widths[i+1] || l.weights.length != widths[i+1] ||
          l.bias.any((x) => !x.isFinite) ||
          l.weights.any((row) => row.length != widths[i] || row.any((x) => !x.isFinite))) {
        throw FormatException('Invalid layer $i');
      }
    }
    return RoamMlpModel._(featureCount: count, features: List.unmodifiable(features),
        scalerMean: means, scalerScale: scales, layers: layers);
  }

  /// Υπολογίζει το suitability_score (0..1) από ένα vector 80 features
  /// στην ΑΚΡΙΒΗ σειρά του feature_manifest.json.
  double predict(List<double> rawFeatures) {
    if (rawFeatures.length != featureCount) {
      throw ArgumentError(
        'Expected $featureCount features, got ${rawFeatures.length}',
      );
    }

    // 1. StandardScaler transform
    List<double> x = List<double>.generate(featureCount, (i) {
      if (!rawFeatures[i].isFinite) throw ArgumentError("Non-finite model input");
      final s = _scalerScale[i];
      return (rawFeatures[i] - _scalerMean[i]) / s;
    });

    // 2. Forward pass
    for (final layer in _layers) {
      final out = List<double>.filled(layer.bias.length, 0.0);
      for (int i = 0; i < layer.bias.length; i++) {
        double sum = layer.bias[i];
        final wRow = layer.weights[i];
        for (int j = 0; j < x.length; j++) {
          sum += wRow[j] * x[j];
        }
        if (layer.activation == 'relu') {
          out[i] = sum > 0 ? sum : 0.0;
        } else if (layer.activation == 'sigmoid') {
          out[i] = 1.0 / (1.0 + math.exp(-sum));
        } else {
          out[i] = sum;
        }
      }
      x = out;
    }

    final score = x.first;
    if (!score.isFinite || score < 0 || score > 1) {
      throw StateError("Invalid MLP output");
    }
    return score;
  }
}