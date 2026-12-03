class SubscriptionhistoryModel {
  final bool success;
  final List<SubscriptionHistory> history;
  final Pagination pagination;
  final Summary summary;

  SubscriptionhistoryModel({
    required this.success,
    required this.history,
    required this.pagination,
    required this.summary,
  });

  factory SubscriptionhistoryModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionhistoryModel(
      success: json['success'] ?? false,
      history: (json['history'] as List<dynamic>)
          .map((e) => SubscriptionHistory.fromJson(e))
          .toList(),
      pagination: Pagination.fromJson(json['pagination']),
      summary: Summary.fromJson(json['summary']),
    );
  }

  Map<String, dynamic> toJson() => {
        "success": success,
        "history": history.map((e) => e.toJson()).toList(),
        "pagination": pagination.toJson(),
        "summary": summary.toJson(),
      };
}

class SubscriptionHistory {
  final int id;
  final int planId;
  final String planName;
  final String planPrice;
  final String billingCycle;
  final String duration;
  final int uploadLimit;
  final int uploadCount;
  final String startsAt;
  final String endsAt;
  final String paymentStatus;
  final String subscriptionStatus;
  final String? paymentId;
  final String orderId;
  final String createdAt;
  final bool isCurrent;

  SubscriptionHistory({
    required this.id,
    required this.planId,
    required this.planName,
    required this.planPrice,
    required this.billingCycle,
    required this.duration,
    required this.uploadLimit,
    required this.uploadCount,
    required this.startsAt,
    required this.endsAt,
    required this.paymentStatus,
    required this.subscriptionStatus,
    required this.paymentId,
    required this.orderId,
    required this.createdAt,
    required this.isCurrent,
  });

  factory SubscriptionHistory.fromJson(Map<String, dynamic> json) {
    return SubscriptionHistory(
      id: json['id'] ?? 0,
      planId: json['plan_id'] ?? 0,
      planName: json['plan_name'] ?? "",
      planPrice: json['plan_price'] ?? "",
      billingCycle: json['billing_cycle'] ?? "",
      duration: json['duration'] ?? "",
      uploadLimit: json['upload_limit'] ?? 0,
      uploadCount: json['upload_count'] ?? 0,
      startsAt: json['starts_at'] ?? "",
      endsAt: json['ends_at'] ?? "",
      paymentStatus: json['payment_status'] ?? "",
      subscriptionStatus: json['subscription_status'] ?? "",
      paymentId: json['payment_id'],
      orderId: json['order_id'] ?? "",
      createdAt: json['created_at'] ?? "",
      isCurrent: json['is_current'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "plan_id": planId,
        "plan_name": planName,
        "plan_price": planPrice,
        "billing_cycle": billingCycle,
        "duration": duration,
        "upload_limit": uploadLimit,
        "upload_count": uploadCount,
        "starts_at": startsAt,
        "ends_at": endsAt,
        "payment_status": paymentStatus,
        "subscription_status": subscriptionStatus,
        "payment_id": paymentId,
        "order_id": orderId,
        "created_at": createdAt,
        "is_current": isCurrent,
      };
}

class Pagination {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int perPage;

  Pagination({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.perPage,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      currentPage: json['current_page'] ?? 1,
      totalPages: json['total_pages'] ?? 1,
      totalItems: json['total_items'] ?? 0,
      perPage: json['per_page'] ?? 10,
    );
  }

  Map<String, dynamic> toJson() => {
        "current_page": currentPage,
        "total_pages": totalPages,
        "total_items": totalItems,
        "per_page": perPage,
      };
}

class Summary {
  final int totalSubscriptions;

  Summary({required this.totalSubscriptions});

  factory Summary.fromJson(Map<String, dynamic> json) {
    return Summary(
      totalSubscriptions: json['total_subscriptions'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        "total_subscriptions": totalSubscriptions,
      };
}
