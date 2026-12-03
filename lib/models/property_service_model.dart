class PropertyServiceResponse {
  final bool success;
  final String message;
  final PropertyServiceData data;

  PropertyServiceResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory PropertyServiceResponse.fromJson(Map<String, dynamic> json) {
    return PropertyServiceResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: PropertyServiceData.fromJson(json['data'] ?? {}),
    );
  }
}

class PropertyServiceData {
  final int currentPage;
  final List<PropertyService> data;
  final String? firstPageUrl;
  final int? from;
  final int lastPage;
  final String? lastPageUrl;
  final List<PageLink> links;
  final String? nextPageUrl;
  final String path;
  final int perPage;
  final String? prevPageUrl;
  final int? to;
  final int total;

  PropertyServiceData({
    required this.currentPage,
    required this.data,
    required this.firstPageUrl,
    required this.from,
    required this.lastPage,
    required this.lastPageUrl,
    required this.links,
    required this.nextPageUrl,
    required this.path,
    required this.perPage,
    required this.prevPageUrl,
    required this.to,
    required this.total,
  });

  factory PropertyServiceData.fromJson(Map<String, dynamic> json) {
    final propertyList = (json['data'] as List<dynamic>?)
            ?.map((x) => PropertyService.fromJson(x))
            .toList() ??
        [];

    return PropertyServiceData(
      currentPage: json['current_page'] ?? 1,
      data: propertyList,
      firstPageUrl: json['first_page_url'],
      from: json['from'],
      lastPage: json['last_page'] ?? 1,
      lastPageUrl: json['last_page_url'],
      links: List<PageLink>.from(
        (json['links'] ?? []).map((x) => PageLink.fromJson(x)),
      ),
      nextPageUrl: json['next_page_url'],
      path: json['path'] ?? '',
      perPage: json['per_page'] is int
          ? json['per_page']
          : int.tryParse(json['per_page'].toString()) ?? 0,
      prevPageUrl: json['prev_page_url'],
      to: json['to'],
      total: json['total'] ?? 0,
    );
  }
}

class PageLink {
  final String? url;
  final String label;
  final bool active;

  PageLink({
    required this.url,
    required this.label,
    required this.active,
  });

  factory PageLink.fromJson(Map<String, dynamic> json) {
    return PageLink(
      url: json['url'],
      label: json['label'] ?? '',
      active: json['active'] ?? false,
    );
  }
}

class PropertyService {
  final int id;
  final String? propertyName;
  final String? formType;
  final String? mobileNumber;
  final String? bedrooms;
  final int averageRating;
  final int totalRatings;
  final String? bathroom;
  final String? uniqueCode;
  final String? actionSlug;
  final String? year;
  final String? furnished;
  final int furnishedId;
  final String? subcategory;
  final String? categoryName;
  final String? slug;
  final int subcategoryId;
  final int stateId;
  final String? state;
  final String? district;
  final String? city;
  final int districtId;
  final int cityId;
  final String? maintenance;
  final int maintenanceId;
  final String? listedBy;
  final int listedById;
  final String? bhk;
  final int bhkId;
  final String? buildingDirection;
  final int buildingDirectionId;
  final String? address;
  final String? description;
  final int superBuiltupArea;
  final int carpetArea;
  final int floorNo;
  final int totalFloors;
  final String? carParking;
  final String? bikeParking;
  final String? washRoom;
  final String? bachelor;
  final int constructionStatusId;
  final String? vendorName;
  final int vendorId;
  final String? profileImage;
  final String? constructionStatusName;
  final String? latitude;
  final String? longtitude;
  final String? postDate;
  final String? postYear;
  final dynamic plotArea;
  final dynamic length;
  final dynamic breadth;
  final double amount;
  final String? status;
  final int isPublished;
  final String? imageUrl;
  final String? videoUrl;
  final String? statusLabel;
  final dynamic deletedAt;
  final int viewCount;

