class AppConstants {
  // App Information
  static const String appName = 'Food Classification';
  static const String appVersion = '1.0.0';

  // Storage Keys
  static const String classificationHistoryBox = 'classification_history';
  static const String settingsBox = 'settings';

  // Image Processing
  static const int imageInputSize = 224;
  static const double confidenceThreshold = 0.5;
  static const int maxHistoryItems = 100;

  // Camera
  static const double cameraAspectRatio = 1.0;

  // Animations
  static const int animationDuration = 300;

  // Network
  static const int connectionTimeout = 30000;
}
