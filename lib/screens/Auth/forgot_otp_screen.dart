import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_assets.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/models/auth_models/send_otp_model.dart';
import 'package:mymediator/models/auth_models/verfiy_otp_model.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:mymediator/conts/comman_sucess_fail_popup.dart';

class ForgotOtpScreen extends ConsumerStatefulWidget {
  const ForgotOtpScreen({super.key});

  @override
  ConsumerState<ForgotOtpScreen> createState() => _ForgotOtpScreenState();
}

class _ForgotOtpScreenState extends ConsumerState<ForgotOtpScreen> {
  String currentText = "";
  late String name;
  late String mobile;
  late String password;

  // Timer variables
  int _remainingSeconds = 30;
  Timer? _timer;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();

    /// ------------------------ READ ARGUMENTS FROM SIGNUP ------------------------
    final args = Get.arguments;

    mobile = args["mobile"] ?? "";

    print("Mobile: $mobile");

    // Start timer on screen load
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    setState(() {
      _remainingSeconds = 30;
      _canResend = false;
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        setState(() {
          _canResend = true;
        });
        timer.cancel();
      }
    });
  }

  void _resendOtp() async {
    if (!_canResend) return;

    final sendOtpModel = SendOtpModel(
      phone: mobile,
      purpose: "password_reset",
    );

    try {
      // Show loading indicator
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final response = await ref.read(sendOtpProvider(sendOtpModel).future);

      // Close loading dialog
      Get.back();

      print("OTP Resent successfully → $response");

      // Show success message
      showCommonPopup(
        context: context,
        type: PopupType.success,
        title: "Success",
        message: response['message'] ?? "OTP sent successfully",
      );

      // Restart timer
      _startTimer();
    } catch (e) {
      // Close loading dialog
      Get.back();

      // Show error message
      showCommonPopup(
        context: context,
        type: PopupType.failure,
        title: "Error",
        message: e.toString(),
      );
    }
  }

  void verifyOtpNow() async {
    if (currentText.length != 4) {
      showCommonPopup(
        context: context,
        type: PopupType.failure,
        title: "Error",
        message: "Please enter a valid 4-digit OTP",
      );
      return;
    }

    final model = VerifyOtpModel(
      phone: mobile,
      purpose: "password_reset",
      otp: currentText,
    );

    try {
      // Show loading
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final response = await ref.read(verifyOtpProvider(model).future);

      // Close loading
      Get.back();

      print("OTP Verified Successfully → $response");

      showCommonPopup(
        context: context,
        type: PopupType.success,
        title: "Success",
        message: response['message'] ?? "OTP Verified Successfully",
      );

      /// 🔥 Navigate to Reset Password Screen
      Future.delayed(const Duration(milliseconds: 500), () {
        Get.toNamed(
          RouterConts.forgotpassword,
          arguments: {
            "mobile": mobile, // pass mobile number properly
          },
        );
      });
    } catch (e) {
      Get.back();

      showCommonPopup(
        context: context,
        type: PopupType.failure,
        title: "Verification Failed",
        message: e.toString(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Image.asset(
                'assets/images/loginappbarimage.png',
                fit: BoxFit.cover,
                width: MediaQuery.of(context).size.width,
                height: 100,
              ),
              Padding(
                padding: const EdgeInsets.only(left: 21),
                child: Align(
                  alignment: Alignment.center,
                  child: Image.asset(
                    AppAssets.forgotpasswordotp,
                    height: 250.h,
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Color(0xFFCECECE), width: 1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(40),
                    topRight: Radius.circular(40),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => Get.back(),
                            child: Icon(
                              Icons.arrow_back_ios_new,
                              size: 20.sp,
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                "OTP Verification",
                                style: FontFamilies.poppinsExtraBold.copyWith(
                                  fontSize: 20.sp,
                                ),
                              ),
                            ),
                          ),
                          Icon(
                            Icons.arrow_back_ios_new,
                            size: 20.sp,
                            color: Colors.transparent,
                          ),
                        ],
                      ),
                      SizedBox(height: 21),
                      Text(
                        "Enter your OTP code here",
                        style: TextStyle(
                          fontFamily: FontFamilies.montserrat,
                          fontSize: 18.22.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 30),
                      PinCodeTextField(
                        appContext: context,
                        length: 4,
                        obscureText: false,
                        animationType: AnimationType.fade,
                        keyboardType: TextInputType.number,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        textStyle: TextStyle(
                          color:
                              currentText.isEmpty ? Colors.black : Colors.white,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                        pinTheme: PinTheme(
                          shape: PinCodeFieldShape.circle,
                          fieldHeight: 56.w,
                          fieldWidth: 56.w,
                          activeColor: Colors.blue,
                          selectedColor: Colors.green,
                          inactiveColor: Colors.grey,
                          activeFillColor: currentText.isEmpty
                              ? const Color(0xFFEDEDED)
                              : const Color(0xFF02487C),
                          inactiveFillColor: const Color(0xFFEDEDED),
                          selectedFillColor: const Color(0xFFEDEDED),
                          fieldOuterPadding:
                              EdgeInsets.symmetric(horizontal: 2.w),
                        ),
                        enableActiveFill: true,
                        onChanged: (value) {
                          setState(() {
                            currentText = value;
                          });
                        },
                        onCompleted: (value) {
                          print("OTP Entered: $value");
                        },
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Don't received code ? ",
                            style: FontFamilies.poppinsSemiBold.copyWith(
                              fontSize: 17.sp,
                              color: Color(0xFF898080),
                            ),
                          ),
                          GestureDetector(
                            onTap: _canResend ? _resendOtp : null,
                            child: Text(
                              _canResend
                                  ? "Resend"
                                  : "Resend ($_remainingSeconds s)",
                              style: FontFamilies.poppinsExtraBold.copyWith(
                                fontSize: 17.sp,
                                color: _canResend
                                    ? Color(0xFF000000)
                                    : Color(0xFF898080),
                              ),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        height: 50.h,
                        child: ElevatedButton(
                          onPressed: verifyOtpNow,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF02487C),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(43.r),
                            ),
                            elevation: 2,
                          ),
                          child: Text(
                            "Verify",
                            style: FontFamilies.poppinsSemiBold.copyWith(
                              fontSize: 18.sp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 40,
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
