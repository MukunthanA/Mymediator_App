import 'dart:convert';

WishlistPropertyModel wishlistPropertyModelFromJson(String str) =>
    WishlistPropertyModel.fromJson(json.decode(str));

int? _parseInt(dynamic val) {
  if (val == null) return null;
  if (val is int) return val;
  if (val is double) return val.toInt();
  if (val is String) {
    final clean = val.replaceAll(',', '').trim();
    return int.tryParse(clean) ?? double.tryParse(clean)?.toInt();
  }
  return null;
}

double? _parseDouble(dynamic val) {
  if (val == null) return null;
  if (val is double) return val;
  if (val is int) return val.toDouble();
  if (val is String) {
    final clean = val.replaceAll(',', '').trim();
    return double.tryParse(clean);
  }
  return null;
}

String? _extractImageUrl(Map<String, dynamic> json) {
  final direct = json["image_url"] ?? json["image"] ?? json["imageUrl"];
  if (direct != null && direct.toString().trim().isNotEmpty) {
    return direct.toString();
  }
  if (json["images"] is List && (json["images"] as List).isNotEmpty) {
    final first = (json["images"] as List).first;
    if (first is Map && first.containsKey("image_url")) {
      return first["image_url"]?.toString();
    }
    return first?.toString();
  }
  return null;
}

// ROOT MODEL
class WishlistPropertyModel {
  final bool success;
  final WishlistData data;

  WishlistPropertyModel({
    required this.success,
    required this.data,
  });

  factory WishlistPropertyModel.fromJson(Map<String, dynamic> json) {
    WishlistData wishlistData;
    if (json["data"] is Map<String, dynamic>) {
      wishlistData = WishlistData.fromJson(json["data"]);
    } else if (json["data"] is List) {
      wishlistData = WishlistData(
        data: (json["data"] as List)
            .whereType<Map<String, dynamic>>()
            .map((x) => WishlistItem.fromJson(x))
            .toList(),
      );
    } else {
      wishlistData = WishlistData(data: []);
    }
    return WishlistPropertyModel(
      success: json["success"] ?? true,
      data: wishlistData,
    );
  }
}

// PAGINATED DATA
class WishlistData {
  final int? currentPage;
  final List<WishlistItem> data;
  final int? from;
  final int? lastPage;
  final String? path;
  final int? perPage;
  final int? to;
  final int? total;

  WishlistData({
    this.currentPage,
    required this.data,
    this.from,
    this.lastPage,
    this.path,
    this.perPage,
    this.to,
    this.total,
  });

  factory WishlistData.fromJson(Map<String, dynamic> json) {
    List<dynamic> rawList = [];
    if (json["data"] is List) {
      rawList = json["data"];
    } else if (json["items"] is List) {
      rawList = json["items"];
    }
    return WishlistData(
      currentPage: _parseInt(json["current_page"]),
      data: rawList
          .whereType<Map<String, dynamic>>()
          .map((x) => WishlistItem.fromJson(x))
          .toList(),
      from: _parseInt(json["from"]),
      lastPage: _parseInt(json["last_page"]),
      path: json["path"]?.toString(),
      perPage: _parseInt(json["per_page"]),
      to: _parseInt(json["to"]),
      total: _parseInt(json["total"]),
    );
  }
}

// ITEM WRAPPER
class WishlistItem {
  final int? id;
  final String? formType;
  final dynamic wishable;

  WishlistItem({
    this.id,
    this.formType,
    this.wishable,
  });

