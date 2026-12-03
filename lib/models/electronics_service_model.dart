class ElectronicsServiceResponse {
  final bool success;
  final String message;
  final ElectronicsServiceData data;

  ElectronicsServiceResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ElectronicsServiceResponse.fromJson(Map<String, dynamic> json) {
    return ElectronicsServiceResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: ElectronicsServiceData.fromJson(json['data'] ?? {}),
    );
  }
}

class ElectronicsServiceData {
  final int currentPage;
  final List<ElectronicsService> data;
  final int lastPage;
  final int total;

  ElectronicsServiceData({
    required this.currentPage,
    required this.data,
    required this.lastPage,
    required this.total,
  });

  factory ElectronicsServiceData.fromJson(Map<String, dynamic> json) {
    return ElectronicsServiceData(
      currentPage: json['current_page'] ?? 1,
      data: (json['data'] as List<dynamic>? ?? [])
          .map((e) => ElectronicsService.fromJson(e))
          .toList(),
      lastPage: json['last_page'] ?? 1,
      total: json['total'] ?? 0,
    );
  }
}

class ElectronicsService {
  final int id;
  final String? uniqueCode;
  final int averageRating;
  final int totalRatings;
  final String? title;
  final String? formType;
  final String? actionSlug;
  final String? brandName;
  final String? modelName;
  final String? brand;
  final int brandId;
  final String? model;
  final int modelId;
  final String? subcategory;
  final int subcategoryId;
  final String? vendorName;
  final int vendorId;
  final String? profileImage;
  final String? latitude;
  final String? longtitude;
  final String? longitude; // for redundancy
  final String? postDate;
  final String? postYear;
  final String? price;
  final String? description;
  final String? features;
  final String? specifications;
  final String? status;
  final String? state;
  final int stateId;
  final String? district;
  final int districtId;
  final String? city;
  final int? cityId;
  final String? address;
  final String? mobileNumber;
  final int isPublished;
  final String? imageUrl;
  final String? videoUrl;
  final dynamic deletedAt;
  final String? statusLabel;
  final int viewCount;

  ElectronicsService({
    required this.id,
    required this.uniqueCode,
    required this.averageRating,
    required this.totalRatings,
    required this.title,
    required this.formType,
    required this.actionSlug,
    required this.brandName,
    required this.modelName,
    required this.brand,
    required this.brandId,
    required this.model,
    required this.modelId,
    required this.subcategory,
    required this.subcategoryId,
    required this.vendorName,
    required this.vendorId,
    required this.profileImage,
    required this.latitude,
    required this.longtitude,
    required this.longitude,
    required this.postDate,
    required this.postYear,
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
    required this.imageUrl,
    required this.videoUrl,
    required this.deletedAt,
    required this.statusLabel,
    required this.viewCount,
  });

  factory ElectronicsService.fromJson(Map<String, dynamic> json) {
    return ElectronicsService(
      id: json['id'] ?? 0,
      uniqueCode: json['unique_code'],
      averageRating: json['average_rating'] ?? 0,
      totalRatings: json['total_ratings'] ?? 0,
      title: json['title'],
      formType: json['form_type'],
      actionSlug: json['action_slug'],
      brandName: json['brand_name'],
      modelName: json['model_name'],
      brand: json['brand'],
      brandId: json['brand_id'] ?? 0,
      model: json['model'],
      modelId: json['model_id'] ?? 0,
      subcategory: json['subcategory'],
      subcategoryId: json['subcategory_id'] ?? 0,
      vendorName: json['vendor_name'],
      vendorId: json['vendor_id'] ?? 0,
      profileImage: json['profile_image'],
      latitude: json['latitude'],
      longtitude: json['longtitude'],
      longitude: json['longitude'],
      postDate: json['post_date'],
      postYear: json['post_year'],
      price: json['price'],
      description: json['description'],
      features: json['features'],
      specifications: json['specifications'],
      status: json['status'],
      state: json['state'],
      stateId: json['state_id'] ?? 0,
      district: json['district'],
      districtId: json['district_id'] ?? 0,
      city: json['city'],
      cityId: json['city_id'],
      address: json['address'],
      mobileNumber: json['mobile_number'],
      isPublished: json['is_published'] ?? 0,
      imageUrl: json['image_url'],
      videoUrl: json['video_url'],
      deletedAt: json['deleted_at'],
      statusLabel: json['status_label'],
      viewCount: json['view_count'] ?? 0,
    );
  }
}
