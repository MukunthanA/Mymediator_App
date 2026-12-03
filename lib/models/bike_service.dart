class BikeServiceResponse {
  final bool success;
  final String message;
  final BikeServiceData data;

  BikeServiceResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory BikeServiceResponse.fromJson(Map<String, dynamic> json) {
    return BikeServiceResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: BikeServiceData.fromJson(json['data'] ?? {}),
    );
  }
}

class BikeServiceData {
  final int currentPage;
  final List<BikeService> data;
  final int lastPage;
  final int total;

  BikeServiceData({
    required this.currentPage,
    required this.data,
    required this.lastPage,
    required this.total,
  });

  factory BikeServiceData.fromJson(Map<String, dynamic> json) {
    return BikeServiceData(
      currentPage: (json['current_page'] as num?)?.toInt() ?? 1,
      data: (json['data'] as List<dynamic>? ?? [])
          .map((e) => BikeService.fromJson(e))
          .toList(),
      lastPage: (json['last_page'] as num?)?.toInt() ?? 1,
      total: (json['total'] as num?)?.toInt() ?? 0,
    );
  }
}

class BikeService {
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
  final String? longitude;
  final String? postDate;
  final String? postYear;
  final String? year;
  final String? engineCc;
  final int kilometers;
  final String? price;
  final String? description;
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

  BikeService({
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
    this.year,
    required this.engineCc,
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
    required this.imageUrl,
    required this.videoUrl,
    required this.deletedAt,
    required this.statusLabel,
    required this.viewCount,
  });

  factory BikeService.fromJson(Map<String, dynamic> json) {
    return BikeService(
      id: (json['id'] as num?)?.toInt() ?? 0,
      uniqueCode: json['unique_code'],
      averageRating: (json['average_rating'] as num?)?.toInt() ?? 0,
      totalRatings: (json['total_ratings'] as num?)?.toInt() ?? 0,
      title: json['title'],
      formType: json['form_type'],
      actionSlug: json['action_slug'],
      brandName: json['brand_name'],
      modelName: json['model_name'],
      brand: json['brand'],
      brandId: (json['brand_id'] as num?)?.toInt() ?? 0,
      model: json['model'],
      modelId: (json['model_id'] as num?)?.toInt() ?? 0,
      subcategory: json['subcategory'],
      subcategoryId: (json['subcategory_id'] as num?)?.toInt() ?? 0,
      vendorName: json['vendor_name'],
      vendorId: (json['vendor_id'] as num?)?.toInt() ?? 0,
      profileImage: json['profile_image'],
      latitude: json['latitude'],
      longtitude: json['longtitude'],
      longitude: json['longitude'],
      postDate: json['post_date'],
      postYear: json['post_year'],
      year: json['year']?.toString(),
      engineCc: json['engine_cc'],
      kilometers: (json['kilometers'] as num?)?.toInt() ?? 0,
      price: json['price'],
      description: json['description'],
      status: json['status'],
      state: json['state'],
      stateId: (json['state_id'] as num?)?.toInt() ?? 0,
      district: json['district'],
      districtId: (json['district_id'] as num?)?.toInt() ?? 0,
      city: json['city'],
      cityId: (json['city_id'] as num?)?.toInt(),
      address: json['address'],
      mobileNumber: json['mobile_number'],
      isPublished: (json['is_published'] as num?)?.toInt() ?? 0,
      imageUrl: json['image_url'],
      videoUrl: json['video_url'],
      deletedAt: json['deleted_at'],
      statusLabel: json['status_label'],
      viewCount: (json['view_count'] as num?)?.toInt() ?? 0,
    );
  }
}
