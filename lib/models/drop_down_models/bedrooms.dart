class Bedrooms {
  final String label;
  final int value;
  final int count;

  Bedrooms({
    required this.label,
    required this.value,
    required this.count,
  });

  factory Bedrooms.fromJson(Map<String, dynamic> json) {
    return Bedrooms(
      label: json['label'],
      value: json['value'],
      count: json['count'],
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
