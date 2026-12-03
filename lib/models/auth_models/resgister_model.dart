class RegisterModel {
  final String phone;
  final String purpose;
  final String otp;

  final String name;
  final String password;

  RegisterModel({
    required this.phone,
    required this.purpose,
    required this.otp,
    required this.name,
    required this.password,
  });

  // Convert model to JSON for API call
  Map<String, dynamic> toJson() {
    return {
      "phone": phone,
      "purpose": purpose,
      "otp": otp,
      "name": name,
      "password": password,
    };
  }

  // Parse JSON response back into model
  factory RegisterModel.fromJson(Map<String, dynamic> json) {
    return RegisterModel(
      phone: json['phone'] ?? "",
      purpose: json['purpose'] ?? "",
      otp: json['otp'] ?? "",
      name: json['name'] ?? "",
      password: json['password'] ?? "",
    );
  }
}
