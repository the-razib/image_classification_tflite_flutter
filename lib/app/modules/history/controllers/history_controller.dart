import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/repositories/classification_repository_impl.dart';
import '../../../domain/entities/classification_result.dart';

class HistoryController extends GetxController {
  final ClassificationRepositoryImpl _repository =
      Get.find<ClassificationRepositoryImpl>();

  final RxList<ClassificationResult> classifications =
      <ClassificationResult>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxString sortBy = 'timestamp'.obs; // timestamp, confidence, name
  final RxBool sortAscending = false.obs;

  List<ClassificationResult> get filteredClassifications {
    var results = classifications.toList();

    // Apply search filter
    if (searchQuery.value.isNotEmpty) {
      results = results
          .where(
            (result) => result.foodLabel.toLowerCase().contains(
              searchQuery.value.toLowerCase(),
            ),
          )
          .toList();
    }

    // Apply sorting
    switch (sortBy.value) {
      case 'timestamp':
        results.sort(
          (a, b) => sortAscending.value
              ? a.timestamp.compareTo(b.timestamp)
              : b.timestamp.compareTo(a.timestamp),
        );
        break;
      case 'confidence':
        results.sort(
          (a, b) => sortAscending.value
              ? a.confidence.compareTo(b.confidence)
              : b.confidence.compareTo(a.confidence),
        );
        break;
      case 'name':
        results.sort(
          (a, b) => sortAscending.value
              ? a.foodLabel.compareTo(b.foodLabel)
              : b.foodLabel.compareTo(a.foodLabel),
        );
        break;
    }

    return results;
  }

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  Future<void> loadHistory() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final results = await _repository.getClassificationHistory();
      classifications.assignAll(results);

      Get.printInfo(info: 'Loaded ${results.length} classification results');
    } catch (e) {
      errorMessage.value = 'Failed to load history: $e';
      Get.printError(info: 'Failed to load history: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteClassification(String id) async {
    try {
      isLoading.value = true;

      await _repository.deleteClassification(id);
      classifications.removeWhere((result) => result.id == id);

      Get.showSnackbar(
        const GetSnackBar(
          title: 'Success',
          message: 'Classification deleted successfully',
          duration: Duration(seconds: 2),
          backgroundColor: Colors.green,
        ),
      );

      Get.printInfo(info: 'Classification $id deleted');
    } catch (e) {
      Get.showSnackbar(
        GetSnackBar(
          title: 'Error',
          message: 'Failed to delete classification: $e',
          duration: const Duration(seconds: 3),
          backgroundColor: Colors.red,
        ),
      );
      Get.printError(info: 'Failed to delete classification: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> clearAllHistory() async {
    try {
      isLoading.value = true;

      await _repository.clearHistory();
      classifications.clear();

      Get.showSnackbar(
        const GetSnackBar(
          title: 'Success',
          message: 'All history cleared successfully',
          duration: Duration(seconds: 2),
          backgroundColor: Colors.green,
        ),
      );

      Get.printInfo(info: 'All classification history cleared');
    } catch (e) {
      Get.showSnackbar(
        GetSnackBar(
          title: 'Error',
          message: 'Failed to clear history: $e',
          duration: const Duration(seconds: 3),
          backgroundColor: Colors.red,
        ),
      );
      Get.printError(info: 'Failed to clear history: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

  void updateSortBy(String newSortBy) {
    if (sortBy.value == newSortBy) {
      // Toggle sort order if same field
      sortAscending.value = !sortAscending.value;
    } else {
      // Change sort field and default to descending
      sortBy.value = newSortBy;
      sortAscending.value = false;
    }
  }

  void refreshHistory() {
    loadHistory();
  }

  void clearSearch() {
    searchQuery.value = '';
  }

  void exportHistory() {
    // Implement export functionality
    Get.showSnackbar(
      const GetSnackBar(
        title: 'Export',
        message: 'Export functionality would be implemented here',
        duration: Duration(seconds: 2),
      ),
    );
  }

  String getStatsText() {
    final total = classifications.length;
    if (total == 0) return 'No classifications yet';

    final averageConfidence =
        classifications.map((e) => e.confidence).reduce((a, b) => a + b) /
        total;

    final onlineCount = classifications.where((e) => !e.isOffline).length;
    final offlineCount = total - onlineCount;

    return 'Total: $total | Avg. Confidence: ${(averageConfidence * 100).toStringAsFixed(1)}% | Online: $onlineCount | Offline: $offlineCount';
  }
}
