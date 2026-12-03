class ElectronicsEnquiryListUserModel {
  final int? id;
  final String? enquirableType;
  final int? enquirableId;
  final String? name;
  final String? mobileNumber;
  final String? whatsappNumber;
  final String? email;
  final String? message;
  final int? userId;
  final String? createdAt;
  final String? updatedAt;
  final ElectronicsItemModel? enquirable;

  ElectronicsEnquiryListUserModel({
    this.id,
    this.enquirableType,
    this.enquirableId,
    this.name,
    this.mobileNumber,
    this.whatsappNumber,
    this.email,
    this.message,
    this.userId,
    this.createdAt,
    this.updatedAt,
    this.enquirable,
  });

  factory ElectronicsEnquiryListUserModel.fromJson(Map<String, dynamic> json) {
    return ElectronicsEnquiryListUserModel(
      id: toInt(json['id']),
      enquirableType: _parseNullableString(json['enquirable_type']),
      enquirableId: toInt(json['enquirable_id']),
      name: _parseNullableString(json['name']),
      mobileNumber: _parseNullableString(json['mobile_number']),
      whatsappNumber: _parseNullableString(json['whatsapp_number']),
      email: _parseNullableString(json['email']),
      message: _parseNullableString(json['message']),
      userId: toInt(json['user_id']),
      createdAt: _parseNullableString(json['created_at']),
      updatedAt: _parseNullableString(json['updated_at']),
      enquirable: json['enquirable'] != null && json['enquirable'] is Map
          ? ElectronicsItemModel.fromJson(
              Map<String, dynamic>.from(json['enquirable']))
          : null,
    );
  }
}

class ElectronicsItemModel {
  final int? id;
  final int? userId;
  final String? title;
  final int? brandId;
  final int? subcategoryId;
  final int? modelId;
  final String? brandName;
  final int? viewCount;
  final String? uniqueCode;
  final String? slug;
  final String? actionslug;
  final int? year;
  final String? modelName;
  final String? price;
  final String? description;
  final String? features;
  final String? specifications;
  final String? status;
  final int? isPublished;
  // final double? latitude;
  // final double? longitude;
  final String? deletedAt;
  final String? createdAt;
  final String? updatedAt;
  final int? stateId;
  final int? districtId;
  final int? cityId;
  final String? address;
  final String? mobileNumber;
  final String? imageUrl; // ✅ added image field

  ElectronicsItemModel({
    this.id,
    this.userId,
    this.title,
    this.brandId,
    this.subcategoryId,
    this.modelId,
    this.brandName,
    this.viewCount,
    this.uniqueCode,
    this.slug,
    this.year,
    this.actionslug,
    this.modelName,
    this.price,
    this.description,
    this.features,
    this.specifications,
    this.status,
    this.isPublished,
    // this.latitude,
    // this.longitude,
    this.deletedAt,
    this.createdAt,
    this.updatedAt,
    this.stateId,
    this.districtId,
    this.cityId,
    this.address,
    this.mobileNumber,
    this.imageUrl, // ✅ include in constructor
  });

  factory ElectronicsItemModel.fromJson(Map<String, dynamic> json) {
    return ElectronicsItemModel(
      id: toInt(json['id']),
      userId: toInt(json['user_id']),
      title: _parseNullableString(json['title'] ?? json['name']),
      brandId: toInt(json['brand_id']),
      subcategoryId: toInt(json['subcategory_id']),
      modelId: toInt(json['model_id']),
      brandName: _parseNullableString(json['brand_name']),
      viewCount: toInt(json['view_count']),
      uniqueCode: _parseNullableString(json['unique_code']),
      slug: _parseNullableString(json['slug']),
      actionslug: _parseNullableString(json['action_slug'] ?? json['actionslug']),
      year: toInt(json['year']),
      modelName: _parseNullableString(json['model_name']),
      price: _parseNullableString(json['price'] ?? json['amount']),
      description: _parseNullableString(json['description']),
      features: _parseNullableString(json['features']),
      specifications: _parseNullableString(json['specifications']),
      status: _parseNullableString(json['status']),
      isPublished: toInt(json['is_published']),
      deletedAt: _parseNullableString(json['deleted_at']),
      createdAt: _parseNullableString(json['created_at']),
      updatedAt: _parseNullableString(json['updated_at']),
      stateId: toInt(json['state_id']),
      districtId: toInt(json['district_id']),
      cityId: toInt(json['city_id']),
      address: _parseNullableString(json['address']),
      mobileNumber: _parseNullableString(json['mobile_number']),
      imageUrl: _parseNullableString(json['image_url'] ?? (json['images'] is List && (json['images'] as List).isNotEmpty ? json['images'][0] : null)),
    );
  }
}

int? toInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is String) return int.tryParse(value);
  return null;
}

String? _parseNullableString(dynamic value) {
  if (value == null) return null;
  return value.toString();
}