  factory WishlistItem.fromJson(Map<String, dynamic> json) {
    // 1. Determine target map containing item attributes (nested in wishable or flat)
    final Map<String, dynamic> dataMap =
        (json["wishable"] is Map<String, dynamic>)
            ? Map<String, dynamic>.from(json["wishable"])
            : Map<String, dynamic>.from(json);

    // Merge in any top-level fields that might be useful
    if (json["wishable"] is Map<String, dynamic>) {
      if (!dataMap.containsKey("id") || dataMap["id"] == null) {
        dataMap["id"] = json["wishable_id"] ?? json["id"];
      }
      if (!dataMap.containsKey("form_type") || dataMap["form_type"] == null) {
        dataMap["form_type"] = json["form_type"] ?? json["wishable_type"];
      }
    }

    // 2. Identify the category
    String rawType = (dataMap["form_type"] ??
            json["form_type"] ??
            json["wishable_type"] ??
            dataMap["wishable_type"] ??
            "")
        .toString()
        .toLowerCase();

    String normalizedType = "";
    if (rawType.contains("prop")) {
      normalizedType = "property";
    } else if (rawType.contains("car")) {
      normalizedType = "car";
    } else if (rawType.contains("bike")) {
      normalizedType = "bike";
    } else if (rawType.contains("elect")) {
      normalizedType = "electronics";
    } else {
      // Fallback heuristics based on distinctive attributes
      if (dataMap.containsKey("property_name") ||
          dataMap.containsKey("bedrooms") ||
          dataMap.containsKey("bhk")) {
        normalizedType = "property";
      } else if (dataMap.containsKey("fuel_type") ||
          dataMap.containsKey("transmission") ||
          dataMap.containsKey("kilometers")) {
        normalizedType = "car";
      } else if (dataMap.containsKey("engine_cc")) {
        normalizedType = "bike";
      } else if (dataMap.containsKey("specifications") ||
          dataMap.containsKey("features")) {
        normalizedType = "electronics";
      } else {
        normalizedType = "property";
      }
    }

    dynamic parsed;
    try {
      switch (normalizedType) {
        case "property":
          parsed = Property.fromJson(dataMap);
          break;
        case "car":
          parsed = Car.fromJson(dataMap);
          break;
        case "bike":
          parsed = Bike.fromJson(dataMap);
          break;
        case "electronics":
          parsed = Electronic.fromJson(dataMap);
          break;
        default:
          parsed = Property.fromJson(dataMap);
      }
    } catch (e) {
      print("Error parsing wishable of type $normalizedType: $e");
      try {
        parsed = Property.fromJson(dataMap);
      } catch (_) {
        parsed = null;
      }
    }

    return WishlistItem(
      id: _parseInt(json["id"]) ?? _parseInt(dataMap["id"]),
      formType: normalizedType,
      wishable: parsed,
    );
  }
}

// PROPERTY MODEL
class Property {
  final int? id;
  final String? propertyName;
  final String? mobileNumber;
  final String? bedrooms;
  final double? averageRating;
  final int? totalRatings;
  final String? bathroom;
  final String? uniqueCode;
  final String? actionSlug;
  final String? furnished;
  final int? furnishedId;
  final String? subcategory;
  final String? categoryName;
  final String? slug;
  final int? subcategoryId;
  final int? stateId;
  final String? state;
  final String? district;
  final String? city;
  final int? districtId;
  final int? cityId;
  final String? maintenance;
  final int? maintenanceId;
  final String? listedBy;
  final int? listedById;
  final String? bhk;
  final int? bhkId;
  final String? buildingDirection;
  final int? buildingDirectionId;
  final String? address;
  final String? description;
  final int? superBuiltupArea;
  final int? carpetArea;
  final int? floorNo;
  final int? totalFloors;
  final String? carParking;
  final String? bikeParking;
  final int? washRoom;
  final bool? bachelor;
  final int? constructionStatusId;
  final String? vendorName;
  final int? vendorId;
  final String? profileImage;
  final String? constructionStatusName;
  final double? latitude;
  final double? longitude;
  final String? postDate;
  final String? postYear;
  final int? plotArea;
  final int? length;
  final int? breadth;
  final int? amount;
  final String? status;
  final bool? isPublished;
  final String? image;
  final String? videoUrl;
  final String? statusLabel;
  final String? deletedAt;
  final int? viewCount;

  Property({
    this.id,
    this.propertyName,
    this.mobileNumber,
    this.bedrooms,
    this.averageRating,
    this.totalRatings,
    this.bathroom,
    this.uniqueCode,
    this.actionSlug,
    this.furnished,
    this.furnishedId,
    this.subcategory,
    this.categoryName,
    this.slug,
    this.subcategoryId,
    this.stateId,
    this.state,
    this.district,
    this.city,
    this.districtId,
    this.cityId,
    this.maintenance,
    this.maintenanceId,
    this.listedBy,
    this.listedById,
    this.bhk,
    this.bhkId,
    this.buildingDirection,
    this.buildingDirectionId,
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
    this.vendorName,
    this.vendorId,
    this.profileImage,
    this.constructionStatusName,
    this.latitude,
    this.longitude,
    this.postDate,
    this.postYear,
    this.plotArea,
    this.length,
    this.breadth,
    this.amount,
    this.status,
    this.isPublished,
    this.image,
    this.videoUrl,
    this.statusLabel,
    this.deletedAt,
    this.viewCount,
  });

