class SendOtpModel {
  final String phone;
  final String purpose; // registration, password_reset

  SendOtpModel({
    required this.phone,
    required this.purpose,
  });

  factory SendOtpModel.fromJson(Map<String, dynamic> json) {
    return SendOtpModel(
      phone: json['phone'] ?? "",
      purpose: json['purpose'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "phone": phone,
      "purpose": purpose,
    };
  }
}
