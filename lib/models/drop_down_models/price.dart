class Price {
  final String label;
  final String value;
  final int count;

  Price({
    required this.label,
    required this.value,
    required this.count,
  });

  factory Price.fromJson(Map<String, dynamic> json) {
    return Price(
      label: json['label'] ?? '',
      value: json['value'] ?? '',
      count: json['count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'value': value,
      'count': count,
    };
  }
}
