import 'package:camera/camera.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../services/camera_service.dart';
import '../../../core/network/connectivity_service.dart';
import '../../../routes/app_routes.dart';

class CameraViewController extends GetxController {
  final CameraService _cameraService = Get.find<CameraService>();
  final ConnectivityService _connectivityService =
      Get.find<ConnectivityService>();

  // Reactive state
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isCameraReady = false.obs;
  final RxBool isFlashOn = false.obs;

  CameraController? get cameraController => _cameraService.controller;
  bool get isConnected => _connectivityService.isConnected;

  @override
  void onInit() {
    super.onInit();
    _initializeCamera();
  }

  void _initializeCamera() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      if (!_cameraService.isCameraInitialized) {
        await _cameraService.init();
      }

      isCameraReady.value = _cameraService.isCameraInitialized;

      if (isCameraReady.value) {
        Get.printInfo(info: 'Camera ready for use');
      }
    } catch (e) {
      errorMessage.value = e.toString();
      Get.printError(info: 'Camera initialization failed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> captureImage() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final image = await _cameraService.takePicture();
      if (image != null) {
        // Navigate to classification result screen with image path
        Get.toNamed(
          Routes.CLASSIFICATION_RESULT,
          arguments: {'imagePath': image.path, 'imageSource': 'camera'},
        );
      }
    } catch (e) {
      errorMessage.value = 'Failed to capture image: $e';
      Get.showSnackbar(
        GetSnackBar(
          title: 'Error',
          message: 'Failed to capture image: $e',
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pickFromGallery() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        // Navigate to classification result screen with image path
        Get.toNamed(
          Routes.CLASSIFICATION_RESULT,
          arguments: {'imagePath': pickedFile.path, 'imageSource': 'gallery'},
        );
      }
    } catch (e) {
      errorMessage.value = 'Failed to pick image: $e';
      Get.showSnackbar(
        GetSnackBar(
          title: 'Error',
          message: 'Failed to pick image: $e',
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleFlash() async {
    try {
      isFlashOn.value = !isFlashOn.value;
      final flashMode = isFlashOn.value ? FlashMode.torch : FlashMode.off;
      await _cameraService.setFlashMode(flashMode);
    } catch (e) {
      Get.printError(info: 'Failed to toggle flash: $e');
    }
  }

  Future<void> switchCamera() async {
    try {
      isLoading.value = true;
      await _cameraService.switchCamera();
      isCameraReady.value = _cameraService.isCameraInitialized;
    } catch (e) {
      errorMessage.value = 'Failed to switch camera: $e';
      Get.showSnackbar(
        GetSnackBar(
          title: 'Error',
          message: 'Failed to switch camera: $e',
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      isLoading.value = false;
    }
  }

  void navigateToHistory() {
    Get.toNamed(Routes.HISTORY);
  }

  void retryInitialization() {
    _initializeCamera();
  }

  void clearError() {
    errorMessage.value = '';
  }
}
