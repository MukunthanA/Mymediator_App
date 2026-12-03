class BikeModel {
  final int id;
  final String? title;
  final String? formType;
  final String? brandName;
  final String? modelName;
  final String? brand;
  final String? slug;
  final int? brandId;
  final String? model;
  final int? modelId;
  final String? subcategory;
  final int? subcategoryId;
  final String? engineCc;
  final String? year;
  final String? kilometers;
  final String? price;
  final String? description;
  final String? status;
  final String? state;
  final int? stateId;
  final String? district;
  final int? districtId;
  final String? city;
  final int? cityId;
  final String? address;
  final String? actionslug;
  final String? mobileNumber;
  final int? isPublished;
  final String? latitude;
  final String? longitude;
  final String? imageUrl;
  final String? videoUrl;
  final String? statusLabel;
  final int? isApproved;
  final String? deletedAt;

  BikeModel({
    required this.id,
    this.title,
    this.formType,
    this.brandName,
    this.modelName,
    this.brand,
    this.brandId,
    this.model,
    this.modelId,
    this.subcategory,
    this.subcategoryId,
    this.engineCc,
    this.year,
    this.slug,
    this.kilometers,
    this.price,
    this.description,
    this.status,
    this.actionslug,
    this.state,
    this.stateId,
    this.district,
    this.districtId,
    this.city,
    this.cityId,
    this.address,
    this.mobileNumber,
    this.isPublished,
    this.latitude,
    this.longitude,
    this.imageUrl,
    this.videoUrl,
    this.statusLabel,
    this.isApproved,
    this.deletedAt,
  });

  factory BikeModel.fromJson(Map<String, dynamic> json) {
    return BikeModel(
      id: json['id'],
      title: json['title'],
      formType: json['form_type'],
      brandName: json['brand_name'],
      modelName: json['model_name'],
      slug: json['slug'],
      brand: json['brand'],
      brandId: json['brand_id'],
      model: json['model'],
      modelId: json['model_id'],
      subcategory: json['subcategory'],
      subcategoryId: json['subcategory_id'],
      engineCc: json['engine_cc']?.toString(),
      year: json['year']?.toString(),
      kilometers: json['kilometers']?.toString(),
      price: json['price']?.toString(),
      description: json['description'],
      status: json['status'],
      state: json['state'],
      actionslug: json['action_slug'],
      stateId: json['state_id'],
      district: json['district'],
      districtId: json['district_id'],
      city: json['city'],
      cityId: json['city_id'],
      address: json['address'],
      mobileNumber: json['mobile_number'],
      isPublished: json['is_published'] is int
          ? json['is_published'] as int
          : int.tryParse(json['is_published']?.toString() ?? ''),
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
      imageUrl: json['image_url'],
      videoUrl: json['video_url'],
      statusLabel: json['status_label'],
      isApproved: json['is_approved'],
      deletedAt: json['deleted_at'],
    );
  }
}
