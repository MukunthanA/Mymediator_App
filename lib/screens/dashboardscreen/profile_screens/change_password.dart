import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_place/google_place.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/comman_headers.dart';
import 'package:mymediator/conts/comman_location.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/models/auth_models/forgot_password_model.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/conts/comman_sucess_fail_popup.dart';

class ChangePassword extends ConsumerStatefulWidget {
  const ChangePassword({super.key});

  @override
  ConsumerState<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends ConsumerState<ChangePassword> {
  final _addressController = TextEditingController();
  final addressError = ValueNotifier<String?>(null);
  final List<AutocompletePrediction> _predictions = [];
  late GooglePlace googlePlace;

  // Password Controllers
  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // Error Messages
  String oldPasswordError = "";
  String newPasswordError = "";
  String confirmPasswordError = "";

  // Password Visibility
  bool isOldPasswordVisible = false;
  bool isNewPasswordVisible = false;
  bool isConfirmPasswordVisible = false;

  // Form State
  bool isFormSubmitted = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    googlePlace = GooglePlace("AIzaSyDpAwWixX0RpZRLKOibcQmEVS65XVVM_mY");
  }

  @override
  void dispose() {
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void validateForm() {
    setState(() {
      isFormSubmitted = true;

      // Validate old password
      if (oldPasswordController.text.isEmpty) {
        oldPasswordError = "Please enter your current password";
      } else if (oldPasswordController.text.length < 6) {
        oldPasswordError = "Password must be at least 6 characters";
      } else {
        oldPasswordError = "";
      }

      // Validate new password
      if (newPasswordController.text.isEmpty) {
        newPasswordError = "Please enter a new password";
      } else if (newPasswordController.text.length < 6) {
        newPasswordError = "Password must be at least 6 characters";
      } else if (newPasswordController.text == oldPasswordController.text) {
        newPasswordError = "New password must be different from old password";
      } else if (!_isPasswordStrong(newPasswordController.text)) {
        newPasswordError = "Password must contain letters and numbers";
      } else {
        newPasswordError = "";
      }

      // Validate confirm password
      if (confirmPasswordController.text.isEmpty) {
        confirmPasswordError = "Please confirm your password";
      } else if (newPasswordController.text != confirmPasswordController.text) {
        confirmPasswordError = "Passwords do not match";
      } else {
        confirmPasswordError = "";
      }
    });
  }

  bool _isPasswordStrong(String password) {
    // Check if password contains at least one letter and one number
    final hasLetter = RegExp(r'[a-zA-Z]').hasMatch(password);
    final hasNumber = RegExp(r'[0-9]').hasMatch(password);
    return hasLetter && hasNumber;
  }

  Future<void> handleChangePassword() async {
    validateForm();

    if (oldPasswordError.isEmpty &&
        newPasswordError.isEmpty &&
        confirmPasswordError.isEmpty) {
      setState(() => isLoading = true);

      try {
        // Get mobile from profile
        final profile = await ref.read(profileProvider.future);
        final mobile = profile.mobileNumber;

        // Create ChangePasswordModel
        final forgotPasswordModel = ForgotPasswordModel(
          newPassword: newPasswordController.text,
          newPasswordConfirmation: confirmPasswordController.text,
          purpose: "change_password",
          mobile: mobile,
        );

        final result =
            await ref.read(forgotPasswordProvider(forgotPasswordModel).future);

        print("Password Changed: $result");

        if (!mounted) return;

        showCommonPopup(
          context: context,
          type: PopupType.success,
          message: "Password changed successfully!",
        );

        // Clear fields
        oldPasswordController.clear();
        newPasswordController.clear();
        confirmPasswordController.clear();

        // Navigate back after a short delay
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) Get.back();
      } catch (e) {
        if (!mounted) return;
        showCommonPopup(
          context: context,
          type: PopupType.failure,
          message: "Error: ${e.toString()}",
        );
      } finally {
        if (mounted) setState(() => isLoading = false);
      }
    }
  }

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: const Icon(
              Icons.lock_reset_rounded,
              color: Color(0xFF02487C),
              size: 22,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Change Password",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Update your security credentials safely",
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openLocationPopup() {
    showLocationPopup(
      context: context,
      googlePlace: googlePlace,
      addressController: _addressController,
      addressError: addressError,
      predictions: _predictions,
      updatePredictions: (newList) {
        setState(() {
          _predictions
            ..clear()
            ..addAll(newList);
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Full-width edge-to-edge CommonHeader
                  profileAsync.when(
                    loading: () => CommonHeader(
                      userName: "User",
                      profileImage: null,
                      onLocationTap: _openLocationPopup,
                    ),
                    error: (err, stack) => CommonHeader(
                      userName: "User",
                      profileImage: null,
                      onLocationTap: _openLocationPopup,
                    ),
                    data: (profile) => CommonHeader(
                      userName: profile.name,
                      profileImage:
                          profile.imageUrl.isEmpty ? null : profile.imageUrl,
                      onLocationTap: _openLocationPopup,
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 14.h),
                        _buildBanner(),
                        SizedBox(height: 24.h),
                        _buildPasswordFields(),
                        SizedBox(height: 36.h),
                        _buildChangePasswordButton(),
                        SizedBox(height: 30.h),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (isLoading)
              Container(
                color: Colors.black.withOpacity(0.3),
                child: const Center(
                  child: CircularProgressIndicator(
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPasswordField(
          label: "Current Password",
          controller: oldPasswordController,
          errorText: isFormSubmitted && oldPasswordError.isNotEmpty
              ? oldPasswordError
              : null,
          isVisible: isOldPasswordVisible,
          onVisibilityToggle: () {
            setState(() {
              isOldPasswordVisible = !isOldPasswordVisible;
            });
          },
          onChanged: (_) {
            if (isFormSubmitted) {
              setState(() {
                oldPasswordError = "";
              });
            }
          },
        ),
        SizedBox(height: 20.h),
        _buildPasswordField(
          label: "New Password",
          controller: newPasswordController,
          errorText: isFormSubmitted && newPasswordError.isNotEmpty
              ? newPasswordError
              : null,
          isVisible: isNewPasswordVisible,
          onVisibilityToggle: () {
            setState(() {
              isNewPasswordVisible = !isNewPasswordVisible;
            });
          },
          onChanged: (_) {
            if (isFormSubmitted) {
              setState(() {
                newPasswordError = "";
              });
            }
          },
        ),
        SizedBox(height: 20.h),
        _buildPasswordField(
          label: "Confirm New Password",
          controller: confirmPasswordController,
          errorText: isFormSubmitted && confirmPasswordError.isNotEmpty
              ? confirmPasswordError
              : null,
          isVisible: isConfirmPasswordVisible,
          onVisibilityToggle: () {
            setState(() {
              isConfirmPasswordVisible = !isConfirmPasswordVisible;
            });
          },
          onChanged: (_) {
            if (isFormSubmitted) {
              setState(() {
                confirmPasswordError = "";
              });
            }
          },
        ),
      ],
    );
  }

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required String? errorText,
    required bool isVisible,
    required VoidCallback onVisibilityToggle,
    required Function(String) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: FontFamilies.poppinsExtraBold.copyWith(
            fontSize: 17.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.dark,
          ),
        ),
        SizedBox(height: 10.h),
        TextFormField(
          controller: controller,
          obscureText: !isVisible,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFFD4D4D4), width: 0.84),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFFD4D4D4), width: 0.84),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 1),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 1),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            hintText: "Enter your ${label.toLowerCase()}",
            hintStyle: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
              fontSize: 12.62,
              color: Color(0xFFC2C2C2),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                isVisible ? Icons.visibility : Icons.visibility_off,
                color: const Color(0xFFC2C2C2),
              ),
              onPressed: onVisibilityToggle,
            ),
            errorText: errorText,
            errorStyle: TextStyle(
              color: Colors.red,
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildChangePasswordButton() {
    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: ElevatedButton(
        onPressed: isLoading ? null : handleChangePassword,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: Text(
          "Change Password",
          style: FontFamilies.poppinsSemiBold.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

// Model class for Change Password
class ChangePasswordModel {
  final String oldPassword;
  final String newPassword;
  final String newPasswordConfirmation;
  final String mobile;

  ChangePasswordModel({
    required this.oldPassword,
    required this.newPassword,
    required this.newPasswordConfirmation,
    required this.mobile,
  });

  Map<String, dynamic> toJson() {
    return {
      'old_password': oldPassword,
      'new_password': newPassword,
      'new_password_confirmation': newPasswordConfirmation,
      'mobile': mobile,
    };
  }
}
