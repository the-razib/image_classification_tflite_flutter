import 'package:get/get.dart';
import '../controllers/history_controller.dart';
import '../../../data/repositories/classification_repository_impl.dart';

class HistoryBinding extends Bindings {
  @override
  void dependencies() {
    // Repository (if not already registered)
    if (!Get.isRegistered<ClassificationRepositoryImpl>()) {
      Get.lazyPut<ClassificationRepositoryImpl>(
        () => ClassificationRepositoryImpl(),
      );
    }

    // Controller
    Get.lazyPut<HistoryController>(() => HistoryController());
  }
}
