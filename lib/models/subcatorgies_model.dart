class SubcategoriesModel {
  final List<SubcategoryData> data;

  SubcategoriesModel({required this.data});

  factory SubcategoriesModel.fromJson(Map<String, dynamic> json) {
    return SubcategoriesModel(
      data: (json['data'] as List)
          .map((e) => SubcategoryData.fromJson(e))
          .toList(),
    );
  }
}

class SubcategoryData {
  final int id;
  final String name;
  final String slug;
  final String formtype;
  final Category? category;
  final String imageUrl;

  SubcategoryData({
    required this.id,
    required this.name,
    required this.slug,
    required this.formtype,
    required this.category,
    required this.imageUrl,
  });

  factory SubcategoryData.fromJson(Map<String, dynamic> json) {
    return SubcategoryData(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      formtype: json['form_type'] ?? '',
      category:
          json['category'] != null ? Category.fromJson(json['category']) : null,
      imageUrl: json['image_url'] ?? '',
    );
  }
}

class Category {
  final int id;
  final String name;
  final String slug;

  Category({
    required this.id,
    required this.name,
    required this.slug,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
    );
  }
}
