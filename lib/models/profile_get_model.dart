class ProfileGetModel {
  final int id;
  final String name;
  final String mobileNumber;
  final String email;
  final String address;
  final String imageUrl;

  ProfileGetModel({
    required this.id,
    required this.name,
    required this.mobileNumber,
    required this.email,
    required this.address,
    required this.imageUrl,
  });

  factory ProfileGetModel.fromJson(Map<String, dynamic> json) {
    return ProfileGetModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      mobileNumber: json['mobile_number'] ?? '',
      email: json['email'] ?? '',
      address: json['address'] ?? '',
      imageUrl: json['image_url'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'mobile_number': mobileNumber,
      'email': email,
      'address': address,
      'image_url': imageUrl,
    };
  }
}
