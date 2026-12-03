class BuildingDirectionModel {
  final bool status;
  final List<BuildingDirection> data;

  BuildingDirectionModel({
    required this.status,
    required this.data,
  });

  factory BuildingDirectionModel.fromJson(Map<String, dynamic> json) {
    return BuildingDirectionModel(
      status: json['status'] ?? false,
      data: (json['data'] as List<dynamic>)
          .map((e) => BuildingDirection.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class BuildingDirection {
  final int id;
  final String name;
  final int active;
  final String? deletedAt;
  final String createdAt;
  final String updatedAt;

  BuildingDirection({
    required this.id,
    required this.name,
    required this.active,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BuildingDirection.fromJson(Map<String, dynamic> json) {
    return BuildingDirection(
      id: json['id'],
      name: json['name'],
      active: json['active'],
      deletedAt: json['deleted_at'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}
