class NotificationResponse {
  final bool success;
  final int unreadCount;
  final List<NotificationItem> data;

  NotificationResponse({
    required this.success,
    required this.unreadCount,
    required this.data,
  });

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    return NotificationResponse(
      success: json['success'] ?? false,
      unreadCount: json['unread_count'] ?? 0,
      data: (json['data'] as List<dynamic>?)
              ?.map((e) => NotificationItem.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class NotificationItem {
  final int id;
  final String title;
  final String message;
  final int isRead;
  final String status;
  final DateTime createdAt;
  final String? type;
  final int? enquiryId;
  final String? category;
  final String? actionSlug;
  final Map<String, dynamic>? rawJson;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.isRead,
    required this.status,
    required this.createdAt,
    this.type,
    this.enquiryId,
    this.category,
    this.actionSlug,
    this.rawJson,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    int? parsedEnquiryId;
    if (json['enquiry_id'] != null) {
      parsedEnquiryId = int.tryParse(json['enquiry_id'].toString());
    } else if (json['enquirable_id'] != null) {
      parsedEnquiryId = int.tryParse(json['enquirable_id'].toString());
    }

    DateTime parsedDate;
    try {
      parsedDate = json['created_at'] != null
          ? (DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now())
          : DateTime.now();
    } catch (_) {
      parsedDate = DateTime.now();
    }

    return NotificationItem(
      id: json['id'] is int
          ? json['id']
          : (int.tryParse(json['id']?.toString() ?? '0') ?? 0),
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      isRead: json['is_read'] is int
          ? json['is_read']
          : (int.tryParse(json['is_read']?.toString() ?? '0') ?? 0),
      status: json['status']?.toString() ?? '',
      createdAt: parsedDate,
      type: json['type']?.toString(),
      enquiryId: parsedEnquiryId,
      category: json['category']?.toString(),
      actionSlug: json['action_slug']?.toString() ?? json['slug']?.toString(),
      rawJson: json,
    );
  }
}
