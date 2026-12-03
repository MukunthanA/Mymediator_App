import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:get/get.dart';

import 'package:mymediator/Routes/Router_conts.dart';
import 'package:mymediator/conts/app_assets.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/conts/respovise_helper.dart';
import 'package:mymediator/models/auth_models/login_model.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/providers/api_conts.dart';
import 'package:mymediator/conts/comman_sucess_fail_popup.dart';
import 'package:mymediator/conts/location_controller.dart';
import 'package:mymediator/screens/Auth/auth_validations.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  String countryCode = '+91';
  String mobileError = '';
  String passwordError = '';
  String apiError = '';
  bool _isPasswordVisible = false;
  final AuthValidation _authValidation = AuthValidation();

  final TextEditingController mobileController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool isFormSubmitted = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        invalidateUserSessionProviders(ref);
      }
    });
  }

  @override
  void dispose() {
    mobileController.dispose();
    passwordController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void validateForm() {
    setState(() {
      isFormSubmitted = true;
      mobileError =
          _authValidation.errValidateMobileNo(mobileController.text) ?? '';
      passwordError = _authValidation
              .errValidatePasswordForLogin(passwordController.text) ??
          '';
      apiError = '';
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> handleLogin() async {
    validateForm();

    if (mobileError.isNotEmpty || passwordError.isNotEmpty) {
      return;
    }

    setState(() {
      isLoading = true;
      apiError = '';
    });

    try {
      final loginModel = LoginModel(
        phoneNumber: countryCode + mobileController.text,
        password: passwordController.text,
      );

      final result = await ref.read(loginRepositoryProvider).loginUser(
            ConstsApi.login,
            loginModel,
          );

      if (result['token'] != null) {
        invalidateUserSessionProviders(ref);
        if (Get.isRegistered<LocationController>()) {
          Get.find<LocationController>().fetchCurrentLocation();
        }
        if (mounted) {
          Get.offAllNamed(RouterConts.dashboard);
        }
      }
    } catch (e) {
      setState(() {
        apiError = e.toString();
      });

      if (mounted) {
        showCommonPopup(
          context: context,
          type: PopupType.failure,
          message: apiError,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveUtils(context);
    final double overlapOffset = responsive.getValue(
      mobile: 30.0,
      tablet: 35.0,
      desktop: 40.0,
    );

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Abstract image
              Image.asset(
                AppAssets.abstract,
                fit: BoxFit.cover,
                width: double.infinity,
              ),

              // Welcome text
              Padding(
                padding: responsive.horizontalPadding(
                  mobile: 16,
                  tablet: 24,
                  desktop: 32,
                ),
                child: Text(
                  'Welcome to app'.toUpperCase(),
                  style: FontFamilies.poppinsExtraBold.copyWith(
                    color: AppColors.primary,
                    fontSize: responsive.getValue(
                      mobile: 20.sp,
                      tablet: 22.sp,
                      desktop: 24.sp,
                    ),
                  ),
                ),
              ),

              Stack(
                children: [
                  // Illustration with bottom padding to make room for overlap
                  Padding(
                    padding: EdgeInsets.only(bottom: overlapOffset),
                    child: Center(
                      child: Image.asset(
                        AppAssets.login,
                        fit: BoxFit.fitWidth,
                        height: responsive.getValue(
                          mobile: 260.h,
                          tablet: 280.h,
                          desktop: 300.h,
                        ),
                      ),
                    ),
                  ),

                  // White fill strip so the rounded card "peeks" over the image
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: overlapOffset,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),

              // White form card with rounded top corners
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  border: const Border(
                    top: BorderSide(
                      color: AppColors.lightgray,
                      width: 1.0,
                    ),
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(responsive.borderRadius(
                      mobile: 40,
                      tablet: 45,
                      desktop: 50,
                    )),
                    topRight: Radius.circular(responsive.borderRadius(
                      mobile: 40,
                      tablet: 45,
                      desktop: 50,
                    )),
                  ),
                  color: Colors.white,
                ),
                child: Padding(
                  padding: responsive.padding(
                    mobile: 16,
                    tablet: 20,
                    desktop: 24,
                  ),
                  child: Column(
                    children: [
                      // Login title
                      Text(
                        "Login",
                        style: FontFamilies.poppinsExtraBold.copyWith(
                          fontSize: responsive.getValue(
                            mobile: 18.sp,
                            tablet: 20.sp,
                            desktop: 22.sp,
                          ),
                        ),
                      ),

                      SizedBox(
                          height: responsive.spacing(
                        mobile: 20,
                        tablet: 25,
                        desktop: 30,
                      )),

                      // Mobile Number Field
                      Container(
                        width: double.infinity,
                        height: responsive.getValue(
                          mobile: 63,
                          tablet: 65,
                          desktop: 68,
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: responsive.getValue(
                            mobile: 10,
                            tablet: 12,
                            desktop: 15,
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
                              tablet: 16,
                              desktop: 18,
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
                              favorite: const ['IN'],
                              showOnlyCountryWhenClosed: true,
                              textStyle: const TextStyle(
                                color: Colors.transparent,
                              ),
                              padding: EdgeInsets.zero,
                              builder: (country) {
                                return Row(
                                  children: [
                                    Image.asset(
                                      country!.flagUri!,
                                      package: 'country_code_picker',
                                      width: responsive.getValue(
                                        mobile: 32,
                                        tablet: 34,
                                        desktop: 36,
                                      ),
                                    ),
                                    const Icon(Icons.arrow_drop_down),
                                  ],
                                );
                              },
                            ),
                            SizedBox(
                                width: responsive.getValue(
                              mobile: 10,
                              tablet: 12,
                              desktop: 15,
                            )),
                            Text(
                              countryCode,
                              style: TextStyle(
                                fontSize: responsive.getValue(
                                  mobile: 16,
                                  tablet: 17,
                                  desktop: 18,
                                ),
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(
                                width: responsive.getValue(
                              mobile: 10,
                              tablet: 12,
                              desktop: 15,
                            )),
                            Expanded(
                              child: TextField(
                                controller: mobileController,
                                keyboardType: TextInputType.phone,
                                enabled: !isLoading,
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  hintText: "Mobile Number",
                                  hintStyle: TextStyle(
                                    color: Color(0xFF9E9E9E),
                                  ),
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

                      if (mobileError.isNotEmpty)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.only(
                              left: responsive.getValue(
                                mobile: 15,
                                tablet: 16,
                                desktop: 18,
                              ),
                              top: responsive.getValue(
                                mobile: 5,
                                tablet: 6,
                                desktop: 8,
                              ),
                            ),
                            child: Text(
                              mobileError,
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: responsive.getValue(
                                  mobile: 12.sp,
                                  tablet: 13.sp,
                                  desktop: 14.sp,
                                ),
                              ),
                            ),
                          ),
                        ),

                      SizedBox(
                          height: responsive.spacing(
                        mobile: 25,
                        tablet: 28,
                        desktop: 32,
                      )),

                      // Password Field
                      TextField(
                        controller: passwordController,
                        obscureText: !_isPasswordVisible,
                        enabled: !isLoading,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFFFCFCFC),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              responsive.borderRadius(
                                mobile: 15,
                                tablet: 16,
                                desktop: 18,
                              ),
                            ),
                            borderSide: const BorderSide(
                              color: Color(0xFFCCCBCB),
                              width: 1,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              responsive.borderRadius(
                                mobile: 15,
                                tablet: 16,
                                desktop: 18,
                              ),
                            ),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 2,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              responsive.borderRadius(
                                mobile: 15,
                                tablet: 16,
                                desktop: 18,
                              ),
                            ),
                            borderSide: const BorderSide(
                              color: Color(0xFFCCCBCB),
                              width: 1,
                            ),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              responsive.borderRadius(
                                mobile: 15,
                                tablet: 16,
                                desktop: 18,
                              ),
                            ),
                            borderSide: const BorderSide(
                              color: Color(0xFFE0E0E0),
                              width: 1,
                            ),
                          ),
                          hintText: "Enter the password",
                          hintStyle: const TextStyle(
                            color: AppColors.gray,
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            vertical: responsive.getValue(
                              mobile: 20,
                              tablet: 22,
                              desktop: 24,
                            ),
                            horizontal: responsive.getValue(
                              mobile: 15,
                              tablet: 18,
                              desktop: 20,
                            ),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: Colors.grey,
                              size: responsive.getValue(
                                mobile: 24,
                                tablet: 26,
                                desktop: 28,
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                _isPasswordVisible = !_isPasswordVisible;
                              });
                            },
                          ),
                        ),
                        onChanged: (value) {
                          if (isFormSubmitted) {
                            setState(() {
                              passwordError = _authValidation
                                      .errValidatePasswordForLogin(value) ??
                                  '';
                            });
                          }
                        },
                      ),

                      if (passwordError.isNotEmpty)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.only(
                              left: responsive.getValue(
                                mobile: 15,
                                tablet: 16,
                                desktop: 18,
                              ),
                              top: responsive.getValue(
                                mobile: 5,
                                tablet: 6,
                                desktop: 8,
                              ),
                            ),
                            child: Text(
                              passwordError,
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: responsive.getValue(
                                  mobile: 12.sp,
                                  tablet: 13.sp,
                                  desktop: 14.sp,
                                ),
                              ),
                            ),
                          ),
                        ),

                      // API Error Display
                      if (apiError.isNotEmpty)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.only(
                              left: responsive.getValue(
                                mobile: 15,
                                tablet: 16,
                                desktop: 18,
                              ),
                              top: responsive.getValue(
                                mobile: 10,
                                tablet: 12,
                                desktop: 15,
                              ),
                            ),
                            child: Text(
                              apiError,
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: responsive.getValue(
                                  mobile: 12.sp,
                                  tablet: 13.sp,
                                  desktop: 14.sp,
                                ),
                              ),
                            ),
                          ),
                        ),

                      SizedBox(
                          height: responsive.getValue(
                        mobile: 8,
                        tablet: 10,
                        desktop: 12,
                      )),

                      // Forgot Password
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: isLoading
                              ? null
                              : () {
                                  Get.toNamed(
                                    RouterConts.forgotPassmobileScreen,
                                  );
                                },
                          child: Text(
                            "Forget Password ?",
                            style: TextStyle(
                              color: isLoading ? Colors.grey : AppColors.red,
                              fontSize: responsive.getValue(
                                mobile: 15.h,
                                tablet: 16.h,
                                desktop: 17.h,
                              ),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(
                          height: responsive.getValue(
                        mobile: 10,
                        tablet: 12,
                        desktop: 15,
                      )),

                      // Login Button
                      SizedBox(
                        width: double.infinity,
                        height: responsive.getValue(
                          mobile: 50.h,
                          tablet: 52.h,
                          desktop: 55.h,
                        ),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isLoading
                                ? Colors.grey
                                : const Color(0xFF02487C),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                responsive.borderRadius(
                                  mobile: 43,
                                  tablet: 45,
                                  desktop: 48,
                                ),
                              ),
                            ),
                          ),
                          onPressed: isLoading ? null : handleLogin,
                          child: isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                )
                              : Text(
                                  "Login",
                                  style: FontFamilies.poppinsSemiBold.copyWith(
                                    color: Colors.white,
                                    fontSize: responsive.getValue(
                                      mobile: 20.h,
                                      tablet: 21.h,
                                      desktop: 22.h,
                                    ),
                                  ),
                                ),
                        ),
                      ),

                      SizedBox(
                          height: responsive.spacing(
                        mobile: 15,
                        tablet: 18,
                        desktop: 20,
                      )),

                      // Sign Up Link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Didn't have account ? ",
                            style: FontFamilies.poppinsSemiBold.copyWith(
                              color: AppColors.gray,
                              fontSize: responsive.getValue(
                                mobile: 16.h,
                                tablet: 17.h,
                                desktop: 18.h,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: isLoading
                                ? null
                                : () {
                                    Get.toNamed(
                                      RouterConts.signupScreen,
                                    );
                                  },
                            child: Text(
                              "Sign up",
                              style: FontFamilies.poppinsExtraBold.copyWith(
                                color:
                                    isLoading ? Colors.grey : AppColors.black,
                                fontSize: responsive.getValue(
                                  mobile: 16.h,
                                  tablet: 17.h,
                                  desktop: 18.h,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 20.h),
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
