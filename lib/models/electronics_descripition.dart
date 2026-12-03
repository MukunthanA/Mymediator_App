class ElectronicsDescriptionModel {
  final int id;
  final String uniqueCode;
  final double averageRating;
  final int totalRatings;
  final String title;
  final String formType;
  final String? brandName;
  final String? modelName;
  final String brand;
  final int brandId;
  final String model;
  final int modelId;
  final String subcategory;
  final int subcategoryId;
  final String vendorName;
  final double? latitude;
  final double? longitude;
  final String? year;
  final String? storage;
  final String? postDate;
  final String? postYear;
  final double price;
  final String description;
  final String features;
  final String specifications;
  final String status;
  final String state;
  final int stateId;
  final String district;
  final int districtId;
  final String? city;
  final int? cityId;
  final String address;
  final String mobileNumber;
  final int isPublished;
  final List<String> imageUrl;
  final List<String> videoUrl;
  final String? deletedAt;
  final String statusLabel;
  final int viewCount;
  final int vendorid;
  final bool? wishlist;
  // New fields
  final String? listedBy;
  final String? profileImage;
  final int? isApproved;

  ElectronicsDescriptionModel({
    required this.id,
    required this.uniqueCode,
    required this.averageRating,
    required this.totalRatings,
    required this.title,
    required this.formType,
    required this.year,
    this.storage,
    this.brandName,
    this.modelName,
    required this.brand,
    required this.brandId,
    required this.model,
    required this.modelId,
    required this.subcategory,
    required this.subcategoryId,
    required this.vendorName,
    this.latitude,
    this.longitude,
    this.postDate,
    this.postYear,
    required this.price,
    required this.description,
    required this.features,
    required this.specifications,
    required this.status,
    required this.state,
    required this.stateId,
    required this.district,
    required this.districtId,
    this.city,
    this.cityId,
    required this.address,
    required this.mobileNumber,
    required this.isPublished,
    required this.imageUrl,
    required this.videoUrl,
    this.deletedAt,
    required this.statusLabel,
    required this.viewCount,
    required this.vendorid,
    this.wishlist,
    // New fields
    this.listedBy,
    this.profileImage,
    this.isApproved,
  });

  factory ElectronicsDescriptionModel.fromJson(Map<String, dynamic> json) {
    return ElectronicsDescriptionModel(
      id: json['id'] ?? 0,
      uniqueCode: json['unique_code'] ?? '',
      averageRating:
          double.tryParse(json['average_rating']?.toString() ?? '') ?? 0.0,
      totalRatings: int.tryParse(json['total_ratings']?.toString() ?? '') ?? 0,
      title: json['title'] ?? '',
      formType: json['form_type'] ?? '',
      year: json['year']?.toString(),
      storage: json['storage']?.toString(),
      brandName: json['brand_name'],
      modelName: json['model_name'],
      brand: json['brand'] ?? '',
      brandId: json['brand_id'] ?? 0,
      model: json['model'] ?? '',
      modelId: json['model_id'] ?? 0,
      subcategory: json['subcategory'] ?? '',
      subcategoryId: json['subcategory_id'] ?? 0,
      vendorName: json['vendor_name'] ?? '',
      latitude: double.tryParse(json['latitude']?.toString() ?? ''),
      // Handle both 'longitude' and 'longtitude' (API typo)
      longitude: double.tryParse(json['longitude']?.toString() ?? '') ??
          double.tryParse(json['longtitude']?.toString() ?? ''),
      postDate: json['post_date'],
      postYear: json['post_year'],
      price: double.tryParse(
              json['price']?.toString().replaceAll(',', '') ?? '') ??
          0.0,
      description: json['description'] ?? '',
      features: json['features'] ?? '',
      specifications: json['specifications'] ?? '',
      status: json['status'] ?? '',
      state: json['state'] ?? '',
      stateId: json['state_id'] ?? 0,
      district: json['district'] ?? '',
      districtId: json['district_id'] ?? 0,
      city: json['city'],
      cityId: json['city_id'],
      address: json['address'] ?? '',
      mobileNumber: json['mobile_number'] ?? '',
      isPublished: json['is_published'] ?? 0,
      imageUrl: _parseStringOrList(json['image_url']),
      videoUrl: _parseStringOrList(json['video_url']),
      deletedAt: json['deleted_at'],
      statusLabel: json['status_label'] ?? '',
      viewCount: int.tryParse(json['view_count']?.toString() ?? '') ?? 0,
      vendorid: json['vendor_id'] ?? 0,
      wishlist: json['wishlist'] == 1 || json['wishlist'] == true,
      // New fields
      listedBy: json['listed_by'],
      profileImage: json['profile_image'],
      isApproved: json['is_approved'],
    );
  }

  static List<String> _parseStringOrList(dynamic data) {
    if (data is List) {
      return data.map((e) => e.toString()).toList();
    } else if (data is String && data.isNotEmpty) {
      return data.split(',').map((e) => e.trim()).toList();
    } else {
      return [];
    }
  }
}
