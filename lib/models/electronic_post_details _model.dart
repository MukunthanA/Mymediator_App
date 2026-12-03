import 'dart:convert';

class ElectronicPostDetailsModel {
  final bool success;
  final String message;
  final electronicVendorData? vendor;
  final ElectronicsPaginationData data;

  ElectronicPostDetailsModel({
    required this.success,
    required this.message,
    this.vendor,
    required this.data,
  });

  factory ElectronicPostDetailsModel.fromJson(Map<String, dynamic> json) {
    // First check if 'data' is a List or a Map
    final electronicData = json['data'];
    List<ElectronicsItem> Electronics = [];

    if (electronicData is List) {
      Electronics =
          electronicData.map((e) => ElectronicsItem.fromJson(e)).toList();
    } else if (electronicData is Map<String, dynamic>) {
      // If 'data' is a Map, try to extract the list from it
      if (electronicData['data'] is List) {
        Electronics = (electronicData['data'] as List)
            .map((e) => ElectronicsItem.fromJson(e))
            .toList();
      }
    }

    return ElectronicPostDetailsModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      vendor: json['vendor'] != null
          ? electronicVendorData.fromJson(json['vendor'])
          : null,
      data: ElectronicsPaginationData(
        currentPage: json['current_page'] ?? 1,
        electrion: Electronics,
        nextPageUrl: json['next_page_url'],
        prevPageUrl: json['prev_page_url'],
        lastPage: json['last_page'] ?? 1,
      ),
    );
  }

  List<ElectronicsItem> get electronics => data.electrion;
}

class electronicVendorData {
  final String? name;
  final String? profileImage;
  final String? phone;

  electronicVendorData({this.name, this.profileImage, this.phone});

  factory electronicVendorData.fromJson(Map<String, dynamic> json) {
    return electronicVendorData(
      name: json['name'],
      profileImage: json['profile_image'],
      phone: json['phone'],
    );
  }
}

class ElectronicsPaginationData {
  final int currentPage;
  final List<ElectronicsItem> electrion;
  final String? nextPageUrl;
  final String? prevPageUrl;
  final int lastPage;

  ElectronicsPaginationData({
    required this.currentPage,
    required this.electrion,
    required this.nextPageUrl,
    required this.prevPageUrl,
    required this.lastPage,
  });
}

class ElectronicsItem {
  final int id;
  final String formType;
  final String uniqueCode;
  final String actionSlug;
  final String postDate;
  final String postYear;
  final String title;
  final String? brandName;
  final String? modelName;
  final String brand;
  final int brandId;
  final String model;
  final int modelId;
  final String subcategory;
  final int subcategoryId;
  final String price;
  final String description;
  final String status;
  final int isPublished;
  // final double? latitude;
  // final double? longitude;
  final String state;
  final int stateId;
  final String district;
  final int districtId;
  final String city;
  final int cityId;
  final String address;
  final String mobileNumber;
  // final List<String> features;
  final String specifications;
  final String? imageUrl;
  final String? videoUrl;
  final String statusLabel;
  final String? deletedAt;

  ElectronicsItem({
    required this.id,
    required this.formType,
    required this.uniqueCode,
    required this.actionSlug,
    required this.postDate,
    required this.postYear,
    required this.title,
    this.brandName,
    this.modelName,
    required this.brand,
    required this.brandId,
    required this.model,
    required this.modelId,
    required this.subcategory,
    required this.subcategoryId,
    required this.price,
    required this.description,
    required this.status,
    required this.isPublished,
    // this.latitude,
    // this.longitude,
    required this.state,
    required this.stateId,
    required this.district,
    required this.districtId,
    required this.city,
    required this.cityId,
    required this.address,
    required this.mobileNumber,
    // required this.features,
    required this.specifications,
    this.imageUrl,
    this.videoUrl,
    required this.statusLabel,
    this.deletedAt,
  });

  factory ElectronicsItem.fromJson(Map<String, dynamic> json) {
    return ElectronicsItem(
      id: json['id'] ?? 0,
      formType: json['form_type'] ?? '',
      uniqueCode: json['unique_code'] ?? '',
      actionSlug: json['action_slug'] ?? '',
      postDate: json['post_date'] ?? '',
      postYear: json['post_year'] ?? '',
      title: json['title'] ?? '',
      brandName: json['brand_name'],
      modelName: json['model_name'],
      brand: json['brand'] ?? '',
      brandId: json['brand_id'] ?? 0,
      model: json['model'] ?? '',
      modelId: json['model_id'] ?? 0,
      subcategory: json['subcategory'] ?? '',
      subcategoryId: json['subcategory_id'] ?? 0,
      price: json['price'] ?? '0',
      description: json['description'] ?? '',
      status: json['status'] ?? '',
      isPublished: json['is_published'] ?? 0,
      // latitude: json['latitude']?.toDouble(),
      // longitude: json['longitude']?.toDouble(),
      state: json['state'] ?? '',
      stateId: json['state_id'] ?? 0,
      district: json['district'] ?? '',
      districtId: json['district_id'] ?? 0,
      city: json['city'] ?? '',
      cityId: json['city_id'] ?? 0,
      address: json['address'] ?? '',
      mobileNumber: json['mobile_number'] ?? '',
      // features: json['features'] is String
      //     ? List<String>.from(jsonDecode(json['features']))
      //     : (json['features'] as List<dynamic>?)
      //             ?.map((e) => e.toString())
      //             .toList() ??
      //         [],
      specifications: json['specifications'] ?? '',
      imageUrl: json['image_url'],
      videoUrl: json['video_url'],
      statusLabel: json['status_label'] ?? '',
      deletedAt: json['deleted_at'],
    );
  }
}
