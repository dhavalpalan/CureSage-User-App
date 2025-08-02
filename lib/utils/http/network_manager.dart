import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../loaders/loaders.dart';

class NetworkManager extends GetxController {
  static NetworkManager get instance => Get.find();

  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;
  final Rx<ConnectivityResult> _connectionStatus = ConnectivityResult.none.obs;

  @override
  void onInit() {
    super.onInit();
    // Listen to connectivity changes and process the first result
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((resultList) {
      if (resultList.isNotEmpty) {
        _updateConnectionStatus(resultList.first);
      }
    });
  }

  Future<void> _updateConnectionStatus(ConnectivityResult result) async {
    _connectionStatus.value = result;

    if (_connectionStatus.value == ConnectivityResult.none) {
     CLoaders.warningSnackBar(
        title: "No Internet Connection",
        message: "Please check your internet connection.",
      );
    }
  }

  Future<bool> isConnected() async {
    try {
      final result = await _connectivity.checkConnectivity();
      if (result.isEmpty || result.every((result) => result == ConnectivityResult.none)) {
        return false;
      }else{
        return true;
      }
    } on PlatformException catch (_) {
      return false;
    }
  }

  @override
  void onClose() {
    super.onClose();
    // Cancel the subscription to avoid memory leaks
    _connectivitySubscription.cancel();
  }
}
