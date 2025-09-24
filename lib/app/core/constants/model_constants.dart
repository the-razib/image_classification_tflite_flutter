class ModelConstants {
  // Model Files
  static const String modelPath = 'lib/assets/models/food_101_model.tflite';
  static const String labelsPath = 'lib/assets/models/food_101_labels.txt';

  // Model Input Configuration
  static const int inputSize = 224;
  static const int numChannels = 3;
  static const int numClasses = 101;

  // Data Types
  static const String inputDataType = 'uint8';
  static const String outputDataType = 'float32';

  // Preprocessing (for uint8 input, no normalization needed)
  // Values are kept in 0-255 range for uint8 tensor input
  static const double mean = 0.0;
  static const double std = 1.0;

  // Output Configuration
  static const int topPredictions = 5;
}
