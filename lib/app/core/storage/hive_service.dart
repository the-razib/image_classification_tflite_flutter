import 'package:hive_flutter/hive_flutter.dart';
import 'package:get/get.dart';
import '../constants/app_constants.dart';
import '../../data/datasources/models/classification_model.dart';

class HiveService extends GetxService {
  static final HiveService _instance = HiveService._internal();
  static HiveService get instance => _instance;

  HiveService._internal();

  late Box<ClassificationResultModel> _classificationBox;
  late Box _settingsBox;

  Box<ClassificationResultModel> get classificationBox => _classificationBox;
  Box get settingsBox => _settingsBox;

  Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ClassificationResultModelAdapter());
    }

    // Open boxes
    _classificationBox = await Hive.openBox<ClassificationResultModel>(
      AppConstants.classificationHistoryBox,
    );
    _settingsBox = await Hive.openBox(AppConstants.settingsBox);
  }

  // Classification History Methods
  Future<void> saveClassification(ClassificationResultModel result) async {
    await _classificationBox.put(result.id, result);

    // Keep only the latest items to prevent unlimited growth
    if (_classificationBox.length > AppConstants.maxHistoryItems) {
      final keys = _classificationBox.keys.toList();
      final oldestKey = keys.first;
      await _classificationBox.delete(oldestKey);
    }
  }

  List<ClassificationResultModel> getAllClassifications() {
    return _classificationBox.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Future<void> deleteClassification(String id) async {
    await _classificationBox.delete(id);
  }

  Future<void> clearAllClassifications() async {
    await _classificationBox.clear();
  }

  ClassificationResultModel? getClassification(String id) {
    return _classificationBox.get(id);
  }

  // Settings Methods
  Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  T? getSetting<T>(String key, {T? defaultValue}) {
    return _settingsBox.get(key, defaultValue: defaultValue);
  }

  Future<void> deleteSetting(String key) async {
    await _settingsBox.delete(key);
  }

  @override
  void onClose() {
    _classificationBox.close();
    _settingsBox.close();
    super.onClose();
  }
}
