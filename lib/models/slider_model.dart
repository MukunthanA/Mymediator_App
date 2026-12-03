class SliderModel {
  final List<SliderData> data;
  final bool success;
  final int status;
  final String message;

  SliderModel({
    required this.data,
    required this.success,
    required this.status,
    required this.message,
  });

  factory SliderModel.fromJson(Map<String, dynamic> json) {
    return SliderModel(
      data: (json['data'] as List).map((e) => SliderData.fromJson(e)).toList(),
      success: json['success'] ?? false,
      status: json['status'] ?? 0,
      message: json['message'] ?? '',
    );
  }
}

class SliderData {
  final int id;
  final String title;
  final int categoryId;
  final String imageUrl;

  SliderData({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.imageUrl,
  });

  factory SliderData.fromJson(Map<String, dynamic> json) {
    String img = json['image_url'] ?? json['image'] ?? json['url'] ?? json['path'] ?? '';
    if (img.isNotEmpty) {
      if (img.contains('www.mymediator.in/backend')) {
        img = img.replaceAll('https://www.mymediator.in/backend', 'https://backend.mymediator.in');
        img = img.replaceAll('http://www.mymediator.in/backend', 'https://backend.mymediator.in');
      } else if (img.contains('www.mymediator.in')) {
        img = img.replaceAll('https://www.mymediator.in', 'https://backend.mymediator.in');
        img = img.replaceAll('http://www.mymediator.in', 'https://backend.mymediator.in');
      } else if (!img.startsWith('http')) {
        if (img.startsWith('/')) {
          img = 'https://backend.mymediator.in$img';
        } else {
          img = 'https://backend.mymediator.in/$img';
        }
      }
    }
    return SliderData(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      categoryId: json['category_id'] ?? 0,
      imageUrl: img,
    );
  }
}
