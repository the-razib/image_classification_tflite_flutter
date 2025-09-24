import 'exceptions.dart';
import 'failures.dart';

class ErrorHandler {
  // Convert exceptions to failures
  static Failure handleException(Exception exception) {
    if (exception is ModelNotLoadedException) {
      return const ModelFailure('Model is not loaded. Please restart the app.');
    } else if (exception is ModelLoadException) {
      return ModelFailure(exception.message);
    } else if (exception is ClassificationException) {
      return ModelFailure(exception.message);
    } else if (exception is CameraException) {
      return CameraFailure(exception.message);
    } else if (exception is CameraNotInitializedException) {
      return const CameraFailure(
        'Camera is not initialized. Please restart the app.',
      );
    } else if (exception is CameraPermissionException) {
      return const PermissionFailure(
        'Camera permission is required to take photos.',
      );
    } else if (exception is StorageException) {
      return StorageFailure(exception.message);
    } else if (exception is NetworkException) {
      return NetworkFailure(exception.message);
    } else if (exception is NoInternetException) {
      return const NetworkFailure('Please check your internet connection.');
    } else if (exception is ImageProcessingException) {
      return ImageProcessingFailure(exception.message);
    } else if (exception is InvalidImageException) {
      return const ImageProcessingFailure(
        'The selected image is invalid or corrupted.',
      );
    } else {
      return UnknownFailure(exception.toString());
    }
  }

  // Get user-friendly error message
  static String getErrorMessage(Failure failure) {
    switch (failure.runtimeType) {
      case ModelFailure:
        return _getModelErrorMessage(failure as ModelFailure);
      case CameraFailure:
        return _getCameraErrorMessage(failure as CameraFailure);
      case PermissionFailure:
        return _getPermissionErrorMessage(failure as PermissionFailure);
      case StorageFailure:
        return _getStorageErrorMessage(failure as StorageFailure);
      case NetworkFailure:
        return _getNetworkErrorMessage(failure as NetworkFailure);
      case ImageProcessingFailure:
        return _getImageProcessingErrorMessage(
          failure as ImageProcessingFailure,
        );
      default:
        return failure.message;
    }
  }

  static String _getModelErrorMessage(ModelFailure failure) {
    return failure.message;
  }

  static String _getCameraErrorMessage(CameraFailure failure) {
    return failure.message;
  }

  static String _getPermissionErrorMessage(PermissionFailure failure) {
    return failure.message;
  }

  static String _getStorageErrorMessage(StorageFailure failure) {
    return failure.message;
  }

  static String _getNetworkErrorMessage(NetworkFailure failure) {
    return failure.message;
  }

  static String _getImageProcessingErrorMessage(
    ImageProcessingFailure failure,
  ) {
    return failure.message;
  }
}
