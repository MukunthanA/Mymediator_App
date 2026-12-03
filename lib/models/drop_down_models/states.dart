// models/drop_down_models/states.dart

class StatesModel {
  final bool status;
  final List<States> data;

  StatesModel({
    required this.status,
    required this.data,
  });

  factory StatesModel.fromJson(Map<String, dynamic> json) {
    return StatesModel(
      status: json['status'],
      data: List<States>.from(json['data'].map((x) => States.fromJson(x))),
    );
  }
}

class States {
  final int id;
  final String name;
  final int status;
  final String? deletedAt;
  final String createdAt;
  final String updatedAt;

  States({
    required this.id,
    required this.name,
    required this.status,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory States.fromJson(Map<String, dynamic> json) {
    return States(
      id: json['id'],
      name: json['name'],
      status: json['status'],
      deletedAt: json['deleted_at'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is States && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
