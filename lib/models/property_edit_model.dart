class PropertyEditModel {
  final bool status;
  final String message;
  final PropertyData data;

  PropertyEditModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory PropertyEditModel.fromJson(Map<String, dynamic> json) {
    return PropertyEditModel(
      status: json['status'],
      message: json['message'],
      data: PropertyData.fromJson(json['data']),
    );
  }
}

class PropertyData {
  final int actionId;
  final String propertyName;
  final String mobileNumber;
  final int? bedrooms;
  final int? bathroom;
  final String address;
  final int subcategoryId;
  final String subcategory;
  final String slug;
  final String formType;
  final int? furnishedId;
  final int stateId;
  final int districtId;
  final int cityId;
  final int? maintenanceId;
  final int listedBy;
  final int? superBuiltupArea;
  final int? carpetArea;
  final String? bachelor;
  final int? washRoom;
  final int? floorNo;
  final int? totalFloors;
  final int? buildingDirectionId;
  final int amount;
  final String description;
  final int? carParking;
  final int? bikeParking;
  final int? bhkId;
  final int? constructionStatusId;
  final int plotArea;
  final String? cent;
  final int length;
  final int breadth;
  final String status;
  final int isPublished;
  final double? latitude;
  final double? longitude;
  final List<PropertyImage> images;
  final List<PropertyVideo> videos;

  PropertyData({
    required this.actionId,
    required this.propertyName,
    required this.mobileNumber,
    this.bedrooms,
    this.bathroom,
    required this.address,
    required this.subcategoryId,
    required this.subcategory,
    required this.slug,
    required this.formType,
    this.furnishedId,
    required this.stateId,
    required this.districtId,
    required this.cityId,
    this.maintenanceId,
    required this.listedBy,
    this.superBuiltupArea,
    this.carpetArea,
    this.bachelor,
    this.washRoom,
    this.floorNo,
    this.totalFloors,
    this.buildingDirectionId,
    required this.amount,
    required this.description,
    this.carParking,
    this.bikeParking,
    this.bhkId,
    this.constructionStatusId,
    required this.plotArea,
    this.cent,
    required this.length,
    required this.breadth,
    required this.status,
    required this.isPublished,
    this.latitude,
    this.longitude,
    required this.images,
    required this.videos,
  });

  factory PropertyData.fromJson(Map<String, dynamic> json) {
    return PropertyData(
      actionId: int.tryParse(json['action_id'].toString()) ?? 0,
      propertyName: json['property_name'] ?? '',
      mobileNumber: json['mobile_number'] ?? '',
      bedrooms: json['bedrooms'] != null
          ? int.tryParse(json['bedrooms'].toString())
          : null,
      bathroom: json['bathroom'] != null
          ? int.tryParse(json['bathroom'].toString())
          : null,
      address: json['address'] ?? '',
      subcategoryId: int.tryParse(json['subcategory_id'].toString()) ?? 0,
      subcategory: json['subcategory'] ?? '',
      slug: json['slug'] ?? '',
      formType: json['form_type'] ?? '',
      furnishedId: json['furnished_id'] != null
          ? int.tryParse(json['furnished_id'].toString())
          : null,
      stateId: int.tryParse(json['state_id'].toString()) ?? 0,
      districtId: int.tryParse(json['district_id'].toString()) ?? 0,
      cityId: int.tryParse(json['city_id'].toString()) ?? 0,
      maintenanceId: json['maintenance_id'] != null
          ? int.tryParse(json['maintenance_id'].toString())
          : null,
      listedBy: int.tryParse(json['listed_by'].toString()) ?? 0,
      superBuiltupArea: json['super_builtup_area'] != null
          ? int.tryParse(json['super_builtup_area'].toString())
          : null,
      carpetArea: json['carpet_area'] != null
          ? int.tryParse(json['carpet_area'].toString())
          : null,
      bachelor: json['bachelor']?.toLowerCase(),
      washRoom: json['wash_room'] != null
          ? int.tryParse(json['wash_room'].toString())
          : null,
      floorNo: json['floor_no'] != null
          ? int.tryParse(json['floor_no'].toString())
          : null,
      totalFloors: json['total_floors'] != null
          ? int.tryParse(json['total_floors'].toString())
          : null,
      buildingDirectionId: json['building_direction_id'] != null
          ? int.tryParse(json['building_direction_id'].toString())
          : null,
      amount: int.tryParse(json['amount'].toString()) ?? 0,
      description: json['description'] ?? '',
      carParking: json['car_parking'] != null
          ? int.tryParse(json['car_parking'].toString())
          : null,
      bikeParking: json['bike_parking'] != null
          ? int.tryParse(json['bike_parking'].toString())
          : null,
      bhkId: json['bhk_id'] != null
          ? int.tryParse(json['bhk_id'].toString())
          : null,
      constructionStatusId: json['construction_status_id'] != null
          ? int.tryParse(json['construction_status_id'].toString())
          : null,
      plotArea: int.tryParse(json['plot_area'].toString()) ?? 0,
      cent: json['cent']?.toString(),
      length: int.tryParse(json['length'].toString()) ?? 0,
      breadth: int.tryParse(json['breadth'].toString()) ?? 0,
      status: json['status'] ?? '',
      isPublished: int.tryParse(json['is_published'].toString()) ?? 0,
      latitude: json['latitude'] != null
          ? double.tryParse(json['latitude'].toString())
          : null,
      longitude: json['longitude'] != null
          ? double.tryParse(json['longitude'].toString())
          : null,
      images: (json['images'] as List)
          .map((e) => PropertyImage.fromJson(e))
          .toList(),
      videos: (json['videos'] as List)
          .map((e) => PropertyVideo.fromJson(e))
          .toList(),
    );
  }
}

class PropertyImage {
  final int mediaImageId;
  final String url;

  PropertyImage({
    required this.mediaImageId,
    required this.url,
  });

  factory PropertyImage.fromJson(Map<String, dynamic> json) {
    return PropertyImage(
      mediaImageId: int.tryParse(json['media_image_id'].toString()) ?? 0,
      url: json['url'] ?? '',
    );
  }
}

class PropertyVideo {
  final int mediaVideoId;
  final String url;

  PropertyVideo({
    required this.mediaVideoId,
    required this.url,
  });

  factory PropertyVideo.fromJson(Map<String, dynamic> json) {
    return PropertyVideo(
      mediaVideoId: int.tryParse(json['media_video_id'].toString()) ?? 0,
      url: json['url'] ?? '',
    );
  }
}
