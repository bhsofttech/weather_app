import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:weather/views/no_internet_screen.dart';

class NetworkController extends GetxController {
  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;
  bool isShowingNoInternetDialog = false;

  @override
  void onInit() {
    super.onInit();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
  }

  void _updateConnectionStatus(List<ConnectivityResult> connectivityResult) {
    if (connectivityResult.contains(ConnectivityResult.none) && connectivityResult.length == 1) {
      if (!isShowingNoInternetDialog) {
        isShowingNoInternetDialog = true;
        Get.to(
          () => const NoInternetScreen(),
          transition: Transition.fadeIn,
          fullscreenDialog: true,
        );
      }
    } else {
      if (isShowingNoInternetDialog) {
        isShowingNoInternetDialog = false;
        Get.back();
      }
    }
  }

  Future<void> checkConnectionManual() async {
    List<ConnectivityResult> result = await _connectivity.checkConnectivity();
    if (result.contains(ConnectivityResult.none) && result.length == 1) {
      Get.snackbar(
        "No Internet",
        "Please check your internet connection and try again.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent.withOpacity(0.8),
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
    } else {
      if (isShowingNoInternetDialog) {
        isShowingNoInternetDialog = false;
        Get.back();
      }
    }
  }

  @override
  void onClose() {
    _connectivitySubscription.cancel();
    super.onClose();
  }
}
