# Food Classification Flutter App - Complete Project Plan Using GetX

## Project Overview

Build a mobile application that uses TensorFlow Lite to classify food images in real-time, implementing clean architecture principles with GetX state management, dependency injection, and offline-first capabilities.

## Technology Stack & Dependencies

### Core Dependencies[1][2][3]
```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # GetX Framework (State Management, DI, Navigation)
  get: ^4.6.6
  
  # Camera & Image Handling
  camera: ^0.10.5+9
  image_picker: ^1.1.2
  path_provider: ^2.1.3
  path: ^1.9.0
  
  # TensorFlow Lite Integration
  tflite_flutter: ^0.11.0
  
  # Connectivity & Offline Support
  connectivity_plus: ^6.0.5
  
  # Local Storage
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  shared_preferences: ^2.3.2
  
  # Image Processing
  image: ^4.2.0
  
  # Utilities
  permission_handler: ^11.3.1
  
  # JSON Serialization
  json_annotation: ^4.9.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  hive_generator: ^2.0.1
  json_serializable: ^6.8.0
  build_runner: ^2.4.12
  mockito: ^5.4.4
  get_test: ^4.6.6
```

## Project Structure (Feature-First Clean Architecture with GetX)[4][5][1]

```
lib/
├── app/
│   ├── core/
│   │   ├── constants/              # App Constants
│   │   │   ├── app_constants.dart
│   │   │   └── model_constants.dart
│   │   ├── errors/                 # Error Handling
│   │   │   ├── exceptions.dart
│   │   │   ├── failures.dart
│   │   │   └── error_handler.dart
│   │   ├── network/                # Network & Connectivity
│   │   │   ├── network_info.dart
│   │   │   └── connectivity_service.dart
│   │   ├── storage/                # Local Storage Services
│   │   │   ├── hive_service.dart
│   │   │   └── cache_manager.dart
│   │   ├── utils/                  # Utility Functions
│   │   │   ├── image_utils.dart
│   │   │   ├── permission_utils.dart
│   │   │   └── logger.dart
│   │   └── widgets/                # Shared UI Components
│   │       ├── error_widget.dart
│   │       ├── loading_widget.dart
│   │       └── offline_banner.dart
│   ├── data/
│   │   ├── datasources/
│   │   │   ├── local/
│   │   │   │   ├── classification_local_datasource.dart
│   │   │   │   └── classification_cache_service.dart
│   │   │   └── models/
│   │   │       ├── classification_model.dart
│   │   │       └── prediction_result_model.dart
│   │   └── repositories/
│   │       └── classification_repository_impl.dart
│   ├── domain/
│   │   ├── entities/
│   │   │   ├── classification_result.dart
│   │   │   └── food_prediction.dart
│   │   ├── repositories/
│   │   │   └── classification_repository.dart
│   │   └── usecases/
│   │       ├── classify_image.dart
│   │       ├── get_classification_history.dart
│   │       └── save_classification_result.dart
│   ├── modules/
│   │   ├── camera/
│   │   │   ├── controllers/
│   │   │   │   └── camera_controller.dart
│   │   │   ├── views/
│   │   │   │   └── camera_screen.dart
│   │   │   └── bindings/
│   │   │       └── camera_binding.dart
│   │   ├── classification/
│   │   │   ├── controllers/
│   │   │   │   └── classification_controller.dart
│   │   │   ├── views/
│   │   │   │   ├── classification_result_screen.dart
│   │   │   │   └── widgets/
│   │   │   │       ├── classification_display.dart
│   │   │   │       └── confidence_bar.dart
│   │   │   └── bindings/
│   │   │       └── classification_binding.dart
│   │   ├── history/
│   │   │   ├── controllers/
│   │   │   │   └── history_controller.dart
│   │   │   ├── views/
│   │   │   │   └── history_screen.dart
│   │   │   └── bindings/
│   │   │       └── history_binding.dart
│   │   └── connectivity/
│   │       ├── controllers/
│   │       │   └── connectivity_controller.dart
│   │       └── bindings/
│   │           └── connectivity_binding.dart
│   ├── routes/
│   │   ├── app_pages.dart
│   │   └── app_routes.dart
│   └── services/
│       ├── tflite_service.dart
│       ├── camera_service.dart
│       └── storage_service.dart
├── assets/
│   ├── models/
│   │   ├── food-101.tflite
│   │   └── labels.txt
│   └── images/
└── main.dart
```

## Detailed Implementation Plan

