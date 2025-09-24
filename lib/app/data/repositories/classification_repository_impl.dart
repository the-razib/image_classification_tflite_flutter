import 'package:get/get.dart';
import '../../domain/entities/classification_result.dart';
import '../../domain/repositories/classification_repository.dart';
import '../../services/tflite_service.dart';
import '../../core/storage/hive_service.dart';
import '../../core/network/connectivity_service.dart';
import '../datasources/models/classification_model.dart';

class ClassificationRepositoryImpl extends GetxService
    implements ClassificationRepository {
  final TFLiteService _tfliteService = Get.find<TFLiteService>();
  final HiveService _hiveService = Get.find<HiveService>();
  final ConnectivityService _connectivityService =
      Get.find<ConnectivityService>();

  @override
  Future<ClassificationResult> classifyImage(String imagePath) async {
    try {
      // Perform classification using TensorFlow Lite
      final predictionResult = await _tfliteService.classifyImage(imagePath);

      // Create classification result
      final result = ClassificationResult(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        foodLabel: predictionResult.topPrediction.label,
        confidence: predictionResult.topPrediction.confidence,
        imagePath: imagePath,
        timestamp: DateTime.now(),
        isOffline: !_connectivityService.isConnected,
        source: 'camera', // Default, can be overridden
      );

      // Save to local storage
      await _saveToLocal(result);

      return result;
    } catch (e) {
      Get.printError(info: 'Classification failed: $e');
      rethrow;
    }
  }

  @override
  Future<List<ClassificationResult>> getClassificationHistory() async {
    try {
      final models = _hiveService.getAllClassifications();
      return models.map((model) => model.toEntity()).toList();
    } catch (e) {
      Get.printError(info: 'Failed to get classification history: $e');
      rethrow;
    }
  }

  @override
  Future<void> saveClassificationResult(ClassificationResult result) async {
    try {
      await _saveToLocal(result);
    } catch (e) {
      Get.printError(info: 'Failed to save classification result: $e');
      rethrow;
    }
  }

  @override
  Future<void> deleteClassification(String id) async {
    try {
      await _hiveService.deleteClassification(id);
    } catch (e) {
      Get.printError(info: 'Failed to delete classification: $e');
      rethrow;
    }
  }

  @override
  Future<void> clearHistory() async {
    try {
      await _hiveService.clearAllClassifications();
    } catch (e) {
      Get.printError(info: 'Failed to clear history: $e');
      rethrow;
    }
  }

  Future<void> _saveToLocal(ClassificationResult result) async {
    final model = ClassificationResultModel.fromEntity(result);
    await _hiveService.saveClassification(model);
  }
}
