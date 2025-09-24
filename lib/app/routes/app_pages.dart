import 'package:get/get.dart';
import '../modules/camera/bindings/camera_binding.dart';
import '../modules/camera/views/camera_screen.dart';
import '../modules/classification/bindings/classification_binding.dart';
import '../modules/classification/views/classification_result_screen.dart';
import '../modules/history/bindings/history_binding.dart';
import '../modules/history/views/history_screen.dart';
import 'app_routes.dart';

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
