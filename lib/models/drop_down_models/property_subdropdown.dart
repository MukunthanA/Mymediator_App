class PropertySubdropdownResponse {
  final bool status;
  final String message;
  final List<PropertySubdropdown> data;

  PropertySubdropdownResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory PropertySubdropdownResponse.fromJson(Map<String, dynamic> json) {
    return PropertySubdropdownResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>)
          .map((item) => PropertySubdropdown.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'data': data.map((item) => item.toJson()).toList(),
    };
  }
}

class PropertySubdropdown {
  final int id;
  final String name;
  final int categoryId;
  final String formType;
  final String imageUrl;
  final Category category;

  PropertySubdropdown({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.formType,
    required this.imageUrl,
    required this.category,
  });

  factory PropertySubdropdown.fromJson(Map<String, dynamic> json) {
    return PropertySubdropdown(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      categoryId: json['category_id'] ?? 0,
      formType: json['form_type'] ?? '',
      imageUrl: json['image_url'] ?? '',
      category: Category.fromJson(json['category'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category_id': categoryId,
      'form_type': formType,
      'image_url': imageUrl,
      'category': category.toJson(),
    };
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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
    };
  }
}
