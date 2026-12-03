import 'package:flutter/cupertino.dart';

class CarEnquiryListUserModel {
  final int id;
  final String enquirableType;
  final int enquirableId;
  final String name;
  final String mobileNumber;
  final String whatsappNumber;
  final String email;
  final String message;
  final int userId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final CarEnquirable? enquirable;

  CarEnquiryListUserModel({
    required this.id,
    required this.enquirableType,
    required this.enquirableId,
    required this.name,
    required this.mobileNumber,
    required this.whatsappNumber,
    required this.email,
    required this.message,
    required this.userId,
    required this.createdAt,
    required this.updatedAt,
    this.enquirable,
  });

  factory CarEnquiryListUserModel.fromJson(Map<String, dynamic> json) {
    // Parse enquirable only if it exists and is a Map
    final enquirableData = json['enquirable'];
    CarEnquirable? parsedEnquirable;

    if (enquirableData != null && enquirableData is Map<String, dynamic>) {
      try {
        parsedEnquirable = CarEnquirable.fromJson(enquirableData);
      } catch (e) {
        debugPrint('Error parsing enquirable: $e');
      }
    }

    return CarEnquiryListUserModel(
      id: json['id'] as int? ?? 0,
      enquirableType: json['enquirable_type'] as String? ?? '',
      enquirableId: json['enquirable_id'] as int? ?? 0,
      name: json['name'] as String? ?? 'No Name',
      mobileNumber: json['mobile_number'] as String? ?? '',
      whatsappNumber: json['whatsapp_number'] as String? ?? '',
      email: json['email'] as String? ?? '',
      message: json['message'] as String? ?? '',
      userId: json['user_id'] as int? ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      enquirable: parsedEnquirable,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'enquirable_type': enquirableType,
        'enquirable_id': enquirableId,
        'name': name,
        'mobile_number': mobileNumber,
        'whatsapp_number': whatsappNumber,
        'email': email,
        'message': message,
        'user_id': userId,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'enquirable': enquirable?.toJson(),
      };
}

class CarEnquirable {
  final int id;
  final int userId;
  final String title;
  final String year;
  final int viewCount;
  final String uniqueCode;
  final String slug;
  final String actionslug;
  final String? brandName;
  final String? modelName;
  final int kilometers;
  final int brandId;
  final int subcategoryId;
  final int modelId;
  final int fuelTypeId;
  final int transmissionId;
  final int numberOfOwnerId;
  final String price;
  final String description;
  final String status;
  final int isPublished;
  final double? latitude;
  final double? longitude;
  final String? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int stateId;
  final int districtId;
  final int cityId;
  final String address;
  final String mobileNumber;
  final String? imageUrl; // ✅ Added image field

  CarEnquirable({
    required this.id,
    required this.userId,
    required this.title,
    required this.year,
    required this.viewCount,
    required this.uniqueCode,
    required this.slug,
    required this.actionslug,
    this.brandName,
    this.modelName,
    required this.kilometers,
    required this.brandId,
    required this.subcategoryId,
    required this.modelId,
    required this.fuelTypeId,
    required this.transmissionId,
    required this.numberOfOwnerId,
    required this.price,
    required this.description,
    required this.status,
    required this.isPublished,
    this.latitude,
    this.longitude,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
    required this.stateId,
    required this.districtId,
    required this.cityId,
    required this.address,
    required this.mobileNumber,
    this.imageUrl, // ✅ Constructor update
  });

  factory CarEnquirable.fromJson(Map<String, dynamic> json) {
    return CarEnquirable(
      id: json['id'] as int? ?? 0,
      userId: json['user_id'] as int? ?? 0,
      title: json['title'] as String? ?? 'No Title',
      year: json['year'] as String? ?? 'N/A',
      viewCount: json['view_count'] as int? ?? 0,
      uniqueCode: json['unique_code'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      brandName: json['brand_name'] as String?,
      modelName: json['model_name'] as String?,
      actionslug: json['action_slug'] as String? ?? '',

      kilometers: json['kilometers'] as int? ?? 0,
      brandId: json['brand_id'] as int? ?? 0,
      subcategoryId: json['subcategory_id'] as int? ?? 0,
      modelId: json['model_id'] as int? ?? 0,
      fuelTypeId: json['fuel_type_id'] as int? ?? 0,
      transmissionId: json['transmission_id'] as int? ?? 0,
      numberOfOwnerId: json['number_of_owner_id'] as int? ?? 0,
      price: json['price'] as String? ?? '0',
      description: json['description'] as String? ?? '',
      status: json['status'] as String? ?? 'active',
      isPublished: json['is_published'] as int? ?? 0,
      latitude: json['latitude'] != null
          ? double.tryParse(json['latitude'].toString())
          : null,
      longitude: json['longitude'] != null
          ? double.tryParse(json['longitude'].toString())
          : null,
      deletedAt: json['deleted_at'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      stateId: json['state_id'] as int? ?? 0,
      districtId: json['district_id'] as int? ?? 0,
      cityId: json['city_id'] as int? ?? 0,
      address: json['address'] as String? ?? 'Address not available',
      mobileNumber: json['mobile_number'] as String? ?? '',
      imageUrl: json['image_url'] as String?, // ✅ Parse image
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'title': title,
        'year': year,
        'view_count': viewCount,
        'unique_code': uniqueCode,
        'slug': slug,
        'brand_name': brandName,
        'model_name': modelName,
        'kilometers': kilometers,
        'brand_id': brandId,
        'subcategory_id': subcategoryId,
        'model_id': modelId,
        'fuel_type_id': fuelTypeId,
        'transmission_id': transmissionId,
        'number_of_owner_id': numberOfOwnerId,
        'price': price,
        'description': description,
        'status': status,
        'is_published': isPublished,
        'latitude': latitude,
        'longitude': longitude,
        'deleted_at': deletedAt,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'state_id': stateId,
        'district_id': districtId,
        'city_id': cityId,
        'address': address,
        'mobile_number': mobileNumber,
        'image_url': imageUrl, // ✅ include in toJson
      };
}
