import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NetworkController extends GetxController {
  static NetworkController get to => Get.find<NetworkController>();

  final RxBool isConnected = true.obs;
  final RxBool isChecking = false.obs;

  Timer? _periodicTimer;
  bool _isDisposed = false;

  @override
  void onInit() {
    super.onInit();
    checkConnectionNow();
    _startMonitoring();
  }

  void _startMonitoring() {
    _periodicTimer?.cancel();
    _periodicTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      _checkSilently();
    });
  }

  Future<void> _checkSilently() async {
    if (_isDisposed || isChecking.value) return;
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 2));
      final online = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
      if (isConnected.value != online) {
        isConnected.value = online;
      }
    } on SocketException catch (_) {
      if (isConnected.value != false) {
        isConnected.value = false;
      }
    } catch (_) {
      if (isConnected.value != false) {
        isConnected.value = false;
      }
    }
  }

  Future<bool> checkConnectionNow() async {
    if (isChecking.value) return isConnected.value;
    isChecking.value = true;
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 3));
      final online = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
      isConnected.value = online;
      return online;
    } on SocketException catch (_) {
      isConnected.value = false;
      return false;
    } catch (_) {
      isConnected.value = false;
      return false;
    } finally {
      isChecking.value = false;
    }
  }

  void setDisconnected() {
    if (isConnected.value != false) {
      isConnected.value = false;
    }
  }

  void setConnected() {
    if (isConnected.value != true) {
      isConnected.value = true;
    }
  }

  @override
  void onClose() {
    _isDisposed = true;
    _periodicTimer?.cancel();
    super.onClose();
  }
}
