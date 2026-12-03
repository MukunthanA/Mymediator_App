import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:mymediator/conts/app_colors.dart';
import 'package:mymediator/conts/fonts_family.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:http/http.dart' as http;
import 'package:mymediator/providers/api_controller.dart';
import 'dart:convert';

import 'package:mymediator/models/profile_get_model.dart';
import 'package:mymediator/providers/api_conts.dart';
import 'package:mymediator/screens/dashboardscreen/Enqurie_form/comman_popup.dart';
import 'package:mymediator/conts/facebook_analytics_service.dart';

class EnquirynowPage extends ConsumerStatefulWidget {
  final int id;
  final String formtype;
  final String? initialMessage;
  const EnquirynowPage({
    super.key,
    required this.id,
    required this.formtype,
    this.initialMessage,
  });

  @override
  ConsumerState<EnquirynowPage> createState() => _EnquirynowPageState();
}

class _EnquirynowPageState extends ConsumerState<EnquirynowPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _whatsappController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  double _rating = 0.0; // Store rating globally
  bool _isSubmitted = false;

  @override
  void initState() {
    super.initState();
    _initMessage();
    _initUserData();
  }

  void _initMessage() {
    if (widget.initialMessage != null && widget.initialMessage!.trim().isNotEmpty) {
      _messageController.text = widget.initialMessage!;
    } else {
      final formTypeLower = widget.formtype.toLowerCase();
      if (formTypeLower.contains('electr')) {
        _messageController.text =
            "I'm interested in this electronics. Please provide more details.";
      } else if (formTypeLower.contains('car')) {
        _messageController.text =
            "I'm interested in this car. Please provide more details.";
      } else if (formTypeLower.contains('bike')) {
        _messageController.text =
            "I'm interested in this bike. Please provide more details.";
      } else if (formTypeLower.contains('property')) {
        _messageController.text =
            "I'm interested in this property. Please provide more details.";
      } else if (widget.formtype.trim().isNotEmpty) {
        _messageController.text =
            "I'm interested in this ${widget.formtype}. Please provide more details.";
      } else {
        _messageController.text =
            "I'm interested in this electronics. Please provide more details.";
      }
    }
  }

  String _cleanPhoneNumber(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 10 && digits.startsWith('91')) {
      return digits.substring(digits.length - 10);
    } else if (digits.length > 10) {
      return digits.substring(digits.length - 10);
    }
    return digits.isNotEmpty ? digits : phone.trim();
  }

  void _populateUserFields(ProfileGetModel profile) {
    if (profile.id != 0) {
      if (_nameController.text.trim().isEmpty &&
          profile.name.trim().isNotEmpty &&
          profile.name != 'User') {
        _nameController.text = profile.name;
      } else if (_nameController.text.trim().isEmpty &&
          profile.name.trim().isNotEmpty) {
        _nameController.text = profile.name;
      }

      if (_emailController.text.trim().isEmpty &&
          profile.email.trim().isNotEmpty) {
        _emailController.text = profile.email;
      }

      final formattedPhone = _cleanPhoneNumber(profile.mobileNumber);
      if (_phoneController.text.trim().isEmpty && formattedPhone.isNotEmpty) {
        _phoneController.text = formattedPhone;
      }

      if (_whatsappController.text.trim().isEmpty && formattedPhone.isNotEmpty) {
        _whatsappController.text = formattedPhone;
      }
    }
  }

  void _initUserData() {
    // 1. Synchronously pre-fill if profileProvider already has cached data
    final cachedProfile = ref.read(profileProvider).value;
    if (cachedProfile != null) {
      _populateUserFields(cachedProfile);
    }

    // 2. Fetch or await the profile asynchronously
    Future.microtask(() async {
      try {
        final profile = await ref.read(profileProvider.future);
        if (mounted) {
          _populateUserFields(profile);
        }
      } catch (e) {
        // Silently ignore if unauthenticated or offline
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _showRatingPopup() {
    _rating = 0.0; // Start with 0 filled stars
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.primary,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          contentPadding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: SizedBox(
            width: MediaQuery.of(context).size.width,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Clearly visible Close Button at the top right (no text overlap)
                  Align(
                    alignment: Alignment.topRight,
                    child: InkWell(
                      onTap: () {
                        Navigator.of(dialogContext).pop();
                        if (mounted) {
                          Navigator.of(context).pop();
                        }
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "Share your Feedback",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: RatingBar.builder(
                        initialRating: 0,
                        minRating: 1,
                        direction: Axis.horizontal,
                        allowHalfRating: false,
                        itemCount: 5,
                        itemSize: 36,
                        itemPadding:
                            const EdgeInsets.symmetric(horizontal: 4.0),
                        unratedColor: Colors.white.withOpacity(0.35),
                        itemBuilder: (context, _) => const Icon(
                          Icons.star_rounded,
                          color: Color(0xFFFFD700), // Vibrant Gold
                        ),
                        onRatingUpdate: (rating) {
                          _rating = rating;
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () async {
                      if (_rating > 0) {
                        Navigator.of(dialogContext).pop(); // Close popup
                        await submitRating(); // Call rating API
                      } else {
                        Navigator.of(dialogContext).pop();
                        if (mounted) {
                          Navigator.of(context).pop();
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
                      "Submit",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> submitRating() async {
    final url = Uri.parse(ConstsApi.rating);
    final FlutterSecureStorage secureStorage = const FlutterSecureStorage();
    final token = await secureStorage.read(key: 'auth_token');

    final body = {
      'rateable_type': widget.formtype.toLowerCase(),
      'rateable_id': widget.id.toString(),
      'rating': _rating.round().toString(),
    };

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      final responseBody = response.body;

      if (!mounted) return;

      // ✅ SUCCESS
      if (response.statusCode == 200) {
        // Meta / Facebook App Event: Rate
        FacebookAnalyticsService.logRate(
          rating: _rating,
          contentType: widget.formtype,
        );

        // Invalidate description providers to refresh the details page
        ref.invalidate(descriptionProvider);
        ref.invalidate(bikedescriptionProvider);
        ref.invalidate(cardescriptionProvider);
        ref.invalidate(electronnicsdescriptionProvider);

        CommonPopup.show(
          context,
          title: "Thank You",
          message: "Thanks for your feedback!",
          isSuccess: true,
          onOk: () {
            if (mounted) {
              Navigator.of(context).pop();
            }
          },
        );
      }

      // ⚠️ VALIDATION ERROR
      else if (response.statusCode == 422) {
        final errorJson = json.decode(responseBody);
        final errors = errorJson['errors'] as Map<String, dynamic>?;

        if (errors != null && errors.isNotEmpty) {
          final firstKey = errors.keys.first;
          final firstMessage = errors[firstKey][0].toString();

          CommonPopup.show(
            context,
            title: "Validation Error",
            message: "$firstKey : $firstMessage",
          );
        } else {
          CommonPopup.show(
            context,
            title: "Validation Error",
            message: "Validation failed",
          );
        }
      }

      // ❌ OTHER API ERROR
      else {
        final errorJson = json.decode(responseBody);
        final message = errorJson['message'] ?? 'An unknown error occurred.';

        CommonPopup.show(
          context,
          title: "Error",
          message: message,
        );
      }
    }

    // ❌ EXCEPTION
    catch (e) {
      if (!mounted) return;

      CommonPopup.show(
        context,
        title: "Exception",
        message: e.toString(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios),
        ),
        title: Text(
          'Enquiry Now',
          style: FontFamilies.poppinsBold.copyWith(
            fontSize: 16.sp,
            color: AppColors.dark,
          ),
        ),
        centerTitle: true,
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTextField(
                        "Name", "Enter Name", _nameController, TextInputType.name),
                    _buildTextField("Mobile number", "Enter Mobile Phone",
                        _phoneController, TextInputType.phone),
                    _buildTextField("WhatsApp number", "Enter WhatsApp number",
                        _whatsappController, TextInputType.phone),
                    _buildTextField("E-mail ID", "Enter Email ID", _emailController,
                        TextInputType.emailAddress),
                    _buildTextField("Message", "Enter Message", _messageController,
                        TextInputType.text,
                        maxLines: 4),
                    SizedBox(height: 20.h),
                    SizedBox(
                      height: 50.h,
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          setState(() {
                            _isSubmitted = false;
                          });
                          if (_formKey.currentState!.validate()) {
                            await submitEnquiry();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                        ),
                        child: Text(
                          'Submit',
                          style: FontFamilies.poppinsBold.copyWith(
                            fontSize: 16.sp,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, String hint,
      TextEditingController controller, TextInputType inputType,
      {int maxLines = 1}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: FontFamilies.poppinsExtraBold.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 8.h),
          TextFormField(
            controller: controller,
            keyboardType: inputType,
            maxLines: maxLines,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            decoration: InputDecoration(
              labelText: hint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13.54),
              ),
            ),
            validator: (value) {
              if (_isSubmitted) return null;
              if (value == null || value.trim().isEmpty) {
                return 'Please enter $label';
              }
              if (inputType == TextInputType.emailAddress) {
                final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                if (!emailRegex.hasMatch(value.trim())) {
                  return 'Please enter a valid email address';
                }
              }
              if (inputType == TextInputType.phone) {
                final phoneRegex = RegExp(r'^[0-9]{10}$');
                if (!phoneRegex.hasMatch(value.trim())) {
                  return 'Please enter a valid 10-digit number';
                }
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Future<void> submitEnquiry() async {
    final url = Uri.parse(ConstsApi.enqurieupload);
    final FlutterSecureStorage secureStorage = const FlutterSecureStorage();
    final token = await secureStorage.read(key: 'auth_token');

    final body = {
      'enquirable_type': widget.formtype.toLowerCase(),
      'enquirable_id': widget.id.toString(),
      'name': _nameController.text,
      'mobile_number': _phoneController.text,
      'whatsapp_number': _whatsappController.text,
      'email': _emailController.text,
      'message': _messageController.text,
    };

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      final responseBody = response.body;

      if (!mounted) return;

      // ✅ SUCCESS
      if (response.statusCode == 200) {
        setState(() {
          _isSubmitted = true;
        });
        _formKey.currentState?.reset();
        _nameController.clear();
        _emailController.clear();
        _phoneController.clear();
        _whatsappController.clear();
        _messageController.clear();

        ref.invalidate(enquiryListUserbikeProvider);
        ref.invalidate(enquiryListvendorbikeProvider);
        ref.invalidate(enquiryListUserPropertyProvider);
        ref.invalidate(enquiryListvendorPropertyProvider);
        ref.invalidate(enquiryListUserelectronicProvider);
        ref.invalidate(enquiryListUsercarProvider);
        ref.invalidate(enquiryListvendorcarProvider);
        ref.invalidate(enquiryListvendorelectronicProvider);

        // Meta / Facebook App Event: Submit Application
        FacebookAnalyticsService.logSubmitApplication(
          listingId: widget.id.toString(),
          category: widget.formtype,
        );

        CommonPopup.show(
          context,
          title: "Successfully",
          message: "Your enquiry has been submitted successfully",
          isSuccess: true,
          onOk: () {
            _showRatingPopup(); // 👉 OK press pannina apram rating popup
          },
        );
      }

      // ⚠️ VALIDATION ERROR
      else if (response.statusCode == 422) {
        final errorJson = json.decode(responseBody);
        final errors = errorJson['errors'] as Map<String, dynamic>?;

        if (errors != null && errors.isNotEmpty) {
          final firstKey = errors.keys.first;
          final firstMessage = errors[firstKey][0].toString();

          CommonPopup.show(
            context,
            title: "Validation Error",
            message: "$firstKey : $firstMessage",
          );
        } else {
          CommonPopup.show(
            context,
            title: "Validation Error",
            message: "Validation failed",
          );
        }
      }

      // ❌ OTHER API ERROR
      else {
        final errorJson = json.decode(responseBody);
        final message = errorJson['message'] ?? 'An unknown error occurred.';

        CommonPopup.show(
          context,
          title: "Error",
          message: message,
        );
      }
    }

    // ❌ EXCEPTION
    catch (e) {
      if (!mounted) return;

      CommonPopup.show(
        context,
        title: "Exception",
        message: e.toString(),
      );
    }
  }

  // void _showSuccessPopup() {
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (context) {
  //       return AlertDialog(
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(20),
  //         ),
  //         contentPadding: const EdgeInsets.all(24),
  //         content: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             Container(
  //               padding: const EdgeInsets.all(20),
  //               decoration: const BoxDecoration(
  //                 color: AppColors.primary,
  //                 shape: BoxShape.circle,
  //               ),
  //               child: const Icon(
  //                 Icons.check,
  //                 color: Colors.white,
  //                 size: 40,
  //               ),
  //             ),
  //             const SizedBox(height: 20),
  //             const Text(
  //               "Successfully",
  //               style: TextStyle(
  //                 fontSize: 20,
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //             const SizedBox(height: 10),
  //             const Text(
  //               "Your enquiry has been submitted successfully",
  //               textAlign: TextAlign.center,
  //             ),
  //             const SizedBox(height: 24),
  //             SizedBox(
  //               width: double.infinity,
  //               height: 45,
  //               child: ElevatedButton(
  //                 onPressed: () {
  //                   Navigator.of(context).pop(); // close success popup
  //                   _showRatingPopup(); // open feedback popup
  //                 },
  //                 style: ElevatedButton.styleFrom(
  //                   backgroundColor: AppColors.primary,
  //                   shape: RoundedRectangleBorder(
  //                     borderRadius: BorderRadius.circular(30),
  //                   ),
  //                 ),
  //                 child: const Text(
  //                   "OK",
  //                   style: TextStyle(color: Colors.white),
  //                 ),
  //               ),
  //             )
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }
}
