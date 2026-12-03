import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_assets.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/models/auth_models/send_otp_model.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/screens/Auth/auth_validations.dart';
import 'package:mymediator/conts/comman_sucess_fail_popup.dart';

class ForgotPassMobileScreen extends ConsumerStatefulWidget {
  const ForgotPassMobileScreen({super.key});

  @override
  ConsumerState<ForgotPassMobileScreen> createState() =>
      _ForgotPassMobileScreenState();
}

class _ForgotPassMobileScreenState
    extends ConsumerState<ForgotPassMobileScreen> {
  String countryCode = '+91';
  String mobileError = '';

  final AuthValidation _authValidation = AuthValidation();
  bool isFormSubmitted = false;
  bool isLoading = false;

  final TextEditingController mobileController = TextEditingController();
  final FocusNode _mobileFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _mobileFocusNode.addListener(() => setState(() {}));
    _mobileFocusNode.addListener(_scrollToField);
  }

  @override
  void dispose() {
    mobileController.dispose();
    _scrollController.dispose();
    _mobileFocusNode.dispose();
    super.dispose();
  }

  void validateForm() {
    setState(() {
      isFormSubmitted = true;
      mobileError =
          _authValidation.errValidateMobileNo(mobileController.text) ?? "";
    });
  }

  Future<void> handleSignup() async {
    validateForm();

    if (mobileError.isEmpty) {
      setState(() => isLoading = true);

      try {
        // Create SendOtpModel
        final otpModel = SendOtpModel(
          phone: "$countryCode${mobileController.text.trim()}",
          purpose: "password_reset",
        );

        final result = await ref.read(sendOtpProvider(otpModel).future);

        print("OTP Sent: $result");

        if (!mounted) return;

        showCommonPopup(
          context: context,
          type: PopupType.success,
          message: "OTP sent successfully!",
        );

        Get.toNamed(
          RouterConts.forgototpScreen,
          arguments: {
            "mobile": "$countryCode${mobileController.text.trim()}",
          },
        );
      } catch (e) {
        if (!mounted) return;
        showCommonPopup(
          context: context,
          type: PopupType.failure,
          message: "Error: $e",
        );
      } finally {
        if (mounted) setState(() => isLoading = false);
      }
    }
  }

  void _scrollToField() {
    if (_mobileFocusNode.hasFocus) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isLargeScreen = screenWidth > 400;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          child: SizedBox(
            height: screenHeight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(AppAssets.abstract),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    "WELCOME TO APP",
                    style: FontFamilies.poppinsExtraBold.copyWith(
                      color: AppColors.primary,
                      fontSize: 20.sp,
                    ),
                  ),
                ),
                Center(
                  child: Image.asset(
                    AppAssets.forgotpassword,
                    height: isLargeScreen ? 275.h : 200.h,
                    fit: BoxFit.fitWidth,
                  ),
                ),
                Transform.translate(
                  offset: const Offset(0, -30),
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: AppColors.lightgray,
                          width: 1.0,
                        ),
                      ),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(40),
                        topRight: Radius.circular(40),
                      ),
                      color: Colors.white,
                    ),
                    padding: const EdgeInsets.symmetric(
                        vertical: 50, horizontal: 16),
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
                                  "Forgot Password",
                                  style: FontFamilies.poppinsExtraBold.copyWith(
                                    fontSize: 18.sp,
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

                        SizedBox(height: 30.h),

                        /// Mobile Field
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          height: _mobileFocusNode.hasFocus ? 70 : 63,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFCFCFC),
                              border: Border.all(
                                color: const Color(0xFFCCCBCB),
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Row(
                              children: [
                                CountryCodePicker(
                                  onChanged: (code) {
                                    setState(() {
                                      countryCode = code.dialCode!;
                                    });
                                  },
                                  initialSelection: 'IN',
                                  showFlag: true,
                                  showDropDownButton: true,
                                  favorite: ['IN'],
                                  showOnlyCountryWhenClosed: true,
                                  textStyle: const TextStyle(
                                      color: Colors.transparent),
                                  padding: EdgeInsets.zero,
                                  builder: (country) {
                                    return Row(
                                      children: [
                                        Image.asset(
                                          country!.flagUri!,
                                          package: 'country_code_picker',
                                          width: 32,
                                        ),
                                        const Icon(Icons.arrow_drop_down),
                                      ],
                                    );
                                  },
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  countryCode,
                                  style: const TextStyle(
                                      fontSize: 16, color: Colors.black),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: mobileController,
                                    focusNode: _mobileFocusNode,
                                    keyboardType: TextInputType.phone,
                                    enabled: !isLoading,
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      hintText: "Mobile Number",
                                      hintStyle:
                                          TextStyle(color: AppColors.gray),
                                    ),
                                    onChanged: (value) {
                                      if (isFormSubmitted) {
                                        setState(() {
                                          mobileError = _authValidation
                                                  .errValidateMobileNo(value) ??
                                              '';
                                        });
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (mobileError.isNotEmpty)
                          _buildErrorText(mobileError),

                        SizedBox(height: 40.h),

                        /// Send OTP Button
                        SizedBox(
                          width: double.infinity,
                          height: 50.h,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : handleSignup,
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  isLoading ? Colors.grey : AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(43),
                              ),
                            ),
                            child: isLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : Text(
                                    "Send OTP",
                                    style:
                                        FontFamilies.poppinsSemiBold.copyWith(
                                      fontSize: 20.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),

                        SizedBox(height: 10.h),
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorText(String error) {
    return Padding(
      padding: const EdgeInsets.only(left: 5, top: 5),
      child: Text(
        error,
        style: TextStyle(
          color: Colors.red,
          fontSize: 12.sp,
        ),
      ),
    );
  }
}
