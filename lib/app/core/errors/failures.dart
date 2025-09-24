// Base failure class
abstract class Failure {
  final String message;
  final String? code;

  const Failure(this.message, {this.code});

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Failure && other.message == message && other.code == code;
  }

  @override
  int get hashCode => message.hashCode ^ code.hashCode;
}

// Model failures
class ModelFailure extends Failure {
  const ModelFailure(String message, {String? code})
    : super(message, code: code);
}

// Camera failures
class CameraFailure extends Failure {
  const CameraFailure(String message, {String? code})
    : super(message, code: code);
}

// Storage failures
class StorageFailure extends Failure {
  const StorageFailure(String message, {String? code})
    : super(message, code: code);
}

// Network failures
class NetworkFailure extends Failure {
  const NetworkFailure(String message, {String? code})
    : super(message, code: code);
}

// Image processing failures
class ImageProcessingFailure extends Failure {
  const ImageProcessingFailure(String message, {String? code})
    : super(message, code: code);
}

// Permission failures
class PermissionFailure extends Failure {
  const PermissionFailure(String message, {String? code})
    : super(message, code: code);
}

// Generic failures
class UnknownFailure extends Failure {
  const UnknownFailure([String message = 'An unknown error occurred'])
    : super(message);
}
