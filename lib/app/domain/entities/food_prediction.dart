class FoodPrediction {
  final String label;
  final double confidence;
  final int index;

  FoodPrediction({
    required this.label,
    required this.confidence,
    required this.index,
  });

  FoodPrediction copyWith({String? label, double? confidence, int? index}) {
    return FoodPrediction(
      label: label ?? this.label,
      confidence: confidence ?? this.confidence,
      index: index ?? this.index,
    );
  }

  Map<String, dynamic> toJson() => {
    'label': label,
    'confidence': confidence,
    'index': index,
  };

  factory FoodPrediction.fromJson(Map<String, dynamic> json) => FoodPrediction(
    label: json['label'],
    confidence: json['confidence'],
    index: json['index'],
  );

  @override
  String toString() {
    return 'FoodPrediction(label: $label, confidence: ${(confidence * 100).toStringAsFixed(1)}%, index: $index)';
  }
}
