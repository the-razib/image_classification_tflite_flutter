import 'package:get/get.dart';
import '../controllers/camera_controller.dart';

class CameraBinding extends Bindings {
  @override
  void dependencies() {
    // Lazy initialization - only create when needed
    Get.lazyPut<CameraViewController>(
      () => CameraViewController(),
      fenix: true, // Keep instance alive even when not used
    );
  }
}
