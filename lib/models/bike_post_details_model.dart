class BikePostDetailsModel {
  final bool success;
  final String message;
  final BikeVendorData? vendor;
  final BikePaginationData data;

  BikePostDetailsModel({
    required this.success,
    required this.message,
    this.vendor,
    required this.data,
  });

  factory BikePostDetailsModel.fromJson(Map<String, dynamic> json) {
    final bikeData = json['data'];
    List<BikeItem> bikes = [];

    if (bikeData['data'] is List) {
      bikes =
          (bikeData['data'] as List).map((e) => BikeItem.fromJson(e)).toList();
    }

    return BikePostDetailsModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      vendor: json['vendor'] != null
          ? BikeVendorData.fromJson(json['vendor'])
          : null,
      data: BikePaginationData(
        currentPage: bikeData['current_page'] ?? 1,
        bikes: bikes,
        nextPageUrl: bikeData['next_page_url'],
        prevPageUrl: bikeData['prev_page_url'],
        lastPage: bikeData['last_page'] ?? 1,
      ),
    );
  }

  List<BikeItem> get allBikes => data.bikes;
}

class BikeVendorData {
  final int? id;
  final String? name;
  final String? email;
  final String? phone;
  final String? profileImage;

  BikeVendorData({
    this.id,
    this.name,
    this.email,
    this.phone,
    this.profileImage,
  });

  factory BikeVendorData.fromJson(Map<String, dynamic> json) {
    return BikeVendorData(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      profileImage: json['profile_image'],
    );
  }
}

class BikePaginationData {
  final int currentPage;
  final List<BikeItem> bikes;
  final String? nextPageUrl;
  final String? prevPageUrl;
  final int lastPage;

  BikePaginationData({
    required this.currentPage,
    required this.bikes,
    this.nextPageUrl,
    this.prevPageUrl,
    required this.lastPage,
  });
}

class BikeItem {
  final int id;
  final String title;
  final String formType;
  final String uniqueCode;
  final String actionSlug;
  final String postDate;
  final String postYear;
  final String? brandName;
  final String? modelName;
  final String? brand;
  final int? brandId;
  final String? model;
  final int? modelId;
  final String subcategory;
  final String slug;
  final int subcategoryId;
  final String? engineCc;
  final String? year;
  final int? kilometers;
  final String price;
  final String description;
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
  final double? latitude;
  final double? longitude;
  final String? imageUrl;
  final String? videoUrl;
  final String statusLabel;
  final String? deletedAt;

  BikeItem({
    required this.id,
    required this.title,
    required this.formType,
    required this.uniqueCode,
    required this.actionSlug,
    required this.postDate,
    required this.postYear,
    this.brandName,
    this.modelName,
    this.brand,
    this.brandId,
    this.model,
    this.modelId,
    required this.subcategory,
    required this.slug,
    required this.subcategoryId,
    this.engineCc,
    this.year,
    this.kilometers,
    required this.price,
    required this.description,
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
    this.latitude,
    this.longitude,
    this.imageUrl,
    this.videoUrl,
    required this.statusLabel,
    this.deletedAt,
  });

  factory BikeItem.fromJson(Map<String, dynamic> json) {
    return BikeItem(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      formType: json['form_type'] ?? '',
      uniqueCode: json['unique_code'] ?? '',
      actionSlug: json['action_slug'] ?? '',
      postDate: json['post_date'] ?? '',
      postYear: json['post_year'] ?? '',
      brandName: json['brand_name'],
      modelName: json['model_name'],
      brand: json['brand'],
      brandId: json['brand_id'],
      model: json['model'],
      modelId: json['model_id'],
      subcategory: json['subcategory'] ?? '',
      slug: json['slug'] ?? '',
      subcategoryId: json['subcategory_id'] ?? 0,
      engineCc: json['engine_cc'],
      year: json['year'],
      kilometers: json['kilometers'],
      price: json['price']?.toString() ?? '0',
      description: json['description'] ?? '',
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
      latitude: _parseDouble(json['latitude']),
      longitude: _parseDouble(json['longitude']),
      imageUrl: json['image_url'],
      videoUrl: json['video_url'],
      statusLabel: json['status_label'] ?? '',
      deletedAt: json['deleted_at'],
    );
  }

  // Helper function to safely parse the latitude and longitude
  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is String) {
      return double.tryParse(value); // safely parse string to double
    } else if (value is num) {
      return value.toDouble(); // already a number, just convert to double
    }
    return null;
  }
}
