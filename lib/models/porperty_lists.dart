class PropertyList {
  final int id;
  final String propertyName;
  final String mobileNumber;
  final String? bedrooms;
  final String? bathroom;
  final String? furnished;
  final int? furnishedId;
  final String subcategory;
  final String formtype;
  final String slug;
  final String actionslug;
  final int subcategoryId;
  final String state;
  final int stateId;
  final String district;
  final int districtId;
  final String city;
  final int cityId;
  final String? maintenance;
  final int? maintenanceId;
  final String listedBy;
  final int listedById;
  final String? bhk;
  final int? bhkId;
  final String? buildingDirection;
  final int? buildingDirectionId;
  final String address;
  final String description;
  final String? superBuiltupArea;
  final String? carpetArea;
  final String? floorNo;
  final String? totalFloors;
  final String? carParking;
  final String? bikeParking;
  final String? washRoom;
  final String? bachelor;
  final int? constructionStatusId;
  final int? plotArea;
  final int? length;
  final int? breadth;
  final String? amount;
  final String status;
  final int isPublished;
  final String imageUrl;
  final String videoUrl;
  final String statusLabel;
  final int isApproved;
  final String? deletedAt;

  PropertyList({
    required this.id,
    required this.propertyName,
    required this.mobileNumber,
    this.bedrooms,
    this.bathroom,
    this.furnished,
    this.furnishedId,
    required this.formtype,
    required this.subcategory,
    required this.slug,
    required this.actionslug,
    required this.subcategoryId,
    required this.state,
    required this.stateId,
    required this.district,
    required this.districtId,
    required this.city,
    required this.cityId,
    this.maintenance,
    this.maintenanceId,
    required this.listedBy,
    required this.listedById,
    this.bhk,
    this.bhkId,
    this.buildingDirection,
    this.buildingDirectionId,
    required this.address,
    required this.description,
    this.superBuiltupArea,
    this.carpetArea,
    this.floorNo,
    this.totalFloors,
    this.carParking,
    this.bikeParking,
    this.washRoom,
    this.bachelor,
    this.constructionStatusId,
    this.plotArea,
    this.length,
    this.breadth,
    this.amount,
    required this.status,
    required this.isPublished,
    required this.imageUrl,
    required this.videoUrl,
    required this.statusLabel,
    required this.isApproved,
    this.deletedAt,
  });

  factory PropertyList.fromJson(Map<String, dynamic> json) {
    return PropertyList(
      id: toInt(json['id']) ?? 0,
      formtype: json['form_type'] ?? '',
      propertyName: json['property_name'] ?? '',
      mobileNumber: json['mobile_number'] ?? '',
      bedrooms: json['bedrooms']?.toString(),
      bathroom: json['bathroom']?.toString(),
      furnished: json['furnished'],
      furnishedId: toInt(json['furnished_id']),
      subcategory: json['subcategory'] ?? '',
      slug: json['slug'] ?? '',
      actionslug: json['action_slug'] ?? '',
      subcategoryId: toInt(json['subcategory_id']) ?? 0,
      state: json['state'] ?? '',
      stateId: toInt(json['state_id']) ?? 0,
      district: json['district'] ?? '',
      districtId: toInt(json['district_id']) ?? 0,
      city: json['city'] ?? '',
      cityId: toInt(json['city_id']) ?? 0,
      maintenance: json['maintenance'],
      maintenanceId: toInt(json['maintenance_id']),
      listedBy: json['listed_by'] ?? '',
      listedById: toInt(json['listed_by_id']) ?? 0,
      bhk: json['bhk'],
      bhkId: toInt(json['bhk_id']),
      buildingDirection: json['building_direction'],
      buildingDirectionId: toInt(json['building_direction_id']),
      address: json['address'] ?? '',
      description: json['description'] ?? '',
      superBuiltupArea: json['super_builtup_area']?.toString(),
      carpetArea: json['carpet_area']?.toString(),
      floorNo: json['floor_no']?.toString(),
      totalFloors: json['total_floors']?.toString(),
      carParking: json['car_parking']?.toString(),
      bikeParking: json['bike_parking']?.toString(),
      washRoom: json['wash_room']?.toString(),
      bachelor: json['bachelor']?.toString(),
      constructionStatusId: toInt(json['construction_status_id']),
      plotArea: toInt(json['plot_area']),
      length: toInt(json['length']),
      breadth: toInt(json['breadth']),
      amount: json['amount'].toString(),
      status: json['status'] ?? '',
      isPublished: toInt(json['is_published']) ?? 0, // ✅ safe
      imageUrl: json['image_url'] ?? '',
      videoUrl: json['video_url'] ?? '',
      statusLabel: json['status_label'] ?? '',
      isApproved: toInt(json['is_approved']) ?? 0,
      deletedAt: json['deleted_at'],
    );
  }
}

// 🔧 Helper function to safely parse dynamic values into int
int? toInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is String) return int.tryParse(value);
  return null;
}
