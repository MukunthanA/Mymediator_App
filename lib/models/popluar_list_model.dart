class PopularListModel {
  final bool success;
  final String message;
  final List<PopulardataData> data;

  PopularListModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory PopularListModel.fromJson(Map<String, dynamic> json) {
    return PopularListModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>? ?? [])
          .map((e) => PopulardataData.fromJson(e))
          .toList(),
    );
  }
}

class PopulardataData {
  final int id;
  final String? propertyName;
  final String? mobileNumber;
  final String? uniqueCode;
  final String? actionSlug;
  final String? bedrooms;
  final String? bathroom;
  final String? furnished;
  final int? furnishedId;
  final String? subcategory;
  final String? slug;
  final String? formType;
  final int subcategoryId;
  final String? state;
  final int stateId;
  final String? district;
  final int districtId;
  final String? city;
  final int cityId;
  final String? maintenance;
  final int? maintenanceId;
  final String? listedBy;
  final int? listedById;
  final String? bhk;
  final int? bhkId;
  final String? buildingDirection;
  final int buildingDirectionId;
  final String? address;
  final String? description;
  final num? superBuiltupArea;
  final num? carpetArea;
  final int? floorNo;
  final int? totalFloors;
  final String? carParking;
  final String? bikeParking;
  final int? washRoom;
  final dynamic bachelor;
  final int? constructionStatusId;
  final num? plotArea;
  final num? length;
  final num? breadth;
  final String? amount;
  final String? status;
  final int isPublished;
  final String? imageUrl;
  final String? videoUrl;
  final String? statusLabel;
  final dynamic deletedAt;

  PopulardataData({
    required this.id,
    this.propertyName,
    this.mobileNumber,
    this.uniqueCode,
    this.actionSlug,
    this.bedrooms,
    this.bathroom,
    this.furnished,
    this.furnishedId,
    this.subcategory,
    this.slug,
    this.formType,
    required this.subcategoryId,
    this.state,
    required this.stateId,
    this.district,
    required this.districtId,
    this.city,
    required this.cityId,
    this.maintenance,
    this.maintenanceId,
    this.listedBy,
    this.listedById,
    this.bhk,
    this.bhkId,
    this.buildingDirection,
    required this.buildingDirectionId,
    this.address,
    this.description,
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
    required this.amount,
    this.status,
    required this.isPublished,
    this.imageUrl,
    this.videoUrl,
    this.statusLabel,
    this.deletedAt,
  });

  factory PopulardataData.fromJson(Map<String, dynamic> json) {
    return PopulardataData(
      id: _parseInt(json['id']),
      propertyName: json['property_name'],
      mobileNumber: json['mobile_number'],
      uniqueCode: json['unique_code'],
      actionSlug: json['action_slug'],
      bedrooms: json['bedrooms'],
      bathroom: json['bathroom'],
      furnished: json['furnished'],
      furnishedId: _parseInt(json['furnished_id']),
      subcategory: json['subcategory'],
      slug: json['slug'],
      formType: json['form_type'],
      subcategoryId: _parseInt(json['subcategory_id']),
      state: json['state'],
      stateId: _parseInt(json['state_id']),
      district: json['district'],
      districtId: _parseInt(json['district_id']),
      city: json['city'],
      cityId: _parseInt(json['city_id']),
      maintenance: json['maintenance'],
      maintenanceId: _parseInt(json['maintenance_id']),
      listedBy: json['listed_by'],
      listedById: _parseInt(json['listed_by_id']),
      bhk: json['bhk'],
      bhkId: _parseInt(json['bhk_id']),
      buildingDirection: json['building_direction'],
      buildingDirectionId: _parseInt(json['building_direction_id']),
      address: json['address'],
      description: json['description'],
      superBuiltupArea: _parseNum(json['super_builtup_area']),
      carpetArea: _parseNum(json['carpet_area']),
      floorNo: _parseInt(json['floor_no']),
      totalFloors: _parseInt(json['total_floors']),
      carParking: json['car_parking'],
      bikeParking: json['bike_parking'],
      washRoom: _parseInt(json['wash_room']),
      bachelor: json['bachelor'],
      constructionStatusId: _parseInt(json['construction_status_id']),
      plotArea: _parseNum(json['plot_area']),
      length: _parseNum(json['length']),
      breadth: _parseNum(json['breadth']),
      amount: json['amount']?.toString(),
      status: json['status'],
      isPublished: _parseInt(json['is_published']),
      imageUrl: json['image_url'],
      videoUrl: json['video_url'],
      statusLabel: json['status_label'],
      deletedAt: json['deleted_at'],
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static num? _parseNum(dynamic value) {
    if (value == null) return null;
    if (value is num) return value;
    if (value is String) return num.tryParse(value);
    return null;
  }
}
