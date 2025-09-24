import 'package:get/get.dart';
import '../../../data/repositories/classification_repository_impl.dart';
import '../../../domain/entities/classification_result.dart';
import '../../../routes/app_routes.dart';

// Classification States
abstract class ClassificationState {
  const ClassificationState();
}

class ClassificationInitial extends ClassificationState {
  const ClassificationInitial();
}

class ClassificationLoading extends ClassificationState {
  const ClassificationLoading();
}

class ClassificationSuccess extends ClassificationState {
  final ClassificationResult result;
  const ClassificationSuccess(this.result);
}

class ClassificationError extends ClassificationState {
  final String message;
  const ClassificationError(this.message);
}

class ClassificationController extends GetxController {
  final ClassificationRepositoryImpl _repository =
      Get.find<ClassificationRepositoryImpl>();

  // Reactive state
  final Rx<ClassificationState> state = Rx<ClassificationState>(
    const ClassificationInitial(),
  );
  final RxString imagePath = ''.obs;
  final RxString imageSource = 'camera'.obs;

  @override
  void onInit() {
    super.onInit();

    // Get arguments from navigation
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      imagePath.value = args['imagePath'] ?? '';
      imageSource.value = args['imageSource'] ?? 'camera';

      if (imagePath.value.isNotEmpty) {
        classifyImage();
      }
    }
  }

  Future<void> classifyImage() async {
    if (imagePath.value.isEmpty) {
      state.value = const ClassificationError('No image selected');
      return;
    }

    try {
      state.value = const ClassificationLoading();

      // Classify the image
      final result = await _repository.classifyImage(imagePath.value);

      // Update the source if needed
      final updatedResult = result.copyWith(source: imageSource.value);

      state.value = ClassificationSuccess(updatedResult);

      Get.printInfo(
        info:
            'Classification successful: ${result.foodLabel} (${(result.confidence * 100).toStringAsFixed(1)}%)',
      );
    } catch (e) {
      final errorMessage = _mapErrorToMessage(e);
      state.value = ClassificationError(errorMessage);
      Get.printError(info: 'Classification failed: $e');
    }
  }

  void retryClassification() {
    if (imagePath.value.isNotEmpty) {
      classifyImage();
    }
  }

  void navigateToHistory() {
    Get.toNamed(Routes.HISTORY);
  }

  void captureAnother() {
    Get.offAllNamed(Routes.CAMERA);
  }

  void shareResult() {
    final currentState = state.value;
    if (currentState is ClassificationSuccess) {
      // Implement sharing functionality
      Get.showSnackbar(
        const GetSnackBar(
          title: 'Share',
          message: 'Sharing functionality would be implemented here',
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void saveToFavorites() {
    final currentState = state.value;
    if (currentState is ClassificationSuccess) {
      // Implement favorites functionality
      Get.showSnackbar(
        const GetSnackBar(
          title: 'Favorites',
          message: 'Added to favorites!',
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  String _mapErrorToMessage(dynamic error) {
    // Map different types of errors to user-friendly messages
    final errorString = error.toString().toLowerCase();

    if (errorString.contains('model not loaded')) {
      return 'The AI model is not ready. Please restart the app.';
    } else if (errorString.contains('invalid image')) {
      return 'The selected image is invalid or corrupted.';
    } else if (errorString.contains('classification failed')) {
      return 'Failed to analyze the image. Please try again.';
    } else if (errorString.contains('permission')) {
      return 'Permission denied. Please check app permissions.';
    } else if (errorString.contains('network') ||
        errorString.contains('internet')) {
      return 'Network error. The app will work offline with limited features.';
    } else {
      return 'An unexpected error occurred. Please try again.';
    }
  }
}