### Phase 1: Core Setup and GetX Infrastructure[2][3][1]

**Step 1.1: Project Initialization and Configuration**
```dart
// main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive for local storage
  await HiveService.instance.init();
  
  // Initialize GetX services
  await initServices();
  
  runApp(const FoodClassificationApp());
}

Future<void> initServices() async {
  // Initialize core services
  await Get.putAsync<TFLiteService>(() => TFLiteService().init());
  await Get.putAsync<CameraService>(() => CameraService().init());
  Get.put<ConnectivityService>(ConnectivityService(), permanent: true);
  Get.put<HiveService>(HiveService.instance, permanent: true);
}

class FoodClassificationApp extends StatelessWidget {
  const FoodClassificationApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Food Classification',
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
    );
  }
}
```

**Step 1.2: Routes Configuration**
```dart
// app/routes/app_routes.dart
abstract class Routes {
  static const CAMERA = '/camera';
  static const CLASSIFICATION_RESULT = '/classification-result';
  static const HISTORY = '/history';
}

// app/routes/app_pages.dart
class AppPages {
  static const INITIAL = Routes.CAMERA;
  
  static final routes = [
    GetPage(
      name: Routes.CAMERA,
      page: () => const CameraScreen(),
      binding: CameraBinding(),
    ),
    GetPage(
      name: Routes.CLASSIFICATION_RESULT,
      page: () => const ClassificationResultScreen(),
      binding: ClassificationBinding(),
    ),
    GetPage(
      name: Routes.HISTORY,
      page: () => const HistoryScreen(),
      binding: HistoryBinding(),
    ),
  ];
}
```

### Phase 2: TensorFlow Lite Service with GetX[6][7]

**Step 2.1: TFLite Service Implementation**
```dart
// app/services/tflite_service.dart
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
      Get.log('TFLite model loaded successfully');
    } catch (e) {
      Get.log('Error loading TFLite model: $e');
      throw ModelLoadException('Failed to load TensorFlow Lite model: $e');
    }
    return this;
  }
  
  Future<void> _loadModel() async {
    _interpreter = await Interpreter.fromAsset('assets/models/food-101.tflite');
  }
  
  Future<void> _loadLabels() async {
    final labelsData = await rootBundle.loadString('assets/labels.txt');
    _labels = labelsData.split('\n').where((label) => label.isNotEmpty).toList();
  }
  
  Future<PredictionResult> classifyImage(Uint8List imageBytes) async {
    if (_interpreter == null || _labels == null) {
      throw ModelNotLoadedException('Model not properly loaded');
    }
    
    try {
      // Preprocess image to 224x224x3 for food-101 model
      final preprocessed = _preprocessImage(imageBytes);
      
      // Run inference
      final output = List.filled(101, 0.0).reshape([1, 101]);
      _interpreter!.run(preprocessed, output);
      
      // Get predictions
      final predictions = output[0] as List<double>;
      final maxIndex = predictions.indexOf(predictions.reduce(math.max));
      
      return PredictionResult(
        label: _labels![maxIndex],
        confidence: predictions[maxIndex],
        predictions: predictions,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      throw ClassificationException('Classification failed: $e');
    }
  }
  
  List<List<List<List<double>>>> _preprocessImage(Uint8List bytes) {
    final image = img.decodeImage(bytes)!;
    final resized = img.copyResize(image, width: 224, height: 224);
    
    final input = List.generate(1, (i) =>
      List.generate(224, (y) =>
        List.generate(224, (x) =>
          List.generate(3, (c) {
            final pixel = resized.getPixel(x, y);
            return [pixel.r, pixel.g, pixel.b][c] / 255.0;
          })
        )
      )
    );
    
    return input;
  }
  
  @override
  void onClose() {
    _interpreter?.close();
    super.onClose();
  }
}
```

### Phase 3: Camera Controller with GetX[8][2]

**Step 3.1: Camera Service**
```dart
// app/services/camera_service.dart
class CameraService extends GetxService {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  
  final RxBool _isCameraInitialized = false.obs;
  bool get isCameraInitialized => _isCameraInitialized.value;
  
  CameraController? get controller => _cameraController;
  
  Future<CameraService> init() async {
    await _initializeCamera();
    return this;
  }
  
  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras!.isNotEmpty) {
        _cameraController = CameraController(
          _cameras!.first,
          ResolutionPreset.high,
          enableAudio: false,
        );
        await _cameraController!.initialize();
        _isCameraInitialized.value = true;
      }
    } catch (e) {
      throw CameraException('Failed to initialize camera: $e');
    }
  }
  
  Future<XFile?> takePicture() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      throw CameraNotInitializedException('Camera not initialized');
    }
    
    try {
      return await _cameraController!.takePicture();
    } catch (e) {
      throw CameraCaptureException('Failed to capture image: $e');
    }
  }
  
  @override
  void onClose() {
    _cameraController?.dispose();
    super.onClose();
  }
}
```

