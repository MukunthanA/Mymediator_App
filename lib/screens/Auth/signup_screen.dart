// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:get/get.dart';

import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_assets.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/conts/respovise_helper.dart';

import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/screens/Auth/auth_validations.dart';
import 'package:mymediator/models/auth_models/send_otp_model.dart';
import 'package:mymediator/conts/comman_sucess_fail_popup.dart';

class SignupPage extends ConsumerStatefulWidget {
  const SignupPage({super.key});

  @override
  ConsumerState<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends ConsumerState<SignupPage> {
  String countryCode = '+91';

  String mobileError = '';
  String nameError = '';
  String passwordError = '';

  final AuthValidation _authValidation = AuthValidation();
  bool isFormSubmitted = false;
  bool isLoading = false;
  bool _obscurePassword = true;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _mobileFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _nameFocusNode.addListener(() => setState(() {}));
    _mobileFocusNode.addListener(() => setState(() {}));
    _passwordFocusNode.addListener(() => setState(() {}));

    _mobileFocusNode.addListener(_scrollToField);
    _passwordFocusNode.addListener(_scrollToField);
  }

  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    passwordController.dispose();
    _scrollController.dispose();

    _nameFocusNode.dispose();
    _mobileFocusNode.dispose();
    _passwordFocusNode.dispose();

