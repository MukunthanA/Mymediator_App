class CarMostOrRecentModel {
  final bool success;
  final String message;
  final List<CarDatarecent> data;

  CarMostOrRecentModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory CarMostOrRecentModel.fromJson(Map<String, dynamic> json) {
    return CarMostOrRecentModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>?)
              ?.map((e) => CarDatarecent.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class CarDatarecent {
  final int id;
  final String title;
  final String formType;
  final String uniqueCode;
  final String actionSlug;
  final String? brandName;
  final String? modelName;
  final String? brand;
  final int? brandId;
  final String? model;
  final int? modelId;
  final String subcategory;
  final int subcategoryId;
  final String year;
  final int kilometers;
  final String fuelType;
  final int fuelTypeId;
  final String transmission;
  final int transmissionId;
  final String numberOfOwner;
  final int numberOfOwnerId;
  final double amount;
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
  final double? latitude;
  final double? longitude;
  final String imageUrl;
  final String? videoUrl;
  final String statusLabel;
  final String? deletedAt;

  CarDatarecent({
    required this.id,
    required this.title,
    required this.formType,
    required this.uniqueCode,
    required this.actionSlug,
    this.brandName,
    this.modelName,
    this.brand,
    this.brandId,
    this.model,
    this.modelId,
    required this.subcategory,
    required this.subcategoryId,
    required this.year,
    required this.kilometers,
    required this.fuelType,
    required this.fuelTypeId,
    required this.transmission,
    required this.transmissionId,
    required this.numberOfOwner,
    required this.numberOfOwnerId,
    required this.amount,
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
    this.latitude,
    this.longitude,
    required this.imageUrl,
    this.videoUrl,
    required this.statusLabel,
    this.deletedAt,
  });

  factory CarDatarecent.fromJson(Map<String, dynamic> json) {
    return CarDatarecent(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      formType: json['form_type'] ?? '',
      uniqueCode: json['unique_code'] ?? '',
      actionSlug: json['action_slug'] ?? '',
      brandName: json['brand_name'],
      modelName: json['model_name'],
      brand: json['brand'],
      brandId: json['brand_id'],
      model: json['model'],
      modelId: json['model_id'],
      subcategory: json['subcategory'] ?? '',
      subcategoryId: json['subcategory_id'] ?? 0,
      year: json['year'] ?? '',
      kilometers: json['kilometers'] ?? 0,
      fuelType: json['fuel_type'] ?? '',
      fuelTypeId: json['fuel_type_id'] ?? 0,
      transmission: json['transmission'] ?? '',
      transmissionId: json['transmission_id'] ?? 0,
      numberOfOwner: json['number_of_owner'] ?? '',
      numberOfOwnerId: json['number_of_owner_id'] ?? 0,
      amount: double.tryParse(json['price'].toString().replaceAll(',', '')) ?? 0.0,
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
      latitude: (json['latitude'] != null)
          ? double.tryParse(json['latitude'].toString())
          : null,
      longitude: (json['longitude'] != null)
          ? double.tryParse(json['longitude'].toString())
          : null,
      imageUrl: json['image_url'] ?? '',
      videoUrl: json['video_url'],
      statusLabel: json['status_label'] ?? '',
      deletedAt: json['deleted_at'],
    );
  }
}
