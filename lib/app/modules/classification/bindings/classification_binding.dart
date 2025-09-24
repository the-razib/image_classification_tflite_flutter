import 'package:get/get.dart';
import '../controllers/classification_controller.dart';
import '../../../data/repositories/classification_repository_impl.dart';

class ClassificationBinding extends Bindings {
  @override
  void dependencies() {
    // Repository (if not already registered)
    if (!Get.isRegistered<ClassificationRepositoryImpl>()) {
      Get.lazyPut<ClassificationRepositoryImpl>(
        () => ClassificationRepositoryImpl(),
      );
    }

    // Controller
    Get.lazyPut<ClassificationController>(() => ClassificationController());
  }
}