**Step 3.2: Camera Controller**
```dart
// app/modules/camera/controllers/camera_controller.dart
class CameraViewController extends GetxController {
  final CameraService _cameraService = Get.find<CameraService>();
  final ConnectivityService _connectivityService = Get.find<ConnectivityService>();
  
  // Reactive state
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isCameraReady = false.obs;
  
  CameraController? get cameraController => _cameraService.controller;
  
  @override
  void onInit() {
    super.onInit();
    _initializeCamera();
  }
  
  void _initializeCamera() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      // Check camera permission
      final permission = await Permission.camera.request();
      if (permission != PermissionStatus.granted) {
        errorMessage.value = 'Camera permission denied';
        return;
      }
      
      // Initialize camera if not already done
      if (!_cameraService.isCameraInitialized) {
        await _cameraService.init();
      }
      
      isCameraReady.value = true;
    } catch (e) {
      errorMessage.value = 'Failed to initialize camera: $e';
      Get.log('Camera initialization error: $e');
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<void> captureImage() async {
    try {
      isLoading.value = true;
      
      final image = await _cameraService.takePicture();
      if (image != null) {
        // Navigate to classification result screen
        Get.toNamed(Routes.CLASSIFICATION_RESULT, arguments: {
          'imagePath': image.path,
          'source': 'camera'
        });
      }
    } catch (e) {
      errorMessage.value = 'Failed to capture image: $e';
      Get.snackbar(
        'Error',
        'Failed to capture image',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<void> pickFromGallery() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        Get.toNamed(Routes.CLASSIFICATION_RESULT, arguments: {
          'imagePath': pickedFile.path,
          'source': 'gallery'
        });
      }
    } catch (e) {
      errorMessage.value = 'Failed to pick image from gallery: $e';
      Get.snackbar(
        'Error',
        'Failed to pick image from gallery',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
  
  void retryInitialization() {
    _initializeCamera();
  }
}
```

### Phase 4: Data Layer with GetX Repository Pattern[5][9]

**Step 4.1: Domain Entities**
```dart
// app/domain/entities/classification_result.dart
class ClassificationResult {
  final String id;
  final String foodLabel;
  final double confidence;
  final String imagePath;
  final DateTime timestamp;
  final bool isOffline;
  final String source; // 'camera' or 'gallery'
  
  ClassificationResult({
    required this.id,
    required this.foodLabel,
    required this.confidence,
    required this.imagePath,
    required this.timestamp,
    this.isOffline = false,
    this.source = 'camera',
  });
  
  ClassificationResult copyWith({
    String? id,
    String? foodLabel,
    double? confidence,
    String? imagePath,
    DateTime? timestamp,
    bool? isOffline,
    String? source,
  }) {
    return ClassificationResult(
      id: id ?? this.id,
      foodLabel: foodLabel ?? this.foodLabel,
      confidence: confidence ?? this.confidence,
      imagePath: imagePath ?? this.imagePath,
      timestamp: timestamp ?? this.timestamp,
      isOffline: isOffline ?? this.isOffline,
      source: source ?? this.source,
    );
  }
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'foodLabel': foodLabel,
    'confidence': confidence,
    'imagePath': imagePath,
    'timestamp': timestamp.toIso8601String(),
    'isOffline': isOffline,
    'source': source,
  };
  
  factory ClassificationResult.fromJson(Map<String, dynamic> json) =>
    ClassificationResult(
      id: json['id'],
      foodLabel: json['foodLabel'],
      confidence: json['confidence'].toDouble(),
      imagePath: json['imagePath'],
      timestamp: DateTime.parse(json['timestamp']),
      isOffline: json['isOffline'] ?? false,
      source: json['source'] ?? 'camera',
    );
}
```

