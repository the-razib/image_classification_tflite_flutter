import 'package:camera/camera.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import '../core/errors/exceptions.dart' as app_exceptions;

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
      // Request camera permission
      final permissionStatus = await Permission.camera.request();
      if (!permissionStatus.isGranted) {
        throw const app_exceptions.CameraPermissionException();
      }

      // Get available cameras
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        throw const app_exceptions.CameraException(
          'No cameras available on this device',
        );
      }

      // Initialize camera controller with back camera
      _cameraController = CameraController(
        _cameras!.first,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController!.initialize();
      _isCameraInitialized.value = true;

      Get.printInfo(info: 'Camera initialized successfully');
    } catch (e) {
      Get.printError(info: 'Failed to initialize camera: $e');
      if (e is app_exceptions.CameraException ||
          e is app_exceptions.CameraPermissionException) {
        rethrow;
      }
      throw app_exceptions.CameraException(e.toString());
    }
  }

  Future<XFile?> takePicture() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      throw const app_exceptions.CameraNotInitializedException();
    }

    try {
      final image = await _cameraController!.takePicture();
      Get.printInfo(info: 'Picture taken: ${image.path}');
      return image;
    } catch (e) {
      Get.printError(info: 'Failed to take picture: $e');
      throw app_exceptions.CameraException('Failed to take picture: $e');
    }
  }

  Future<void> switchCamera() async {
    if (_cameras == null || _cameras!.length < 2) {
      return;
    }

    try {
      _isCameraInitialized.value = false;
      await _cameraController?.dispose();

      // Find next camera
      final currentCameraIndex = _cameras!.indexOf(
        _cameraController!.description,
      );
      final nextCameraIndex = (currentCameraIndex + 1) % _cameras!.length;

      _cameraController = CameraController(
        _cameras![nextCameraIndex],
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController!.initialize();
      _isCameraInitialized.value = true;

      Get.printInfo(info: 'Camera switched successfully');
    } catch (e) {
      Get.printError(info: 'Failed to switch camera: $e');
      throw app_exceptions.CameraException('Failed to switch camera: $e');
    }
  }

  Future<void> setFlashMode(FlashMode mode) async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      await _cameraController!.setFlashMode(mode);
    } catch (e) {
      Get.printError(info: 'Failed to set flash mode: $e');
    }
  }

  @override
  void onClose() {
    _cameraController?.dispose();
    super.onClose();
  }
}
