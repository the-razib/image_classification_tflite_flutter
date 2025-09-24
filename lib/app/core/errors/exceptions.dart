// Custom exceptions for the app
class AppException implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, {this.code});

  @override
  String toString() => 'AppException: $message';
}

// Model related exceptions
class ModelNotLoadedException extends AppException {
  const ModelNotLoadedException()
    : super('TensorFlow Lite model is not loaded');
}

class ModelLoadException extends AppException {
  const ModelLoadException(String message)
    : super('Failed to load model: $message');
}

class ClassificationException extends AppException {
  const ClassificationException(String message)
    : super('Classification failed: $message');
}

// Camera related exceptions
class CameraException extends AppException {
  const CameraException(String message) : super('Camera error: $message');
}

class CameraNotInitializedException extends AppException {
  const CameraNotInitializedException() : super('Camera is not initialized');
}

class CameraPermissionException extends AppException {
  const CameraPermissionException() : super('Camera permission not granted');
}

// Storage related exceptions
class StorageException extends AppException {
  const StorageException(String message) : super('Storage error: $message');
}

// Network related exceptions
class NetworkException extends AppException {
  const NetworkException(String message) : super('Network error: $message');
}

class NoInternetException extends AppException {
  const NoInternetException() : super('No internet connection available');
}

// Image processing exceptions
class ImageProcessingException extends AppException {
  const ImageProcessingException(String message)
    : super('Image processing error: $message');
}

class InvalidImageException extends AppException {
  const InvalidImageException()
    : super('Invalid image format or corrupted image');
}
