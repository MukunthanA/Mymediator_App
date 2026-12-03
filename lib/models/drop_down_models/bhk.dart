class BhkModel {
  final bool status;
  final List<Bhk> data;

  BhkModel({
    required this.status,
    required this.data,
  });

  factory BhkModel.fromJson(Map<String, dynamic> json) {
    return BhkModel(
      status: json['status'] ?? false,
      data: (json['data'] as List<dynamic>)
          .map((e) => Bhk.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Bhk {
  final int id;
  final String name;
  final int active;
  final String? deletedAt;
  final String createdAt;
  final String updatedAt;

  Bhk({
    required this.id,
    required this.name,
    required this.active,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Bhk.fromJson(Map<String, dynamic> json) {
    return Bhk(
      id: json['id'],
      name: json['name'],
      active: json['active'],
      deletedAt: json['deleted_at'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}