  String? get imageUrl => image;
  String? get title => propertyName;

  factory Property.fromJson(Map<String, dynamic> json) => Property(
        id: _parseInt(json["id"]),
        propertyName: json["property_name"]?.toString(),
        mobileNumber: json["mobile_number"]?.toString(),
        bedrooms: json["bedrooms"]?.toString(),
        averageRating: _parseDouble(json["average_rating"]) ?? 0.0,
        totalRatings: _parseInt(json["total_ratings"]),
        bathroom: json["bathroom"]?.toString(),
        uniqueCode: json["unique_code"]?.toString(),
        actionSlug: json["action_slug"]?.toString(),
        furnished: json["furnished"]?.toString(),
        furnishedId: _parseInt(json["furnished_id"]),
        subcategory: json["subcategory"]?.toString(),
        categoryName: json["category_name"]?.toString(),
        slug: json["slug"]?.toString(),
        subcategoryId: _parseInt(json["subcategory_id"]),
        stateId: _parseInt(json["state_id"]),
        state: json["state"]?.toString(),
        district: json["district"]?.toString(),
        city: json["city"]?.toString(),
        districtId: _parseInt(json["district_id"]),
        cityId: _parseInt(json["city_id"]),
        maintenance: json["maintenance"]?.toString(),
        maintenanceId: _parseInt(json["maintenance_id"]),
        listedBy: json["listed_by"]?.toString(),
        listedById: _parseInt(json["listed_by_id"]),
        bhk: json["bhk"]?.toString(),
        bhkId: _parseInt(json["bhk_id"]),
        buildingDirection: json["building_direction"]?.toString(),
        buildingDirectionId: _parseInt(json["building_direction_id"]),
        address: json["address"]?.toString(),
        description: json["description"]?.toString(),
        superBuiltupArea: _parseInt(json["super_builtup_area"]),
        carpetArea: _parseInt(json["carpet_area"]),
        floorNo: _parseInt(json["floor_no"]),
        totalFloors: _parseInt(json["total_floors"]),
        carParking: json["car_parking"]?.toString(),
        bikeParking: json["bike_parking"]?.toString(),
        washRoom: _parseInt(json["wash_room"]),
        bachelor: json["bachelor"] == null
            ? null
            : json["bachelor"].toString().toLowerCase() == "true" ||
                json["bachelor"] == 1,
        constructionStatusId: _parseInt(json["construction_status_id"]),
        vendorName: json["vendor_name"]?.toString(),
        vendorId: _parseInt(json["vendor_id"]),
        profileImage: json["profile_image"]?.toString(),
        constructionStatusName: json["construction_status_name"]?.toString(),
        latitude: _parseDouble(json["latitude"]),
        longitude: _parseDouble(json["longtitude"] ?? json["longitude"]),
        postDate: json["post_date"]?.toString(),
        postYear: json["post_year"]?.toString(),
        plotArea: _parseInt(json["plot_area"]),
        length: _parseInt(json["length"]),
        breadth: _parseInt(json["breadth"]),
        amount: _parseInt(json["amount"]),
        status: json["status"]?.toString(),
        isPublished: json["is_published"] == 1 ||
            json["is_published"].toString().toLowerCase() == "true",
        image: _extractImageUrl(json),
        videoUrl: json["video_url"]?.toString(),
        statusLabel: json["status_label"]?.toString(),
        deletedAt: json["deleted_at"]?.toString(),
        viewCount: _parseInt(json["view_count"]),
      );
}

