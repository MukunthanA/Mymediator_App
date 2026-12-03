class CarListModel {
  final int id;
  final String title;
  final String form;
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
  final String price;
  final String description;
  final String status;
  final String actionslug;
  final String state;
  final int stateId;
  final String district;
  final int districtId;
  final String city;
  final int cityId;
  final String? address;
  final String? mobileNumber;
  final int isPublished;
  final double? latitude;
  final double? longitude;
  final String imageUrl;
  final String? videoUrl;
  final String statusLabel;
  final int isApproved;
  final DateTime? deletedAt;

  CarListModel({
    required this.id,
    required this.title,
    this.brandName,
    this.modelName,
    this.brand,
    this.brandId,
    this.model,
    this.modelId,
    required this.actionslug,
    required this.form,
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
    required this.price,
    required this.description,
    required this.status,
    required this.state,
    required this.stateId,
    required this.district,
    required this.districtId,
    required this.city,
    required this.cityId,
    this.address,
    this.mobileNumber,
    required this.isPublished,
    this.latitude,
    this.longitude,
    required this.imageUrl,
    this.videoUrl,
    required this.statusLabel,
    required this.isApproved,
    this.deletedAt,
  });

  factory CarListModel.fromJson(Map<String, dynamic> json) {
    return CarListModel(
      id: json['id'] as int? ?? 0,
      title: json['title']?.toString() ?? '',
      brandName: json['brand_name']?.toString(),
      modelName: json['model_name']?.toString(),
      brand: json['brand']?.toString(),
      brandId: json['brand_id'] as int?,
      model: json['model']?.toString(),
      modelId: json['model_id'] as int?,
      subcategory: json['subcategory']?.toString() ?? '',
      subcategoryId: json['subcategory_id'] as int? ?? 0,
      year: json['year']?.toString() ?? '',
      kilometers: json['kilometers'] is int
          ? json['kilometers']
          : int.tryParse(json['kilometers'].toString()) ?? 0,
      fuelType: json['fuel_type']?.toString() ?? '',
      form: json['form_type']?.toString() ?? '',
      fuelTypeId: json['fuel_type_id'] as int? ?? 0,
      transmission: json['transmission']?.toString() ?? '',
      transmissionId: json['transmission_id'] as int? ?? 0,
      numberOfOwner: json['number_of_owner']?.toString() ?? '',
      numberOfOwnerId: json['number_of_owner_id'] as int? ?? 0,
      price: json['price']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      actionslug: json['action_slug']?.toString() ?? '',
      stateId: json['state_id'] as int? ?? 0,
      district: json['district']?.toString() ?? '',
      districtId: json['district_id'] as int? ?? 0,
      city: json['city']?.toString() ?? '',
      cityId: json['city_id'] as int? ?? 0,
      address: json['address']?.toString(),
      mobileNumber: json['mobile_number']?.toString(),
      isPublished: json['is_published'] is int
          ? json['is_published'] as int
          : (int.tryParse(json['is_published']?.toString() ?? '') ?? 0),
      latitude: json['latitude'] != null
          ? double.tryParse(json['latitude'].toString())
          : null,
      longitude: json['longitude'] != null
          ? double.tryParse(json['longitude'].toString())
          : null,
      imageUrl: json['image_url']?.toString() ?? '',
      videoUrl: json['video_url']?.toString(),
      statusLabel: json['status_label']?.toString() ?? '',
      isApproved: json['is_approved'] as int? ?? 0,
      deletedAt: json['deleted_at'] != null
          ? DateTime.tryParse(json['deleted_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'brand_name': brandName,
      'model_name': modelName,
      'brand': brand,
      'brand_id': brandId,
      'model': model,
      'model_id': modelId,
      'subcategory': subcategory,
      'subcategory_id': subcategoryId,
      'year': year,
      'form_type': form,
      'kilometers': kilometers,
      'fuel_type': fuelType,
      'fuel_type_id': fuelTypeId,
      'transmission': transmission,
      'transmission_id': transmissionId,
      'number_of_owner': numberOfOwner,
      'number_of_owner_id': numberOfOwnerId,
      'price': price,
      'description': description,
      'status': status,
      'state': state,
      'state_id': stateId,
      'district': district,
      'district_id': districtId,
      'city': city,
      'city_id': cityId,
      'address': address,
      'mobile_number': mobileNumber,
      'is_published': isPublished,
      'latitude': latitude,
      'longitude': longitude,
      'image_url': imageUrl,
      'video_url': videoUrl,
      'status_label': statusLabel,
      'is_approved': isApproved,
      'deleted_at': deletedAt?.toIso8601String(),
    };
  }
}
