class CarEditModel {
  final bool status;
  final String message;
  final CarData data;

  CarEditModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory CarEditModel.fromJson(Map<String, dynamic> json) {
    return CarEditModel(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: CarData.fromJson(json['data']),
    );
  }
}

class CarData {
  final int actionId;
  final String formType;
  final String title;
  final String? brandName;
  final String? modelName;
  final int subcategoryId;
  final String subcategory;
  final String slug;
  final int brandId;
  final String brand;
  final int modelId;
  final String model;
  final int fuelTypeId;
  final String fuelType;
  final int transmissionId;
  final String transmission;
  final int numberOfOwnerId;
  final String numberOfOwner;
  final String year;
  final int kilometers;
  final String? engineCc;
  final String price;
  final String description;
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
  final List<CarImage> images;
  final List<CarVideo> videos;

  CarData({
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
    required this.fuelTypeId,
    required this.fuelType,
    required this.transmissionId,
    required this.transmission,
    required this.numberOfOwnerId,
    required this.numberOfOwner,
    required this.year,
    required this.kilometers,
    this.engineCc,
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
    required this.isPublished,
    this.latitude,
    this.longitude,
    required this.images,
    required this.videos,
  });

  factory CarData.fromJson(Map<String, dynamic> json) {
    return CarData(
      actionId: int.tryParse(json['action_id'].toString()) ?? 0,
      formType: json['form_type'] ?? '',
      title: json['title'] ?? '',
      brandName: json['brand_name'],
      modelName: json['model_name'],
      subcategoryId: int.tryParse(json['subcategory_id'].toString()) ?? 0,
      subcategory: json['subcategory'] ?? '',
      slug: json['slug'] ?? '',
      brandId: int.tryParse(json['brand_id'].toString()) ?? 0,
      brand: json['brand'] ?? '',
      modelId: int.tryParse(json['model_id'].toString()) ?? 0,
      model: json['model'] ?? '',
      fuelTypeId: int.tryParse(json['fuel_type_id'].toString()) ?? 0,
      fuelType: json['fuel_type'] ?? '',
      transmissionId: int.tryParse(json['transmission_id'].toString()) ?? 0,
      transmission: json['transmission'] ?? '',
      numberOfOwnerId: int.tryParse(json['number_of_owner_id'].toString()) ?? 0,
      numberOfOwner: json['number_of_owner'] ?? '',
      year: json['year'] ?? '',
      kilometers: int.tryParse(json['kilometers'].toString()) ?? 0,
      engineCc: json['engine_cc']?.toString() ?? '',
      price: json['price'] ?? '',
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
      isPublished: int.tryParse(json['is_published'].toString()) ?? 0,
      latitude: json['latitude'] != null
          ? double.tryParse(json['latitude'].toString())
          : null,
      longitude: json['longitude'] != null
          ? double.tryParse(json['longitude'].toString())
          : null,
      images: (json['images'] as List)
          .map((e) => CarImage.fromJson(e))
          .toList(),
      videos: (json['videos'] as List)
          .map((e) => CarVideo.fromJson(e))
          .toList(),
    );
  }
}

class CarImage {
  final int mediaImageId;
  final String url;

  CarImage({
    required this.mediaImageId,
    required this.url,
  });

  factory CarImage.fromJson(Map<String, dynamic> json) {
    return CarImage(
      mediaImageId: int.tryParse(json['media_image_id'].toString()) ?? 0,
      url: json['url'] ?? '',
    );
  }
}

class CarVideo {
  final int mediaVideoId;
  final String url;

  CarVideo({
    required this.mediaVideoId,
    required this.url,
  });

  factory CarVideo.fromJson(Map<String, dynamic> json) {
    return CarVideo(
      mediaVideoId: int.tryParse(json['media_video_id'].toString()) ?? 0,
      url: json['url'] ?? '',
    );
  }
}
