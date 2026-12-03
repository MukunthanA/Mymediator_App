class ElectronicsMostRecent {
  final bool success;
  final String message;
  final List<ElectronicsDatamost> data;

  ElectronicsMostRecent({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ElectronicsMostRecent.fromJson(Map<String, dynamic> json) {
    return ElectronicsMostRecent(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List)
          .map((item) => ElectronicsDatamost.fromJson(item))
          .toList(),
    );
  }
}

class ElectronicsDatamost {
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
  final String year;
  final String subcategory;
  final int subcategoryId;
  final num price;
  final String description;
  final String features;
  final String specifications;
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
  final double? latitude;
  final double? longitude;
  final String imageUrl;
  final String? videoUrl;
  final String statusLabel;
  final dynamic deletedAt;
  final int viewCount;

  ElectronicsDatamost({
    required this.id,
    required this.title,
    required this.formType,
    required this.uniqueCode,
    required this.actionSlug,
    this.brandName,
    this.modelName,
    required this.brand,
    required this.year,
    required this.brandId,
    required this.model,
    required this.modelId,
    required this.subcategory,
    required this.subcategoryId,
    required this.price,
    required this.description,
    required this.features,
    required this.specifications,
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
    this.videoUrl,
    required this.statusLabel,
    this.deletedAt,
    required this.viewCount,
  });

  factory ElectronicsDatamost.fromJson(Map<String, dynamic> json) {
    return ElectronicsDatamost(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      formType: json['form_type'] ?? '',
      uniqueCode: json['unique_code'] ?? '',
      actionSlug: json['action_slug'] ?? '',
      brandName: json['brand_name'],
      modelName: json['model_name'],
      year: json['year'] ?? '',
      brand: json['brand'] ?? '',
      brandId: json['brand_id'] ?? 0,
      model: json['model'] ?? '',
      modelId: json['model_id'] ?? 0,
      subcategory: json['subcategory'] ?? '',
      subcategoryId: json['subcategory_id'] ?? 0,
      price: num.tryParse(json['price'].toString()) ?? 0, // ✅ Fixed line

      description: json['description'] ?? '',
      features: json['features'] ?? '',
      specifications: json['specifications'] ?? '',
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
      latitude: json['latitude'] != null
          ? double.tryParse(json['latitude'].toString())
          : null,
      longitude: json['longitude'] != null
          ? double.tryParse(json['longitude'].toString())
          : null,
      imageUrl: json['image_url'] ?? '',
      videoUrl: json['video_url'],
      statusLabel: json['status_label'] ?? '',
      deletedAt: json['deleted_at'],
      viewCount: json['view_count'] ?? 0,
    );
  }
}
