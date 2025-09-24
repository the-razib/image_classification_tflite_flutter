import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/core/storage/hive_service.dart';
import 'app/services/tflite_service.dart';
import 'app/services/camera_service.dart';
import 'app/core/network/connectivity_service.dart';
import 'app/data/repositories/classification_repository_impl.dart';
import 'app/routes/app_pages.dart';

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
  try {
    await Get.putAsync<TFLiteService>(() => TFLiteService().init());
    await Get.putAsync<CameraService>(() => CameraService().init());
    Get.put<ConnectivityService>(ConnectivityService(), permanent: true);
    Get.put<HiveService>(HiveService.instance, permanent: true);
    Get.put<ClassificationRepositoryImpl>(
      ClassificationRepositoryImpl(),
      permanent: true,
    );

    Get.printInfo(info: 'All services initialized successfully');
  } catch (e) {
    Get.printError(info: 'Failed to initialize services: $e');
  }
}

class FoodClassificationApp extends StatelessWidget {
  const FoodClassificationApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Food Classification',
      theme: ThemeData(
        primarySwatch: Colors.green,
        primaryColor: Colors.green,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        useMaterial3: true,
      ),
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
      debugShowCheckedModeBanner: false,
    );
  }
}
