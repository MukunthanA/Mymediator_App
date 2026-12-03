class VerifyOtpModel {
  final String phone;
  final String purpose; // change_password, password_reset
  final String otp;

  VerifyOtpModel({
    required this.phone,
    required this.purpose,
    required this.otp,
  });

  // Convert Model → JSON
  Map<String, dynamic> toJson() {
    return {
      "phone": phone,
      "purpose": purpose,
      "otp": otp,
    };
  }

  // Convert JSON → Model (optional if you don’t need response mapping)
  factory VerifyOtpModel.fromJson(Map<String, dynamic> json) {
    return VerifyOtpModel(
      phone: json["phone"] ?? "",
      purpose: json["purpose"] ?? "",
      otp: json["otp"] ?? "",
    );
  }
}
