import '../../../domain/entities/food_prediction.dart';

class PredictionResult {
  final List<FoodPrediction> predictions;
  final FoodPrediction topPrediction;
  final double processingTime;

  PredictionResult({
    required this.predictions,
    required this.topPrediction,
    required this.processingTime,
  });

  factory PredictionResult.fromPredictions(
    List<FoodPrediction> predictions,
    double processingTime,
  ) {
    final sortedPredictions = List<FoodPrediction>.from(predictions)
      ..sort((a, b) => b.confidence.compareTo(a.confidence));

    return PredictionResult(
      predictions: sortedPredictions,
      topPrediction: sortedPredictions.first,
      processingTime: processingTime,
    );
  }

  Map<String, dynamic> toJson() => {
    'predictions': predictions.map((p) => p.toJson()).toList(),
    'topPrediction': topPrediction.toJson(),
    'processingTime': processingTime,
  };

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    final predictionsList = (json['predictions'] as List)
        .map((p) => FoodPrediction.fromJson(p))
        .toList();

    return PredictionResult(
      predictions: predictionsList,
      topPrediction: FoodPrediction.fromJson(json['topPrediction']),
      processingTime: json['processingTime'],
    );
  }
}
