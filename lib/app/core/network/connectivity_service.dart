import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ConnectivityService extends GetxService {
  final Connectivity _connectivity = Connectivity();

  final RxBool _isConnected = false.obs;
  bool get isConnected => _isConnected.value;

  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;

  @override
  void onInit() {
    super.onInit();
    _initConnectivity();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _updateConnectionStatus,
    );
  }

  Future<void> _initConnectivity() async {
    try {
      final result = await _connectivity.checkConnectivity();
      _updateConnectionStatus(result);
    } catch (e) {
      Get.printError(info: 'Failed to check connectivity: $e');
    }
  }

  void _updateConnectionStatus(List<ConnectivityResult> results) {
    _isConnected.value = !results.contains(ConnectivityResult.none);

    if (_isConnected.value) {
      Get.printInfo(
        info: 'Device is online - Connection: ${results.first.name}',
      );
    } else {
      Get.printInfo(info: 'Device is offline');
    }

    // You can show snackbars or handle connection changes here
    if (!_isConnected.value) {
      Get.showSnackbar(
        const GetSnackBar(
          title: 'No Internet Connection',
          message:
              'You are currently offline. The app will work with limited functionality.',
          duration: Duration(seconds: 3),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  void onClose() {
    _connectivitySubscription.cancel();
    super.onClose();
  }
}
