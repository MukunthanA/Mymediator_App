// ignore_for_file: sort_child_properties_last

import 'dart:async';
import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/models/auth_models/resgister_model.dart';
import 'package:mymediator/models/auth_models/send_otp_model.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:mymediator/conts/comman_sucess_fail_popup.dart';
import 'package:mymediator/conts/respovise_helper.dart';
import 'package:mymediator/conts/location_controller.dart';
import 'package:mymediator/conts/facebook_analytics_service.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  String currentText = "";
  late String name;
  late String mobile;
  late String password;

  // Timer variables
  int _remainingSeconds = 30;
  Timer? _timer;
  bool _canResend = false;
  bool _otpExpired = false; // ✅ NEW: Track if OTP expired

  // ✅ NEW: Controller to programmatically clear PIN field
  final TextEditingController _pinController = TextEditingController();

  @override
  void initState() {
    super.initState();

    /// ------------------------ READ ARGUMENTS FROM SIGNUP ------------------------
    final args = Get.arguments;

    name = args["name"] ?? "";
    mobile = args["mobile"] ?? "";
    password = args["password"] ?? "";

    print("📌 RECEIVED FROM SIGNUP:");
    print("Name: $name");
    print("Mobile: $mobile");
    print("Password: $password");
    print("------------------------------------------------------");

    // Start timer on screen load
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    // _pinController.dispose(); // ✅ Dispose controller
    super.dispose();
  }

  void _startTimer() {
    setState(() {
      _remainingSeconds = 30;
      _canResend = false;
      _otpExpired = false; // ✅ Reset expired flag when timer starts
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
          _otpExpired = true; // ✅ Mark OTP as expired
        });
        timer.cancel();

        // ✅ AUTO CLEAR PIN when timer expires
        _clearPin();
      }
    });
  }

  // ✅ NEW: Clear PIN field and reset currentText
  void _clearPin() {
    _pinController.clear();
    setState(() {
      currentText = "";
    });
  }

  void _resendOtp() async {
    if (!_canResend) return;

    // ✅ AUTO CLEAR PIN when Resend is tapped
    _clearPin();

    final sendOtpModel = SendOtpModel(
      phone: mobile,
      purpose: "registration",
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
    // ✅ NEW: Block verify if OTP is expired
    if (_otpExpired) {
      showCommonPopup(
        context: context,
        type: PopupType.failure,
        title: "OTP Expired",
        message: "Your OTP has expired. Please resend and try again.",
      );
      return;
    }

    if (currentText.length != 4) {
      showCommonPopup(
        context: context,
        type: PopupType.failure,
        title: "Error",
        message: "Please enter valid 4-digit OTP",
      );
      return;
    }

    final model = RegisterModel(
      phone: mobile,
      purpose: "registration",
      otp: currentText,
      name: name,
      password: password,
    );

    try {
      // Show loading indicator
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final response = await ref.read(registerUserProvider(model).future);

      // Close loading dialog
      Get.back();

      print("OTP Verified successfully → $response");

      // Meta / Facebook App Event: Complete Registration
      FacebookAnalyticsService.logCompleteRegistration(
        registrationMethod: "Mobile OTP",
      );

      // Show success message
      showCommonPopup(
        context: context,
        type: PopupType.success,
        title: "Success",
        message: response['message'] ?? "Registration successful",
      );

      // Navigate to dashboard after a short delay, clearing previous auth routes
      Future.delayed(const Duration(milliseconds: 500), () {
        invalidateUserSessionProviders(ref);
        if (Get.isRegistered<LocationController>()) {
          Get.find<LocationController>().fetchCurrentLocation();
        }
        Get.offAllNamed(RouterConts.dashboard);
      });
    } catch (e) {
      // Close loading dialog
      Get.back();

      // Show error message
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
    final responsive = context.responsive;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/images/loginappbarimage.png',
                        fit: BoxFit.cover,
                        width: MediaQuery.of(context).size.width,
                        height: responsive.getValue(
                          mobile: 100,
                          tablet: 120,
                          desktop: 140,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 21),
                        child: Align(
                          alignment: Alignment.center,
                          child: Image.asset(
                            "assets/images/otp.png",
                            height: responsive.getValue(
                              mobile: 200,
                              tablet: 230,
                              desktop: 250,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border:
                                Border.all(color: Color(0xFFCECECE), width: 1),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(40),
                              topRight: Radius.circular(40),
                            ),
                          ),
                          child: Padding(
                            padding: responsive.padding(
                              mobile: 16,
                              tablet: 24,
                              desktop: 32,
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () => Get.back(),
                                      child: Icon(
                                        Icons.arrow_back_ios_new,
                                        size: responsive.fontSize(
                                          mobile: 20,
                                          tablet: 24,
                                          desktop: 28,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Center(
                                        child: Text(
                                          "OTP Verification",
                                          style: FontFamilies.poppinsExtraBold
                                              .copyWith(
                                            fontSize: responsive.fontSize(
                                              mobile: 20,
                                              tablet: 24,
                                              desktop: 28,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_back_ios_new,
                                      size: responsive.fontSize(
                                        mobile: 20,
                                        tablet: 24,
                                        desktop: 28,
                                      ),
                                      color: Colors.transparent,
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: responsive.spacing(
                                    mobile: 15,
                                    tablet: 18,
                                    desktop: 21,
                                  ),
                                ),
                                Text(
                                  "Enter your OTP code here",
                                  style: TextStyle(
                                    fontFamily: FontFamilies.montserrat,
                                    fontSize: responsive.fontSize(
                                      mobile: 16,
                                      tablet: 18,
                                      desktop: 20,
                                    ),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(
                                  height: responsive.spacing(
                                    mobile: 20,
                                    tablet: 25,
                                    desktop: 30,
                                  ),
                                ),

                                // ✅ UPDATED: Added controller to PinCodeTextField
                                PinCodeTextField(
                                  appContext: context,
                                  length: 4,
                                  controller:
                                      _pinController, // ✅ Linked controller
                                  obscureText: false,
                                  animationType: AnimationType.fade,
                                  keyboardType: TextInputType.number,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  textStyle: TextStyle(
                                    color: currentText.isEmpty
                                        ? Colors.black
                                        : Colors.white,
                                    fontSize: responsive.fontSize(
                                      mobile: 20,
                                      tablet: 22,
                                      desktop: 24,
                                    ),
                                    fontWeight: FontWeight.bold,
                                  ),
                                  pinTheme: PinTheme(
                                    shape: PinCodeFieldShape.circle,
                                    fieldHeight: responsive.getValue(
                                      mobile: 56,
                                      tablet: 65,
                                      desktop: 72,
                                    ),
                                    fieldWidth: responsive.getValue(
                                      mobile: 56,
                                      tablet: 65,
                                      desktop: 72,
                                    ),
                                    activeColor: Colors.blue,
                                    selectedColor: Colors.green,
                                    inactiveColor: Colors.grey,
                                    activeFillColor: currentText.isEmpty
                                        ? Color(0xFFEDEDED)
                                        : Color(0xFF02487C),
                                    inactiveFillColor: Color(0xFFEDEDED),
                                    selectedFillColor: Color(0xFFEDEDED),
                                    fieldOuterPadding:
                                        EdgeInsets.symmetric(horizontal: 1),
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

                                // ✅ NEW: Show expired warning message below PIN field
                                if (_otpExpired)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Text(
                                      "OTP expired. Please resend to get a new one.",
                                      style: TextStyle(
                                        color: Colors.red,
                                        fontSize: responsive.fontSize(
                                          mobile: 13,
                                          tablet: 14,
                                          desktop: 15,
                                        ),
                                        fontWeight: FontWeight.w500,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),

                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Don't received code ? ",
                                      style:
                                          FontFamilies.poppinsSemiBold.copyWith(
                                        fontSize: responsive.fontSize(
                                          mobile: 15,
                                          tablet: 16,
                                          desktop: 17,
                                        ),
                                        color: Color(0xFF898080),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: _canResend ? _resendOtp : null,
                                      child: Text(
                                        _canResend
                                            ? "Resend"
                                            : "Resend ($_remainingSeconds s)",
                                        style: FontFamilies.poppinsExtraBold
                                            .copyWith(
                                          fontSize: responsive.fontSize(
                                            mobile: 15,
                                            tablet: 16,
                                            desktop: 17,
                                          ),
                                          color: _canResend
                                              ? Color(0xFF000000)
                                              : Color(0xFF898080),
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                                SizedBox(
                                  height: responsive.spacing(
                                    mobile: 20,
                                    tablet: 25,
                                    desktop: 30,
                                  ),
                                ),

                                // ✅ UPDATED: Button visually disabled when OTP expired
                                SizedBox(
                                  width: responsive.getValue(
                                    mobile: double.infinity,
                                    tablet: 400,
                                    desktop: 500,
                                  ),
                                  height: responsive.getValue(
                                    mobile: 50,
                                    tablet: 52,
                                    desktop: 55,
                                  ),
                                  child: ElevatedButton(
                                    onPressed: _otpExpired ? null : verifyOtpNow,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _otpExpired
                                          ? Colors.grey
                                          : const Color(0xFF02487C),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(43),
                                      ),
                                      elevation: 2,
                                    ),
                                    child: Text(
                                      "Verify",
                                      style: FontFamilies.poppinsSemiBold
                                          .copyWith(
                                        fontSize: responsive.fontSize(
                                          mobile: 18,
                                          tablet: 20,
                                          desktop: 22,
                                        ),
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
