class SubscribeResponse {
  final bool success;
  final String message;
  final SubscriptionData subscription;
  final String razorpayOrderId;
  final String currency;
  final int amount;
  final String phone;
  final String name;
  final String email;
  final String razorpayKey;

  SubscribeResponse({
    required this.success,
    required this.message,
    required this.subscription,
    required this.razorpayOrderId,
    required this.currency,
    required this.amount,
    required this.phone,
    required this.name,
    required this.email,
    required this.razorpayKey,
  });

  factory SubscribeResponse.fromJson(Map<String, dynamic> json) {
    return SubscribeResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      subscription: SubscriptionData.fromJson(json['subscription'] ?? {}),
      razorpayOrderId: json['razorpay_order_id'] ?? '',
      currency: json['currency'] ?? '',
      amount: json['amount'] ?? 0,
      phone: json['phone'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      razorpayKey: json['razorpay_key'] ?? '',
    );
  }
}

class SubscriptionData {
  final int id;
  final int userId;
  final int planId;
  final String paymentStatus;
  final String subscriptionStatus;
  final String razorpayOrderId;

  SubscriptionData({
    required this.id,
    required this.userId,
    required this.planId,
    required this.paymentStatus,
    required this.subscriptionStatus,
    required this.razorpayOrderId,
  });

  factory SubscriptionData.fromJson(Map<String, dynamic> json) {
    return SubscriptionData(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      planId: json['plan_id'] ?? 0,
      paymentStatus: json['payment_status'] ?? '',
      subscriptionStatus: json['subscription_status'] ?? '',
      razorpayOrderId: json['razorpay_order_id'] ?? '',
    );
  }
}
