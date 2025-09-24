class ClassificationResult {
  final String id;
  final String foodLabel;
  final double confidence;
  final String imagePath;
  final DateTime timestamp;
  final bool isOffline;
  final String source; // 'camera' or 'gallery'

  ClassificationResult({
    required this.id,
    required this.foodLabel,
    required this.confidence,
    required this.imagePath,
    required this.timestamp,
    required this.isOffline,
    this.source = 'camera',
  });

  ClassificationResult copyWith({
    String? id,
    String? foodLabel,
    double? confidence,
    String? imagePath,
    DateTime? timestamp,
    bool? isOffline,
    String? source,
  }) {
    return ClassificationResult(
      id: id ?? this.id,
      foodLabel: foodLabel ?? this.foodLabel,
      confidence: confidence ?? this.confidence,
      imagePath: imagePath ?? this.imagePath,
      timestamp: timestamp ?? this.timestamp,
      isOffline: isOffline ?? this.isOffline,
      source: source ?? this.source,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'foodLabel': foodLabel,
    'confidence': confidence,
    'imagePath': imagePath,
    'timestamp': timestamp.toIso8601String(),
    'isOffline': isOffline,
    'source': source,
  };

  factory ClassificationResult.fromJson(Map<String, dynamic> json) =>
      ClassificationResult(
        id: json['id'],
        foodLabel: json['foodLabel'],
        confidence: json['confidence'],
        imagePath: json['imagePath'],
        timestamp: DateTime.parse(json['timestamp']),
        isOffline: json['isOffline'],
        source: json['source'] ?? 'camera',
      );
}
