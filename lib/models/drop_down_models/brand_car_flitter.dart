class BrandCarFilter {
  final List<CarBrand> brands;

  BrandCarFilter({required this.brands});

  factory BrandCarFilter.fromJson(Map<String, dynamic> json) {
    return BrandCarFilter(
      brands: (json['brands'] as List<dynamic>? ?? [])
          .map((e) => CarBrand.fromJson(e))
          .toList(),
    );
  }
}

class CarBrand {
  final int id;
  final String name;
  final int carCount;

  CarBrand({
    required this.id,
    required this.name,
    required this.carCount,
  });

  factory CarBrand.fromJson(Map<String, dynamic> json) {
    return CarBrand(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      carCount: json['car_count'] ?? 0,
    );
  }
}
