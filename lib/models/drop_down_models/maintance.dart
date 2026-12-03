class MaintenanceModel {
  final bool status;
  final List<Maintenance> data;

  MaintenanceModel({
    required this.status,
    required this.data,
  });

  factory MaintenanceModel.fromJson(Map<String, dynamic> json) {
    return MaintenanceModel(
      status: json['status'] ?? false,
      data: (json['data'] as List<dynamic>)
          .map((e) => Maintenance.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Maintenance {
  final int id;
  final String name;
  final int active;
  final String? deletedAt;
  final String createdAt;
  final String updatedAt;

  Maintenance({
    required this.id,
    required this.name,
    required this.active,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Maintenance.fromJson(Map<String, dynamic> json) {
    return Maintenance(
      id: json['id'],
      name: json['name'],
      active: json['active'],
      deletedAt: json['deleted_at'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}
