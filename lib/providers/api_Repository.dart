import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:mymediator/models/auth_models/fcm_token.dart';
import 'package:mymediator/models/chat_model.dart';
import 'package:mymediator/models/auth_models/forgot_password_model.dart';
import 'package:mymediator/models/auth_models/login_model.dart';
import 'package:mymediator/models/auth_models/resgister_model.dart';
import 'package:mymediator/models/auth_models/send_otp_model.dart';
import 'package:mymediator/models/auth_models/verfiy_otp_model.dart';
import 'package:mymediator/models/bike_descripition_model.dart';
import 'package:mymediator/models/bike_edit_model.dart';
import 'package:mymediator/models/bike_enqury_list_model.dart';
import 'package:mymediator/models/bike_fresh_model.dart';
import 'package:mymediator/models/bike_model.dart';
import 'package:mymediator/models/bike_most_model.dart';
import 'package:mymediator/models/bike_post_details_model.dart';
import 'package:mymediator/models/bike_service.dart';
import 'package:mymediator/models/car_descripition_model.dart';
import 'package:mymediator/models/car_edit_model.dart';
import 'package:mymediator/models/car_enquriy_list_user_model.dart';
import 'package:mymediator/models/car_fresh_model.dart';
import 'package:mymediator/models/car_most_or_recent_model.dart';
import 'package:mymediator/models/car_post_details_model.dart';
import 'package:mymediator/models/car_service.dart';
import 'package:mymediator/models/carlist_model.dart';
import 'package:mymediator/models/catgories_model.dart';
import 'package:mymediator/models/descripition_property_model.dart';
import 'package:mymediator/models/electronic_post_details _model.dart';
import 'package:mymediator/models/electronics_descripition.dart';
import 'package:mymediator/models/electronics_edit_model.dart'
    hide ElectronicsData;
import 'package:mymediator/models/electronics_enquriy_listuser_model.dart';
import 'package:mymediator/models/electronics_model.dart';
import 'package:mymediator/models/electronics_most_recent.dart';
import 'package:mymediator/models/electronics_popular_model.dart';
import 'package:mymediator/models/electronics_service_model.dart';

import 'package:mymediator/models/most_recent_model.dart';
import 'package:mymediator/models/notification_model.dart';
import 'package:mymediator/models/packagescreen/package_screen_model.dart';
import 'package:mymediator/models/packagescreen/response_model.dart';
import 'package:mymediator/models/popluar_list_model.dart';
import 'package:mymediator/models/porperty_lists.dart';
import 'package:mymediator/models/post_detailspro_model.dart';
import 'package:mymediator/models/profile_get_model.dart';
import 'package:mymediator/models/property_edit_model.dart';
import 'package:mymediator/models/property_enquriy_list_model.dart';
import 'package:mymediator/models/property_service_model.dart';
import 'package:mymediator/models/slider_model.dart';
import 'package:mymediator/models/subcatorgies_model.dart';
import 'package:mymediator/models/subcripition_model.dart';
import 'package:mymediator/models/tems_model.dart';
import 'package:mymediator/models/wishlist_property_model.dart';
import 'package:mymediator/providers/api_conts.dart';
import 'package:get/get.dart';
import 'package:mymediator/conts/location_controller.dart';

class ApiRepository {
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();

