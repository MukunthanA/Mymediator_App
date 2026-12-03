class CarPostDetailsModel {
  final bool success;
  final String message;
  final CarVendorData? vendor;
  final CarPaginationData data;

  CarPostDetailsModel({
    required this.success,
    required this.message,
    this.vendor,
    required this.data,
  });

  factory CarPostDetailsModel.fromJson(Map<String, dynamic> json) {
    final carData = json['data'];
    List<CarItem> cars = [];

    if (carData['data'] is List) {
      cars = (carData['data'] as List).map((e) => CarItem.fromJson(e)).toList();
    }

    return CarPostDetailsModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      vendor: json['vendor'] != null
          ? CarVendorData.fromJson(json['vendor'])
          : null,
      data: CarPaginationData(
        currentPage: carData['current_page'] ?? 1,
        cars: cars,
        nextPageUrl: carData['next_page_url'],
        prevPageUrl: carData['prev_page_url'],
        lastPage: carData['last_page'] ?? 1,
      ),
    );
  }

  List<CarItem> get allCars => data.cars;
}

class CarVendorData {
  final int? id;
  final String? name;
  final String? email;
  final String? phone;
  final String? profileImage;

  CarVendorData(
      {this.id, this.name, this.email, this.phone, this.profileImage});

  factory CarVendorData.fromJson(Map<String, dynamic> json) {
    return CarVendorData(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      profileImage: json['profile_image'],
    );
  }
}

class CarPaginationData {
  final int currentPage;
  final List<CarItem> cars;
  final String? nextPageUrl;
  final String? prevPageUrl;
  final int lastPage;

  CarPaginationData({
    required this.currentPage,
    required this.cars,
    this.nextPageUrl,
    this.prevPageUrl,
    required this.lastPage,
  });
}

class CarItem {
  final int id;
  final String title;
  final String formType;
  final String? brandName;
  final String? modelName;
  final String brand;
  final String uniqueCode;
  final String actionSlug;
  final int brandId;
  final String model;
  final int modelId;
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
  final String? price;
  final String postDate;
  final String postYear;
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

  CarItem({
    required this.id,
    required this.title,
    required this.formType,
    this.brandName,
    this.modelName,
    required this.brand,
    required this.uniqueCode,
    required this.actionSlug,
    required this.brandId,
    required this.model,
    required this.modelId,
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
    required this.postDate,
    required this.postYear,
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

  factory CarItem.fromJson(Map<String, dynamic> json) {
    return CarItem(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      formType: json['form_type'] ?? '',
      brandName: json['brand_name'],
      modelName: json['model_name'],
      brand: json['brand'] ?? '',
      uniqueCode: json['unique_code'] ?? '',
      actionSlug: json['action_slug'] ?? '',
      brandId: json['brand_id'] ?? 0,
      model: json['model'] ?? '',
      modelId: json['model_id'] ?? 0,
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
      price: json['price']?.toString(),
      postDate: json['post_date'] ?? '',
      postYear: json['post_year'] ?? '',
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
      latitude: json['latitude'] != null
          ? double.tryParse(json['latitude'].toString())
          : null,
      longitude: json['longitude'] != null
          ? double.tryParse(json['longitude'].toString())
          : null,
      imageUrl: json['image_url'],
      videoUrl: json['video_url'],
      statusLabel: json['status_label'] ?? '',
      deletedAt: json['deleted_at'],
    );
  }
}
