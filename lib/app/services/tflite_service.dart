import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import '../core/constants/model_constants.dart';
import '../core/errors/exceptions.dart';
import '../data/datasources/models/prediction_result_model.dart';
import '../domain/entities/food_prediction.dart';

class TFLiteService extends GetxService {
  Interpreter? _interpreter;
  List<String>? _labels;

  final RxBool _isModelLoaded = false.obs;
  bool get isModelLoaded => _isModelLoaded.value;

  Future<TFLiteService> init() async {
    try {
      await _loadModel();
      await _loadLabels();
      _isModelLoaded.value = true;
      Get.printInfo(info: 'TensorFlow Lite model loaded successfully');
    } catch (e) {
      Get.printError(info: 'Failed to load TensorFlow Lite model: $e');
      throw ModelLoadException(e.toString());
    }
    return this;
  }

  Future<void> _loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset(ModelConstants.modelPath);
      Get.printInfo(info: 'Model loaded from: ${ModelConstants.modelPath}');
    } catch (e) {
      throw ModelLoadException('Failed to load model: $e');
    }
  }

  Future<void> _loadLabels() async {
    try {
      final labelsData = await rootBundle.loadString(ModelConstants.labelsPath);
      _labels = labelsData
          .split('\n')
          .where((label) => label.isNotEmpty)
          .toList();
      Get.printInfo(info: 'Labels loaded: ${_labels?.length} classes');
    } catch (e) {
      throw ModelLoadException('Failed to load labels: $e');
    }
  }

  Future<PredictionResult> classifyImage(String imagePath) async {
    if (_interpreter == null || _labels == null) {
      throw const ModelNotLoadedException();
    }

    try {
      final stopwatch = Stopwatch()..start();

      // Load and preprocess image
      final imageBytes = await File(imagePath).readAsBytes();
      final input = _preprocessImage(imageBytes);

      // Create output buffer dynamically based on the interpreter's output tensor shape
      final outputTensors = _interpreter!.getOutputTensors();
      final outputShape =
          outputTensors.first.shape; // e.g. [1, 101] or [1, 2024]

      final output = _createOutputBuffer(outputShape);

      // Run inference
      _interpreter!.run(input, output);

      stopwatch.stop();

      // Flatten and interpret results. Many models return [1, N]; others may return
      // different shapes. We flatten and then take the first batch slice if present.
      final flat = _flattenOutput(output);
      int classesLen = flat.length;
      if (outputShape.isNotEmpty) {
        if (outputShape.length >= 2 && outputShape[0] == 1) {
          classesLen = outputShape[1];
        } else if (outputShape.length == 1) {
          classesLen = outputShape[0];
        }
      }
      final modelOutput = flat.sublist(0, classesLen);

      // Process results (modelOutput should be List<double> of length N)
      final predictions = _processOutput(modelOutput);

      return PredictionResult.fromPredictions(
        predictions,
        stopwatch.elapsedMilliseconds.toDouble(),
      );
    } catch (e) {
      throw ClassificationException(e.toString());
    }
  }

  /// Preprocesses image for TensorFlow Lite inference
  ///
  /// The model expects uint8 input data (0-255 range) with shape [1, 224, 224, 3]
  /// Returns a 4D tensor: [batch_size, height, width, channels]
  List<List<List<List<int>>>> _preprocessImage(Uint8List bytes) {
    try {
      final image = img.decodeImage(bytes);
      if (image == null) {
        throw const InvalidImageException();
      }

      // Resize image to model input size
      final resizedImage = img.copyResize(
        image,
        width: ModelConstants.inputSize,
        height: ModelConstants.inputSize,
      );

      // Convert to uint8 format (0-255 range)
      final input = List.generate(
        1,
        (index) => List.generate(
          ModelConstants.inputSize,
          (y) => List.generate(
            ModelConstants.inputSize,
            (x) => List.generate(ModelConstants.numChannels, (c) {
              final pixel = resizedImage.getPixel(x, y);
              int value;
              switch (c) {
                case 0:
                  value = pixel.r.toInt();
                  break;
                case 1:
                  value = pixel.g.toInt();
                  break;
                case 2:
                  value = pixel.b.toInt();
                  break;
                default:
                  value = 0;
              }
              // Keep values in uint8 range (0-255)
              return value.clamp(0, 255);
            }),
          ),
        ),
      );

      return input;
    } catch (e) {
      throw ImageProcessingException('Failed to preprocess image: $e');
    }
  }

  List<FoodPrediction> _processOutput(List<double> output) {
    final predictions = <FoodPrediction>[];

    for (int i = 0; i < output.length && i < _labels!.length; i++) {
      predictions.add(
        FoodPrediction(label: _labels![i], confidence: output[i], index: i),
      );
    }

    // Sort by confidence and return top predictions
    predictions.sort((a, b) => b.confidence.compareTo(a.confidence));
    return predictions.take(ModelConstants.topPredictions).toList();
  }

  /// Creates an output buffer matching the interpreter's expected output shape.
  /// The TFLite Interpreter expects nested Lists/TypedData matching the tensor shape.
  dynamic _createOutputBuffer(List<int> shape) {
    // Simple recursive builder for nested List structure filled with 0.0
    dynamic build(int dim) {
      if (dim >= shape.length) return 0.0;
      return List.generate(shape[dim], (_) => build(dim + 1));
    }

    return build(0);
  }

  /// Flattens the nested output buffer returned by Interpreter.run into a List<double>.
  List<double> _flattenOutput(dynamic output) {
    final list = <double>[];

    void walk(dynamic o) {
      if (o is double) {
        list.add(o);
      } else if (o is int) {
        list.add(o.toDouble());
      } else if (o is List) {
        for (final e in o) {
          walk(e);
        }
      } else if (o is Float32List) {
        for (final e in o) {
          list.add(e.toDouble());
        }
      } else if (o is Int32List) {
        for (final e in o) {
          list.add(e.toDouble());
        }
      } else if (o is Uint8List) {
        for (final e in o) {
          list.add(e.toDouble());
        }
      } else {
        // Fallback: try to convert with toDouble if possible
        try {
          list.add((o as num).toDouble());
        } catch (_) {
          // ignore unknown types
        }
      }
    }

    walk(output);
    return list;
  }

  @override
  void onClose() {
    _interpreter?.close();
    super.onClose();
  }
}