// CAR MODEL
class Car {
  final int? id;
  final String? uniqueCode;
  final double? averageRating;
  final int? totalRatings;
  final String? title;
  final String? formType;
  final String? actionSlug;
  final String? brandName;
  final int? brandId;
  final String? modelName;
  final int? modelId;
  final String? subcategory;
  final int? subcategoryId;
  final String? vendorName;
  final int? vendorId;
  final String? profileImage;
  final String? postDate;
  final String? postYear;
  final String? year;
  final int? kilometers;
  final String? fuelType;
  final int? fuelTypeId;
  final String? transmission;
  final int? transmissionId;
  final String? numberOfOwner;
  final int? numberOfOwnerId;
  final String? price;
  final String? description;
  final String? state;
  final int? stateId;
  final String? district;
  final int? districtId;
  final String? city;
  final int? cityId;
  final String? address;
  final String? mobileNumber;
  final bool? isPublished;
  final double? latitude;
  final double? longitude;
  final String? imageUrl;
  final String? videoUrl;
  final String? status;
  final String? statusLabel;
  final String? deletedAt;
  final int? viewCount;

  Car({
    this.id,
    this.uniqueCode,
    this.averageRating,
    this.totalRatings,
    this.title,
    this.formType,
    this.actionSlug,
    this.brandName,
    this.brandId,
    this.modelName,
    this.modelId,
    this.subcategory,
    this.subcategoryId,
    this.vendorName,
    this.vendorId,
    this.profileImage,
    this.postDate,
    this.postYear,
    this.year,
    this.kilometers,
    this.fuelType,
    this.fuelTypeId,
    this.transmission,
    this.transmissionId,
    this.numberOfOwner,
    this.numberOfOwnerId,
    this.price,
    this.description,
    this.state,
    this.stateId,
    this.district,
    this.districtId,
    this.city,
    this.cityId,
    this.address,
    this.mobileNumber,
    this.isPublished,
    this.latitude,
    this.longitude,
    this.imageUrl,
    this.videoUrl,
    this.status,
    this.statusLabel,
    this.deletedAt,
    this.viewCount,
  });

  String? get image => imageUrl;
  String? get propertyName => title;

  factory Car.fromJson(Map<String, dynamic> json) => Car(
        id: _parseInt(json["id"]),
        uniqueCode: json["unique_code"]?.toString(),
        averageRating: _parseDouble(json["average_rating"]) ?? 0.0,
        totalRatings: _parseInt(json["total_ratings"]),
        title: (json["title"] ?? json["property_name"])?.toString(),
        formType: json["form_type"]?.toString(),
        actionSlug: json["action_slug"]?.toString(),
        brandName: (json["brand_name"] ?? json["brand"])?.toString(),
        brandId: _parseInt(json["brand_id"]),
        modelName: (json["model_name"] ?? json["model"])?.toString(),
        modelId: _parseInt(json["model_id"]),
        subcategory: json["subcategory"]?.toString(),
        subcategoryId: _parseInt(json["subcategory_id"]),
        vendorName: json["vendor_name"]?.toString(),
        vendorId: _parseInt(json["vendor_id"]),
        profileImage: json["profile_image"]?.toString(),
        postDate: json["post_date"]?.toString(),
        postYear: json["post_year"]?.toString(),
        year: json["year"]?.toString(),
        kilometers: _parseInt(json["kilometers"]),
        fuelType: json["fuel_type"]?.toString(),
        fuelTypeId: _parseInt(json["fuel_type_id"]),
        transmission: json["transmission"]?.toString(),
        transmissionId: _parseInt(json["transmission_id"]),
        numberOfOwner: json["number_of_owner"]?.toString(),
        numberOfOwnerId: _parseInt(json["number_of_owner_id"]),
        price: json["amount"]?.toString() ?? json["price"]?.toString(),
        description: json["description"]?.toString(),
        state: json["state"]?.toString(),
        stateId: _parseInt(json["state_id"]),
        district: json["district"]?.toString(),
        districtId: _parseInt(json["district_id"]),
        city: json["city"]?.toString(),
        cityId: _parseInt(json["city_id"]),
        address: json["address"]?.toString(),
        mobileNumber: json["mobile_number"]?.toString(),
        isPublished: json["is_published"] == 1 ||
            json["is_published"].toString().toLowerCase() == "true",
        latitude: _parseDouble(json["latitude"]),
        longitude: _parseDouble(json["longtitude"] ?? json["longitude"]),
        imageUrl: _extractImageUrl(json),
        videoUrl: json["video_url"]?.toString(),
        status: json["status"]?.toString(),
        statusLabel: json["status_label"]?.toString(),
        deletedAt: json["deleted_at"]?.toString(),
        viewCount: _parseInt(json["view_count"]),
      );
}

