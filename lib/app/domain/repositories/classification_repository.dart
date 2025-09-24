import '../entities/classification_result.dart';

abstract class ClassificationRepository {
  Future<ClassificationResult> classifyImage(String imagePath);
  Future<List<ClassificationResult>> getClassificationHistory();
  Future<void> saveClassificationResult(ClassificationResult result);
  Future<void> deleteClassification(String id);
  Future<void> clearHistory();
}
