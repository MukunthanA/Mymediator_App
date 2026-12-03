class DescripitionPropertyModel {
  final int id;
  final String propertyName;
  final String mobileNumber;
  final String uniqueCode;
  final String actionSlug;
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
  final String? maintenance;
  final int? maintenanceId;
  final String? listedBy;
  final int? listedById;
  final bool? wishlist;
  final String? bhk;
  final int? bhkId;
  final String? buildingDirection;
  final int? buildingDirectionId;
  final String address;
  final String description;
  final double? superBuiltupArea;
  final double? carpetArea;
  final int? floorNo;
  final int? totalFloors;
  final String? carParking;
  final String? bikeParking;
  final String? washRoom;
  final String? bachelor;
  final int? constructionStatusId;
  final double? plotArea;
  final String? cent;
  final double? length;
  final double? breadth;
  final String? amount;
  final String status;
  final int isPublished;
  final List<String> imageUrl;
  final List<String> videoUrl;
  final String statusLabel;
  final String? deletedAt;

  // Additional fields
  final double? averageRating;
  final int? totalRatings;
  final String? vendorName;
  final String? profileImage;
  final String? constructionStatusName;
  final double? latitude;
  final double? longtitude;
  final String? postDate;
  final String? postYear;
  final int? viewCount;
  final int? vendorid;

  DescripitionPropertyModel({
    required this.id,
    required this.propertyName,
    required this.mobileNumber,
    required this.uniqueCode,
    required this.actionSlug,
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
    this.maintenance,
    this.maintenanceId,
    this.listedBy,
    this.listedById,
    this.wishlist,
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
    this.cent,
    this.length,
    this.breadth,
    this.amount,
    required this.status,
    required this.isPublished,
    required this.imageUrl,
    required this.videoUrl,
    required this.statusLabel,
    this.deletedAt,
    this.averageRating,
    this.totalRatings,
    this.vendorName,
    this.profileImage,
    this.constructionStatusName,
    this.latitude,
    this.longtitude,
    this.postDate,
    this.postYear,
    this.viewCount,
    this.vendorid,
  });

  factory DescripitionPropertyModel.fromJson(Map<String, dynamic> json) {
    String _parseToString(dynamic value) {
      if (value == null) return '';
      if (value is List) return value.join(', ');
      return value.toString();
    }

    return DescripitionPropertyModel(
      id: json['id'] ?? 0,
      propertyName: _parseToString(json['property_name']),
      mobileNumber: _parseToString(json['mobile_number']),
      uniqueCode: _parseToString(json['unique_code']),
      actionSlug: _parseToString(json['action_slug']),
      bedrooms: json['bedrooms']?.toString(),
      bathroom: json['bathroom']?.toString(),
      furnished: json['furnished']?.toString(),
      furnishedId: json['furnished_id'],
      subcategory: _parseToString(json['subcategory']),
      slug: _parseToString(json['slug']),
      formType: _parseToString(json['form_type']),
      subcategoryId: json['subcategory_id'] ?? 0,
      state: _parseToString(json['state']),
      stateId: json['state_id'] ?? 0,
      district: _parseToString(json['district']),
      districtId: json['district_id'] ?? 0,
      city: _parseToString(json['city']),
      cityId: json['city_id'] ?? 0,
      maintenance: json['maintenance']?.toString(),
      maintenanceId: json['maintenance_id'],
      listedBy: json['listed_by']?.toString(),
      listedById: json['listed_by_id'],
      wishlist: json['wishlist'] == 1 || json['wishlist'] == true,
      bhk: json['bhk']?.toString(),
      bhkId: json['bhk_id'],
      buildingDirection: json['building_direction']?.toString(),
      buildingDirectionId: json['building_direction_id'],
      address: _parseToString(json['address']),
      description: _parseToString(json['description']),
      superBuiltupArea:
          double.tryParse(json['super_builtup_area']?.toString() ?? ''),
      carpetArea: double.tryParse(json['carpet_area']?.toString() ?? ''),
      floorNo: json['floor_no'],
      totalFloors: json['total_floors'],
      carParking: json['car_parking']?.toString(),
      bikeParking: json['bike_parking']?.toString(),
      washRoom: json['wash_room']?.toString(),
      bachelor: json['bachelor']?.toString(),
      constructionStatusId: json['construction_status_id'],
      plotArea: double.tryParse(
          json['plot_area']?.toString().replaceAll(',', '') ?? ''),
      cent: json['cent']?.toString(),
      length:
          double.tryParse(json['length']?.toString().replaceAll(',', '') ?? ''),
      breadth: double.tryParse(
          json['breadth']?.toString().replaceAll(',', '') ?? ''),
      amount: json['amount']?.toString(),
      isPublished: json['is_published'] ?? 0,
      imageUrl: _parseStringOrList(json['image_url']),
      videoUrl: _parseStringOrList(json['video_url']),
      statusLabel: _parseToString(json['status_label']),
      deletedAt: json['deleted_at'],
      averageRating: double.tryParse(json['average_rating']?.toString() ?? ''),
      totalRatings: int.tryParse(json['total_ratings']?.toString() ?? ''),
      vendorName: json['vendor_name']?.toString(),
      constructionStatusName: json['construction_status_name']?.toString(),
      latitude: double.tryParse(json['latitude']?.toString() ?? ''),
      longtitude: double.tryParse(json['longtitude']?.toString() ?? ''),
      postDate: json['post_date']?.toString(),
      postYear: json['post_year']?.toString(),
      viewCount: int.tryParse(json['view_count']?.toString() ?? ''),
      vendorid: json['vendor_id'],
      profileImage: json['profile_image']?.toString(),
      status: json['status'],
    );
  }

  static List<String> _parseStringOrList(dynamic data) {
    if (data is List) {
      return data.map((e) => e.toString()).toList();
    } else if (data is String && data.isNotEmpty) {
      return data.contains(',')
          ? data.split(',').map((e) => e.trim()).toList()
          : [data.trim()];
    } else {
      return [];
    }
  }
}