// BIKE MODEL
class Bike {
  final int? id;
  final String? uniqueCode;
  final String? title;
  final String? formType;
  final String? actionSlug;
  final String? brandName;
  final int? brandId;
  final String? modelName;
  final int? modelId;
  final String? subcategory;
  final int? subcategoryId;
  final String? vendorName;
  final int? vendorId;
  final String? profileImage;
  final double? latitude;
  final double? longitude;
  final String? postDate;
  final String? postYear;
  final String? engineCC;
  final String? year;
  final String? kilometers;
  final String? price;
  final String? description;
  final String? status;
  final String? state;
  final int? stateId;
  final String? district;
  final int? districtId;
  final String? city;
  final int? cityId;
  final String? address;
  final String? mobileNumber;
  final bool? isPublished;
  final String? imageUrl;
  final String? videoUrl;
  final String? deletedAt;
  final String? statusLabel;
  final int? viewCount;
  final double? averageRating;
  final int? totalRatings;

  Bike({
    this.id,
    this.uniqueCode,
    this.title,
    this.formType,
    this.actionSlug,
    this.brandName,
    this.brandId,
    this.modelName,
    this.modelId,
    this.subcategory,
    this.subcategoryId,
    this.vendorName,
    this.vendorId,
    this.profileImage,
    this.latitude,
    this.longitude,
    this.postDate,
    this.postYear,
    this.engineCC,
    this.year,
    this.kilometers,
    this.price,
    this.description,
    this.status,
    this.state,
    this.stateId,
    this.district,
    this.districtId,
    this.city,
    this.cityId,
    this.address,
    this.mobileNumber,
    this.isPublished,
    this.imageUrl,
    this.videoUrl,
    this.deletedAt,
    this.statusLabel,
    this.viewCount,
    this.averageRating,
    this.totalRatings,
  });

  String? get image => imageUrl;
  String? get propertyName => title;

  factory Bike.fromJson(Map<String, dynamic> json) => Bike(
        id: _parseInt(json["id"]),
        uniqueCode: json["unique_code"]?.toString(),
        title: (json["title"] ?? json["property_name"])?.toString(),
        formType: json["form_type"]?.toString(),
        actionSlug: json["action_slug"]?.toString(),
        brandName: (json["brand_name"] ?? json["brand"])?.toString(),
        brandId: _parseInt(json["brand_id"]),
        modelName: (json["model_name"] ?? json["model"])?.toString(),
        modelId: _parseInt(json["model_id"]),
        subcategory: json["subcategory"]?.toString(),
        subcategoryId: _parseInt(json["subcategory_id"]),
        vendorName: json["vendor_name"]?.toString(),
        vendorId: _parseInt(json["vendor_id"]),
        profileImage: json["profile_image"]?.toString(),
        latitude: _parseDouble(json["latitude"]),
        longitude: _parseDouble(json["longtitude"] ?? json["longitude"]),
        postDate: json["post_date"]?.toString(),
        postYear: json["post_year"]?.toString(),
        engineCC: json["engine_cc"]?.toString(),
        year: json["year"]?.toString(),
        kilometers: json["kilometers"]?.toString(),
        price: json["amount"]?.toString() ?? json["price"]?.toString(),
        description: json["description"]?.toString(),
        status: json["status"]?.toString(),
        state: json["state"]?.toString(),
        stateId: _parseInt(json["state_id"]),
        district: json["district"]?.toString(),
        districtId: _parseInt(json["district_id"]),
        city: json["city"]?.toString(),
        cityId: _parseInt(json["city_id"]),
        address: json["address"]?.toString(),
        mobileNumber: json["mobile_number"]?.toString(),
        isPublished: json["is_published"] == 1 ||
            json["is_published"].toString().toLowerCase() == "true",
        imageUrl: _extractImageUrl(json),
        videoUrl: json["video_url"]?.toString(),
        deletedAt: json["deleted_at"]?.toString(),
        statusLabel: json["status_label"]?.toString(),
        viewCount: _parseInt(json["view_count"]),
        averageRating: _parseDouble(json["average_rating"]) ?? 0.0,
        totalRatings: _parseInt(json["total_ratings"]),
      );
}