  Future<Map<String, dynamic>> registerUser(
    String url,
    RegisterModel registerModel,
  ) async {
    try {
      // 1) Ensure FCM token is generated and attached to payload if needed by backend
      String? token = await FirebaseMessaging.instance.getToken();

      final Map<String, dynamic> body = registerModel.toJson();
      if (token != null && token.isNotEmpty) {
        body["fcm_token"] = token;
      }
      debugPrint("✅ FCM TOKEN (Register): $token");
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final token = decoded['token'];
        final role = decoded['user']?['role'];

        await secureStorage.write(key: 'auth_token', value: token);
        await secureStorage.write(key: 'user_role', value: role);

        return decoded;
      } else if (response.statusCode == 422) {
        // Laravel-style validation error
        final errors = decoded['errors'] as Map<String, dynamic>?;
        if (errors != null && errors.isNotEmpty) {
          // Get the first error message
          final firstKey = errors.keys.first;
          final messageList = errors[firstKey];
          if (messageList is List && messageList.isNotEmpty) {
            throw messageList.first;
          }
        }
        // Fallback
        throw decoded['message'] ?? 'Validation failed';
      } else {
        final errorMessage = decoded['message'] ??
            decoded['error'] ??
            (decoded['errors']?.values.first as List?)?.first ??
            'Unknown error occurred';
        throw errorMessage;
      }
    } catch (e) {
      throw 'Registration failed: $e';
    }
  }

  Future<Map<String, dynamic>> forgotPassword(
    String url,
    ForgotPasswordModel model,
  ) async {
    try {
      // Read token
      final token = await secureStorage.read(key: 'auth_token');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode(model.toJson()),
      );

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Update token/role if returned
        final newToken = decoded['token'];
        final role = decoded['user']?['role'];

        if (newToken != null) {
          await secureStorage.write(key: 'auth_token', value: newToken);
        }
        if (role != null) {
          await secureStorage.write(key: 'user_role', value: role);
        }

        return decoded;
      }

      // Laravel validation errors
      else if (response.statusCode == 422) {
        final errors = decoded['errors'] as Map<String, dynamic>?;

        if (errors != null && errors.isNotEmpty) {
          final firstKey = errors.keys.first;
          final messageList = errors[firstKey];

          if (messageList is List && messageList.isNotEmpty) {
            throw messageList.first;
          }
        }

        throw decoded['message'] ?? 'Validation failed';
      }

      // Other errors
      else {
        final errorMessage = decoded['message'] ??
            decoded['error'] ??
            (decoded['errors']?.values.first as List?)?.first ??
            'Unknown error occurred';

        throw errorMessage;
      }
    } catch (e) {
      throw 'Password reset failed: $e';
    }
  }

  Future<Map<String, dynamic>> forgotPasswordVerifyOtp(
    String url,
    VerifyOtpModel verifyOtpModel,
  ) async {
    try {
      // Attach FCM token in OTP verification request if available
      final String? fcmToken = await FirebaseMessaging.instance.getToken();
      final Map<String, dynamic> body = verifyOtpModel.toJson();
      if (fcmToken != null && fcmToken.isNotEmpty) {
        body['fcm_token'] = fcmToken;
      }
      debugPrint("✅ FCM TOKEN (OTP Verify): $fcmToken");
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // If your OTP API returns token/user details — save them
        final token = decoded['token'];
        final role = decoded['user']?['role'];

        if (token != null) {
          await secureStorage.write(key: 'auth_token', value: token);
        }
        if (role != null) {
          await secureStorage.write(key: 'user_role', value: role);
        }

        return decoded;
      }

      // Laravel validation error (status 422)
      else if (response.statusCode == 422) {
        final errors = decoded['errors'] as Map<String, dynamic>?;

        if (errors != null && errors.isNotEmpty) {
          final firstKey = errors.keys.first;
          final messageList = errors[firstKey];

          if (messageList is List && messageList.isNotEmpty) {
            throw messageList.first;
          }
        }

        throw decoded['message'] ?? 'Validation failed';
      }

      // Other errors
      else {
        final errorMessage = decoded['message'] ??
            decoded['error'] ??
            (decoded['errors']?.values.first as List?)?.first ??
            'Unknown error occurred';

        throw errorMessage;
      }
    } catch (e) {
      throw 'OTP Verification failed: $e';
    }
  }

  Future<Map<String, dynamic>> sendOtp(
    String url,
    SendOtpModel sendOtpModel,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(sendOtpModel.toJson()),
      );

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return decoded;
      }

      // 🔴 Validation errors (422)
      if (response.statusCode == 422) {
        final errors = decoded['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final firstError = errors.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            throw firstError.first.toString();
          }
        }
        throw decoded['message'] ?? 'Validation failed';
      }

      // 🔴 Other API errors
      throw decoded['message'] ?? decoded['error'] ?? 'Something went wrong';
    } on FormatException {
      throw 'Invalid server response';
    } catch (e) {
      // ⚠️ DO NOT wrap again
      rethrow;
    }
  }

  Future<NotificationResponse> fetchNotifications() async {
    try {
      final token = await secureStorage.read(key: 'auth_token');

      if (token == null || token.isEmpty) {
        return NotificationResponse(
          success: false,
          unreadCount: 0,
          data: [],
        );
      }

      const url = ConstsApi.notification;

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      final bodyStr = response.body.trim();
      final isHtml = bodyStr.startsWith('<!DOCTYPE') ||
          bodyStr.startsWith('<html') ||
          bodyStr.startsWith('<?xml');

      if (response.statusCode == 200 && !isHtml) {
        final jsonBody = jsonDecode(response.body);
        return NotificationResponse.fromJson(jsonBody);
      }
    } catch (e) {
      print('Notification fetch error: $e');
    }

    return NotificationResponse(
      success: false,
      unreadCount: 0,
      data: [],
    );
  }

  Future<Map<String, dynamic>> loginUser(
    String url,
    LoginModel loginModel,
  ) async {
    try {
      // 1) Fetch the FCM token dynamically during login (safe fallback)
      String? fcmToken;
      try {
        fcmToken = await FirebaseMessaging.instance.getToken();
        FcmService.fcmToken = fcmToken;
        debugPrint("✅ FCM TOKEN (Login): $fcmToken");
      } catch (e) {
        debugPrint("⚠️ FCM token fetch warning during login: $e");
      }

      final Map<String, dynamic> body = loginModel.toJson();
      if (fcmToken != null && fcmToken.isNotEmpty) {
        body["fcm_token"] = fcmToken;
      }

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final token = decoded['token'];
        final role = decoded['user']?['role'];

        await secureStorage.write(key: 'auth_token', value: token);
        await secureStorage.write(key: 'user_role', value: role);
        debugPrint("✅ TOKEN: $token");
        return decoded;
      } else if (response.statusCode == 422) {
        final errors = decoded['errors'] as Map<String, dynamic>?;
        if (errors != null && errors.isNotEmpty) {
          final firstKey = errors.keys.first;
          final messageList = errors[firstKey];
          if (messageList is List && messageList.isNotEmpty) {
            throw messageList.first;
          }
        }
        throw decoded['message'] ?? 'Validation failed';
      } else {
        final errorMessage = decoded['message'] ??
            (decoded['errors']?.values.first as List?)?.first ??
            'Login failed. Please try again.';
        throw errorMessage;
      }
    } catch (e) {
      throw 'Login failed: $e';
    }
  }

  Future<void> logoutUser(String url) async {
    // 1. Best-effort backend logout call
    try {
      final token = await secureStorage.read(key: 'auth_token');
      if (token != null && token.isNotEmpty) {
        await http.post(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ).timeout(const Duration(seconds: 4));
      }
    } catch (e) {
      debugPrint('Backend logout API notice (ignored): $e');
    }

    // 2. Clear secure storage completely (MUST always succeed)
    try {
      await secureStorage.delete(key: 'auth_token');
      await secureStorage.delete(key: 'user_role');
      await secureStorage.deleteAll();
      debugPrint('✅ Secure storage successfully wiped on logout');
    } catch (e) {
      debugPrint('Secure storage wipe error: $e');
    }

    // Clear saved location on logout so next login prompts freshly
    try {
      if (Get.isRegistered<LocationController>()) {
        await Get.find<LocationController>().clearLocationOnLogout();
      }
    } catch (e) {
      debugPrint('Location reset error on logout: $e');
    }

    // 3. Clear FCM Token (safely wrapped so Firebase errors won't block logout)
    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (e) {
      debugPrint('FCM deleteToken notice (ignored): $e');
    }
    FcmService.fcmToken = null;
  }

  Future<List<CategoryData>> fetchCategories(String url) async {
    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        // Parse the full response as CategoriesModel first
        final categoriesModel = CategoriesModel.fromJson(jsonBody);

        // Return just the data list
        return categoriesModel.data;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Failed to fetch categories';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Categories fetch error: $e');
      throw Exception('Error fetching categories: $e');
    }
  }

  Future<SubscriptionResponseModel> fetchSubscriptions(String url) async {
    try {
      // ✅ READ TOKEN FROM SECURE STORAGE
      final token = await secureStorage.read(key: 'auth_token');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        debugPrint("✅ SUBSCRIPTION DATA: $jsonBody");
        return SubscriptionResponseModel.fromJson(jsonBody);
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Failed to fetch subscription data';
        throw Exception(errorMessage);
      }
    } catch (e) {
      debugPrint('Subscription fetch error: $e');
      throw Exception('Error fetching subscription: $e');
    }
  }

  Future<List<SubcategoryData>> fetchSubCategories(int categoryId) async {
    try {
      // Construct URL with category ID
      final url =
          '${ConstsApi.subcatgories}/$categoryId/subcategories'; // or however your API expects the ID
      // Alternative: '${ConstsApi.subcatgories}?category_id=$categoryId'

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        // Parse the JSON response correctly
        final subcategoriesModel = SubcategoriesModel.fromJson(jsonBody);

        // Return the list of SubcategoryData
        return subcategoriesModel.data;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Failed to fetch subcategories';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Subcategories fetch error: $e');
      throw Exception('Error fetching subcategories: $e');
    }
  }

  Future<List<CategoryData>> fetchsellCategories(String url) async {
    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        // Parse the full response as CategoriesModel first
        final categoriesModel = CategoriesModel.fromJson(jsonBody);

        // Return just the data list
        return categoriesModel.data;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Failed to fetch categories';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Categories fetch error: $e');
      throw Exception('Error fetching categories: $e');
    }
  }

  Future<List<SubcategoryData>> fetchsellSubCategories(int categoryId) async {
    try {
      // Construct URL with category ID
      final url =
          '${ConstsApi.subcatgories}/$categoryId/subcategories'; // or however your API expects the ID
      // Alternative: '${ConstsApi.subcatgories}?category_id=$categoryId'

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        // Parse the JSON response correctly
        final subcategoriesModel = SubcategoriesModel.fromJson(jsonBody);

        // Return the list of SubcategoryData
        return subcategoriesModel.data;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Failed to fetch subcategories';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Subcategories fetch error: $e');
      throw Exception('Error fetching subcategories: $e');
    }
  }

  Future<bool> readNotification(int notificationId) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');

      final url = "${ConstsApi.readnotification}/$notificationId";

      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token", // 🔥 TOKEN ADDED HERE
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        // success true or false
        final success = jsonBody['success'] ?? false;

        return success;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Failed to mark notification as read';

        throw Exception(errorMessage);
      }
    } catch (e) {
      print("Read Notification Error: $e");
      throw Exception("Error reading notification: $e");
    }
  }

  Future<List<PropertyList>> fetchPropertyList(String url) async {
    try {
      // Read the token
      final token = await secureStorage.read(key: 'auth_token');

      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Send GET request with Authorization header
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        if (jsonBody['success'] == true && jsonBody['data'] is List) {
          return (jsonBody['data'] as List)
              .map((item) => PropertyList.fromJson(item))
              .toList();
        } else {
          throw Exception('Invalid response format');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Failed to fetch properties';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Property fetch error: $e');
      throw Exception('Error fetching properties: $e');
    }
  }

  // Add this method to your ApiRepository class

  // Add this method to your ApiRepository class
  Future<SubscriptionhistoryModel> fetchSubscriptionHistoryWithPagination(
      String url, int page) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');

      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // 👉 Attach page as query parameter
      final uri = Uri.parse(url).replace(queryParameters: {
        'page': page.toString(),
      });

      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        if (jsonBody['success'] == true) {
          return SubscriptionhistoryModel.fromJson(jsonBody);
        } else {
          throw Exception("Invalid response format");
        }
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(
            errorBody['message'] ?? "Failed to fetch subscription history");
      }
    } catch (e) {
      print("Subscription fetch error: $e");
      throw Exception("Error fetching subscription history: $e");
    }
  }

  Future<LegalContentModel> fetchLegalContent(String url) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        return LegalContentModel.fromJson(jsonBody);
      } else {
        throw Exception("Failed to load legal content");
      }
    } catch (e) {
      throw Exception("Error fetching content: $e");
    }
  }

  Future<List<CarListModel>> fetchcarList(String url) async {
    try {
      // Read the token
      final token = await secureStorage.read(key: 'auth_token');

      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Send GET request with Authorization header
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        if (jsonBody['success'] == true && jsonBody['data'] is List) {
          return (jsonBody['data'] as List)
              .map((item) => CarListModel.fromJson(item))
              .toList();
        } else {
          throw Exception('Invalid response format');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Failed to fetch properties';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Property fetch error: $e');
      throw Exception('Error fetching properties: $e');
    }
  }

  Future<List<ElectronicsModel>> fetchelectronicsList(String url) async {
    try {
      // Read the token
      final token = await secureStorage.read(key: 'auth_token');

      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Send GET request with Authorization header
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        if (jsonBody['success'] == true && jsonBody['data'] is List) {
          return (jsonBody['data'] as List)
              .map((item) => ElectronicsModel.fromJson(item))
              .toList();
        } else {
          throw Exception('Invalid response format');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Failed to fetch properties';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Property fetch error: $e');
      throw Exception('Error fetching properties: $e');
    }
  }

  Future<List<BikeModel>> fetchbikeList(String url) async {
    try {
      // Read the token
      final token = await secureStorage.read(key: 'auth_token');

      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Send GET request with Authorization header
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        if (jsonBody['success'] == true && jsonBody['data'] is List) {
          return (jsonBody['data'] as List)
              .map((item) => BikeModel.fromJson(item))
              .toList();
        } else {
          throw Exception('Invalid response format');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Failed to fetch properties';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Property fetch error: $e');
      throw Exception('Error fetching properties: $e');
    }
  }

  Future<PropertyEditModel> fetchPropertyEdit(int id) async {
    try {
      // Read the token from secure storage
      final token = await secureStorage.read(key: 'auth_token');

      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final url = '${ConstsApi.propertyedit}/$id/edit';
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // Add the token to headers
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        final propertyEditModel = PropertyEditModel.fromJson(jsonBody);
        return propertyEditModel;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch edit';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Property edit fetch error: $e');
      throw Exception('Error fetching property edit: $e');
    }
  }

  Future<CarEditModel> fetchcarEdit(int id) async {
    try {
      // Read the token from secure storage
      final token = await secureStorage.read(key: 'auth_token');

      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final url = '${ConstsApi.caredit}/$id/edit';
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // Add the token to headers
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        final carEditModel = CarEditModel.fromJson(jsonBody);
        return carEditModel;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch edit';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('car edit fetch error: $e');
      throw Exception('Error car property edit: $e');
    }
  }

  Future<ElectronicsEditModel> fetchelectronicsEdit(int id) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');

      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final url = '${ConstsApi.electronicedit}/$id/edit';
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        final editModel = ElectronicsEditModel.fromJson(jsonBody);
        return editModel;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch edit';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('electronics edit fetch error: $e');
      throw Exception('Error fetching electronics property edit: $e');
    }
  }

  Future<BikeEditModel> fetchelBikeEdit(int id) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');

      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final url = '${ConstsApi.bikeedit}/$id/edit';
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        final bikeEditModel = BikeEditModel.fromJson(jsonBody);
        return bikeEditModel;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch edit';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('electronics edit fetch error: $e');
      throw Exception('Error fetching electronics property edit: $e');
    }
  }

  Future<PopularListModel> fetchPopularPropertyList(int id,
      {String? latitude, String? longitude}) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final effectiveLat = (latitude != null &&
              latitude.isNotEmpty &&
              latitude != '0.0')
          ? latitude
          : '13.0827';
      final effectiveLng = (longitude != null &&
              longitude.isNotEmpty &&
              longitude != '0.0')
          ? longitude
          : '80.2707';

      final url = Uri.parse(ConstsApi.popularList).replace(
        queryParameters: {
          'except': id.toString(),
          'latitude': effectiveLat,
          'longitude': effectiveLng,
        },
      );

      final headers = {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        var model = PopularListModel.fromJson(jsonBody);
        if (model.data.isEmpty &&
            (effectiveLat != '13.0827' || effectiveLng != '80.2707')) {
          final fallbackUrl = Uri.parse(ConstsApi.popularList).replace(
            queryParameters: {
              'except': id.toString(),
              'latitude': '13.0827',
              'longitude': '80.2707',
            },
          );
          final fallbackRes = await http.get(fallbackUrl, headers: headers);
          if (fallbackRes.statusCode == 200) {
            model = PopularListModel.fromJson(jsonDecode(fallbackRes.body));
          }
        }
        return model;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Failed to fetch properties';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Popular property fetch error: $e');
      throw Exception('Error fetching popular properties: $e');
    }
  }

  Future<List<MostRecentData>> fetchMostorrecentList({
    String? latitude,
    String? longitude,
  }) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final effectiveLat = (latitude != null &&
              latitude.isNotEmpty &&
              latitude != '0.0')
          ? latitude
          : '13.0827';
      final effectiveLng = (longitude != null &&
              longitude.isNotEmpty &&
              longitude != '0.0')
          ? longitude
          : '80.2707';

      final url = Uri.parse(ConstsApi.popularList).replace(
        queryParameters: {
          'latitude': effectiveLat,
          'longitude': effectiveLng,
        },
      );

      final headers = {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        var model = MostRecentModel.fromJson(jsonBody);
        if (model.data.isEmpty &&
            (effectiveLat != '13.0827' || effectiveLng != '80.2707')) {
          final fallbackUrl = Uri.parse(ConstsApi.popularList).replace(
            queryParameters: {
              'latitude': '13.0827',
              'longitude': '80.2707',
            },
          );
          final fallbackRes = await http.get(fallbackUrl, headers: headers);
          if (fallbackRes.statusCode == 200) {
            model = MostRecentModel.fromJson(jsonDecode(fallbackRes.body));
          }
        }
        return model.data;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Failed to fetch properties';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Most recent property fetch error: $e');
      throw Exception('Error fetching most recent properties: $e');
    }
  }

  Future<List<CarFreshModel>> fetchCarFreshList(
    int id, {
    String? latitude,
    String? longitude,
  }) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final effectiveLat = (latitude != null &&
              latitude.isNotEmpty &&
              latitude != '0.0')
          ? latitude
          : '13.0827';
      final effectiveLng = (longitude != null &&
              longitude.isNotEmpty &&
              longitude != '0.0')
          ? longitude
          : '80.2707';

      final url = Uri.parse(ConstsApi.carfreshList).replace(
        queryParameters: {
          'except': id.toString(),
          'latitude': effectiveLat,
          'longitude': effectiveLng,
        },
      );

      final headers = {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        List<dynamic> data = jsonBody['data'] ?? [];
        if (data.isEmpty &&
            (effectiveLat != '13.0827' || effectiveLng != '80.2707')) {
          final fallbackUrl = Uri.parse(ConstsApi.carfreshList).replace(
            queryParameters: {
              'except': id.toString(),
              'latitude': '13.0827',
              'longitude': '80.2707',
            },
          );
          final fallbackRes = await http.get(fallbackUrl, headers: headers);
          if (fallbackRes.statusCode == 200) {
            data = jsonDecode(fallbackRes.body)['data'] ?? [];
          }
        }
        return data.map((e) => CarFreshModel.fromJson(e)).toList();
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch car list';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Car fresh fetch error: $e');
      throw Exception('Error fetching car fresh list: $e');
    }
  }

  Future<List<CarDatarecent>> fetchCarmostorrecentList({
    String? latitude,
    String? longitude,
  }) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final effectiveLat = (latitude != null &&
              latitude.isNotEmpty &&
              latitude != '0.0')
          ? latitude
          : '13.0827';
      final effectiveLng = (longitude != null &&
              longitude.isNotEmpty &&
              longitude != '0.0')
          ? longitude
          : '80.2707';

      final url = Uri.parse(ConstsApi.carmostorrecentList).replace(
        queryParameters: {
          'latitude': effectiveLat,
          'longitude': effectiveLng,
        },
      );

      final headers = {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        var carResponse = CarMostOrRecentModel.fromJson(jsonBody);
        if (carResponse.data.isEmpty &&
            (effectiveLat != '13.0827' || effectiveLng != '80.2707')) {
          final fallbackUrl = Uri.parse(ConstsApi.carmostorrecentList).replace(
            queryParameters: {
              'latitude': '13.0827',
              'longitude': '80.2707',
            },
          );
          final fallbackRes = await http.get(fallbackUrl, headers: headers);
          if (fallbackRes.statusCode == 200) {
            carResponse =
                CarMostOrRecentModel.fromJson(jsonDecode(fallbackRes.body));
          }
        }
        return carResponse.data;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch car list';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Car most/recent fetch error: $e');
      throw Exception('Error fetching car list: $e');
    }
  }

  Future<ElectronicsPopularModel> fetchPopularElectronicsList(
    int id, {
    String? latitude,
    String? longitude,
  }) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final effectiveLat = (latitude != null &&
              latitude.isNotEmpty &&
              latitude != '0.0')
          ? latitude
          : '13.0827';
      final effectiveLng = (longitude != null &&
              longitude.isNotEmpty &&
              longitude != '0.0')
          ? longitude
          : '80.2707';

      final url = Uri.parse(ConstsApi.electronicsfreshList).replace(
        queryParameters: {
          'except': id.toString(),
          'latitude': effectiveLat,
          'longitude': effectiveLng,
        },
      );

      final headers = {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        var model = ElectronicsPopularModel.fromJson(jsonBody);
        if ((model.data == null || model.data!.isEmpty) &&
            (effectiveLat != '13.0827' || effectiveLng != '80.2707')) {
          final fallbackUrl = Uri.parse(ConstsApi.electronicsfreshList).replace(
            queryParameters: {
              'except': id.toString(),
              'latitude': '13.0827',
              'longitude': '80.2707',
            },
          );
          final fallbackRes = await http.get(fallbackUrl, headers: headers);
          if (fallbackRes.statusCode == 200) {
            model =
                ElectronicsPopularModel.fromJson(jsonDecode(fallbackRes.body));
          }
        }
        return model;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Failed to fetch electronics';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Popular electronics fetch error: $e');
      throw Exception('Error fetching popular electronics: $e');
    }
  }

  Future<List<ElectronicsDatamost>> fetchElectronicsMostRecentList({
    String? latitude,
    String? longitude,
  }) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final effectiveLat = (latitude != null &&
              latitude.isNotEmpty &&
              latitude != '0.0')
          ? latitude
          : '13.0827';
      final effectiveLng = (longitude != null &&
              longitude.isNotEmpty &&
              longitude != '0.0')
          ? longitude
          : '80.2707';

      final url = Uri.parse(ConstsApi.electronicsmostorrecentList).replace(
        queryParameters: {
          'latitude': effectiveLat,
          'longitude': effectiveLng,
        },
      );

      final headers = {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        var electronicsResponse = ElectronicsMostRecent.fromJson(jsonBody);
        if (electronicsResponse.data.isEmpty &&
            (effectiveLat != '13.0827' || effectiveLng != '80.2707')) {
          final fallbackUrl =
              Uri.parse(ConstsApi.electronicsmostorrecentList).replace(
            queryParameters: {
              'latitude': '13.0827',
              'longitude': '80.2707',
            },
          );
          final fallbackRes = await http.get(fallbackUrl, headers: headers);
          if (fallbackRes.statusCode == 200) {
            electronicsResponse =
                ElectronicsMostRecent.fromJson(jsonDecode(fallbackRes.body));
          }
        }
        return electronicsResponse.data;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Failed to fetch electronics list';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Electronics fetch error: $e');
      throw Exception('Error fetching electronics list: $e');
    }
  }

  Future<List<BikeFreshData>> fetchbikeFreshList(
    int id, {
    String? latitude,
    String? longitude,
  }) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final effectiveLat = (latitude != null &&
              latitude.isNotEmpty &&
              latitude != '0.0')
          ? latitude
          : '13.0827';
      final effectiveLng = (longitude != null &&
              longitude.isNotEmpty &&
              longitude != '0.0')
          ? longitude
          : '80.2707';

      final url = Uri.parse(ConstsApi.bikefreshList).replace(
        queryParameters: {
          'except': id.toString(),
          'latitude': effectiveLat,
          'longitude': effectiveLng,
        },
      );

      final headers = {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        List<dynamic> data = jsonBody['data'] ?? [];
        if (data.isEmpty &&
            (effectiveLat != '13.0827' || effectiveLng != '80.2707')) {
          final fallbackUrl = Uri.parse(ConstsApi.bikefreshList).replace(
            queryParameters: {
              'except': id.toString(),
              'latitude': '13.0827',
              'longitude': '80.2707',
            },
          );
          final fallbackRes = await http.get(fallbackUrl, headers: headers);
          if (fallbackRes.statusCode == 200) {
            data = jsonDecode(fallbackRes.body)['data'] ?? [];
          }
        }
        return data.map((e) => BikeFreshData.fromJson(e)).toList();
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Failed to fetch bike list';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Bike fresh fetch error: $e');
      throw Exception('Error fetching bike fresh list: $e');
    }
  }

  Future<List<BikeMostData>> fetchBikemostorrecentList({
    String? latitude,
    String? longitude,
  }) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final effectiveLat = (latitude != null &&
              latitude.isNotEmpty &&
              latitude != '0.0')
          ? latitude
          : '13.0827';
      final effectiveLng = (longitude != null &&
              longitude.isNotEmpty &&
              longitude != '0.0')
          ? longitude
          : '80.2707';

      final url = Uri.parse(ConstsApi.bikemostorrecentList).replace(
        queryParameters: {
          'latitude': effectiveLat,
          'longitude': effectiveLng,
        },
      );

      final headers = {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        if (response.body.isEmpty) return [];

        final jsonBody = jsonDecode(response.body);
        if (jsonBody == null || jsonBody is! Map<String, dynamic>) return [];
        developer.log('Bike Most/Recent API Response: ${jsonEncode(jsonBody)}',
            name: 'BikeAPI');
        var bikeResponse = BikeMostModel.fromJson(jsonBody);
        if (bikeResponse.data.isEmpty &&
            (effectiveLat != '13.0827' || effectiveLng != '80.2707')) {
          final fallbackUrl =
              Uri.parse(ConstsApi.bikemostorrecentList).replace(
            queryParameters: {
              'latitude': '13.0827',
              'longitude': '80.2707',
            },
          );
          final fallbackRes = await http.get(fallbackUrl, headers: headers);
          if (fallbackRes.statusCode == 200 && fallbackRes.body.isNotEmpty) {
            bikeResponse =
                BikeMostModel.fromJson(jsonDecode(fallbackRes.body));
          }
        }
        return bikeResponse.data;
      } else {
        String errorMessage =
            'Failed to fetch bike list (Status: ${response.statusCode})';
        try {
          final errorBody = jsonDecode(response.body);
          errorMessage = errorBody['message'] ?? errorMessage;
        } catch (_) {}
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Bike most/recent fetch error: $e');
      return [];
    }
  }

  Future<List<SliderData>> fetchSliderList({int? categoryId}) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');

      final headers = {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      Uri uri = Uri.parse(ConstsApi.slider);
      if (categoryId != null) {
        uri = uri
            .replace(queryParameters: {'category_id': categoryId.toString()});
      }

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        final sliderResponse = SliderModel.fromJson(jsonBody);
        return sliderResponse.data;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Failed to fetch slider list';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Slider list fetch error: $e');
      throw Exception('Error fetching slider list: $e');
    }
  }

  Future<List<DescripitionPropertyModel>> fetchDescriptionData(
      String formType, String actionSlug) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final url = '${ConstsApi.baseUrl}/$formType/$actionSlug';
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        final dynamic data = jsonBody['data'];

        if (data is List) {
          return data
              .map((e) => DescripitionPropertyModel.fromJson(
                  Map<String, dynamic>.from(e)))
              .toList();
        } else if (data is Map) {
          return [
            DescripitionPropertyModel.fromJson(Map<String, dynamic>.from(data))
          ];
        } else {
          throw Exception('Unexpected data format: ${data.runtimeType}');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch data';
        throw Exception('HTTP ${response.statusCode}: $errorMessage');
      }
    } catch (e) {
      print('Error fetching description: $e'); // Add logging
      throw Exception('Error fetching description: $e');
    }
  }

  Future<List<BikeDescripitionModel>> fetchbikedescripitionData(
      String formType, String actionSlug) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final url = '${ConstsApi.baseUrl}/$formType/$actionSlug';
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        final dynamic data = jsonBody['data'];

        if (data is List) {
          return data
              .map((e) =>
                  BikeDescripitionModel.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        } else if (data is Map) {
          return [
            BikeDescripitionModel.fromJson(Map<String, dynamic>.from(data))
          ];
        } else {
          throw Exception('Unexpected data format: ${data.runtimeType}');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch data';
        throw Exception('HTTP ${response.statusCode}: $errorMessage');
      }
    } catch (e) {
      print('Error fetching description: $e'); // Add logging
      throw Exception('Error fetching description: $e');
    }
  }

  Future<List<CarDescriptionModel>> fetchcardescripitionData(
      String formType, String actionSlug) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final url = '${ConstsApi.baseUrl}/$formType/$actionSlug';
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        final dynamic data = jsonBody['data'];

        if (data is List) {
          return data
              .map((e) =>
                  CarDescriptionModel.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        } else if (data is Map) {
          return [
            CarDescriptionModel.fromJson(Map<String, dynamic>.from(data))
          ];
        } else {
          throw Exception('Unexpected data format: ${data.runtimeType}');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch data';
        throw Exception('HTTP ${response.statusCode}: $errorMessage');
      }
    } catch (e) {
      print('Error fetching description: $e'); // Add logging
      throw Exception('Error fetching description: $e');
    }
  }

  Future<List<ElectronicsDescriptionModel>> fetchelectrionsdescripitionData(
      String formType, String actionSlug) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final url = '${ConstsApi.baseUrl}/$formType/$actionSlug';
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        final dynamic data = jsonBody['data'];

        if (data is List) {
          return data
              .map((e) => ElectronicsDescriptionModel.fromJson(
                  Map<String, dynamic>.from(e)))
              .toList();
        } else if (data is Map) {
          return [
            ElectronicsDescriptionModel.fromJson(
                Map<String, dynamic>.from(data))
          ];
        } else {
          throw Exception('Unexpected data format: ${data.runtimeType}');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch data';
        throw Exception('HTTP ${response.statusCode}: $errorMessage');
      }
    } catch (e) {
      print('Error fetching description: $e'); // Add logging
      throw Exception('Error fetching description: $e');
    }
  }

  Future<List<PropertyEnquiryListModel>> fetchPropertyEnquiryList(
    String type,
  ) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final headers = {
        'Accept': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

      List<PropertyEnquiryListModel> parseResponseData(dynamic outerData) {
        List<PropertyEnquiryListModel> results = [];
        dynamic listToParse;
        if (outerData is Map && outerData.containsKey('data')) {
          listToParse = outerData['data'];
        } else if (outerData is List) {
          listToParse = outerData;
        }

        if (listToParse is List) {
          for (var item in listToParse) {
            try {
              final model = PropertyEnquiryListModel.fromJson(
                  Map<String, dynamic>.from(item));
              results.add(model);
            } catch (e) {
              print('Error parsing PropertyEnquiryListModel item: $e');
            }
          }
        }
        return results;
      }

      final url = '${ConstsApi.enquriylistuser}?type=$type';
      final response = await http.get(Uri.parse(url), headers: headers);

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        print('Full API Response: ${response.body}');
        final results = parseResponseData(jsonBody['data']);

        // Fallback for property vs properties
        if (results.isEmpty && (type == 'property' || type == 'properties')) {
          final altType = type == 'property' ? 'properties' : 'property';
          final fallbackUrl = '${ConstsApi.enquriylistuser}?type=$altType';
          final fbRes = await http.get(Uri.parse(fallbackUrl), headers: headers);
          if (fbRes.statusCode == 200) {
            final fbJson = jsonDecode(fbRes.body);
            final fbResults = parseResponseData(fbJson['data']);
            if (fbResults.isNotEmpty) return fbResults;
          }
        }
        return results;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch data';
        throw Exception('HTTP ${response.statusCode}: $errorMessage');
      }
    } catch (e) {
      print('Error fetching Enquriylist: $e');
      throw Exception('Error fetching Enquriylist: $e');
    }
  }

  Future<List<PropertyEnquiryListModel>> fetchPropertyvendorEnquiryList(
    String type,
  ) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final headers = {
        'Accept': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

      List<PropertyEnquiryListModel> parseResponseData(dynamic outerData) {
        List<PropertyEnquiryListModel> results = [];
        dynamic listToParse;
        if (outerData is Map && outerData.containsKey('data')) {
          listToParse = outerData['data'];
        } else if (outerData is List) {
          listToParse = outerData;
        }

        if (listToParse is List) {
          for (var item in listToParse) {
            try {
              final model = PropertyEnquiryListModel.fromJson(
                  Map<String, dynamic>.from(item));
              results.add(model);
            } catch (e) {
              print('Error parsing PropertyEnquiryListModel vendor item: $e');
            }
          }
        }
        return results;
      }

      final url = '${ConstsApi.enquriylistvendor}?type=$type';
      final response = await http.get(Uri.parse(url), headers: headers);

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        print('Full Vendor API Response: ${response.body}');
        final results = parseResponseData(jsonBody['data']);

        // Fallback for property vs properties
        if (results.isEmpty && (type == 'property' || type == 'properties')) {
          final altType = type == 'property' ? 'properties' : 'property';
          final fallbackUrl = '${ConstsApi.enquriylistvendor}?type=$altType';
          final fbRes = await http.get(Uri.parse(fallbackUrl), headers: headers);
          if (fbRes.statusCode == 200) {
            final fbJson = jsonDecode(fbRes.body);
            final fbResults = parseResponseData(fbJson['data']);
            if (fbResults.isNotEmpty) return fbResults;
          }
        }
        return results;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch data';
        throw Exception('HTTP ${response.statusCode}: $errorMessage');
      }
    } catch (e) {
      print('Error fetching Enquriylist: $e');
      throw Exception('Error fetching Enquriylist: $e');
    }
  }

  Future<List<ElectronicsEnquiryListUserModel>> fetchelectronicEnquiryList(
    String type,
  ) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final headers = {
        'Accept': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

      List<ElectronicsEnquiryListUserModel> parseResponseData(dynamic outerData) {
        List<ElectronicsEnquiryListUserModel> results = [];
        dynamic listToParse;
        if (outerData is Map && outerData.containsKey('data')) {
          listToParse = outerData['data'];
        } else if (outerData is List) {
          listToParse = outerData;
        }

        if (listToParse is List) {
          for (var item in listToParse) {
            try {
              final model = ElectronicsEnquiryListUserModel.fromJson(
                  Map<String, dynamic>.from(item));
              results.add(model);
            } catch (e) {
              print('Error parsing ElectronicsEnquiryListUserModel item: $e');
            }
          }
        }
        return results;
      }

      final url = '${ConstsApi.enquriylistuser}?type=$type';
      final response = await http.get(Uri.parse(url), headers: headers);

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        print('Full API Response: ${response.body}');
        final results = parseResponseData(jsonBody['data']);

        // Fallback for electronic vs electronics
        if (results.isEmpty && (type == 'electronic' || type == 'electronics')) {
          final altType = type == 'electronic' ? 'electronics' : 'electronic';
          final fallbackUrl = '${ConstsApi.enquriylistuser}?type=$altType';
          final fbRes = await http.get(Uri.parse(fallbackUrl), headers: headers);
          if (fbRes.statusCode == 200) {
            final fbJson = jsonDecode(fbRes.body);
            final fbResults = parseResponseData(fbJson['data']);
            if (fbResults.isNotEmpty) return fbResults;
          }
        }
        return results;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch data';
        throw Exception('HTTP ${response.statusCode}: $errorMessage');
      }
    } catch (e) {
      print('Error fetching Enquriylist: $e');
      throw Exception('Error fetching Enquriylist: $e');
    }
  }

  Future<List<ElectronicsEnquiryListUserModel>>
      fetchelectronicvendorEnquiryList(
    String type,
  ) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final headers = {
        'Accept': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

      List<ElectronicsEnquiryListUserModel> parseResponseData(dynamic outerData) {
        List<ElectronicsEnquiryListUserModel> results = [];
        dynamic listToParse;
        if (outerData is Map && outerData.containsKey('data')) {
          listToParse = outerData['data'];
        } else if (outerData is List) {
          listToParse = outerData;
        }

        if (listToParse is List) {
          for (var item in listToParse) {
            try {
              final model = ElectronicsEnquiryListUserModel.fromJson(
                  Map<String, dynamic>.from(item));
              results.add(model);
            } catch (e) {
              print('Error parsing ElectronicsEnquiryListUserModel vendor item: $e');
            }
          }
        }
        return results;
      }

      final url = '${ConstsApi.enquriylistvendor}?type=$type';
      final response = await http.get(Uri.parse(url), headers: headers);

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        print('Full API Response: ${response.body}');
        final results = parseResponseData(jsonBody['data']);

        // Fallback for electronic vs electronics
        if (results.isEmpty && (type == 'electronic' || type == 'electronics')) {
          final altType = type == 'electronic' ? 'electronics' : 'electronic';
          final fallbackUrl = '${ConstsApi.enquriylistvendor}?type=$altType';
          final fbRes = await http.get(Uri.parse(fallbackUrl), headers: headers);
          if (fbRes.statusCode == 200) {
            final fbJson = jsonDecode(fbRes.body);
            final fbResults = parseResponseData(fbJson['data']);
            if (fbResults.isNotEmpty) return fbResults;
          }
        }
        return results;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch data';
        throw Exception('HTTP ${response.statusCode}: $errorMessage');
      }
    } catch (e) {
      print('Error fetching Enquriylist: $e');
      throw Exception('Error fetching Enquriylist: $e');
    }
  }

  Future<List<CarEnquiryListUserModel>> fetchcarEnquiryList(
    String type,
  ) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final url = '${ConstsApi.enquriylistuser}?type=$type'; // ✅ Fixed here

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        // DEBUG: Print the full response to see what we're getting
        print('Full API Response: ${response.body}');

        final dynamic outerData = jsonBody['data'];

        // FIXED: Handle the nested structure correctly
        if (outerData is Map && outerData.containsKey('data')) {
          // This is a paginated response with nested structure
          final dynamic innerData = outerData['data'];

          if (innerData is List) {
            List<CarEnquiryListUserModel> results = [];

            print(
                'Processing ${innerData.length} items from nested data array');

            for (var item in innerData) {
              // DEBUG: Print each item to see the structure
              print('Processing item: $item');
              print('Enquirable data in item: ${item['enquirable']}');

              try {
                final model = CarEnquiryListUserModel.fromJson(
                    Map<String, dynamic>.from(item));

                // DEBUG: Check if enquirable is parsed correctly
                print(
                    'Model created - Enquirable is null: ${model.enquirable == null}');
                if (model.enquirable != null) {
                  print('Enquirable property name: ${model.enquirable!.title}');
                }

                results.add(model);
              } catch (e) {
                print('Error parsing item: $e');
                print('Item data: $item');
              }
            }

            return results;
          } else {
            throw Exception(
                'Inner data is not a list: ${innerData.runtimeType}');
          }
        } else if (outerData is List) {
          // Direct list response (no pagination)
          List<CarEnquiryListUserModel> results = [];

          for (var item in outerData) {
            try {
              final model = CarEnquiryListUserModel.fromJson(
                  Map<String, dynamic>.from(item));
              results.add(model);
            } catch (e) {
              print('Error parsing item: $e');
            }
          }

          return results;
        } else {
          throw Exception('Unexpected data format: ${outerData.runtimeType}');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch data';
        throw Exception('HTTP ${response.statusCode}: $errorMessage');
      }
    } catch (e) {
      print('Error fetching Enquriylist: $e');
      throw Exception('Error fetching Enquriylist: $e');
    }
  }

  Future<List<CarEnquiryListUserModel>> fetchcarvendorEnquiryList(
    String type,
  ) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final url = '${ConstsApi.enquriylistvendor}?type=$type'; // ✅ Fixed here

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        // DEBUG: Print the full response to see what we're getting
        print('Full API Response: ${response.body}');

        final dynamic outerData = jsonBody['data'];

        // FIXED: Handle the nested structure correctly
        if (outerData is Map && outerData.containsKey('data')) {
          // This is a paginated response with nested structure
          final dynamic innerData = outerData['data'];

          if (innerData is List) {
            List<CarEnquiryListUserModel> results = [];

            print(
                'Processing ${innerData.length} items from nested data array');

            for (var item in innerData) {
              // DEBUG: Print each item to see the structure
              print('Processing item: $item');
              print('Enquirable data in item: ${item['enquirable']}');

              try {
                final model = CarEnquiryListUserModel.fromJson(
                    Map<String, dynamic>.from(item));

                // DEBUG: Check if enquirable is parsed correctly
                print(
                    'Model created - Enquirable is null: ${model.enquirable == null}');
                if (model.enquirable != null) {
                  print('Enquirable property name: ${model.enquirable!.title}');
                }

                results.add(model);
              } catch (e) {
                print('Error parsing item: $e');
                print('Item data: $item');
              }
            }

            return results;
          } else {
            throw Exception(
                'Inner data is not a list: ${innerData.runtimeType}');
          }
        } else if (outerData is List) {
          // Direct list response (no pagination)
          List<CarEnquiryListUserModel> results = [];

          for (var item in outerData) {
            try {
              final model = CarEnquiryListUserModel.fromJson(
                  Map<String, dynamic>.from(item));
              results.add(model);
            } catch (e) {
              print('Error parsing item: $e');
            }
          }

          return results;
        } else {
          throw Exception('Unexpected data format: ${outerData.runtimeType}');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch data';
        throw Exception('HTTP ${response.statusCode}: $errorMessage');
      }
    } catch (e) {
      print('Error fetching Enquriylist: $e');
      throw Exception('Error fetching Enquriylist: $e');
    }
  }

  Future<List<BikeEnquryListModel>> fetchbikeEnquiryList(
    String type,
  ) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final url = '${ConstsApi.enquriylistuser}?type=$type'; // ✅ Fixed here

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        // DEBUG: Print the full response to see what we're getting
        print('Full API Response: ${response.body}');

        final dynamic outerData = jsonBody['data'];

        // FIXED: Handle the nested structure correctly
        if (outerData is Map && outerData.containsKey('data')) {
          // This is a paginated response with nested structure
          final dynamic innerData = outerData['data'];

          if (innerData is List) {
            List<BikeEnquryListModel> results = [];

            print(
                'Processing ${innerData.length} items from nested data array');

            for (var item in innerData) {
              // DEBUG: Print each item to see the structure
              print('Processing item: $item');
              print('Enquirable data in item: ${item['enquirable']}');

              try {
                final model = BikeEnquryListModel.fromJson(
                    Map<String, dynamic>.from(item));

                // DEBUG: Check if enquirable is parsed correctly
                print(
                    'Model created - Enquirable is null: ${model.enquirable == null}');
                if (model.enquirable != null) {
                  print('Enquirable property name: ${model.enquirable!.title}');
                }

                results.add(model);
              } catch (e) {
                print('Error parsing item: $e');
                print('Item data: $item');
              }
            }

            return results;
          } else {
            throw Exception(
                'Inner data is not a list: ${innerData.runtimeType}');
          }
        } else if (outerData is List) {
          // Direct list response (no pagination)
          List<BikeEnquryListModel> results = [];

          for (var item in outerData) {
            try {
              final model =
                  BikeEnquryListModel.fromJson(Map<String, dynamic>.from(item));
              results.add(model);
            } catch (e) {
              print('Error parsing item: $e');
            }
          }

          return results;
        } else {
          throw Exception('Unexpected data format: ${outerData.runtimeType}');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch data';
        throw Exception('HTTP ${response.statusCode}: $errorMessage');
      }
    } catch (e) {
      print('Error fetching Enquriylist: $e');
      throw Exception('Error fetching Enquriylist: $e');
    }
  }

  Future<List<BikeEnquryListModel>> fetchbikevendorEnquiryList(
    String type,
  ) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final url = '${ConstsApi.enquriylistvendor}?type=$type'; // ✅ Fixed here

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);

        // DEBUG: Print the full response to see what we're getting
        print('Full API Response: ${response.body}');

        final dynamic outerData = jsonBody['data'];

        // FIXED: Handle the nested structure correctly
        if (outerData is Map && outerData.containsKey('data')) {
          // This is a paginated response with nested structure
          final dynamic innerData = outerData['data'];

          if (innerData is List) {
            List<BikeEnquryListModel> results = [];

            print(
                'Processing ${innerData.length} items from nested data array');

            for (var item in innerData) {
              // DEBUG: Print each item to see the structure
              print('Processing item: $item');
              print('Enquirable data in item: ${item['enquirable']}');

              try {
                final model = BikeEnquryListModel.fromJson(
                    Map<String, dynamic>.from(item));

                // DEBUG: Check if enquirable is parsed correctly
                print(
                    'Model created - Enquirable is null: ${model.enquirable == null}');
                if (model.enquirable != null) {
                  print('Enquirable property name: ${model.enquirable!.title}');
                }

                results.add(model);
              } catch (e) {
                print('Error parsing item: $e');
                print('Item data: $item');
              }
            }

            return results;
          } else {
            throw Exception(
                'Inner data is not a list: ${innerData.runtimeType}');
          }
        } else if (outerData is List) {
          // Direct list response (no pagination)
          List<BikeEnquryListModel> results = [];

          for (var item in outerData) {
            try {
              final model =
                  BikeEnquryListModel.fromJson(Map<String, dynamic>.from(item));
              results.add(model);
            } catch (e) {
              print('Error parsing item: $e');
            }
          }

          return results;
        } else {
          throw Exception('Unexpected data format: ${outerData.runtimeType}');
        }
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch data';
        throw Exception('HTTP ${response.statusCode}: $errorMessage');
      }
    } catch (e) {
      print('Error fetching Enquriylist: $e');
      throw Exception('Error fetching Enquriylist: $e');
    }
  }

  Future<List<WishlistItem>> fetchWishlist(String type, int page) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');

      // API: https://www.mymediator.in/backend/api/wishlist?type=property&page=2
      final url = Uri.parse(ConstsApi.wislistproperty).replace(
        queryParameters: {
          'type': type,
          'page': page.toString(),
        },
      );

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        final wishlistModel = WishlistPropertyModel.fromJson(jsonBody);

        // Returns parsed list of WishlistItem (wishable can be Property/Electronic/Bike/Car)
        return wishlistModel.data.data;
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch wishlist';
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Wishlist fetch error: $e');
      throw Exception('Error fetching wishlist: $e');
    }
  }

  Future<PostDetailsProModel> fetchPostDetails(int page, int vendorId) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final url =
          '${ConstsApi.baseUrl}/properties/list/foruser?vendor_id=$vendorId&page=$page';

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        return PostDetailsProModel.fromJson(jsonBody);
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch data';
        throw Exception('HTTP ${response.statusCode}: $errorMessage');
      }
    } catch (e) {
      print('Error fetching PostDetails: $e');
      throw Exception('Error fetching PostDetails: $e');
    }
  }

  Future<ElectronicPostDetailsModel> fetchelectronicspostDetails(
      int page, int vendorId) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final url =
          '${ConstsApi.baseUrl}/gelectronics/foruser?vendor_id=$vendorId&page=$page';

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        return ElectronicPostDetailsModel.fromJson(jsonBody);
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch data';
        throw Exception('HTTP ${response.statusCode}: $errorMessage');
      }
    } catch (e) {
      print('Error fetching PostDetails: $e');
      throw Exception('Error fetching PostDetails: $e');
    }
  }

  Future<BikePostDetailsModel> fetchBikePostDetails(
      int page, int vendorId) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final url =
          '${ConstsApi.baseUrl}/gbike/list/foruser?vendor_id=$vendorId&page=$page';

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        return BikePostDetailsModel.fromJson(jsonBody);
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage =
            errorBody['message'] ?? 'Failed to fetch bike data';
        throw Exception('HTTP ${response.statusCode}: $errorMessage');
      }
    } catch (e) {
      print('Error fetching BikePostDetails: $e');
      throw Exception('Error fetching BikePostDetails: $e');
    }
  }

  Future<SubscribeResponse> subscribePlan(int planId) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');

      final url = ConstsApi.subscribe;

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'plan_id': planId,
        }),
      );

      final jsonBody = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (jsonBody['success'] == true) {
          return SubscribeResponse.fromJson(jsonBody); // ✅ FULL DATA RETURN
        } else {
          throw Exception(jsonBody['message'] ?? 'Subscription failed');
        }
      } else {
        throw Exception(jsonBody['message'] ?? 'Failed to subscribe');
      }
    } catch (e) {
      debugPrint('Error subscribing plan: $e');
      rethrow;
    }
  }

  Future<SubscribeResponse> verifyPayment({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');

      const url = ConstsApi.verifyPayment;

      final bodyData = {
        'razorpay_order_id': razorpayOrderId,
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_signature': razorpaySignature,
      };

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(bodyData),
      );

      final jsonBody = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (jsonBody['success'] == true) {
          return SubscribeResponse.fromJson(jsonBody);
        } else {
          throw Exception(jsonBody['message'] ?? 'Payment verification failed');
        }
      } else {
        throw Exception(jsonBody['message'] ?? 'Failed to verify payment');
      }
    } catch (e) {
      debugPrint('Error verifying payment: $e');
      rethrow;
    }
  }

  Future<CarPostDetailsModel> fetchCarPostDetails(
      int page, int vendorId) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final url =
          '${ConstsApi.baseUrl}/gcar/list/foruser?vendor_id=$vendorId&page=$page';

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        return CarPostDetailsModel.fromJson(jsonBody);
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? 'Failed to fetch car data';
        throw Exception('HTTP ${response.statusCode}: $errorMessage');
      }
    } catch (e) {
      print('Error fetching CarPostDetails: $e');
      throw Exception('Error fetching CarPostDetails: $e');
    }
  }

  Future<ProfileGetModel> fetchProfileData() async {
    try {
      final token = await secureStorage.read(key: 'auth_token');

      if (token == null || token.isEmpty) {
        return ProfileGetModel(
          id: 0,
          name: 'User',
          mobileNumber: '',
          email: '',
          address: '',
          imageUrl: '',
        );
      }

      const url = ConstsApi.proifleget;
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      final bodyStr = response.body.trim();
      final isHtml = bodyStr.startsWith('<!DOCTYPE') ||
          bodyStr.startsWith('<html') ||
          bodyStr.startsWith('<?xml');

      if (response.statusCode == 200 && !isHtml) {
        final jsonBody = jsonDecode(response.body);
        final profileData = (jsonBody is Map<String, dynamic> &&
                jsonBody.containsKey('data') &&
                jsonBody['data'] != null)
            ? jsonBody['data']
            : jsonBody;
        if (profileData is Map<String, dynamic>) {
          return ProfileGetModel.fromJson(profileData);
        }
      } else if (response.statusCode == 401) {
        print('Profile fetch: Token expired or unauthorized (401)');
        await secureStorage.delete(key: 'auth_token');
      } else {
        print('Profile fetch error status: ${response.statusCode}');
      }
    } catch (e) {
      print('Profile fetch error: $e');
    }

    // Safe fallback profile to prevent UI crashes and red error screens
    return ProfileGetModel(
      id: 0,
      name: 'User',
      mobileNumber: '',
      email: '',
      address: '',
      imageUrl: '',
    );
  }

  Future<Map<String, dynamic>> reportAd({
    required String reportableType,
    required int reportableId,
    required String reason,
    required String description,
  }) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final url = Uri.parse(ConstsApi.report);

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'reportable_type': reportableType,
          'reportable_id': reportableId,
          'reason': reason,
          'description': description,
        }),
      );

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return decoded;
      } else {
        final errorMessage = decoded['message'] ?? 'Failed to submit report';
        throw errorMessage;
      }
    } catch (e) {
      print('Report submission error: $e');
      throw 'Error submitting report: $e';
    }
  }

  Future<List<ChatConversation>> fetchChatConversations(int userId) async {
    try {
      if (userId == 0) return [];
      final token = await secureStorage.read(key: 'auth_token');
      final url = Uri.parse("${ConstsApi.baseUrl}/chat/conversations?in_user_id=$userId");

      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final bodyStr = response.body.trim();
        if (bodyStr.startsWith('<!DOCTYPE') || bodyStr.startsWith('<html')) return [];
        final decoded = jsonDecode(response.body);
        if (decoded['status'] == true && decoded['conversations'] is List) {
          return (decoded['conversations'] as List)
              .map((e) => ChatConversation.fromJson(e))
              .toList();
        }
      }
      return [];
    } catch (e) {
      print('Fetch conversations error: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> fetchChatMessages(int userId, int partnerId) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final url = Uri.parse("${ConstsApi.baseUrl}/chat/messages/$partnerId?in_user_id=$userId");

      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final bodyStr = response.body.trim();
        if (bodyStr.startsWith('<!DOCTYPE') || bodyStr.startsWith('<html')) {
          return {'partner': ChatPartner(id: partnerId, name: 'User'), 'messages': <ChatMessage>[]};
        }
        final decoded = jsonDecode(response.body);
        if (decoded['status'] == true) {
          final partner = ChatPartner.fromJson(decoded['partner'] ?? {});
          final messages = (decoded['messages'] as List? ?? [])
              .map((e) => ChatMessage.fromJson(e))
              .toList();
          return {
            'partner': partner,
            'messages': messages,
          };
        }
      }
      return {'partner': ChatPartner(id: partnerId, name: 'User'), 'messages': <ChatMessage>[]};
    } catch (e) {
      print('Fetch messages error: $e');
      return {'partner': ChatPartner(id: partnerId, name: 'User'), 'messages': <ChatMessage>[]};
    }
  }

  Future<bool> sendChatMessage({
    required int inUserId,
    required int outUserId,
    required String message,
  }) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');
      final url = Uri.parse(ConstsApi.chatSend);

      final response = await http.post(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'in_user_id': inUserId,
          'out_user_id': outUserId,
          'message': message,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);
        return decoded['status'] == true || decoded['success'] == true;
      }
      return false;
    } catch (e) {
      print('Send message error: $e');
      return false;
    }
  }
}

