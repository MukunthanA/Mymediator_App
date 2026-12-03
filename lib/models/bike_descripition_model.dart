class BikeDescripitionModel {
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
  final int vendorId;
  int get vendorid => vendorId;
  final String vendorName;
  final double? latitude;
  final double? longtitude;
  final String? postDate;
  final String? postYear;
  final String engineCC;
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
  final String fuelType;
  final int fuelTypeId;
  final String numberOfOwner;
  final int numberOfOwnerId;
  final String mobileNumber;
  final int isPublished;
  final List<String> imageUrl;
  final List<String> videoUrl;
  final String? deletedAt;
  final String statusLabel;
  final int viewCount;
  final bool wishlist; // ✅ New field
  final String? profileImage;

  BikeDescripitionModel({
    required this.id,
    required this.uniqueCode,
    required this.averageRating,
    required this.totalRatings,
    required this.title,
    required this.formType,
    this.brandName,
    this.modelName,
    required this.fuelType,
    required this.fuelTypeId,
    required this.brand,
    required this.brandId,
    required this.numberOfOwner,
    required this.numberOfOwnerId,
    required this.model,
    required this.modelId,
    required this.subcategory,
    required this.subcategoryId,
    required this.vendorName,
    this.latitude,
    this.longtitude,
    this.postDate,
    this.postYear,
    required this.engineCC,
    required this.year,
    required this.vendorId,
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
    this.deletedAt,
    required this.statusLabel,
    required this.viewCount,
    required this.wishlist, // ✅ New field in constructor
    this.profileImage,
  });

  factory BikeDescripitionModel.fromJson(Map<String, dynamic> json) {
    return BikeDescripitionModel(
      id: json['id'] ?? 0,
      uniqueCode: json['unique_code'] ?? '',
      averageRating:
          double.tryParse(json['average_rating']?.toString() ?? '') ?? 0.0,
      totalRatings: int.tryParse(json['total_ratings']?.toString() ?? '') ?? 0,
      title: json['title'] ?? '',
      formType: json['form_type'] ?? '',
      brandName: json['brand_name'],
      modelName: json['model_name'],
      fuelType: _parseFuelType(json),
      fuelTypeId: _parseFuelTypeId(json),
      brand: json['brand'] ?? json['brand_name'] ?? '',
      brandId: int.tryParse(json['brand_id']?.toString() ?? '') ?? 0,
      model: json['model'] ?? json['model_name'] ?? '',
      modelId: int.tryParse(json['model_id']?.toString() ?? '') ?? 0,
      numberOfOwner: json['number_of_owner']?.toString() ?? '',
      numberOfOwnerId: int.tryParse(json['number_of_owner_id']?.toString() ?? '') ?? 0,
      subcategory: _parseSubcategory(json),
      subcategoryId: _parseSubcategoryId(json),
      vendorName: json['vendor_name'] ?? '',
      latitude: double.tryParse(json['latitude']?.toString() ?? ''),
      longtitude: double.tryParse(json['longtitude']?.toString() ?? ''),
      postDate: json['post_date']?.toString(),
      postYear: json['post_year']?.toString(),
      engineCC: _parseEngineCC(json),
      year: json['year']?.toString() ?? '',
      vendorId: int.tryParse(json['vendor_id']?.toString() ?? '') ?? 0,
      kilometers: int.tryParse(
              json['kilometers']?.toString().replaceAll(',', '') ?? '') ??
          0,
      price: double.tryParse(
              json['price']?.toString().replaceAll(',', '') ?? '') ??
          0.0,
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      stateId: int.tryParse(json['state_id']?.toString() ?? '') ?? 0,
      district: json['district']?.toString() ?? '',
      districtId: int.tryParse(json['district_id']?.toString() ?? '') ?? 0,
      city: json['city']?.toString() ?? '',
      cityId: int.tryParse(json['city_id']?.toString() ?? '') ?? 0,
      address: json['address']?.toString() ?? '',
      mobileNumber: json['mobile_number']?.toString() ?? '',
      isPublished: int.tryParse(json['is_published']?.toString() ?? '') ?? 0,
      imageUrl: _parseStringOrList(json['image_url']),
      videoUrl: _parseStringOrList(json['video_url']),
      deletedAt: json['deleted_at']?.toString(),
      statusLabel: json['status_label']?.toString() ?? '',
      viewCount: int.tryParse(json['view_count']?.toString() ?? '') ?? 0,
      wishlist: json['wishlist'] == 1 ||
          json['wishlist'] == true, // ✅ Handle both int/bool
      profileImage: json['profile_image']?.toString(),
    );
  }

  static String _parseEngineCC(Map<String, dynamic> json) {
    final raw = (json['engine_cc'] ?? json['engineCC'] ?? json['cc'] ?? '')
        .toString()
        .trim();
    if (raw == 'null' || raw == '0') return '';
    return raw;
  }

  static String _parseFuelType(Map<String, dynamic> json) {
    String ft = '';
    if (json['fuel_type'] is Map) {
      ft = (json['fuel_type']['name'] ?? json['fuel_type']['title'] ?? '').toString();
    } else {
      ft = (json['fuel_type'] ?? json['fuel_type_name'] ?? '').toString();
    }
    if (ft == 'null' || ft == '0') ft = '';
    return ft;
  }

  static int _parseFuelTypeId(Map<String, dynamic> json) {
    if (json['fuel_type'] is Map) {
      return int.tryParse(json['fuel_type']['id']?.toString() ?? '') ?? 0;
    }
    return int.tryParse(json['fuel_type_id']?.toString() ?? '') ?? 0;
  }

  static String _parseSubcategory(Map<String, dynamic> json) {
    if (json['subcategory'] is Map) {
      return (json['subcategory']['name'] ?? json['subcategory']['title'] ?? '').toString();
    }
    return (json['subcategory'] ??
            json['subcategory_name'] ??
            json['sub_category'] ??
            json['sub_category_name'] ??
            '')
        .toString();
  }

  static int _parseSubcategoryId(Map<String, dynamic> json) {
    if (json['subcategory'] is Map) {
      return int.tryParse(json['subcategory']['id']?.toString() ?? '') ?? 0;
    }
    return int.tryParse(json['subcategory_id']?.toString() ??
            json['sub_category_id']?.toString() ??
            '') ??
        0;
  }

  bool get isElectric {
    final sub = subcategory.toLowerCase();
    final t = title.toLowerCase();
    final f = fuelType.toLowerCase();
    final eng = engineCC.toLowerCase();
    return sub.contains("electric") ||
        t.contains("electric") ||
        f.contains("electric") ||
        fuelTypeId == 3 ||
        subcategoryId == 20 ||
        eng.contains("kwh");
  }

  bool get isBicycle {
    final sub = subcategory.toLowerCase();
    final t = title.toLowerCase();
    if (sub.contains("motor") || t.contains("motor")) return false;
    return sub.contains("bicycle") ||
        t.contains("bicycle") ||
        subcategoryId == 19 ||
        sub == "cycle" ||
        sub == "cycles";
  }

  String get resolvedFuelType {
    if (isBicycle) return '';
    if (fuelType.isNotEmpty && fuelType != '0' && fuelType != 'null') {
      return fuelType;
    }
    if (fuelTypeId == 1) return 'Petrol';
    if (fuelTypeId == 2) return 'Diesel';
    if (fuelTypeId == 3) return 'Electric';
    if (fuelTypeId == 5) return 'HYBRID MODEL';
    return isElectric ? 'Electric' : 'Petrol';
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
