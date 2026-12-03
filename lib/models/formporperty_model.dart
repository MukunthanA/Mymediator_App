class PropertyFormUploadModel {
  final String propertyName;
  final String mobileNumber;
  final String address;
  final String description;
  final String amount;
  final int stateId;
  final int districtId;
  final int cityId;
  final int listedById;
  final int buildingDirectionId;
  
  // Optional fields based on property type
  final String? bathroom;
  final String? bedroom;
  final int? furnishedId;
  final String? superBuildArea;
  final String? carpetArea;
  final String? floorNumber;
  final String? totalFloor;
  final String? bikeParking;
  final String? carParking;
  final int? bhkId;
  final int? constructionStatusId;
  final int? maintenanceId;
  final String? bachelor;
  final String? washRoom;
  final String? plotArea;
  final String? cent;
  final String? length;
  final String? breadth;
  
  // Property type identifiers
  final int categoryId;
  final String slug;
  final String propertyType;

  PropertyFormUploadModel({
    required this.propertyName,
    required this.mobileNumber,
    required this.address,
    required this.description,
    required this.amount,
    required this.stateId,
    required this.districtId,
    required this.cityId,
    required this.listedById,
    required this.buildingDirectionId,
    required this.categoryId,
    required this.slug,
    required this.propertyType,
    this.bathroom,
    this.bedroom,
    this.furnishedId,
    this.superBuildArea,
    this.carpetArea,
    this.floorNumber,
    this.totalFloor,
    this.bikeParking,
    this.carParking,
    this.bhkId,
    this.constructionStatusId,
    this.maintenanceId,
    this.bachelor,
    this.washRoom,
    this.plotArea,
    this.cent,
    this.length,
    this.breadth,
  });
}