class PropertyServiceApi {
  static final _storage = FlutterSecureStorage();
  static const _timeout = Duration(seconds: 60); // Increased timeout
  static const _maxRetries = 3;

  static Future<PropertyServiceResponse?> fetchProperties(
    int page, {
    Map<String, String>? filters,
    String? latitude,
    String? longitude,
  }) async {
    for (int attempt = 0; attempt < _maxRetries; attempt++) {
      try {
        final token = await _storage.read(key: 'auth_token');
        final effectiveLat = (latitude != null &&
                latitude.isNotEmpty &&
                latitude != '0.0')
            ? latitude
            : '13.0827';
        final effectiveLng = (longitude != null &&
                longitude.isNotEmpty &&
                longitude != '0.0')
            ? longitude
            : '80.2707';

        final queryParams = {
          'type': 'property',
          'page': page.toString(),
          if (filters != null) ...filters,
          'latitude': effectiveLat,
          'longitude': effectiveLng,
        };

        final uri = Uri.parse(ConstsApi.propertyserivce).replace(
          queryParameters: queryParams,
        );

        // Create HTTP client with custom settings
        final client = http.Client();
        final headers = {
          'Accept': 'application/json',
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Connection': 'keep-alive',
        };

        try {
          final response = await client.get(
            uri,
            headers: headers,
          ).timeout(
            _timeout,
            onTimeout: () {
              throw TimeoutException('Request timeout', _timeout);
            },
          );

          if (response.statusCode == 200) {
            developer.log('Raw Property API response: ${response.body}',
                name: 'PropertyServiceApi');
            final jsonData = jsonDecode(response.body);
            developer.log("ListData Property: ${jsonData.toString()}",
                name: 'PropertyServiceApi');
            var parsed = PropertyServiceResponse.fromJson(jsonData);
            if (parsed.data.data.isEmpty &&
                (effectiveLat != '13.0827' || effectiveLng != '80.2707')) {
              final fallbackParams = {
                'type': 'property',
                'page': page.toString(),
                if (filters != null) ...filters,
                'latitude': '13.0827',
                'longitude': '80.2707',
              };
              final fallbackUri = Uri.parse(ConstsApi.propertyserivce).replace(
                queryParameters: fallbackParams,
              );
              final fallbackRes = await client.get(fallbackUri, headers: headers).timeout(_timeout);
              if (fallbackRes.statusCode == 200) {
                parsed = PropertyServiceResponse.fromJson(jsonDecode(fallbackRes.body));
              }
            }
            return parsed;
          } else if (response.statusCode == 401) {
            // Token expired, could trigger re-authentication here
            throw Exception('Authentication failed - ${response.statusCode}');
          } else {
            throw Exception(
                'Failed to load properties - ${response.statusCode}: ${response.body}');
          }
        } finally {
          client.close();
        }
      } on TimeoutException catch (e) {
        print('PropertyServiceApi Timeout (attempt ${attempt + 1}): $e');
        if (attempt == _maxRetries - 1) {
          throw TimeoutException(
              'Request timed out after $_maxRetries attempts', _timeout);
        }
        // Wait before retrying (exponential backoff)
        await Future.delayed(Duration(seconds: (attempt + 1) * 2));
      } on SocketException catch (e) {
        print('PropertyServiceApi Network Error: $e');
        throw SocketException('Network error: ${e.message}');
      } catch (e) {
        print('PropertyServiceApi Error (attempt ${attempt + 1}): $e');
        if (attempt == _maxRetries - 1) {
          rethrow;
        }
        // Wait before retrying for non-network errors
        await Future.delayed(Duration(seconds: 2));
      }
    }

    return null;
  }
}

