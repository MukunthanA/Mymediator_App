import 'dart:convert';
import 'package:mymediator/providers/api_conts.dart';

class BikeMostModel {
  final bool success;
  final String message;
  final List<BikeMostData> data;

  BikeMostModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory BikeMostModel.fromJson(Map<String, dynamic> json) {
    dynamic dataJson = json['data'];
    List<BikeMostData> items = [];

    if (dataJson is List) {
      items = dataJson.map((e) => BikeMostData.fromJson(e)).toList();
    } else if (dataJson is Map<String, dynamic> && dataJson['data'] is List) {
      items = (dataJson['data'] as List)
          .map((e) => BikeMostData.fromJson(e))
          .toList();
    }

    return BikeMostModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: items,
    );
  }
}

class BikeMostData {
  final int id;
  final String title;
  final String formType;
  final String uniqueCode;
  final String? actionSlug;
  final String postDate;
  final String postYear;
  final String? brand; // string not object
  final int brandId;
  final String? model; // string not object
  final int modelId;
  final String? subcategory; // string not object
  final int subcategoryId;
  final String engineCc;
  final String year;
  final int kilometers;
  final num price;
  final String numberOfOwner;
  final String description;
  final String status;
  final String? state; // string not object
  final int stateId;
  final String? district; // string not object
  final int districtId;
  final String? city; // string not object
  final int? cityId;
  final String address;
  final String mobileNumber;
  final int isPublished;
  final double? latitude;
  final double? longitude;
  final String imageUrl;
  final String videoUrl;
  final String statusLabel;
  final String? deletedAt;

  BikeMostData({
    required this.id,
    required this.title,
    required this.formType,
    required this.uniqueCode,
    this.actionSlug,
    required this.postDate,
    required this.postYear,
    this.brand,
    required this.brandId,
    this.model,
    required this.modelId,
    this.subcategory,
    required this.subcategoryId,
    required this.engineCc,
    required this.year,
    required this.kilometers,
    required this.price,
    required this.numberOfOwner,
    required this.description,
    required this.status,
    this.state,
    required this.stateId,
    this.district,
    required this.districtId,
    this.city,
    this.cityId,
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

  factory BikeMostData.fromJson(Map<String, dynamic> json) {
    String? parseStringField(dynamic value) {
      if (value == null) return null;
      if (value is String) return value;
      if (value is Map<String, dynamic>) {
        return (value['name'] ?? value['title'] ?? value['label'])?.toString();
      }
      return value.toString();
    }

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
      // Note: We use the domain root if the path starts with uploads/
      if (path.startsWith('uploads/')) {
        return 'https://backend.mymediator.in/$path';
      }

      // Fallback to prepending baseUrl if explicitly requested by user logic
      return '${ConstsApi.baseUrl}/$path';
    }

    return BikeMostData(
      id: json['id'] ?? 0,
      title: parseStringField(json['title']) ?? '',
      formType: parseStringField(json['form_type']) ?? '',
      uniqueCode: parseStringField(json['unique_code']) ?? '',
      actionSlug: parseStringField(json['action_slug'] ?? json['slug']),
      postDate: parseStringField(json['post_date']) ?? '',
      postYear: parseStringField(json['post_year']) ?? '',
      brand: parseStringField(json['brand']),
      brandId: json['brand_id'] ?? 0,
      model: parseStringField(json['model']),
      modelId: json['model_id'] ?? 0,
      subcategory: parseStringField(json['subcategory']),
      subcategoryId: json['subcategory_id'] ?? 0,
      engineCc: json['engine_cc'] ?? '',
      year: json['year'] ?? '',
      kilometers: json['kilometers'] ?? 0,
      price: num.tryParse(json['price'].toString().replaceAll(',', '')) ?? 0,
      numberOfOwner: parseStringField(json['number_of_owner']) ?? '',
      description: parseStringField(json['description']) ?? '',
      status: parseStringField(json['status']) ?? '',
      state: parseStringField(json['state']),
      stateId: json['state_id'] ?? 0,
      district: parseStringField(json['district']),
      districtId: json['district_id'] ?? 0,
      city: parseStringField(json['city']),
      cityId: json['city_id'],
      address: parseStringField(json['address']) ?? '',
      mobileNumber: parseStringField(json['mobile_number']) ?? '',
      isPublished: json['is_published'] ?? 0,
      latitude: json['latitude'] != null
          ? double.tryParse(json['latitude'].toString())
          : null,
      longitude: json['longitude'] != null
          ? double.tryParse(json['longitude'].toString())
          : null,
      imageUrl: parseImageUrl(json['image_url'] ?? json['image']),
      videoUrl: parseImageUrl(json['video_url'] ?? json['video']),
      statusLabel: json['status_label'] ?? '',
      deletedAt: json['deleted_at'],
    );
  }
}
