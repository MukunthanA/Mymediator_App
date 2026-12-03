class MostRecentModel {
  final bool success;
  final String message;
  final List<MostRecentData> data;

  MostRecentModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory MostRecentModel.fromJson(Map<String, dynamic> json) {
    return MostRecentModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List? ?? [])
          .map((e) => MostRecentData.fromJson(e))
          .toList(),
    );
  }
}

class MostRecentData {
  final int id;
  final String propertyName;
  final String mobileNumber;
  final String uniqueCode;
  final String actionSlug;
  final String bedrooms;
  final String bathroom;
  final String furnished;
  final int furnishedId;
  final String subcategory;
  final String slug;
  final String formType;
  final int subcategoryId;
  final String state;
  final int stateId;
  final String district;
  final int districtId;
  final String city;
  final int cityId;
  final String maintenance;
  final int maintenanceId;
  final String listedBy;
  final int listedById;
  final String bhk;
  final int bhkId;
  final String buildingDirection;
  final int buildingDirectionId;
  final String address;
  final String description;
  final int superBuiltupArea;
  final int carpetArea;
  final int floorNo;
  final int totalFloors;
  final String carParking;
  final String bikeParking;
  final int washRoom;
  final int? constructionStatusId;
  final int plotArea;
  final int length;
  final int breadth;
  final String? amount;
  final String status;
  final int isPublished;
  final String? imageUrl;
  final String? videoUrl;
  final String statusLabel;
  final String? bachelor;
  final String? deletedAt;

  MostRecentData({
    required this.id,
    required this.propertyName,
    required this.mobileNumber,
    required this.uniqueCode,
    required this.actionSlug,
    required this.bedrooms,
    required this.bathroom,
    required this.furnished,
    required this.furnishedId,
    required this.subcategory,
    required this.slug,
    required this.formType,
    required this.subcategoryId,
    required this.state,
    required this.stateId,
    required this.district,
    required this.districtId,
    required this.city,
    required this.cityId,
    required this.maintenance,
    required this.maintenanceId,
    required this.listedBy,
    required this.listedById,
    required this.bhk,
    required this.bhkId,
    required this.buildingDirection,
    required this.buildingDirectionId,
    required this.address,
    required this.description,
    required this.superBuiltupArea,
    required this.carpetArea,
    required this.floorNo,
    required this.totalFloors,
    required this.carParking,
    required this.bikeParking,
    required this.washRoom,
    required this.constructionStatusId,
    required this.plotArea,
    required this.length,
    required this.breadth,
    required this.amount,
    required this.status,
    required this.isPublished,
    this.imageUrl,
    this.videoUrl,
    required this.statusLabel,
    this.bachelor,
    this.deletedAt,
  });

  factory MostRecentData.fromJson(Map<String, dynamic> json) {
    return MostRecentData(
      id: _parseInt(json['id']),
      propertyName: _parseString(json['property_name']),
      mobileNumber: _parseString(json['mobile_number']),
      uniqueCode: _parseString(json['unique_code']),
      actionSlug: _parseString(json['action_slug']),
      bedrooms: _parseString(json['bedrooms']),
      bathroom: _parseString(json['bathroom']),
      furnished: _parseString(json['furnished']),
      furnishedId: _parseInt(json['furnished_id']),
      subcategory: _parseString(json['subcategory']),
      slug: _parseString(json['slug']),
      formType: _parseString(json['form_type']),
      subcategoryId: _parseInt(json['subcategory_id']),
      state: _parseString(json['state']),
      stateId: _parseInt(json['state_id']),
      district: _parseString(json['district']),
      districtId: _parseInt(json['district_id']),
      city: _parseString(json['city']),
      cityId: _parseInt(json['city_id']),
      maintenance: _parseString(json['maintenance']),
      maintenanceId: _parseInt(json['maintenance_id']),
      listedBy: _parseString(json['listed_by']),
      listedById: _parseInt(json['listed_by_id']),
      bhk: _parseString(json['bhk']),
      bhkId: _parseInt(json['bhk_id']),
      buildingDirection: _parseString(json['building_direction']),
      buildingDirectionId: _parseInt(json['building_direction_id']),
      address: _parseString(json['address']),
      description: _parseString(json['description']),
      superBuiltupArea: _parseInt(json['super_builtup_area']),
      carpetArea: _parseInt(json['carpet_area']),
      floorNo: _parseInt(json['floor_no']),
      totalFloors: _parseInt(json['total_floors']),
      carParking: _parseString(json['car_parking']),
      bikeParking: _parseString(json['bike_parking']),
      washRoom: _parseInt(json['wash_room']),
      constructionStatusId: _parseNullableInt(json['construction_status_id']),
      plotArea: _parseInt(json['plot_area']),
      length: _parseInt(json['length']),
      breadth: _parseInt(json['breadth']),
      amount: json['amount']?.toString(),
      status: _parseString(json['status']),
      isPublished: _parseInt(json['is_published']),
      imageUrl: json['image_url'],
      videoUrl: json['video_url'],
      statusLabel: _parseString(json['status_label']),
      bachelor: json['bachelor']?.toString(),
      deletedAt: json['deleted_at']?.toString(),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static int? _parseNullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }
}