  PropertyService({
    required this.id,
    required this.propertyName,
    required this.formType,
    required this.mobileNumber,
    required this.bedrooms,
    required this.averageRating,
    required this.totalRatings,
    required this.bathroom,
    required this.uniqueCode,
    required this.actionSlug,
    required this.year,
    required this.furnished,
    required this.furnishedId,
    required this.subcategory,
    required this.categoryName,
    required this.slug,
    required this.subcategoryId,
    required this.stateId,
    required this.state,
    required this.district,
    required this.city,
    required this.districtId,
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
    required this.bachelor,
    required this.constructionStatusId,
    required this.vendorName,
    required this.vendorId,
    required this.profileImage,
    required this.constructionStatusName,
    required this.latitude,
    required this.longtitude,
    required this.postDate,
    required this.postYear,
    required this.plotArea,
    required this.length,
    required this.breadth,
    required this.amount,
    required this.status,
    required this.isPublished,
    required this.imageUrl,
    required this.videoUrl,
    required this.statusLabel,
    required this.deletedAt,
    required this.viewCount,
  });

  factory PropertyService.fromJson(Map<String, dynamic> json) {
    return PropertyService(
      id: json['id'] ?? 0,
      propertyName: json['property_name'],
      formType: json['form_type'],
      mobileNumber: json['mobile_number'],
      bedrooms: json['bedrooms']?.toString(),
      averageRating: (json['average_rating'] as num?)?.toInt() ?? 0,
      totalRatings: (json['total_ratings'] as num?)?.toInt() ?? 0,
      bathroom: json['bathroom']?.toString(),
      uniqueCode: json['unique_code'],
      actionSlug: json['action_slug'],
      year: json['year']?.toString(),
      furnished: json['furnished']?.toString(),
      furnishedId: (json['furnished_id'] as num?)?.toInt() ?? 0,
      subcategory: json['subcategory'],
      categoryName: json['category_name'],
      slug: json['slug'],
      subcategoryId: (json['subcategory_id'] as num?)?.toInt() ?? 0,
      stateId: (json['state_id'] as num?)?.toInt() ?? 0,
      state: json['state'],
      district: json['district'],
      city: json['city'],
      districtId: (json['district_id'] as num?)?.toInt() ?? 0,
      cityId: (json['city_id'] as num?)?.toInt() ?? 0,
      maintenance: json['maintenance']?.toString(),
      maintenanceId: (json['maintenance_id'] as num?)?.toInt() ?? 0,
      listedBy: json['listed_by']?.toString(),
      listedById: (json['listed_by_id'] as num?)?.toInt() ?? 0,
      bhk: json['bhk']?.toString(),
      bhkId: (json['bhk_id'] as num?)?.toInt() ?? 0,
      buildingDirection: json['building_direction']?.toString(),
      buildingDirectionId:
          (json['building_direction_id'] as num?)?.toInt() ?? 0,
      address: json['address'],
      description: json['description'],
      superBuiltupArea: (json['super_builtup_area'] as num?)?.toInt() ?? 0,
      carpetArea: (json['carpet_area'] as num?)?.toInt() ?? 0,
      floorNo: (json['floor_no'] as num?)?.toInt() ?? 0,
      totalFloors: (json['total_floors'] as num?)?.toInt() ?? 0,
      carParking: json['car_parking']?.toString(),
      bikeParking: json['bike_parking']?.toString(),
      washRoom: json['wash_room']?.toString(),
      bachelor: json['bachelor']?.toString(),
      constructionStatusId:
          (json['construction_status_id'] as num?)?.toInt() ?? 0,
      vendorName: json['vendor_name'],
      vendorId: (json['vendor_id'] as num?)?.toInt() ?? 0,
      profileImage: json['profile_image'],
      constructionStatusName: json['construction_status_name'],
      latitude: json['latitude'],
      longtitude: json['longtitude'],
      postDate: json['post_date'],
      postYear: json['post_year'],
      plotArea: json['plot_area'],
      length: json['length'],
      breadth: json['breadth'],
      amount: double.tryParse(json['amount'].toString().replaceAll(',', '')) ?? 0.0,
      status: json['status'],
      isPublished: (json['is_published'] as num?)?.toInt() ?? 0,
      imageUrl: json['image_url'],
      videoUrl: json['video_url'],
      statusLabel: json['status_label'],
      deletedAt: json['deleted_at'],
      viewCount: (json['view_count'] as num?)?.toInt() ?? 0,
    );
  }
}