class ElectronicsServiceApi {
  static final _storage = FlutterSecureStorage();
  static const _timeout = Duration(seconds: 60); // same as property & car
  static const _maxRetries = 3;

  static Future<ElectronicsServiceResponse?> fetchElectronics(
    int page, {
    Map<String, String>? filters,
    String? latitude,
    String? longitude,
  }) async {
    for (int attempt = 0; attempt < _maxRetries; attempt++) {
      try {
        final token = await _storage.read(key: 'auth_token');
        final effectiveLat = (latitude != null &&
                latitude.isNotEmpty &&
                latitude != '0.0')
            ? latitude
            : '13.0827';
        final effectiveLng = (longitude != null &&
                longitude.isNotEmpty &&
                longitude != '0.0')
            ? longitude
            : '80.2707';

        final queryParams = {
          'type': 'electronics',
          'page': page.toString(),
          if (filters != null) ...filters,
          'latitude': effectiveLat,
          'longitude': effectiveLng,
        };

        final uri = Uri.parse(ConstsApi.propertyserivce).replace(
          queryParameters: queryParams,
        );

        final client = http.Client();
        final headers = {
          'Accept': 'application/json',
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Connection': 'keep-alive',
        };

        try {
          final response = await client.get(
            uri,
            headers: headers,
          ).timeout(
            _timeout,
            onTimeout: () {
              throw TimeoutException('Request timeout', _timeout);
            },
          );

          if (response.statusCode == 200) {
            developer.log('Raw Electronics API response: ${response.body}',
                name: 'ElectronicsServiceApi');
            final jsonData = jsonDecode(response.body);
            developer.log("ListData Electronics: ${jsonData.toString()}",
                name: 'ElectronicsServiceApi');
            var parsed = ElectronicsServiceResponse.fromJson(jsonData);
            if (parsed.data.data.isEmpty &&
                (effectiveLat != '13.0827' || effectiveLng != '80.2707')) {
              final fallbackParams = {
                'type': 'electronics',
                'page': page.toString(),
                if (filters != null) ...filters,
                'latitude': '13.0827',
                'longitude': '80.2707',
              };
              final fallbackUri = Uri.parse(ConstsApi.propertyserivce).replace(
                queryParameters: fallbackParams,
              );
              final fallbackRes = await client.get(fallbackUri, headers: headers).timeout(_timeout);
              if (fallbackRes.statusCode == 200) {
                parsed = ElectronicsServiceResponse.fromJson(jsonDecode(fallbackRes.body));
              }
            }
            return parsed;
          } else if (response.statusCode == 401) {
            throw Exception('Authentication failed - ${response.statusCode}');
          } else {
            throw Exception(
              'Failed to load electronics - ${response.statusCode}: ${response.body}',
            );
          }
        } finally {
          client.close();
        }
      } on TimeoutException catch (e) {
        print('ElectronicsServiceApi Timeout (attempt ${attempt + 1}): $e');
        if (attempt == _maxRetries - 1) {
          throw TimeoutException(
              'Request timed out after $_maxRetries attempts', _timeout);
        }
        await Future.delayed(Duration(seconds: (attempt + 1) * 2));
      } on SocketException catch (e) {
        print('ElectronicsServiceApi Network Error: $e');
        throw SocketException('Network error: ${e.message}');
      } catch (e) {
        print('ElectronicsServiceApi Error (attempt ${attempt + 1}): $e');
        if (attempt == _maxRetries - 1) {
          rethrow;
        }
        await Future.delayed(Duration(seconds: 2));
      }
    }
    return null;
  }
}

