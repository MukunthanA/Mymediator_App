class ForgotPasswordModel {
  final String purpose; // change_password or password_reset
  final String mobile;
  final String newPassword;
  final String newPasswordConfirmation;

  ForgotPasswordModel({
    required this.purpose,
    required this.mobile,
    required this.newPassword,
    required this.newPasswordConfirmation,
  });

  Map<String, dynamic> toJson() {
    return {
      "purpose": purpose,
      "phone": mobile,
      "new_password": newPassword,
      "new_password_confirmation": newPasswordConfirmation,
    };
  }

  factory ForgotPasswordModel.fromJson(Map<String, dynamic> json) {
    return ForgotPasswordModel(
      purpose: json["purpose"] ?? "",
      mobile: json["phone"] ?? "",
      newPassword: json["new_password"] ?? "",
      newPasswordConfirmation: json["new_password_confirmation"] ?? "",
    );
  }
}