**Step 4.2: Repository Implementation**
```dart
// app/data/repositories/classification_repository_impl.dart
class ClassificationRepositoryImpl extends GetxService implements ClassificationRepository {
  final TFLiteService _tfliteService = Get.find<TFLiteService>();
  final HiveService _hiveService = Get.find<HiveService>();
  final ConnectivityService _connectivityService = Get.find<ConnectivityService>();
  
  @override
  Future<ClassificationResult> classifyImage(String imagePath) async {
    try {
      // Read image file
      final imageFile = File(imagePath);
      final imageBytes = await imageFile.readAsBytes();
      
      // Classify using TFLite
      final prediction = await _tfliteService.classifyImage(imageBytes);
      
      // Create classification result
      final result = ClassificationResult(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        foodLabel: prediction.label,
        confidence: prediction.confidence,
        imagePath: imagePath,
        timestamp: prediction.timestamp,
        isOffline: !_connectivityService.isConnected,
        source: imagePath.contains('camera') ? 'camera' : 'gallery',
      );
      
      // Save to local storage
      await _saveToLocal(result);
      
      return result;
    } catch (e) {
      throw ClassificationException('Classification failed: $e');
    }
  }
  
  @override
  Future<List<ClassificationResult>> getClassificationHistory() async {
    try {
      final results = await _hiveService.getClassifications();
      return results.map((model) => ClassificationResult.fromJson(model.toJson())).toList();
    } catch (e) {
      throw CacheException('Failed to load classification history: $e');
    }
  }
  
  @override
  Future<void> deleteClassification(String id) async {
    try {
      await _hiveService.deleteClassification(id);
    } catch (e) {
      throw CacheException('Failed to delete classification: $e');
    }
  }
  
  @override
  Future<void> clearHistory() async {
    try {
      await _hiveService.clearHistory();
    } catch (e) {
      throw CacheException('Failed to clear history: $e');
    }
  }
  
  Future<void> _saveToLocal(ClassificationResult result) async {
    final model = ClassificationResultModel.fromEntity(result);
    await _hiveService.saveClassification(model);
  }
}
```

### Phase 5: Classification Controller with GetX[10][2][8]

**Step 5.1: Classification Controller**
```dart
// app/modules/classification/controllers/classification_controller.dart
class ClassificationController extends GetxController {
  final ClassificationRepository _repository = Get.find<ClassificationRepositoryImpl>();
  
  // Reactive state
  final Rx<ClassificationState> state = ClassificationState.initial().obs;
  final RxString imagePath = ''.obs;
  final RxString imageSource = 'camera'.obs;
  
  @override
  void onInit() {
    super.onInit();
    
    // Get arguments from route
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      imagePath.value = args['imagePath'] ?? '';
      imageSource.value = args['source'] ?? 'camera';
      
      if (imagePath.value.isNotEmpty) {
        classifyImage();
      }
    }
  }
  
  Future<void> classifyImage() async {
    try {
      state.value = ClassificationState.loading();
      
      final result = await _repository.classifyImage(imagePath.value);
      
      state.value = ClassificationState.success(result);
      
      // Show success snackbar
      Get.snackbar(
        'Classification Complete',
        'Food identified: ${result.foodLabel}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
      
    } catch (e) {
      final errorMessage = _mapErrorToMessage(e);
      state.value = ClassificationState.error(errorMessage);
      
      Get.snackbar(
        'Classification Failed',
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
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
  
  String _mapErrorToMessage(dynamic error) {
    if (error is ModelNotLoadedException) {
      return 'Model not loaded. Please restart the app.';
    } else if (error is ClassificationException) {
      return 'Failed to classify the image. Please try again.';
    } else if (error is CacheException) {
      return 'Failed to save result. Storage may be full.';
    } else {
      return 'An unexpected error occurred. Please try again.';
    }
  }
}

// Classification States
abstract class ClassificationState {
  const ClassificationState();
  
  factory ClassificationState.initial() = ClassificationInitial;
  factory ClassificationState.loading() = ClassificationLoading;
  factory ClassificationState.success(ClassificationResult result) = ClassificationSuccess;
  factory ClassificationState.error(String message) = ClassificationError;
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
```

### Phase 6: Connectivity Management for Offline-First[11][12][13]