class CarServiceApi {
  static final _storage = FlutterSecureStorage();
  static const _timeout =
      Duration(seconds: 60); // Increased timeout for stability
  static const _maxRetries = 3;

  static Future<CarServiceResponse?> fetchCars(
    int page, {
    Map<String, String>? filters,
    String? latitude,
    String? longitude,
  }) async {
    for (int attempt = 0; attempt < _maxRetries; attempt++) {
      try {
        final token = await _storage.read(key: 'auth_token');
        final effectiveLat = (latitude != null &&
                latitude.isNotEmpty &&
                latitude != '0.0')
            ? latitude
            : '13.0827';
        final effectiveLng = (longitude != null &&
                longitude.isNotEmpty &&
                longitude != '0.0')
            ? longitude
            : '80.2707';

        final queryParams = {
          'type': 'car',
          'page': page.toString(),
          if (filters != null) ...filters,
          'latitude': effectiveLat,
          'longitude': effectiveLng,
        };

        final uri = Uri.parse(ConstsApi.propertyserivce).replace(
          queryParameters: queryParams,
        );

        // Create HTTP client with custom settings
        final client = http.Client();
        final headers = {
          'Accept': 'application/json',
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Connection': 'keep-alive',
        };

        try {
          final response = await client.get(
            uri,
            headers: headers,
          ).timeout(
            _timeout,
            onTimeout: () {
              throw TimeoutException('Request timeout', _timeout);
            },
          );

          if (response.statusCode == 200) {
            developer.log('Raw Car API response: ${response.body}',
                name: 'CarServiceApi');
            final jsonData = jsonDecode(response.body);
            developer.log("ListData Car: ${jsonData.toString()}",
                name: 'CarServiceApi');
            var parsed = CarServiceResponse.fromJson(jsonData);
            if (parsed.data.data.isEmpty &&
                (effectiveLat != '13.0827' || effectiveLng != '80.2707')) {
              final fallbackParams = {
                'type': 'car',
                'page': page.toString(),
                if (filters != null) ...filters,
                'latitude': '13.0827',
                'longitude': '80.2707',
              };
              final fallbackUri = Uri.parse(ConstsApi.propertyserivce).replace(
                queryParameters: fallbackParams,
              );
              final fallbackRes = await client.get(fallbackUri, headers: headers).timeout(_timeout);
              if (fallbackRes.statusCode == 200) {
                parsed = CarServiceResponse.fromJson(jsonDecode(fallbackRes.body));
              }
            }
            return parsed;
          } else if (response.statusCode == 401) {
            throw Exception('Authentication failed - ${response.statusCode}');
          } else {
            throw Exception(
              'Failed to load cars - ${response.statusCode}: ${response.body}',
            );
          }
        } finally {
          client.close();
        }
      } on TimeoutException catch (e) {
        print('CarServiceApi Timeout (attempt ${attempt + 1}): $e');
        if (attempt == _maxRetries - 1) {
          throw TimeoutException(
              'Request timed out after $_maxRetries attempts', _timeout);
        }
        // Wait before retrying (exponential backoff)
        await Future.delayed(Duration(seconds: (attempt + 1) * 2));
      } on SocketException catch (e) {
        print('CarServiceApi Network Error: $e');
        throw SocketException('Network error: ${e.message}');
      } catch (e) {
        print('CarServiceApi Error (attempt ${attempt + 1}): $e');
        if (attempt == _maxRetries - 1) {
          rethrow;
        }
        // Wait before retrying for non-network errors
        await Future.delayed(Duration(seconds: 2));
      }
    }

    return null;
  }
}

