class BrandFilter {
  final int id;
  final String name;
  final int electronicsCount;

  BrandFilter({
    required this.id,
    required this.name,
    required this.electronicsCount,
  });

  factory BrandFilter.fromJson(Map<String, dynamic> json) {
    return BrandFilter(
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