**Step 6.1: Connectivity Service**
```dart
// app/core/network/connectivity_service.dart
class ConnectivityService extends GetxService {
  final Connectivity _connectivity = Connectivity();
  
  final RxBool _isConnected = false.obs;
  bool get isConnected => _isConnected.value;
  
  late StreamSubscription<ConnectivityResult> _connectivitySubscription;
  
  @override
  void onInit() {
    super.onInit();
    _initConnectivity();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
  }
  
  Future<void> _initConnectivity() async {
    try {
      final result = await _connectivity.checkConnectivity();
      _updateConnectionStatus(result);
    } catch (e) {
      Get.log('Failed to check connectivity: $e');
      _isConnected.value = false;
    }
  }
  
  void _updateConnectionStatus(ConnectivityResult result) {
    _isConnected.value = result != ConnectivityResult.none;
    
    if (_isConnected.value) {
      Get.snackbar(
        'Connection Restored',
        'You are back online',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } else {
      Get.snackbar(
        'Connection Lost',
        'You are now offline',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.orange.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    }
  }
  
  @override
  void onClose() {
    _connectivitySubscription.cancel();
    super.onClose();
  }
}

// Connectivity Controller
class ConnectivityController extends GetxController {
  final ConnectivityService _connectivityService = Get.find<ConnectivityService>();
  
  bool get isConnected => _connectivityService.isConnected;
  
  // Stream for reactive UI updates
  Stream<bool> get connectivityStream => 
    _connectivityService._connectivity.onConnectivityChanged
        .map((result) => result != ConnectivityResult.none);
}
```

### Phase 7: UI Implementation with GetX Views[14][1][2]

