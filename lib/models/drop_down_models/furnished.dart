class FurnishedModel {
  final bool status;
  final List<FurnishedData> data;

  FurnishedModel({
    required this.status,
    required this.data,
  });

  factory FurnishedModel.fromJson(Map<String, dynamic> json) {
    return FurnishedModel(
      status: json['status'],
      data: List<FurnishedData>.from(
        json['data'].map((item) => FurnishedData.fromJson(item)),
      ),
    );
  }
}

class FurnishedData {
  final int id;
  final String name;
  final int active;
  final String? deletedAt;
  final String createdAt;
  final String updatedAt;

  FurnishedData({
    required this.id,
    required this.name,
    required this.active,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory FurnishedData.fromJson(Map<String, dynamic> json) {
    return FurnishedData(
      id: json['id'],
      name: json['name'],
      active: json['active'],
      deletedAt: json['deleted_at'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}
