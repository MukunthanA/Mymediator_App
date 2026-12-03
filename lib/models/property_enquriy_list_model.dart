class PropertyEnquiryListModel {
  final int id;
  final String enquirableType;
  final int enquirableId;
  final String name;
  final String mobileNumber;
  final String whatsappNumber;
  final String email;
  final String message;
  final int userId;
  final String createdAt;
  final String updatedAt;
  final Enquirable? enquirable;

  PropertyEnquiryListModel({
    required this.id,
    required this.enquirableType,
    required this.enquirableId,
    required this.name,
    required this.mobileNumber,
    required this.whatsappNumber,
    required this.email,
    required this.message,
    required this.userId,
    required this.createdAt,
    required this.updatedAt,
    this.enquirable,
  });

  factory PropertyEnquiryListModel.fromJson(Map<String, dynamic> json) {
    // DEBUG: Print the enquirable data
    print('Parsing enquirable from JSON: ${json['enquirable']}');

    Enquirable? enquirableObj;
    if (json['enquirable'] != null) {
      try {
        enquirableObj = Enquirable.fromJson(json['enquirable']);
        print('Successfully parsed enquirable: ${enquirableObj.propertyName}');
      } catch (e) {
        print('Error parsing enquirable: $e');
        print('Enquirable data: ${json['enquirable']}');
      }
    } else {
      print('Enquirable is null in JSON');
    }

    return PropertyEnquiryListModel(
      id: toInt(json['id']) ?? 0,
      enquirableType: _parseString(json['enquirable_type']),
      enquirableId: toInt(json['enquirable_id']) ?? 0,
      name: _parseString(json['name']),
      mobileNumber: _parseString(json['mobile_number']),
      whatsappNumber: _parseString(json['whatsapp_number']),
      email: _parseString(json['email']),
      message: _parseString(json['message']),
      userId: toInt(json['user_id']) ?? 0,
      createdAt: _parseString(json['created_at']),
      updatedAt: _parseString(json['updated_at']),
      enquirable: enquirableObj,
    );
  }

  // Helper method to get property name safely
  String get propertyName {
    return enquirable?.propertyName ?? 'Property name not available';
  }

  // Helper method to get property address safely
  String get propertyAddress {
    return enquirable?.address ?? 'Address not available';
  }

  // Helper method to check if enquirable data exists
  bool get hasPropertyDetails {
    return enquirable != null;
  }
}

// UPDATED ENQUIRABLE MODEL WITH BETTER ERROR HANDLING
class Enquirable {
  final int id;
  final String propertyName;
  final String uniqueCode;
  final String slug;
  final String actionsulg;
  final int viewCount;
  final String mobileNumber;
  final String bedrooms;
  final String bathroom;
  final String address;
  final int stateId;
  final int districtId;
  final int cityId;
  final int? furnishedId;
  final int? subcategoryId;
  final int? buildingDirectionId;
  final int? constructionStatusId;
  final int? superBuiltupArea;
  final int? carpetArea;
  final int? floorNo;
  final int? totalFloors;
  final int? amount;
  final String? description;
  final String? carParking;
  final String? bikeParking;
  final int? bhkId;
  final int? maintenanceId;
  final String? bachelor;
  final String? status;
  final int? isPublished;
  final int? userId;
  final String? imageUrl; // ✅ New field for image

  Enquirable({
    required this.id,
    required this.propertyName,
    required this.uniqueCode,
    required this.slug,
    required this.viewCount,
    required this.mobileNumber,
    required this.bedrooms,
    required this.bathroom,
    required this.address,
    required this.stateId,
    required this.districtId,
    required this.cityId,
    this.furnishedId,
    this.subcategoryId,
    this.buildingDirectionId,
    this.constructionStatusId,
    this.superBuiltupArea,
    required this.actionsulg,
    this.carpetArea,
    this.floorNo,
    this.totalFloors,
    this.amount,
    this.description,
    this.carParking,
    this.bikeParking,
    this.bhkId,
    this.maintenanceId,
    this.bachelor,
    this.status,
    this.isPublished,
    this.userId,
    this.imageUrl, // ✅ Add in constructor
  });

  factory Enquirable.fromJson(Map<String, dynamic> json) {
    return Enquirable(
      id: toInt(json['id']) ?? 0,
      propertyName: _parseString(json['property_name'] ?? json['title'] ?? json['name']),
      uniqueCode: _parseString(json['unique_code']),
      slug: _parseString(json['slug']),
      viewCount: toInt(json['view_count']) ?? 0,
      mobileNumber: _parseString(json['mobile_number']),
      bedrooms: _parseString(json['bedrooms']),
      bathroom: _parseString(json['bathroom']),
      address: _parseString(json['address']),
      actionsulg: _parseString(json['action_slug'] ?? json['actionslug'] ?? json['slug']),
      stateId: toInt(json['state_id']) ?? 0,
      districtId: toInt(json['district_id']) ?? 0,
      cityId: toInt(json['city_id']) ?? 0,
      furnishedId: toInt(json['furnished_id']),
      subcategoryId: toInt(json['subcategory_id']),
      buildingDirectionId: toInt(json['building_direction_id']),
      constructionStatusId: toInt(json['construction_status_id']),
      superBuiltupArea: toInt(json['super_builtup_area']),
      carpetArea: toInt(json['carpet_area']),
      floorNo: toInt(json['floor_no']),
      totalFloors: toInt(json['total_floors']),
      amount: toInt(json['amount'] ?? json['price']),
      description: _parseString(json['description']),
      carParking: _parseString(json['car_parking']),
      bikeParking: _parseString(json['bike_parking']),
      bhkId: toInt(json['bhk_id']),
      maintenanceId: toInt(json['maintenance_id']),
      bachelor: _parseString(json['bachelor']),
      status: _parseString(json['status']),
      isPublished: toInt(json['is_published']),
      userId: toInt(json['user_id']),
      imageUrl: _parseString(json['image_url'] ?? (json['images'] is List && (json['images'] as List).isNotEmpty ? json['images'][0] : null)),
    );
  }
}

// 🔧 Reusable safe string parsing
String _parseString(dynamic value) {
  if (value == null) return '';
  return value.toString();
}

// 🔧 Reusable safe int parsing
int? toInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is String) return int.tryParse(value);
  return null;
}
