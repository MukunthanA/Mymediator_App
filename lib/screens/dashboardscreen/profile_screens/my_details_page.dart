import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mymediator/conts/app_assets.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:mymediator/providers/api_controller.dart';
import 'package:mymediator/providers/api_conts.dart';
import 'package:mymediator/conts/comman_sucess_fail_popup.dart';
import 'package:mymediator/conts/comman_headers.dart';
import 'package:mymediator/widgets/fast_cached_image.dart';

class MyDetailsPage extends ConsumerStatefulWidget {
  const MyDetailsPage({super.key});

  @override
  ConsumerState<MyDetailsPage> createState() => _MyDetailsPageState();
}

class _MyDetailsPageState extends ConsumerState<MyDetailsPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  String? nameError, mobileError;
  final _formKey = GlobalKey<FormState>();

  File? pickedImage;
  String? networkImageUrl;

  @override
  void initState() {
    super.initState();
    // Synchronously initialize if profileProvider already has cached data
    final currentProfile = ref.read(profileProvider).value;
    if (currentProfile != null) {
      nameController.text = currentProfile.name;
      emailController.text = currentProfile.email;
      mobileController.text = currentProfile.mobileNumber;
      addressController.text = currentProfile.address;
      networkImageUrl = currentProfile.imageUrl;
    }

    Future.microtask(() async {
      final profile = await ref.read(profileProvider.future);
      if (mounted) {
        nameController.text = profile.name;
        emailController.text = profile.email;
        mobileController.text = profile.mobileNumber;
        addressController.text = profile.address;
        setState(() {
          networkImageUrl = profile.imageUrl;
        });
      }
    });
  }

  Future<void> pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'image_picker_dialog',
        barrierColor: Colors.black54,
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
        transitionBuilder: (context, anim1, anim2, child) {
          final curve = CurvedAnimation(parent: anim1, curve: Curves.easeOutBack);
          return ScaleTransition(
            scale: Tween<double>(begin: 0.85, end: 1.0).animate(curve),
            child: FadeTransition(
              opacity: anim1,
              child: AlertDialog(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
                contentPadding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 24.w),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Upload Profile Photo",
                      style: FontFamilies.poppinsBold.copyWith(
                        fontSize: 18.sp,
                        color: AppColors.primary,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              Navigator.pop(context);
                              final XFile? photo = await picker.pickImage(
                                source: ImageSource.camera,
                                imageQuality: 85,
                              );
                              if (photo != null) {
                                setState(() {
                                  pickedImage = File(photo.path);
                                });
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 16.h),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.camera_alt, size: 32.h, color: AppColors.primary),
                                  SizedBox(height: 8.h),
                                  Text(
                                    "Camera",
                                    style: FontFamilies.poppinsSemiBold.copyWith(
                                      fontSize: 14.sp,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              Navigator.pop(context);
                              final XFile? selectedImage = await picker.pickImage(
                                source: ImageSource.gallery,
                                imageQuality: 85,
                              );
                              if (selectedImage != null) {
                                setState(() {
                                  pickedImage = File(selectedImage.path);
                                });
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 16.h),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.photo_library, size: 32.h, color: AppColors.primary),
                                  SizedBox(height: 8.h),
                                  Text(
                                    "Gallery",
                                    style: FontFamilies.poppinsSemiBold.copyWith(
                                      fontSize: 14.sp,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        "Cancel",
                        style: FontFamilies.poppinsMedium.copyWith(
                          fontSize: 14.sp,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    } catch (e) {
      print('Error picking image: $e');
    }
  }

  Future<void> submitProfileUpdate() async {
    try {
      FocusScope.of(context).unfocus(); // Dismiss keyboard
      final FlutterSecureStorage secureStorage = const FlutterSecureStorage();
      final token = await secureStorage.read(key: 'auth_token');

      if (token == null) {
        showCommonPopup(
          context: context,
          type: PopupType.failure,
          message: "User token not found. Please login again.",
        );
        return;
      }

      final uri = Uri.parse(ConstsApi.proifleupload);
      var request = http.MultipartRequest('POST', uri);

      request.fields['name'] = nameController.text.trim();
      request.fields['email'] = emailController.text.trim();
      request.fields['phone'] = mobileController.text.trim();
      request.fields['address'] = addressController.text.trim();

      if (pickedImage != null) {
        request.files
            .add(await http.MultipartFile.fromPath('image', pickedImage!.path));
      }

      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      debugPrint("Profile Update Status: ${response.statusCode}");
      debugPrint("Profile Update Response: $responseBody");

      if (response.statusCode == 200 || response.statusCode == 201) {
        showCommonPopup(
          context: context,
          type: PopupType.success,
          message: "Profile updated successfully!",
        );
        ref.invalidate(profileProvider);
        setState(() {
          pickedImage = null;
        });

        // Add delay before navigating back
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          Navigator.of(context).pop();
        }
      } else if (response.statusCode == 422) {
        try {
          final errorJson = json.decode(responseBody);
          final errors = errorJson['errors'] as Map<String, dynamic>?;
          if (errors != null) {
            errors.forEach((key, messages) {
              if (messages is List && messages.isNotEmpty) {
                final message = messages.first.toString();
                showCommonPopup(
                  context: context,
                  type: PopupType.failure,
                  message: '$key: $message',
                );
              }
            });
          } else {
            showCommonPopup(
              context: context,
              type: PopupType.failure,
              message: errorJson['message'] ?? 'Validation failed.',
            );
          }
        } catch (e) {
          showCommonPopup(
            context: context,
            type: PopupType.failure,
            message: 'Validation Error: $responseBody',
          );
        }
      } else {
        String message = 'An unknown error occurred.';
        try {
          final errorJson = json.decode(responseBody);
          message = errorJson['message'] ?? message;
        } catch (_) {
          message = responseBody;
        }
        showCommonPopup(
          context: context,
          type: PopupType.failure,
          message: 'Error: $message',
        );
      }
    } catch (e) {
      showCommonPopup(
        context: context,
        type: PopupType.failure,
        message: 'Exception: $e',
      );
    }
  }

  void validateForm() {
    bool isValid = true;

    setState(() {
      nameError =
          nameController.text.trim().isEmpty ? "Name cannot be empty" : null;
      mobileError = mobileController.text.trim().isEmpty
          ? "Mobile number cannot be empty"
          : null;
    });

    isValid = nameError == null && mobileError == null;

    if (isValid) {
      submitProfileUpdate();
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    mobileController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);

    return profileAsync.when(
      loading: () => const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        body: Center(child: Text("Error loading profile: $e")),
      ),
      data: (_) => _buildProfileForm(),
    );
  }

  Widget _buildDefaultAvatar(double size) {
    return Container(
      width: size,
      height: size,
      color: const Color(0xFFEFF6FF),
      child: Center(
        child: Icon(
          Icons.person,
          size: size * 0.55,
          color: const Color(0xFF02487C),
        ),
      ),
    );
  }

  Widget _buildHeaderBanner() {
    return Container(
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
              Icons.badge_rounded,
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
                  "Personal Details",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "Manage your profile and contact information",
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

  Widget _buildProfileForm() {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Edge-to-edge Home-style Header
              const CommonHeader(),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 14.h),
                      _buildHeaderBanner(),
                      SizedBox(height: 18.h),
                      _buildProfileImage(),
                      SizedBox(height: 20.h),
                      Container(
                        padding: EdgeInsets.all(16.r),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0F172A).withOpacity(0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTextFormField(
                              "Full Name",
                              nameController,
                              nameError,
                              icon: Icons.person_outline_rounded,
                            ),
                            SizedBox(height: 16.h),
                            _buildTextFormField(
                              "Mobile Number",
                              mobileController,
                              mobileError,
                              readOnly: true,
                              icon: Icons.phone_outlined,
                            ),
                            SizedBox(height: 16.h),
                            _buildTextFormField(
                              "Email Address",
                              emailController,
                              null,
                              icon: Icons.email_outlined,
                            ),
                            SizedBox(height: 16.h),
                            _buildTextFormField(
                              "Address / City",
                              addressController,
                              null,
                              icon: Icons.location_on_outlined,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 24.h),
                      SizedBox(
                        width: double.infinity,
                        height: 50.h,
                        child: ElevatedButton(
                          onPressed: validateForm,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF02487C),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                          ),
                          child: Text(
                            "Save Changes",
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 30.h),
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

  Widget _buildProfileImage() {
    return Center(
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(3.r),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF02487C), width: 2),
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF02487C).withOpacity(0.12),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: SizedBox(
                    width: 96.r,
                    height: 96.r,
                    child: pickedImage != null
                        ? Image.file(pickedImage!, fit: BoxFit.cover)
                        : (networkImageUrl != null &&
                                networkImageUrl!.trim().isNotEmpty)
                            ? FastCachedImage(
                                imageUrl: networkImageUrl!.trim(),
                                width: 96.r,
                                height: 96.r,
                                fit: BoxFit.cover,
                                placeholder: _buildDefaultAvatar(96.r),
                                errorWidget: _buildDefaultAvatar(96.r),
                              )
                            : _buildDefaultAvatar(96.r),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: pickImage,
                  child: Container(
                    width: 34.r,
                    height: 34.r,
                    decoration: BoxDecoration(
                      color: const Color(0xFF02487C),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.18),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      color: Colors.white,
                      size: 17,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            nameController.text.isNotEmpty ? nameController.text : "User Profile",
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextFormField(
    String label,
    TextEditingController controller,
    String? errorText, {
    bool readOnly = false,
    IconData? icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16.r, color: const Color(0xFF64748B)),
              SizedBox(width: 6.w),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF334155),
              ),
            ),
            if (readOnly) ...[
              SizedBox(width: 6.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  "Verified",
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: 6.h),
        TextFormField(
          controller: controller,
          readOnly: readOnly,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: readOnly ? const Color(0xFF64748B) : const Color(0xFF0F172A),
          ),
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: const BorderSide(color: Color(0xFF02487C), width: 1.5),
            ),
            filled: true,
            fillColor: readOnly ? const Color(0xFFF8FAFC) : Colors.white,
            contentPadding: EdgeInsets.symmetric(vertical: 13.h, horizontal: 14.w),
            hintText: "Enter your ${label.toLowerCase()}",
            hintStyle: TextStyle(
              fontSize: 13.sp,
              color: const Color(0xFF94A3B8),
            ),
            errorText: errorText,
          ),
          onChanged: readOnly
              ? null
              : (_) {
                  setState(() {
                    if (controller == nameController) nameError = null;
                    if (controller == mobileController) mobileError = null;
                  });
                },
        ),
      ],
    );
  }
}