class BikeServiceApi {
  static final _storage = FlutterSecureStorage();
  static const _timeout = Duration(seconds: 60); // same as others
  static const _maxRetries = 3;

  static Future<BikeServiceResponse?> fetchBikes(
    int page, {
    Map<String, String>? filters,
    String? latitude,
    String? longitude,
  }) async {
    for (int attempt = 0; attempt < _maxRetries; attempt++) {
      try {
        final token = await _storage.read(key: 'auth_token');
        final effectiveLat = (latitude != null &&
                latitude.isNotEmpty &&
                latitude != '0.0')
            ? latitude
            : '13.0827';
        final effectiveLng = (longitude != null &&
                longitude.isNotEmpty &&
                longitude != '0.0')
            ? longitude
            : '80.2707';

        final queryParams = {
          'type': 'bike',
          'page': page.toString(),
          if (filters != null) ...filters,
          'latitude': effectiveLat,
          'longitude': effectiveLng,
        };

        final uri = Uri.parse(ConstsApi.propertyserivce).replace(
          queryParameters: queryParams,
        );
        developer.log("url Bike : ${uri.toString()}", name: 'BikeServiceApi');
        final client = http.Client();
        final headers = {
          'Accept': 'application/json',
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Connection': 'keep-alive',
        };

        try {
          final response = await client.get(
            uri,
            headers: headers,
          ).timeout(
            _timeout,
            onTimeout: () {
              throw TimeoutException('Request timeout', _timeout);
            },
          );

          if (response.statusCode == 200) {
            developer.log('Raw Bike API response: ${response.body}',
                name: 'BikeServiceApi');
            final jsonData = jsonDecode(response.body);
            developer.log("ListData Bike: ${jsonData.toString()}",
                name: 'BikeServiceApi');
            var parsed = BikeServiceResponse.fromJson(jsonData);
            if (parsed.data.data.isEmpty &&
                (effectiveLat != '13.0827' || effectiveLng != '80.2707')) {
              final fallbackParams = {
                'type': 'bike',
                'page': page.toString(),
                if (filters != null) ...filters,
                'latitude': '13.0827',
                'longitude': '80.2707',
              };
              final fallbackUri = Uri.parse(ConstsApi.propertyserivce).replace(
                queryParameters: fallbackParams,
              );
              final fallbackRes = await client.get(fallbackUri, headers: headers).timeout(_timeout);
              if (fallbackRes.statusCode == 200) {
                parsed = BikeServiceResponse.fromJson(jsonDecode(fallbackRes.body));
              }
            }
            return parsed;
          } else if (response.statusCode == 401) {
            throw Exception('Authentication failed - ${response.statusCode}');
          } else {
            throw Exception(
              'Failed to load bikes - ${response.statusCode}: ${response.body}',
            );
          }
        } finally {
          client.close();
        }
      } on TimeoutException catch (e) {
        print('BikeServiceApi Timeout (attempt ${attempt + 1}): $e');
        if (attempt == _maxRetries - 1) {
          throw TimeoutException(
              'Request timed out after $_maxRetries attempts', _timeout);
        }
        await Future.delayed(Duration(seconds: (attempt + 1) * 2));
      } on SocketException catch (e) {
        print('BikeServiceApi Network Error: $e');
        throw SocketException('Network error: ${e.message}');
      } catch (e) {
        print('BikeServiceApi Error (attempt ${attempt + 1}): $e');
        if (attempt == _maxRetries - 1) {
          rethrow;
        }
        await Future.delayed(Duration(seconds: 2));
      }
    }
    return null;
  }
}
