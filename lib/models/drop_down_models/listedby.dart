class ListedByModel {
  final bool status;
  final List<ListedBy> data;

  ListedByModel({
    required this.status,
    required this.data,
  });

  factory ListedByModel.fromJson(Map<String, dynamic> json) {
    return ListedByModel(
      status: json['status'] ?? false,
      data: (json['data'] as List<dynamic>)
          .map((e) => ListedBy.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ListedBy {
  final int id;
  final String name;
  final int active;
  final String? deletedAt;
  final String createdAt;
  final String updatedAt;

  ListedBy({
    required this.id,
    required this.name,
    required this.active,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ListedBy.fromJson(Map<String, dynamic> json) {
    return ListedBy(
      id: json['id'],
      name: json['name'],
      active: json['active'],
      deletedAt: json['deleted_at'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}
