class LegalContentModel {
  final bool success;
  final String type; // "privacy" or "terms"
  final String content; // HTML text

  LegalContentModel({
    required this.success,
    required this.type,
    required this.content,
  });

  factory LegalContentModel.fromJson(Map<String, dynamic> json) {
    return LegalContentModel(
      success: json['success'] ?? false,
      type: json['type'] ?? '',
      content: json['content'] ?? '',
    );
  }
}
