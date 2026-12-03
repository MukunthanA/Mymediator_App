// ===============================
// SUBSCRIPTION API MODELS
// ===============================

class SubscriptionResponseModel {
  final bool success;
  final List<PlanModel> plans;
  final UserSubscriptionModel subscription;

  SubscriptionResponseModel({
    required this.success,
    required this.plans,
    required this.subscription,
  });

  factory SubscriptionResponseModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionResponseModel(
      success: json['success'] ?? false,
      plans: (json['plans'] as List? ?? [])
          .map((e) => PlanModel.fromJson(e))
          .toList(),
      subscription: UserSubscriptionModel.fromJson(json['subscription'] ?? {}),
    );
  }
}

// ===============================
// PLAN MODEL (ALL PLANS)
// ===============================

class PlanModel {
  final int id;
  final String name;
  final String price;
  final String duration;
  final String billingCycle;
  final int uploadLimit;
  final bool current;
  final bool isFree;
  final List<String> description;

  PlanModel({
    required this.id,
    required this.name,
    required this.price,
    required this.isFree,
    required this.duration,
    required this.billingCycle,
    required this.uploadLimit,
    required this.current,
    required this.description,
  });

  factory PlanModel.fromJson(Map<String, dynamic> json) {
    return PlanModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      name: json['name']?.toString() ?? '',
      price: json['price']?.toString() ?? '0',
      isFree: json['is_free'] ?? false,
      duration: json['duration']?.toString() ?? '',
      billingCycle: json['billing_cycle']?.toString() ?? '',
      uploadLimit: json['upload_limit'] ?? 0,
      current: json['current'] ?? false,
      description: json['description'] is List
          ? List<String>.from(json['description'])
          : [],
    );
  }
}

// ===============================
// USER SUBSCRIPTION ROOT MODEL
// ===============================

class UserSubscriptionModel {
  final bool active;
  final SubscriptionPlanModel? plan;
  final String? startsAt;
  final String? endsAt;
  final int daysRemaining;
  final int uploadCount;
  final int uploadLimit;
  final int remainingUploads;
  final bool isExpiringSoon;

  UserSubscriptionModel({
    required this.active,
    this.plan,
    this.startsAt,
    this.endsAt,
    required this.daysRemaining,
    required this.uploadCount,
    required this.uploadLimit,
    required this.remainingUploads,
    required this.isExpiringSoon,
  });

  factory UserSubscriptionModel.fromJson(Map<String, dynamic> json) {
    return UserSubscriptionModel(
      active: json['active'] ?? false,
      plan: json['plan'] != null
          ? SubscriptionPlanModel.fromJson(json['plan'])
          : null,
      startsAt: json['starts_at']?.toString(),
      endsAt: json['ends_at']?.toString(),
      daysRemaining: json['days_remaining'] ?? 0,
      uploadCount: json['upload_count'] ?? 0,
      uploadLimit: json['upload_limit'] ?? 0,
      remainingUploads: json['remaining_uploads'] ?? 0,
      isExpiringSoon: json['is_expiring_soon'] ?? false,
    );
  }
}

// ===============================
// SUBSCRIPTION PLAN DETAILS MODEL
// ===============================

class SubscriptionPlanModel {
  final int id;
  final String name;
  final int limit;
  final String duration;
  final String price;
  final String currency;
  final String billingCycle;
  final int uploadLimit;
  final int status;

  SubscriptionPlanModel({
    required this.id,
    required this.name,
    required this.limit,
    required this.duration,
    required this.price,
    required this.currency,
    required this.billingCycle,
    required this.uploadLimit,
    required this.status,
  });

  factory SubscriptionPlanModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlanModel(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      limit: json['limit'] ?? 0,
      duration: json['duration']?.toString() ?? '',
      price: json['price']?.toString() ?? '0',
      currency: json['currency']?.toString() ?? 'INR',
      billingCycle: json['billing_cycle']?.toString() ?? '',
      uploadLimit: json['upload_limit'] ?? 0,
      status: json['status'] ?? 0,
    );
  }
}

class PackageScreenModel {
  final String image;
  final String days;
  final String plans;
  final List<String> description;

  PackageScreenModel({
    required this.image,
    required this.days,
    required this.plans,
    required this.description,
  });

  factory PackageScreenModel.fromJson(Map<String, dynamic> json) {
    return PackageScreenModel(
      image: json['image'].toString(),
      days: json['days'].toString(),
      plans: json['plans'].toString(),
      description: List<String>.from(json['description'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'image': image,
      'days': days,
      'plans': plans,
      'description': description,
    };
  }
}

