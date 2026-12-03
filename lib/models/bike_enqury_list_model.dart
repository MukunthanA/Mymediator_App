class BikeEnquryListModel {
  final int id;
  final String enquirableType;
  final int enquirableId;
  final String name;
  final String mobileNumber;
  final String whatsappNumber;
  final String email;
  final String message;
  final int? userId; // Made nullable
  final DateTime createdAt;
  final DateTime updatedAt;
  final BikeEnquirable enquirable;

  BikeEnquryListModel({
    required this.id,
    required this.enquirableType,
    required this.enquirableId,
    required this.name,
    required this.mobileNumber,
    required this.whatsappNumber,
    required this.email,
    required this.message,
    this.userId, // Made nullable
    required this.createdAt,
    required this.updatedAt,
    required this.enquirable,
  });

  factory BikeEnquryListModel.fromJson(Map<String, dynamic> json) {
    return BikeEnquryListModel(
      id: json['id'] as int? ?? 0, // Provide default value if null
      enquirableType: json['enquirable_type'] as String? ?? '',
      enquirableId: json['enquirable_id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      mobileNumber: json['mobile_number'] as String? ?? '',
      whatsappNumber: json['whatsapp_number'] as String? ?? '',
      email: json['email'] as String? ?? '',
      message: json['message'] as String? ?? '',
      userId: json['user_id'] as int?, // Now nullable
      createdAt: DateTime.parse(
          json['created_at'] as String? ?? DateTime.now().toString()),
      updatedAt: DateTime.parse(
          json['updated_at'] as String? ?? DateTime.now().toString()),
      enquirable: BikeEnquirable.fromJson(
          json['enquirable'] as Map<String, dynamic>? ?? {}),
    );
  }
}

class BikeEnquirable {
  final int id;
  final int? userId;
  final String title;
  final String engineCc;
  final int? viewCount;
  final String year;
  final String uniqueCode;
  final String slug;
  final String actionslug;
  final int? kilometers;
  final int? brandId;
  final int? subcategoryId;
  final int? modelId;
  final String? brandName;
  final String? modelName;
  final String price;
  final String description;
  final String status;
  final int? isPublished;
  final double? latitude;
  final double? longitude;
  final String? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? stateId;
  final int? districtId;
  final int? cityId;
  final String address;
  final String mobileNumber;
  final String? imageUrl; // ✅ New field added

  BikeEnquirable({
    required this.id,
    this.userId,
    required this.title,
    required this.engineCc,
    this.viewCount,
    required this.year,
    required this.uniqueCode,
    required this.slug,
    required this.actionslug,
    this.kilometers,
    this.brandId,
    this.subcategoryId,
    this.modelId,
    this.brandName,
    this.modelName,
    required this.price,
    required this.description,
    required this.status,
    this.isPublished,
    this.latitude,
    this.longitude,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
    this.stateId,
    this.districtId,
    this.cityId,
    required this.address,
    required this.mobileNumber,
    this.imageUrl, // ✅ Constructor update
  });

  factory BikeEnquirable.fromJson(Map<String, dynamic>? json) {
    json ??= {}; // Handle null JSON

    return BikeEnquirable(
      id: json['id'] as int? ?? 0,
      userId: json['user_id'] as int?,
      title: json['title'] as String? ?? '',
      engineCc: json['engine_cc'] as String? ?? '',
      viewCount: json['view_count'] as int?,
      year: json['year'] as String? ?? '',
      uniqueCode: json['unique_code'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      actionslug: json['action_slug'] as String? ?? '',
      kilometers: json['kilometers'] as int?,
      brandId: json['brand_id'] as int?,
      subcategoryId: json['subcategory_id'] as int?,
      modelId: json['model_id'] as int?,
      brandName: json['brand_name'] as String?,
      modelName: json['model_name'] as String?,
      price: json['price'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: json['status'] as String? ?? '',
      isPublished: json['is_published'] as int?,
      latitude: json['latitude'] != null
          ? double.tryParse(json['latitude'].toString())
          : null,
      longitude: json['longitude'] != null
          ? double.tryParse(json['longitude'].toString())
          : null,
      deletedAt: json['deleted_at'] as String?,
      createdAt: DateTime.parse(
          json['created_at'] as String? ?? DateTime.now().toString()),
      updatedAt: DateTime.parse(
          json['updated_at'] as String? ?? DateTime.now().toString()),
      stateId: json['state_id'] as int?,
      districtId: json['district_id'] as int?,
      cityId: json['city_id'] as int?,
      address: json['address'] as String? ?? '',
      mobileNumber: json['mobile_number'] as String? ?? '',
      imageUrl: json['image_url'] as String?, // ✅ Parse image
    );
  }
}
