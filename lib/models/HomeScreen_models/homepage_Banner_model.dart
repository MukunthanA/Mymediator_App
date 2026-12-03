class HomepageBannerModel {
  final String image;

  HomepageBannerModel({required this.image});

  factory HomepageBannerModel.fromJson(Map<String, dynamic> json) {
    return HomepageBannerModel(
      image: json['image'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'image': image,
    };
  }
}
