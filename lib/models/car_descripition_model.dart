class CarDescriptionModel {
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
  final int vendorid;
  final double? latitude;
  final double? longitude;
  final String? postDate;
  final String? postYear;
  final String year;
  final int kilometers;
  final String fuelType;
  final int fuelTypeId;
  final String transmission;
  final int transmissionId;
  final String numberOfOwner;
  final int numberOfOwnerId;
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
  final List<String> imageUrl;
  final List<String> videoUrl;
  final String? deletedAt;
  final String statusLabel;
  final int viewCount;
  final bool wishlist; // ✅ New field
  final String? profileImage;

  CarDescriptionModel({
    required this.id,
    required this.uniqueCode,
    required this.averageRating,
    required this.totalRatings,
    required this.title,
    required this.formType,
    required this.vendorid,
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
    required this.year,
    required this.kilometers,
    required this.fuelType,
    required this.fuelTypeId,
    required this.transmission,
    required this.transmissionId,
    required this.numberOfOwner,
    required this.numberOfOwnerId,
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
    this.deletedAt,
    required this.statusLabel,
    required this.viewCount,
    required this.wishlist, // ✅ Constructor updated
    this.profileImage,
  });

  factory CarDescriptionModel.fromJson(Map<String, dynamic> json) {
    return CarDescriptionModel(
      id: json['id'] ?? 0,
      uniqueCode: json['unique_code'] ?? '',
      averageRating:
          double.tryParse(json['average_rating']?.toString() ?? '') ?? 0.0,
      totalRatings: int.tryParse(json['total_ratings']?.toString() ?? '') ?? 0,
      title: json['title'] ?? '',
      formType: json['form_type'] ?? '',
      brandName: json['brand_name'],
      modelName: json['model_name'],
      vendorid: json['vendor_id'] ?? 0,
      brand: json['brand'] ?? '',
      brandId: json['brand_id'] ?? 0,
      model: json['model'] ?? '',
      modelId: json['model_id'] ?? 0,
      subcategory: json['subcategory'] ?? '',
      subcategoryId: json['subcategory_id'] ?? 0,
      vendorName: json['vendor_name'] ?? '',
      latitude: double.tryParse(json['latitude']?.toString() ?? ''),
      longitude: double.tryParse(json['longitude']?.toString() ?? ''),
      postDate: json['post_date'],
      postYear: json['post_year'],
      year: json['year'] ?? '',
      kilometers: int.tryParse(
              json['kilometers']?.toString().replaceAll(',', '') ?? '') ??
          0,
      fuelType: json['fuel_type'] ?? '',
      fuelTypeId: json['fuel_type_id'] ?? 0,
      transmission: json['transmission'] ?? '',
      transmissionId: json['transmission_id'] ?? 0,
      numberOfOwner: json['number_of_owner'] ?? '',
      numberOfOwnerId: json['number_of_owner_id'] ?? 0,
      price: double.tryParse(
              json['price']?.toString().replaceAll(',', '') ?? '') ??
          0.0,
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
      imageUrl: _parseStringOrList(json['image_url']),
      videoUrl: _parseStringOrList(json['video_url']),
      deletedAt: json['deleted_at'],
      statusLabel: json['status_label'] ?? '',
      viewCount: int.tryParse(json['view_count']?.toString() ?? '') ?? 0,
      wishlist:
          json['wishlist'] == 1 || json['wishlist'] == true, // ✅ JSON parsing
      profileImage: json['profile_image']?.toString(),
    );
  }

  static List<String> _parseStringOrList(dynamic data) {
    if (data is List) {
      return List<String>.from(data.map((e) => e.toString()));
    } else if (data is String && data.isNotEmpty) {
      return data.split(',').map((e) => e.trim()).toList();
    } else {
      return [];
    }
  }
}
