class Bathroom {
  final String label;
  final int value;

  Bathroom({
    required this.label,
    required this.value,
  });

  factory Bathroom.fromJson(Map<String, dynamic> json) {
    return Bathroom(
      label: json['label'] ?? '',
      value: json['value'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'value': value,
    };
  }
}