    super.dispose();
  }

  void validateForm() {
    setState(() {
      isFormSubmitted = true;

      nameError = nameController.text.trim().isEmpty ? "Name is required" : "";

      mobileError =
          _authValidation.errValidateMobileNo(mobileController.text) ?? "";

      passwordError =
          _authValidation.errValidatePassword(passwordController.text) ?? "";
    });
  }

  Future<void> handleSignup() async {
    validateForm();

    if (nameError.isEmpty && mobileError.isEmpty && passwordError.isEmpty) {
      setState(() => isLoading = true);

      try {
        final otpModel = SendOtpModel(
          phone: "$countryCode${mobileController.text.trim()}",
          purpose: "registration",
        );

        await ref.read(sendOtpProvider(otpModel).future);

        if (!mounted) return;

        showCommonPopup(
          context: context,
          type: PopupType.success,
          message: "OTP sent successfully!",
        );

        Get.toNamed(
          RouterConts.otpScreen,
          arguments: {
            "name": nameController.text.trim(),
            "mobile": "$countryCode${mobileController.text.trim()}",
            "password": passwordController.text.trim(),
          },
        );
      } catch (e) {
        if (!mounted) return;

        showCommonPopup(
          context: context,
          type: PopupType.failure,
          message: e.toString(),
        );
      } finally {
        if (mounted) setState(() => isLoading = false);
      }
    }
  }

  void _scrollToField() {
    if (_mobileFocusNode.hasFocus || _passwordFocusNode.hasFocus) {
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
    final responsive = context.responsive;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: responsive.screenHeight,
            ),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Abstract image
                  Image.asset(AppAssets.abstract),

                  // Welcome text
                  Padding(
                    padding: responsive.horizontalPadding(
                      mobile: 16,
                      tablet: 32,
                      desktop: 48,
                    ),
                    child: Text(
                      "WELCOME TO APP",
                      style: FontFamilies.poppinsExtraBold.copyWith(
                        color: AppColors.primary,
                        fontSize: responsive.fontSize(
                          mobile: 20,
                          tablet: 24,
                          desktop: 28,
                        ),
                      ),
                    ),
                  ),

                  // Signup illustration
                  Center(
                    child: Image.asset(
                      AppAssets.signup,
                      height: responsive.getValue(
                        mobile: 200,
                        tablet: 250,
                        desktop: 300,
                      ),
                      fit: BoxFit.fitWidth,
                    ),
                  ),

                  // Form container
                  Transform.translate(
                    offset: Offset(
                        0,
                        responsive.getValue(
                          mobile: -30,
                          tablet: -40,
                          desktop: -50,
                        )),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(
                            responsive.borderRadius(
                              mobile: 40,
                              tablet: 50,
                              desktop: 60,
                            ),
                          ),
                        ),
                        color: Colors.white,
                      ),
                      padding: responsive.padding(
                        mobile: 16,
                        tablet: 24,
                        desktop: 32,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: responsive.getValue(
                              mobile: double.infinity,
                              tablet: 500,
                              desktop: 600,
                            ),
                          ),
                          child: Column(
                            children: [
                                 SizedBox(
                                height: responsive.spacing(
                                  mobile: 20,
                                  tablet: 24,
                                  desktop: 28,
                                ),
                              ),
                              // Sign Up title
                       Row(
                        children: [
                          // Back arrow (works for both iOS and Android)
                          GestureDetector(
                            onTap: () => Get.back(),
                            child: Icon(
                              Icons.arrow_back_ios_new, // Works well on both platforms
                              size: responsive.fontSize(
                                mobile: 20,
                                tablet: 24,
                                desktop: 28,
                              ),
                            ),
                          ),

                          // Centered title
                          Expanded(
                            child: Center(
                              child: Text(
                                "Sign Up",
                                style: FontFamilies.poppinsExtraBold.copyWith(
                                  fontSize: responsive.fontSize(
                                    mobile: 18,
                                    tablet: 22,
                                    desktop: 26,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Invisible icon to balance the row (so title stays truly centered)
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
                                  mobile: 20,
                                  tablet: 24,
                                  desktop: 28,
                                ),
                              ),

                              // Name Field
                              _buildTextField(
                                label: "Enter Your Name",
                                controller: nameController,
                                errorText: nameError,
                                focusNode: _nameFocusNode,
                                responsive: responsive,
                              ),

                              SizedBox(
                                height: responsive.spacing(
                                  mobile: 18,
                                  tablet: 20,
                                  desktop: 22,
                                ),
                              ),

                              // Mobile Field
                              _buildMobileField(responsive),

                              if (mobileError.isNotEmpty)
                                _buildErrorText(mobileError, responsive),

                              SizedBox(
                                height: responsive.spacing(
                                  mobile: 18,
                                  tablet: 20,
                                  desktop: 22,
                                ),
                              ),

                              // Password Field
                              _buildPasswordField(responsive),

                              if (passwordError.isNotEmpty)
                                _buildErrorText(passwordError, responsive),

                              SizedBox(
                                height: responsive.spacing(
                                  mobile: 40,
                                  tablet: 48,
                                  desktop: 56,
                                ),
                              ),

                              // Signup Button
                              SizedBox(
                                width: double.infinity,
                                height: responsive.getValue(
                                  mobile: 50,
                                  tablet: 56,
                                  desktop: 60,
                                ),
                                child: ElevatedButton(
                                  onPressed: isLoading ? null : handleSignup,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isLoading
                                        ? Colors.grey
                                        : AppColors.primary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        responsive.borderRadius(
                                          mobile: 43,
                                          tablet: 48,
                                          desktop: 50,
                                        ),
                                      ),
                                    ),
                                  ),
                                  child: isLoading
                                      ? CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: responsive.getValue(
                                            mobile: 3,
                                            tablet: 4,
                                            desktop: 5,
                                          ),
                                        )
                                      : Text(
                                          "Sign Up",
                                          style: FontFamilies.poppinsSemiBold
                                              .copyWith(
                                            fontSize: responsive.fontSize(
                                              mobile: 20,
                                              tablet: 22,
                                              desktop: 24,
                                            ),
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),

                              SizedBox(
                                height: responsive.spacing(
                                  mobile: 10,
                                  tablet: 12,
                                  desktop: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String errorText,
    required FocusNode focusNode,
    required ResponsiveUtils responsive,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          focusNode: focusNode,
          controller: controller,
          style: TextStyle(
            fontSize: responsive.fontSize(
              mobile: 16,
              tablet: 18,
              desktop: 20,
            ),
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFFCFCFC),
            hintText: label,
            hintStyle: TextStyle(
              fontSize: responsive.fontSize(
                mobile: 14,
                tablet: 16,
                desktop: 18,
              ),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: responsive.spacing(
                mobile: 16,
                tablet: 20,
                desktop: 24,
              ),
              vertical: responsive.spacing(
                mobile: 16,
                tablet: 18,
                desktop: 20,
              ),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                responsive.borderRadius(
                  mobile: 15,
                  tablet: 18,
                  desktop: 20,
                ),
              ),
            ),
          ),
          onChanged: (value) {
            if (isFormSubmitted) {
              setState(() {
                nameError = value.isEmpty ? "Name is required" : "";
              });
            }
          },
        ),
        if (errorText.isNotEmpty) _buildErrorText(errorText, responsive),
      ],
    );
  }

  Widget _buildMobileField(ResponsiveUtils responsive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      height: _mobileFocusNode.hasFocus
          ? responsive.getValue(mobile: 70, tablet: 76, desktop: 80)
          : responsive.getValue(mobile: 63, tablet: 68, desktop: 72),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.spacing(
            mobile: 10,
            tablet: 14,
            desktop: 16,
          ),
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFFCFCFC),
          border: Border.all(
            color: const Color(0xFFCCCBCB),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(
            responsive.borderRadius(
              mobile: 15,
              tablet: 18,
              desktop: 20,
            ),
          ),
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
              textStyle: const TextStyle(color: Colors.transparent),
              padding: EdgeInsets.zero,
              builder: (country) {
                return Row(
                  children: [
                    Image.asset(
                      country!.flagUri!,
                      package: 'country_code_picker',
                      width: responsive.getValue(
                        mobile: 32,
                        tablet: 36,
                        desktop: 40,
                      ),
                    ),
                    Icon(
                      Icons.arrow_drop_down,
                      size: responsive.getValue(
                        mobile: 24,
                        tablet: 28,
                        desktop: 32,
                      ),
                    ),
                  ],
                );
              },
            ),
            SizedBox(
              width: responsive.spacing(
                mobile: 10,
                tablet: 12,
                desktop: 14,
              ),
            ),
            Text(
              countryCode,
              style: TextStyle(
                fontSize: responsive.fontSize(
                  mobile: 16,
                  tablet: 18,
                  desktop: 20,
                ),
                color: Colors.black,
              ),
            ),
            SizedBox(
              width: responsive.spacing(
                mobile: 10,
                tablet: 12,
                desktop: 14,
              ),
            ),
            Expanded(
              child: TextField(
                controller: mobileController,
                keyboardType: TextInputType.phone,
                enabled: !isLoading,
                style: TextStyle(
                  fontSize: responsive.fontSize(
                    mobile: 16,
                    tablet: 18,
                    desktop: 20,
                  ),
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: "Mobile Number",
                  hintStyle: TextStyle(
                    color: AppColors.gray,
                    fontSize: responsive.fontSize(
                      mobile: 14,
                      tablet: 16,
                      desktop: 18,
                    ),
                  ),
                ),
                onChanged: (value) {
                  if (isFormSubmitted) {
                    setState(() {
                      mobileError =
                          _authValidation.errValidateMobileNo(value) ?? '';
                    });
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordField(ResponsiveUtils responsive) {
    return TextField(
      controller: passwordController,
      obscureText: _obscurePassword,
      style: TextStyle(
        fontSize: responsive.fontSize(
          mobile: 16,
          tablet: 18,
          desktop: 20,
        ),
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFFFCFCFC),
        hintText: "Enter the password",
        hintStyle: TextStyle(
          fontSize: responsive.fontSize(
            mobile: 14,
            tablet: 16,
            desktop: 18,
          ),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: responsive.spacing(
            mobile: 16,
            tablet: 20,
            desktop: 24,
          ),
          vertical: responsive.spacing(
            mobile: 16,
            tablet: 18,
            desktop: 20,
          ),
        ),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility_off : Icons.visibility,
            size: responsive.getValue(
              mobile: 24,
              tablet: 28,
              desktop: 30,
            ),
          ),
          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            responsive.borderRadius(
              mobile: 15,
              tablet: 18,
              desktop: 20,
            ),
          ),
        ),
      ),
      onChanged: (value) {
        if (isFormSubmitted) {
          setState(() {
            passwordError = _authValidation.errValidatePassword(value) ?? "";
          });
        }
      },
    );
  }

  Widget _buildErrorText(String error, ResponsiveUtils responsive) {
    return Padding(
      padding: EdgeInsets.only(
        left: responsive.spacing(
          mobile: 8,
          tablet: 10,
          desktop: 12,
        ),
        top: responsive.spacing(
          mobile: 6,
          tablet: 8,
          desktop: 10,
        ),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          error,
          textAlign: TextAlign.left,
          style: TextStyle(
            color: Colors.red,
            fontSize: responsive.fontSize(
              mobile: 12,
              tablet: 14,
              desktop: 16,
            ),
          ),
        ),
      ),
    );
  }
}
