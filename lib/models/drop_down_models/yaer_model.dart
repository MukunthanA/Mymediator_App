class YearModel {
  final String label;
  final String value;
  final int count;

  YearModel({
    required this.label,
    required this.value,
    required this.count,
  });

  factory YearModel.fromJson(Map<String, dynamic> json) {
    return YearModel(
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
