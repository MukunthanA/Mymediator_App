class ConstructionStatusModel {
  final bool status;
  final List<ConstructionStatus> data;

  ConstructionStatusModel({
    required this.status,
    required this.data,
  });

  factory ConstructionStatusModel.fromJson(Map<String, dynamic> json) {
    return ConstructionStatusModel(
      status: json['status'] ?? false,
      data: (json['data'] as List<dynamic>)
          .map((e) => ConstructionStatus.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ConstructionStatus {
  final int id;
  final String name;
  final int active;
  final String? deletedAt;
  final String createdAt;
  final String updatedAt;

  ConstructionStatus({
    required this.id,
    required this.name,
    required this.active,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ConstructionStatus.fromJson(Map<String, dynamic> json) {
    return ConstructionStatus(
      id: json['id'],
      name: json['name'],
      active: json['active'],
      deletedAt: json['deleted_at'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}
