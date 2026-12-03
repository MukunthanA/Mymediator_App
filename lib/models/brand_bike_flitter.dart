class BrandBikeFilter {
  final List<BikeBrand> brands;

  BrandBikeFilter({required this.brands});

  factory BrandBikeFilter.fromJson(Map<String, dynamic> json) {
    return BrandBikeFilter(
      brands: (json['brands'] as List<dynamic>? ?? [])
          .map((e) => BikeBrand.fromJson(e))
          .toList(),
    );
  }
}

class BikeBrand {
  final int id;
  final String name;
  final int bikeCount;

  BikeBrand({
    required this.id,
    required this.name,
    required this.bikeCount,
  });

  factory BikeBrand.fromJson(Map<String, dynamic> json) {
    return BikeBrand(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      bikeCount: json['bike_count'] ?? 0,
    );
  }
}
