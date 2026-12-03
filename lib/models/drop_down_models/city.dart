// Fixed City Model (city.dart)
class City {
  final int? id;
  final String? name;
  final int? districtId;
  final int? status;
  final String? deletedAt;
  final String? createdAt;
  final String? updatedAt;

  City({
    this.id,
    this.name,
    this.districtId,
    this.status,
    this.deletedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory City.fromJson(Map<String, dynamic> json) {
    try {
      return City(
        id: _parseIntSafely(json['id']),
        name: _parseStringSafely(json['name']),
        districtId: _parseIntSafely(json['district_id']),
        status: _parseIntSafely(json['status']),
        deletedAt: _parseStringSafely(json['deleted_at']),
        createdAt: _parseStringSafely(json['created_at']),
        updatedAt: _parseStringSafely(json['updated_at']),
      );
    } catch (e) {
      print('❌ Error creating City from JSON: $json');
      print('❌ Error details: $e');
      // Return a default City object instead of rethrowing
      return City(
        id: null,
        name: json['name']?.toString() ?? 'Unknown City',
        districtId: null,
        status: null,
        deletedAt: null,
        createdAt: null,
        updatedAt: null,
      );
    }
  }

  // Enhanced helper method to safely parse integers
  static int? _parseIntSafely(dynamic value) {
    if (value == null) return null;

    if (value is int) return value;

    if (value is String) {
      if (value.isEmpty || value.toLowerCase() == 'null') return null;
      return int.tryParse(value);
    }

    if (value is double) return value.toInt();

    // Try to convert other types to string first, then parse
    try {
      final stringValue = value.toString();
      if (stringValue.toLowerCase() == 'null' || stringValue.isEmpty) {
        return null;
      }
      return int.tryParse(stringValue);
    } catch (e) {
      print('⚠️ Could not parse int from value: $value (${value.runtimeType})');
      return null;
    }
  }

  // Enhanced helper method to safely parse strings
  static String? _parseStringSafely(dynamic value) {
    if (value == null) return null;

    if (value is String) {
      if (value.isEmpty || value.toLowerCase() == 'null') return null;
      return value;
    }

    // Convert other types to string
    try {
      final stringValue = value.toString();
      if (stringValue.toLowerCase() == 'null' || stringValue.isEmpty) {
        return null;
      }
      return stringValue;
    } catch (e) {
      print(
          '⚠️ Could not parse string from value: $value (${value.runtimeType})');
      return null;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'district_id': districtId,
      'status': status,
      'deleted_at': deletedAt,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  @override
  String toString() {
    return 'City(id: $id, name: $name, districtId: $districtId, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is City && other.id == id && other.name == name;
  }

  @override
  int get hashCode => id.hashCode ^ name.hashCode;
}
