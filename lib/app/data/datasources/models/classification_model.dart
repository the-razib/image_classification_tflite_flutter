import 'package:hive/hive.dart';
import '../../../domain/entities/classification_result.dart';

part 'classification_model.g.dart';

@HiveType(typeId: 0)
class ClassificationResultModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String foodLabel;

  @HiveField(2)
  final double confidence;

  @HiveField(3)
  final String imagePath;

  @HiveField(4)
  final DateTime timestamp;

  @HiveField(5)
  final bool isOffline;

  @HiveField(6)
  final String source;

  ClassificationResultModel({
    required this.id,
    required this.foodLabel,
    required this.confidence,
    required this.imagePath,
    required this.timestamp,
    required this.isOffline,
    required this.source,
  });

  // Convert from Entity to Model
  factory ClassificationResultModel.fromEntity(ClassificationResult entity) {
    return ClassificationResultModel(
      id: entity.id,
      foodLabel: entity.foodLabel,
      confidence: entity.confidence,
      imagePath: entity.imagePath,
      timestamp: entity.timestamp,
      isOffline: entity.isOffline,
      source: entity.source,
    );
  }

  // Convert from Model to Entity
  ClassificationResult toEntity() {
    return ClassificationResult(
      id: id,
      foodLabel: foodLabel,
      confidence: confidence,
      imagePath: imagePath,
      timestamp: timestamp,
      isOffline: isOffline,
      source: source,
    );
  }
}
