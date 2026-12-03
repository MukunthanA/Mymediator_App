class NoOfOwner {
  final dynamic id;
  final String name;

  NoOfOwner({
    required this.id,
    required this.name,
  });

  factory NoOfOwner.fromJson(Map<String, dynamic> json) {
    return NoOfOwner(
      id: json['id'],
      name: json['name'] ?? '',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NoOfOwner && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
