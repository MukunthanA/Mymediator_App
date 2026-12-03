class PostDetailsProModel {
  final bool success;
  final String message;
  final VendorData? vendor;
  final PropertyPaginationData data;

  PostDetailsProModel({
    required this.success,
    required this.message,
    this.vendor,
    required this.data,
  });

  factory PostDetailsProModel.fromJson(Map<String, dynamic> json) {
    // First check if 'data' is a List or a Map
    final propertyData = json['data'];
    List<PropertyItem> properties = [];

    if (propertyData is List) {
      properties = propertyData.map((e) => PropertyItem.fromJson(e)).toList();
    } else if (propertyData is Map<String, dynamic>) {
      // If 'data' is a Map, try to extract the list from it
      if (propertyData['data'] is List) {
        properties = (propertyData['data'] as List)
            .map((e) => PropertyItem.fromJson(e))
            .toList();
      }
    }

    return PostDetailsProModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      vendor:
          json['vendor'] != null ? VendorData.fromJson(json['vendor']) : null,
      data: PropertyPaginationData(
        currentPage: json['current_page'] ?? 1,
        properties: properties,
        nextPageUrl: json['next_page_url'],
        prevPageUrl: json['prev_page_url'],
        lastPage: json['last_page'] ?? 1,
      ),
    );
  }

  List<PropertyItem> get properties => data.properties;
}

class VendorData {
  final String? name;
  final String? profileImage;
  final String? phone;

  VendorData({this.name, this.profileImage, this.phone});

  factory VendorData.fromJson(Map<String, dynamic> json) {
    return VendorData(
      name: json['name'],
      profileImage: json['profile_image'],
      phone: json['phone'],
    );
  }
}

class PropertyPaginationData {
  final int currentPage;
  final List<PropertyItem> properties;
  final String? nextPageUrl;
  final String? prevPageUrl;
  final int lastPage;

  PropertyPaginationData({
    required this.currentPage,
    required this.properties,
    required this.nextPageUrl,
    required this.prevPageUrl,
    required this.lastPage,
  });
}

class PropertyItem {
  final int id;
  final String title;
  final String uniqueCode;
  final String actionSlug;
  final String mobileNumber;
  final String? bedrooms;
  final String? bathroom;
  final String? furnished;
  final int? furnishedId;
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
  final int? maintenanceId;
  final String postDate;
  final String postYear;
  final String listedBy;
  final int? listedById;
  final String bhk;
  final int bhkId;
  final String buildingDirection;
  final int buildingDirectionId;
  final String address;
  final String description;
  final num? area;
  final num? carpetArea;
  final int? floorNo;
  final int? totalFloors;
  final String? carParking;
  final String? bikeParking;
  final String? washRoom;
  final String? bachelor;
  final int? constructionStatusId;
  final num? plotArea;
  final num? length;
  final num? breadth;
  final String? price;
  final String status;
  final int isPublished;
  final String? imageUrl;
  final String? videoUrl;
  final String statusLabel;
  final String? deletedAt;

  PropertyItem({
    required this.id,
    required this.title,
    required this.uniqueCode,
    required this.actionSlug,
    required this.mobileNumber,
    this.bedrooms,
    this.bathroom,
    this.furnished,
    this.furnishedId,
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
    this.maintenanceId,
    required this.postDate,
    required this.postYear,
    required this.listedBy,
    this.listedById,
    required this.bhk,
    required this.bhkId,
    required this.buildingDirection,
    required this.buildingDirectionId,
    required this.address,
    required this.description,
    this.area,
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
    required this.price,
    required this.status,
    required this.isPublished,
    this.imageUrl, // ✅ only this one
    this.videoUrl,
    required this.statusLabel,
    this.deletedAt,
  });

  factory PropertyItem.fromJson(Map<String, dynamic> json) {
    return PropertyItem(
      id: json['id'],
      title: _toStr(json['property_name']) ?? 'No Title',
      uniqueCode: _toStr(json['unique_code']) ?? '',
      actionSlug: _toStr(json['action_slug']) ?? '',
      mobileNumber: _toStr(json['mobile_number']) ?? '',
      bedrooms: _toStr(json['bedrooms']),
      bathroom: _toStr(json['bathroom']),
      furnished: _toStr(json['furnished']),
      furnishedId: json['furnished_id'],
      subcategory: _toStr(json['subcategory']) ?? '',
      slug: _toStr(json['slug']) ?? '',
      formType: _toStr(json['form_type']) ?? '',
      subcategoryId: json['subcategory_id'] ?? 0,
      state: _toStr(json['state']) ?? '',
      stateId: json['state_id'] ?? 0,
      district: _toStr(json['district']) ?? '',
      districtId: json['district_id'] ?? 0,
      city: _toStr(json['city']) ?? '',
      cityId: json['city_id'] ?? 0,
      maintenance: _toStr(json['maintenance']) ?? '',
      maintenanceId: json['maintenance_id'],
      postDate: _toStr(json['post_date']) ?? '',
      postYear: _toStr(json['post_year']) ?? '',
      listedBy: _toStr(json['listed_by']) ?? '',
      listedById: json['listed_by_id'],
      bhk: _toStr(json['bhk']) ?? '',
      bhkId: json['bhk_id'] ?? 0,
      buildingDirection: _toStr(json['building_direction']) ?? '',
      buildingDirectionId: json['building_direction_id'] ?? 0,
      address: _toStr(json['address']) ?? '',
      description: _toStr(json['description']) ?? '',
      area: _toNum(json['super_builtup_area']) ?? _toNum(json['plot_area']),
      carpetArea: _toNum(json['carpet_area']),
      floorNo: json['floor_no'],
      totalFloors: json['total_floors'],
      carParking: _toStr(json['car_parking']),
      bikeParking: _toStr(json['bike_parking']),
      washRoom: _toStr(json['wash_room']),
      bachelor: _toStr(json['bachelor']),
      constructionStatusId: json['construction_status_id'],
      plotArea: _toNum(json['plot_area']),
      length: _toNum(json['length']),
      breadth: _toNum(json['breadth']),
      price: json['amount']?.toString(),
      status: _toStr(json['status']) ?? '',
      isPublished: json['is_published'] ?? 0,
      imageUrl: _toStr(json['image_url']),
      videoUrl: _toStr(json['video_url']),
      statusLabel: _toStr(json['status_label']) ?? '',
      deletedAt: _toStr(json['deleted_at']),
    );
  }
}

/// Converts dynamic to String safely
String? _toStr(dynamic val) {
  return val?.toString();
}

/// Converts dynamic to num safely (null if not a number)
num? _toNum(dynamic val) {
  if (val == null) return null;
  if (val is num) return val;
  if (val is String) return num.tryParse(val);
  return null;
}
