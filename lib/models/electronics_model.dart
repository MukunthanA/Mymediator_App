class ElectronicsModel {
  final int id;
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
  final String price;
  final String description;
  final String features;
  final String specifications;
  final String status;
  final String state;
  final int stateId;
  final String district;
  final int districtId;
  final String actionslug;
  final String address;
  final String mobileNumber;
  final int isPublished;
  final String? latitude;
  final String? longitude;
  final String imageUrl;
  final String? videoUrl;
  final String statusLabel;
  final int isApproved;
  final String? deletedAt;

  ElectronicsModel({
    required this.id,
    required this.title,
    required this.formType,
    this.brandName,
    this.modelName,
    required this.brand,
    required this.brandId,
    required this.model,
    required this.modelId,
    required this.subcategory,
    required this.subcategoryId,
    required this.price,
    required this.actionslug,
    required this.description,
    required this.features,
    required this.specifications,
    required this.status,
    required this.state,
    required this.stateId,
    required this.district,
    required this.districtId,
    required this.address,
    required this.mobileNumber,
    required this.isPublished,
    this.latitude,
    this.longitude,
    required this.imageUrl,
    this.videoUrl,
    this.deletedAt,
    required this.isApproved,
    required this.statusLabel,
  });

  factory ElectronicsModel.fromJson(Map<String, dynamic> json) {
    return ElectronicsModel(
      id: json['id'] as int? ?? 0,
      title: json['title'] ?? '',
      formType: json['form_type'] ?? '',
      brandName: json['brand_name'],
      modelName: json['model_name'],
      brand: json['brand'] ?? '',
      brandId: json['brand_id'] as int? ?? 0,
      model: json['model'] ?? '',
      modelId: json['model_id'] as int? ?? 0,
      subcategory: json['subcategory'] ?? '',
      subcategoryId: json['subcategory_id'] as int? ?? 0,
      price: json['price'] ?? '',
      description: json['description'] ?? '',
      features: json['features'] ?? '',
      specifications: json['specifications'] ?? '',
      status: json['status'] ?? '',
      state: json['state'] ?? '',
      actionslug: json['action_slug'] ?? '',
      stateId: json['state_id'] as int? ?? 0,
      district: json['district'] ?? '',
      districtId: json['district_id'] as int? ?? 0,
      address: json['address'] ?? '',
      mobileNumber: json['mobile_number'] ?? '',
      isPublished: json['is_published'] is int
          ? json['is_published'] as int
          : (int.tryParse(json['is_published']?.toString() ?? '') ?? 0),
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
      imageUrl: json['image_url'] ?? '',
      videoUrl: json['video_url'],
      statusLabel: json['status_label'] ?? '',
      isApproved: json['is_approved'] as int? ?? 0,
      deletedAt: json['deleted_at'],
    );
  }
}
