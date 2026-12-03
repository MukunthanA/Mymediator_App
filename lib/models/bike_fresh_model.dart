import 'dart:convert';

import 'package:mymediator/providers/api_conts.dart';

class BikeFreshModel {
  final bool success;
  final String message;
  final List<BikeFreshData> data;

  BikeFreshModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory BikeFreshModel.fromJson(Map<String, dynamic> json) {
    dynamic dataJson = json['data'];
    List<BikeFreshData> items = [];

    if (dataJson is List) {
      items = dataJson.map((e) => BikeFreshData.fromJson(e)).toList();
    } else if (dataJson is Map<String, dynamic> && dataJson['data'] is List) {
      items = (dataJson['data'] as List)
          .map((e) => BikeFreshData.fromJson(e))
          .toList();
    }

    return BikeFreshModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: items,
    );
  }
}

class BikeFreshData {
  final int id;
  final String title;
  final String formType;
  final String uniqueCode;
  final String actionSlug;
  final String? brandName;
  final String? modelName;
  final String brand;
  final int brandId;
  final String model;
  final int modelId;
  final String subcategory;
  final int subcategoryId;
  final String engineCc;
  final String year;
  final int kilometers;
  final double price;
  final String description;
  final String status;
  final String state;
  final int stateId;
  final String district;
  final int districtId;
  final String city;
  final int cityId;
  final String address;
  final String mobileNumber;
  final int isPublished;
  final String? latitude;
  final String? longitude;
  final String imageUrl;
  final String videoUrl;
  final String statusLabel;
  final String? deletedAt;

  BikeFreshData({
    required this.id,
    required this.title,
    required this.formType,
    required this.uniqueCode,
    required this.actionSlug,
    this.brandName,
    this.modelName,
    required this.brand,
    required this.brandId,
    required this.model,
    required this.modelId,
    required this.subcategory,
    required this.subcategoryId,
    required this.engineCc,
    required this.year,
    required this.kilometers,
    required this.price,
    required this.description,
    required this.status,
    required this.state,
    required this.stateId,
    required this.district,
    required this.districtId,
    required this.city,
    required this.cityId,
    required this.address,
    required this.mobileNumber,
    required this.isPublished,
    this.latitude,
    this.longitude,
    required this.imageUrl,
    required this.videoUrl,
    required this.statusLabel,
    this.deletedAt,
  });

  factory BikeFreshData.fromJson(Map<String, dynamic> json) {
    String parseImageUrl(dynamic value) {
      if (value == null) return '';
      String path = '';
      if (value is List) {
        path = value.isNotEmpty ? value[0].toString() : '';
      } else if (value is String) {
        if (value.isEmpty) return '';
        // Handle JSON-encoded list string: "[\"url\"]"
        if (value.startsWith('[') && value.endsWith(']')) {
          try {
            final decoded = jsonDecode(value);
            if (decoded is List && decoded.isNotEmpty) {
              path = decoded[0].toString();
            } else {
              path = value;
            }
          } catch (_) {
            path = value;
          }
        } else if (value.contains(',')) {
          // Handle comma-separated string
          path = value.split(',').first.trim();
        } else {
          path = value;
        }
      } else {
        path = value.toString();
      }

      if (path.isEmpty) return '';
      if (path.startsWith('http')) return path;

      // Prepend base URL for relative paths
      if (path.startsWith('uploads/')) {
        return 'https://backend.mymediator.in/$path';
      }

      return '${ConstsApi.baseUrl}/$path';
    }

    return BikeFreshData(
      id: json['id'],
      title: json['title'] ?? '',
      formType: json['form_type'] ?? '',
      uniqueCode: json['unique_code'] ?? '',
      actionSlug: json['action_slug'] ?? '',
      brandName: json['brand_name'],
      modelName: json['model_name'],
      brand: json['brand'] ?? '',
      brandId: json['brand_id'] ?? 0,
      model: json['model'] ?? '',
      modelId: json['model_id'] ?? 0,
      subcategory: json['subcategory'] ?? '',
      subcategoryId: json['subcategory_id'] ?? 0,
      engineCc: json['engine_cc'] ?? '',
      year: json['year'] ?? '',
      kilometers: json['kilometers'] ?? 0,
      price:
          double.tryParse(json['price'].toString().replaceAll(',', '')) ?? 0.0,
      description: json['description'] ?? '',
      status: json['status'] ?? '',
      state: json['state'] ?? '',
      stateId: json['state_id'] ?? 0,
      district: json['district'] ?? '',
      districtId: json['district_id'] ?? 0,
      city: json['city'] ?? '',
      cityId: json['city_id'] ?? 0,
      address: json['address'] ?? '',
      mobileNumber: json['mobile_number'] ?? '',
      isPublished: json['is_published'] ?? 0,
      latitude: json['latitude'],
      longitude: json['longitude'],
      imageUrl: parseImageUrl(json['image_url'] ?? json['image']),
      videoUrl: parseImageUrl(json['video_url'] ?? json['video']),
      statusLabel: json['status_label'] ?? '',
      deletedAt: json['deleted_at'],
    );
  }
}
