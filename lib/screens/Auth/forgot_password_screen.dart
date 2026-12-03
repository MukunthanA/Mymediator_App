import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/conts/app_assets.dart';
import 'package:mymediator/models/auth_models/forgot_password_model.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/screens/Auth/auth_validations.dart';
import 'package:mymediator/conts/comman_sucess_fail_popup.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  String newPasswordError = '';
  String confirmPasswordError = '';

  final AuthValidation _authValidation = AuthValidation();
  bool isFormSubmitted = false;
  bool isLoading = false;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  late String mobile;

  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final FocusNode _newPasswordFocusNode = FocusNode();
  final FocusNode _confirmPasswordFocusNode = FocusNode();

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _newPasswordFocusNode.addListener(() => setState(() {}));
    _confirmPasswordFocusNode.addListener(() => setState(() {}));

    final args = Get.arguments;
    mobile = args["mobile"] ?? "";

    print("Mobile: $mobile");
    _newPasswordFocusNode.addListener(_scrollToField);
    _confirmPasswordFocusNode.addListener(_scrollToField);
  }

  @override
  void dispose() {
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    _scrollController.dispose();

    _newPasswordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();

    super.dispose();
  }

  void validateForm() {
    setState(() {
      isFormSubmitted = true;

      newPasswordError =
          _authValidation.errValidatePassword(newPasswordController.text) ?? "";

      if (confirmPasswordController.text.isEmpty) {
        confirmPasswordError = "Please confirm your password";
      } else if (newPasswordController.text != confirmPasswordController.text) {
        confirmPasswordError = "Passwords do not match";
      } else {
        confirmPasswordError = "";
      }
    });
  }

  Future<void> handleResetPassword() async {
    validateForm();

    if (newPasswordError.isEmpty && confirmPasswordError.isEmpty) {
      setState(() => isLoading = true);

      try {
        // Create ForgotPasswordModel
        final forgotPasswordModel = ForgotPasswordModel(
          newPassword: newPasswordController.text,
          newPasswordConfirmation: confirmPasswordController.text,
          purpose: "password_reset",
          mobile: mobile,
        );

        final result =
            await ref.read(forgotPasswordProvider(forgotPasswordModel).future);

        print("Password Reset: $result");

        if (!mounted) return;

        showCommonPopup(
          context: context,
          type: PopupType.success,
          message: "Password reset successfully!",
        );

        Get.offAllNamed(RouterConts.loginScreen);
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
    if (_newPasswordFocusNode.hasFocus || _confirmPasswordFocusNode.hasFocus) {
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
                    AppAssets.forgotpasswordotp,
                    height: isLargeScreen ? 275.h : 200.h,
                    fit: BoxFit.fitWidth,
                  ),
                ),
                Transform.translate(
                  offset: const Offset(0, -30),
                  child: Container(
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(40),
                      ),
                      color: Colors.white,
                    ),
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
                                  "Reset Password",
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

                        SizedBox(height: 10.h),

                        Text(
                          "Enter your new password",
                          style: FontFamilies.poppinsRegular.copyWith(
                            fontSize: 14.sp,
                            color: AppColors.gray,
                          ),
                        ),

                        SizedBox(height: 30.h),

                        /// New Password Field
                        _buildPasswordField(
                          controller: newPasswordController,
                          focusNode: _newPasswordFocusNode,
                          obscureText: _obscureNewPassword,
                          hintText: "Enter new password",
                          onToggle: () => setState(
                              () => _obscureNewPassword = !_obscureNewPassword),
                          onChanged: (value) {
                            if (isFormSubmitted) {
                              setState(() {
                                newPasswordError = _authValidation
                                        .errValidatePassword(value) ??
                                    "";
                              });
                            }
                          },
                        ),

                        if (newPasswordError.isNotEmpty)
                          _buildErrorText(newPasswordError),

                        SizedBox(height: 18.h),

                        /// Confirm Password Field
                        _buildPasswordField(
                          controller: confirmPasswordController,
                          focusNode: _confirmPasswordFocusNode,
                          obscureText: _obscureConfirmPassword,
                          hintText: "Confirm new password",
                          onToggle: () => setState(() =>
                              _obscureConfirmPassword =
                                  !_obscureConfirmPassword),
                          onChanged: (value) {
                            if (isFormSubmitted) {
                              setState(() {
                                if (value.isEmpty) {
                                  confirmPasswordError =
                                      "Please confirm your password";
                                } else if (newPasswordController.text !=
                                    value) {
                                  confirmPasswordError =
                                      "Passwords do not match";
                                } else {
                                  confirmPasswordError = "";
                                }
                              });
                            }
                          },
                        ),

                        if (confirmPasswordError.isNotEmpty)
                          _buildErrorText(confirmPasswordError),

                        SizedBox(height: 40.h),

                        /// Reset Password Button
                        SizedBox(
                          width: double.infinity,
                          height: 50.h,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : handleResetPassword,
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
                                    "Reset Password",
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

  Widget _buildPasswordField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required bool obscureText,
    required String hintText,
    required VoidCallback onToggle,
    required Function(String) onChanged,
  }) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscureText,
      enabled: !isLoading,
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFFFCFCFC),
        hintText: hintText,
        hintStyle: const TextStyle(color: AppColors.gray),
        suffixIcon: IconButton(
          icon: Icon(
            obscureText ? Icons.visibility_off : Icons.visibility,
          ),
          onPressed: onToggle,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: Color(0xFFCCCBCB),
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: Color(0xFFCCCBCB),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: AppColors.primary,
            width: 2,
          ),
        ),
      ),
      onChanged: onChanged,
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