**Step 7.1: Camera Screen**
```dart
// app/modules/camera/views/camera_screen.dart
class CameraScreen extends GetView<CameraViewController> {
  const CameraScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Classification'),
        actions: [
          // Connectivity indicator
          GetX<ConnectivityController>(
            builder: (connectivityController) {
              return Icon(
                connectivityController.isConnected ? Icons.wifi : Icons.wifi_off,
                color: connectivityController.isConnected ? Colors.green : Colors.red,
              );
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          // Offline banner
          GetX<ConnectivityController>(
            builder: (connectivityController) {
              if (!connectivityController.isConnected) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  color: Colors.orange,
                  child: const Text(
                    'Working in offline mode',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          
          // Camera preview
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Initializing camera...'),
                    ],
                  ),
                );
              }
              
              if (controller.errorMessage.value.isNotEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        controller.errorMessage.value,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: controller.retryInitialization,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }
              
              if (controller.isCameraReady.value && controller.cameraController != null) {
                return CameraPreview(controller.cameraController!);
              }
              
              return const Center(child: CircularProgressIndicator());
            }),
          ),
          
          // Control buttons
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FloatingActionButton(
                  heroTag: "gallery",
                  onPressed: controller.pickFromGallery,
                  backgroundColor: Colors.blue,
                  child: const Icon(Icons.photo_library),
                ),
                Obx(() => FloatingActionButton.large(
                  heroTag: "camera",
                  onPressed: controller.isLoading.value ? null : controller.captureImage,
                  backgroundColor: controller.isLoading.value ? Colors.grey : Colors.green,
                  child: controller.isLoading.value 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Icon(Icons.camera_alt),
                )),
                FloatingActionButton(
                  heroTag: "history",
                  onPressed: () => Get.toNamed(Routes.HISTORY),
                  backgroundColor: Colors.purple,
                  child: const Icon(Icons.history),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

**Step 7.2: Classification Result Screen**
```dart
// app/modules/classification/views/classification_result_screen.dart
class ClassificationResultScreen extends GetView<ClassificationController> {
  const ClassificationResultScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Classification Result'),
        actions: [
          IconButton(
            onPressed: controller.navigateToHistory,
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      body: Obx(() {
        final state = controller.state.value;
        
        if (state is ClassificationLoading) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(
                  'Analyzing food image...',
                  style: TextStyle(fontSize: 18),
                ),
                SizedBox(height: 8),
                Text(
                  'This may take a few seconds',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }
        
        if (state is ClassificationError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Classification Failed',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: controller.retryClassification,
                        child: const Text('Retry'),
                      ),
                      ElevatedButton(
                        onPressed: controller.captureAnother,
                        child: const Text('Capture Another'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }
        
        if (state is ClassificationSuccess) {
          return _buildSuccessView(context, state.result);
        }
        
        return const SizedBox.shrink();
      }),
    );
  }
  
  Widget _buildSuccessView(BuildContext context, ClassificationResult result) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Image display
          Card(
            elevation: 8,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(result.imagePath),
                height: 300,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Classification result card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'Food Detected',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  
                  // Food label
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Theme.of(context).primaryColor.withOpacity(0.1),
                          Theme.of(context).primaryColor.withOpacity(0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Text(
                      result.foodLabel.toUpperCase(),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Confidence score
                  Text(
                    'Confidence Score',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  
                  // Animated progress bar
                  Container(
                    height: 12,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      color: Colors.grey[300],
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: result.confidence,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          gradient: LinearGradient(
                            colors: [
                              _getConfidenceColor(result.confidence),
                              _getConfidenceColor(result.confidence).withOpacity(0.7),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 8),
                  
                  Text(
                    '${(result.confidence * 100).toStringAsFixed(1)}%',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: _getConfidenceColor(result.confidence),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  
                  // Additional info
                  const SizedBox(height: 16),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildInfoChip(
                        Icons.source,
                        'Source: ${result.source.toUpperCase()}',
                        Colors.blue,
                      ),
                      if (result.isOffline)
                        _buildInfoChip(
                          Icons.wifi_off,
                          'Offline',
                          Colors.orange,
                        ),
                      _buildInfoChip(
                        Icons.schedule,
                        DateFormat('HH:mm').format(result.timestamp),
                        Colors.grey,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: controller.captureAnother,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Classify Another'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: controller.navigateToHistory,
                  icon: const Icon(Icons.history),
                  label: const Text('View History'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Chip(
      avatar: Icon(icon, size: 16, color: color),
      label: Text(
        label,
        style: TextStyle(color: color, fontSize: 12),
      ),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide(color: color.withOpacity(0.3)),
    );
  }
  
  Color _getConfidenceColor(double confidence) {
    if (confidence >= 0.8) return Colors.green;
    if (confidence >= 0.6) return Colors.orange;
    return Colors.red;
  }
}
```

### Phase 8: Bindings for Dependency Injection[15][16][3]

**Step 8.1: Camera Binding**
```dart
// app/modules/camera/bindings/camera_binding.dart
class CameraBinding extends Bindings {
  @override
  void dependencies() {
    // Lazy initialization - only create when needed
    Get.lazyPut<CameraViewController>(
      () => CameraViewController(),
    );
    
    Get.lazyPut<ConnectivityController>(
      () => ConnectivityController(),
    );
  }
}
```

**Step 8.2: Classification Binding**
```dart
// app/modules/classification/bindings/classification_binding.dart
class ClassificationBinding extends Bindings {
  @override
  void dependencies() {
    // Repository (if not already registered)
    Get.lazyPut<ClassificationRepository>(
      () => ClassificationRepositoryImpl(),
    );
    
    // Controller
    Get.lazyPut<ClassificationController>(
      () => ClassificationController(),
    );
  }
}
```

### Phase 9: History Management[14]

**Step 9.1: History Controller**
```dart
// app/modules/history/controllers/history_controller.dart
class HistoryController extends GetxController {
  final ClassificationRepository _repository = Get.find<ClassificationRepositoryImpl>();
  
  final RxList<ClassificationResult> classifications = <ClassificationResult>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  
  List<ClassificationResult> get filteredClassifications {
    if (searchQuery.value.isEmpty) {
      return classifications;
    }
    return classifications
        .where((result) => result.foodLabel
            .toLowerCase()
            .contains(searchQuery.value.toLowerCase()))
        .toList();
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
      classifications.assignAll(results.reversed.toList()); // Latest first
      
    } catch (e) {
      errorMessage.value = 'Failed to load history: $e';
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<void> deleteClassification(String id) async {
    try {
      await _repository.deleteClassification(id);
      classifications.removeWhere((result) => result.id == id);
      
      Get.snackbar(
        'Deleted',
        'Classification removed from history',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete classification',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
  
  Future<void> clearAllHistory() async {
    try {
      await _repository.clearHistory();
      classifications.clear();
      
      Get.snackbar(
        'Cleared',
        'All history has been cleared',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to clear history',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
  
  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }
  
  void refreshHistory() {
    loadHistory();
  }
}
```

**Step 9.2: History Screen**
```dart
// app/modules/history/views/history_screen.dart
class HistoryScreen extends GetView<HistoryController> {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Classification History'),
        actions: [
          IconButton(
            onPressed: _showClearHistoryDialog,
            icon: const Icon(Icons.clear_all),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: controller.updateSearchQuery,
              decoration: InputDecoration(
                hintText: 'Search classifications...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
            ),
          ),
          
          // History list
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              
              if (controller.errorMessage.value.isNotEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(controller.errorMessage.value),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: controller.refreshHistory,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }
              
              final filteredResults = controller.filteredClassifications;
              
              if (filteredResults.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.history, size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      Text(
                        controller.searchQuery.value.isNotEmpty
                            ? 'No results found for "${controller.searchQuery.value}"'
                            : 'No classifications yet',
                        style: const TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Start classifying food images to see your history here',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }
              
              return RefreshIndicator(
                onRefresh: controller.loadHistory,
                child: ListView.builder(
                  itemCount: filteredResults.length,
                  itemBuilder: (context, index) {
                    final result = filteredResults[index];
                    return _buildHistoryItem(context, result);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
  
  Widget _buildHistoryItem(BuildContext context, ClassificationResult result) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            File(result.imagePath),
            width: 60,
            height: 60,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              width: 60,
              height: 60,
              color: Colors.grey[300],
              child: const Icon(Icons.image_not_supported),
            ),
          ),
        ),
        title: Text(
          result.foodLabel,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${(result.confidence * 100).toStringAsFixed(1)}% confidence'),
            Text(
              DateFormat('MMM dd, yyyy • HH:mm').format(result.timestamp),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (result.isOffline)
              const Icon(Icons.wifi_off, color: Colors.orange, size: 16),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'delete') {
                  _showDeleteConfirmation(result);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  void _showDeleteConfirmation(ClassificationResult result) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Classification'),
        content: Text('Are you sure you want to delete "${result.foodLabel}"?'),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteClassification(result.id);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
  
  void _showClearHistoryDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Clear All History'),
        content: const Text('Are you sure you want to clear all classification history? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.clearAllHistory();
            },
            child: const Text('Clear All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
```

### Phase 10: Testing with GetX

**Step 10.1: Controller Tests**
```dart
// test/modules/classification/controllers/classification_controller_test.dart
void main() {
  late ClassificationController controller;
  late MockClassificationRepository mockRepository;
  
  setUp(() {
    Get.testMode = true;
    mockRepository = MockClassificationRepository();
    
    // Register mock repository
    Get.put<ClassificationRepository>(mockRepository);
    
    controller = ClassificationController();
  });
  
  tearDown(() {
    Get.reset();
  });
  
  group('ClassificationController', () {
    testWidgets('should classify image successfully', (tester) async {
      // Arrange
      const testImagePath = '/test/image.jpg';
      final testResult = ClassificationResult(
        id: '1',
        foodLabel: 'pizza',
        confidence: 0.95,
        imagePath: testImagePath,
        timestamp: DateTime.now(),
      );
      
      when(mockRepository.classifyImage(testImagePath))
          .thenAnswer((_) async => testResult);
      
      controller.imagePath.value = testImagePath;
      
      // Act
      await controller.classifyImage();
      
      // Assert
      expect(controller.state.value, isA<ClassificationSuccess>());
      final successState = controller.state.value as ClassificationSuccess;
      expect(successState.result.foodLabel, equals('pizza'));
      expect(successState.result.confidence, equals(0.95));
    });
    
    testWidgets('should handle classification error', (tester) async {
      // Arrange
      const testImagePath = '/test/image.jpg';
      when(mockRepository.classifyImage(testImagePath))
          .thenThrow(ClassificationException('Test error'));
      
      controller.imagePath.value = testImagePath;
      
      // Act
      await controller.classifyImage();
      
      // Assert
      expect(controller.state.value, isA<ClassificationError>());
      final errorState = controller.state.value as ClassificationError;
      expect(errorState.message, contains('Test error'));
    });
  });
}
```

## Key Implementation Features

### **GetX Architecture Benefits**[3][1][2]
- **Reactive State Management**: Automatic UI updates with Obx and reactive variables
- **Dependency Injection**: Easy service registration with Get.put, Get.lazyPut, Get.putAsync
- **Route Management**: Simple navigation with Get.toNamed, Get.offNamed
- **Performance**: Lightweight with selective rebuilds

### **Clean Architecture with GetX**[1][4][5]
- **Controller-Service Separation**: Controllers handle UI logic, Services handle business logic
- **Repository Pattern**: Data access abstraction with GetX dependency injection
- **Reactive Bindings**: Automatic controller lifecycle management

### **Offline-First Capabilities**[12][13][17]
- **Local Storage**: Hive database for classification history
- **Connectivity Monitoring**: Real-time network status with reactive UI updates
- **Offline Mode**: Full app functionality without internet
- **Sync Indicators**: Clear offline/online status display

### **Error Handling & Recovery**[2][10]
- **Reactive Error States**: UI automatically responds to error states
- **User-friendly Messages**: Contextual error messages with retry options
- **GetX Snackbars**: Built-in notifications for success/error feedback

## Development Timeline

1. **Week 1**: GetX setup, core services, and dependency injection
2. **Week 2**: TensorFlow Lite integration with GetX services
3. **Week 3**: Camera implementation and controller setup
4. **Week 4**: Data layer with repository pattern and GetX DI
5. **Week 5**: Classification controller and reactive state management
6. **Week 6**: UI implementation with GetX views and reactive updates
7. **Week 7**: Offline-first features and connectivity management
8. **Week 8**: History management and local storage
9. **Week 9**: Testing, error handling, and performance optimization
10. **Week 10**: Final testing, documentation, and deployment

This comprehensive GetX-based implementation provides a production-ready Flutter application with clean architecture, reactive state management, efficient dependency injection, and excellent offline-first capabilities while maintaining code simplicity and developer productivity.

[1](https://dev.to/ahmaddarwish/flutter-getx-clean-architecture-4ppk)
[2](https://www.bacancytechnology.com/blog/flutter-state-management-using-getx)
[3](https://pub.dev/packages/get)
[4](https://github.com/phamdinhduc795397/flutter-getx-clean-architecture)
[5](https://github.com/iamageo/flutter_mvvm_template)
[6](https://colinchflutter.github.io/2023-09-29/09-25-57-175440-working-with-image-segmentation-and-object-recognition-using-getx/)
[7](https://www.youtube.com/watch?v=yjwCFcPfAcQ)
[8](https://dev.to/arslanyousaf12/flutter-getx-tutorial-the-ultimate-beginners-guide-to-easy-state-management-18kg)
[9](https://blog.logrocket.com/implementing-repository-pattern-flutter/)
[10](https://www.dhiwise.com/post/flutter-state-management-with-getx)
[11](https://www.reddit.com/r/flutterhelp/comments/1n364qp/flutter_getx_app_randomly_stuck_in_no_internet/)
[12](https://stackoverflow.com/questions/64286074/flutter-syncing-offline-data-with-online-server-complete-solution)
[13](https://dev.to/anurag_dev/implementing-offline-first-architecture-in-flutter-part-2-building-sync-mechanisms-and-handling-4mb1)
[14](https://blog.logrocket.com/ultimate-guide-getx-state-management-flutter/)
[15](https://tillitsdone.com/blogs/getx-dependency-injection-guide/)
[16](https://www.linkedin.com/pulse/dependency-injection-flutter-getx-anuj-kumar-0pg1f)
[17](https://docs.flutter.dev/app-architecture/design-patterns/offline-first)
[18](https://www.yourteaminindia.com/blog/getx-and-bloc-architecture-in-flutter)
[19](https://stackoverflow.com/questions/72448676/how-to-use-getx-state-management-without-using-getview)
[20](https://github.com/jonataslaw/getx/discussions/3070)
[21](https://reliasoftware.com/blog/clean-architecture-flutter)
[22](https://www.mindluster.com/lesson/73366-video)
[23](https://blog.stackademic.com/create-flutter-project-with-getx-pattern-d3c1bdaa4109)
[24](https://github.com/topics/flutter-clean-architecture)
[25](https://stackoverflow.com/questions/67856751/can-i-use-getx-and-bloc-state-management-in-one-project-social-network-app-b)
[26](https://www.reddit.com/r/FlutterDev/comments/1eb6lkf/flutter_clean_architecture/)
[27](https://www.blup.in/blog/getx-in-flutter-advanced-state-management-navigation-and-dependency-injection)
[28](https://www.linkedin.com/pulse/starter-flutter-project-getx-jahid-hasan-fpghc)
[29](https://www.linkedin.com/posts/md-golam-kausar-7a34511b0_flutter-mobiledevelopment-offlinefirst-activity-7373012417854943232-t_73)
[30](https://www.reddit.com/r/FlutterDev/comments/1giok8m/what_is_the_most_suitable_architecture_for_my/)
[31](https://www.youtube.com/watch?v=Qm1Gh17NV54)
[32](https://www.oneclickitsolution.com/blog/flutter-getx-routes-management)
[33](https://stackoverflow.com/questions/79643279/what-is-the-recommended-folder-structure-for-a-flutter-project-using-getx-with-m)
[34](https://www.youtube.com/watch?v=Ulhn_Pp5bMo)