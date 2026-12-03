class ElectronicsEditModel {
  final bool status;
  final String message;
  final ElectronicsData data;

  ElectronicsEditModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ElectronicsEditModel.fromJson(Map<String, dynamic> json) {
    return ElectronicsEditModel(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: ElectronicsData.fromJson(json['data']),
    );
  }
}

class ElectronicsData {
  final int actionId;
  final String formType;
  final String title;
  final String? brandName;
  final String? modelName;
  final int subcategoryId;
  final String subcategory;
  final String slug;
  final String year;
  final String? storage;
  final int brandId;
  final String brand;
  final int modelId;
  final String model;
  final String price;
  final String description;
  final String? features;
  final String specifications;
  final String status;
  final int stateId;
  final String state;
  final int districtId;
  final String district;
  final int cityId;
  final String city;
  final String? address;
  final String? mobileNumber;
  final int isPublished;
  final double? latitude;
  final double? longitude;
  final List<MediaImage> images;
  final List<MediaVideo> videos;

  ElectronicsData({
    required this.actionId,
    required this.formType,
    required this.title,
    this.brandName,
    this.modelName,
    required this.subcategoryId,
    required this.subcategory,
    required this.slug,
    required this.brandId,
    required this.brand,
    required this.modelId,
    required this.model,
    required this.year,
    this.storage,
    required this.price,
    required this.description,
    this.features,
    required this.specifications,
    required this.status,
    required this.stateId,
    required this.state,
    required this.districtId,
    required this.district,
    required this.cityId,
    required this.city,
    this.address,
    this.mobileNumber,
    required this.isPublished,
    this.latitude,
    this.longitude,
    required this.images,
    required this.videos,
  });

  factory ElectronicsData.fromJson(Map<String, dynamic> json) {
    return ElectronicsData(
      actionId: int.tryParse(json['action_id'].toString()) ?? 0,
      formType: json['form_type'] ?? '',
      title: json['title'] ?? '',
      brandName: json['brand_name'],
      modelName: json['model_name'],
      subcategoryId: int.tryParse(json['subcategory_id'].toString()) ?? 0,
      subcategory: json['subcategory'] ?? '',
      slug: json['slug'] ?? '',
      year: json['year'] ?? '',
      storage: json['storage']?.toString() ?? '',
      brandId: int.tryParse(json['brand_id'].toString()) ?? 0,
      brand: json['brand'] ?? '',
      modelId: int.tryParse(json['model_id'].toString()) ?? 0,
      model: json['model'] ?? '',
      price: json['price'] ?? '',
      description: json['description'] ?? '',
      features: json['features'],
      specifications: json['specifications'] ?? '',
      status: json['status'] ?? '',
      stateId: int.tryParse(json['state_id'].toString()) ?? 0,
      state: json['state'] ?? '',
      districtId: int.tryParse(json['district_id'].toString()) ?? 0,
      district: json['district'] ?? '',
      cityId: int.tryParse(json['city_id'].toString()) ?? 0,
      city: json['city'] ?? '',
      address: json['address'],
      mobileNumber: json['mobile_number'],
      isPublished: int.tryParse(json['is_published'].toString()) ?? 0,
      latitude: json['latitude'] != null
          ? double.tryParse(json['latitude'].toString())
          : null,
      longitude: json['longitude'] != null
          ? double.tryParse(json['longitude'].toString())
          : null,
      images:
          (json['images'] as List).map((e) => MediaImage.fromJson(e)).toList(),
      videos:
          (json['videos'] as List).map((e) => MediaVideo.fromJson(e)).toList(),
    );
  }
}

class MediaImage {
  final int mediaImageId;
  final String url;

  MediaImage({
    required this.mediaImageId,
    required this.url,
  });

  factory MediaImage.fromJson(Map<String, dynamic> json) {
    return MediaImage(
      mediaImageId: int.tryParse(json['media_image_id'].toString()) ?? 0,
      url: json['url'] ?? '',
    );
  }
}

class MediaVideo {
  final int mediaVideoId;
  final String url;

  MediaVideo({
    required this.mediaVideoId,
    required this.url,
  });

  factory MediaVideo.fromJson(Map<String, dynamic> json) {
    return MediaVideo(
      mediaVideoId: int.tryParse(json['media_video_id'].toString()) ?? 0,
      url: json['url'] ?? '',
    );
  }
}
