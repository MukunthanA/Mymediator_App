import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/base_controller.dart';

class AppColors {
  bool darkTheme = false;

  BaseController baseCtrl = Get.put(BaseController());

  AppColors() {
    baseCtrl.isDarkModeEnabled.listen((value) {
      changeColors();
    });
  }

  changeColors() {
    if (darkTheme == true) {
      dark = Colors.white;
    } else {
      dark = Colors.black;
    }
  }

  static Color dark = Colors.black;
  static const Color primary = Color(0xFF02487C);
  static const Color green = Color(0xFF18A60B);
  static const Color black = Color(0xFF000000);
  static const Color lightgray = Color(0xFFE7E7E7);
  static const Color gray = Color(0xFF858484);
  static const Color red = Color(0xFFFF0000);
  static const Color white = Color(0xFFffffff);
}