// ELECTRONIC MODEL
class Electronic {
  final int? id;
  final String? uniqueCode;
  final String? title;
  final String? formType;
  final String? actionSlug;
  final String? brandName;
  final int? brandId;
  final String? modelName;
  final int? modelId;
  final String? subcategory;
  final int? subcategoryId;
  final String? vendorName;
  final int? vendorId;
  final String? profileImage;
  final double? latitude;
  final double? longitude;
  final String? postDate;
  final String? postYear;
  final String? year;
  final String? price;
  final String? description;
  final String? features;
  final String? specifications;
  final String? status;
  final String? state;
  final int? stateId;
  final String? district;
  final int? districtId;
  final String? city;
  final int? cityId;
  final String? address;
  final String? mobileNumber;
  final bool? isPublished;
  final String? imageUrl;
  final String? videoUrl;
  final String? deletedAt;
  final String? statusLabel;
  final int? viewCount;
  final double? averageRating;
  final int? totalRatings;

  Electronic({
    this.id,
    this.uniqueCode,
    this.title,
    this.formType,
    this.actionSlug,
    this.brandName,
    this.brandId,
    this.modelName,
    this.modelId,
    this.subcategory,
    this.subcategoryId,
    this.vendorName,
    this.vendorId,
    this.profileImage,
    this.latitude,
    this.longitude,
    this.postDate,
    this.postYear,
    this.year,
    this.price,
    this.description,
    this.features,
    this.specifications,
    this.status,
    this.state,
    this.stateId,
    this.district,
    this.districtId,
    this.city,
    this.cityId,
    this.address,
    this.mobileNumber,
    this.isPublished,
    this.imageUrl,
    this.videoUrl,
    this.deletedAt,
    this.statusLabel,
    this.viewCount,
    this.averageRating,
    this.totalRatings,
  });

  String? get image => imageUrl;
  String? get propertyName => title;

  factory Electronic.fromJson(Map<String, dynamic> json) => Electronic(
        id: _parseInt(json["id"]),
        uniqueCode: json["unique_code"]?.toString(),
        title: (json["title"] ?? json["property_name"])?.toString(),
        formType: json["form_type"]?.toString(),
        actionSlug: json["action_slug"]?.toString(),
        brandName: (json["brand_name"] ?? json["brand"])?.toString(),
        brandId: _parseInt(json["brand_id"]),
        modelName: (json["model_name"] ?? json["model"])?.toString(),
        modelId: _parseInt(json["model_id"]),
        subcategory: json["subcategory"]?.toString(),
        subcategoryId: _parseInt(json["subcategory_id"]),
        vendorName: json["vendor_name"]?.toString(),
        vendorId: _parseInt(json["vendor_id"]),
        profileImage: json["profile_image"]?.toString(),
        latitude: _parseDouble(json["latitude"]),
        longitude: _parseDouble(json["longtitude"] ?? json["longitude"]),
        postDate: json["post_date"]?.toString(),
        postYear: json["post_year"]?.toString(),
        year: json["year"]?.toString(),
        price: json["amount"]?.toString() ?? json["price"]?.toString(),
        description: json["description"]?.toString(),
        features: json["features"]?.toString(),
        specifications: json["specifications"]?.toString(),
        status: json["status"]?.toString(),
        state: json["state"]?.toString(),
        stateId: _parseInt(json["state_id"]),
        district: json["district"]?.toString(),
        districtId: _parseInt(json["district_id"]),
        city: json["city"]?.toString(),
        cityId: _parseInt(json["city_id"]),
        address: json["address"]?.toString(),
        mobileNumber: json["mobile_number"]?.toString(),
        isPublished: json["is_published"] == 1 ||
            json["is_published"].toString().toLowerCase() == "true",
        imageUrl: _extractImageUrl(json),
        videoUrl: json["video_url"]?.toString(),
        deletedAt: json["deleted_at"]?.toString(),
        statusLabel: json["status_label"]?.toString(),
        viewCount: _parseInt(json["view_count"]),
        averageRating: _parseDouble(json["average_rating"]) ?? 0.0,
        totalRatings: _parseInt(json["total_ratings"]),
      );
}
