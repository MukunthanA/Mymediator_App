class FlitterModel {
  final int id;
  final String name;
  final int? electronicsCount;

  FlitterModel({
    required this.id,
    required this.name,
    this.electronicsCount,
  });

  factory FlitterModel.fromJson(Map<String, dynamic> json) {
    return FlitterModel(
      id: json['id'],
      name: json['name'],
      electronicsCount: json['electronics_count'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'electronics_count': electronicsCount,
    };
  }
}
