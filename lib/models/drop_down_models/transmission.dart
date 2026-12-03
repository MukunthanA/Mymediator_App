class Transmission {
  final dynamic id;
  final String name;

  Transmission({
    required this.id,
    required this.name,
  });

  factory Transmission.fromJson(Map<String, dynamic> json) {
    return Transmission(
      id: json['id'],
      name: json['name'] ?? '',
    );
  }
}
