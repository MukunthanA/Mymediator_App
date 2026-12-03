class BikeEditModel {
  final bool status;
  final String message;
  final BikeData data;

  BikeEditModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory BikeEditModel.fromJson(Map<String, dynamic> json) {
    return BikeEditModel(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: BikeData.fromJson(json['data']),
    );
  }
}

class BikeData {
  final int actionId;
  final String formType;
  final String title;
  final int brandId;
  final String brand;
  final int modelId;
  final String model;
  final String? brandName;
  final String? modelName;
  final int subcategoryId;
  final String subcategory;
  final String engineCc;
  final int year;
  final int kilometers;
  final String price;
  final String description;
  final String status;
  final int stateId;
  final String state;
  final int numberOfOwnerId;
  final String numberOfOwner;
  final int fuelTypeId;
  final String fuelType;
  final int districtId;
  final String district;
  final int cityId;
  final String city;
  final String? address;
  final String? mobileNumber;
  final double? latitude;
  final double? longitude;
  final int isPublished;
  final List<MediaImage> images;
  final List<MediaVideo> videos;

  BikeData({
    required this.actionId,
    required this.formType,
    required this.title,
    required this.brandId,
    required this.brand,
    required this.modelId,
    required this.model,
    required this.fuelTypeId,
    required this.fuelType,
    this.brandName,
    this.modelName,
    required this.numberOfOwnerId,
    required this.numberOfOwner,
    required this.subcategoryId,
    required this.subcategory,
    required this.engineCc,
    required this.year,
    required this.kilometers,
    required this.price,
    required this.description,
    required this.status,
    required this.stateId,
    required this.state,
    required this.districtId,
    required this.district,
    required this.cityId,
    required this.city,
    this.address,
    this.mobileNumber,
    this.latitude,
    this.longitude,
    required this.isPublished,
    required this.images,
    required this.videos,
  });

  factory BikeData.fromJson(Map<String, dynamic> json) {
    return BikeData(
      actionId: int.tryParse(json['action_id'].toString()) ?? 0,
      formType: json['form_type'] ?? '',
      title: json['title'] ?? '',
      brandId: int.tryParse(json['brand_id'].toString()) ?? 0,
      brand: json['brand'] ?? '',
      modelId: int.tryParse(json['model_id'].toString()) ?? 0,
      fuelTypeId: int.tryParse(json['fuel_type_id'].toString()) ?? 0,
      fuelType: json['fuel_type'] ?? '',
      numberOfOwnerId: int.tryParse(json['number_of_owner_id'].toString()) ?? 0,
      numberOfOwner: json['number_of_owner'] ?? '',
      model: json['model'] ?? '',
      brandName: json['brand_name'],
      modelName: json['model_name'],
      subcategoryId: int.tryParse(json['subcategory_id'].toString()) ?? 0,
      subcategory: json['subcategory'] ?? '',
      engineCc: json['engine_cc'] ?? '',
      year: int.tryParse(json['year'].toString()) ?? 0,
      kilometers: int.tryParse(json['kilometers'].toString()) ?? 0,
      price: json['price'].toString(),
      description: json['description'] ?? '',
      status: json['status'] ?? '',
      stateId: int.tryParse(json['state_id'].toString()) ?? 0,
      state: json['state'] ?? '',
      districtId: int.tryParse(json['district_id'].toString()) ?? 0,
      district: json['district'] ?? '',
      cityId: int.tryParse(json['city_id'].toString()) ?? 0,
      city: json['city'] ?? '',
      address: json['address'],
      mobileNumber: json['mobile_number'],
      latitude: json['latitude'] != null
          ? double.tryParse(json['latitude'].toString())
          : null,
      longitude: json['longitude'] != null
          ? double.tryParse(json['longitude'].toString())
          : null,
      isPublished: int.tryParse(json['is_published'].toString()) ?? 0,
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
