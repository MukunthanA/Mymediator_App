class ChatPartner {
  final int id;
  final String name;
  final String? email;

  ChatPartner({
    required this.id,
    required this.name,
    this.email,
  });

  factory ChatPartner.fromJson(Map<String, dynamic> json) {
    return ChatPartner(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'User',
      email: json['email'],
    );
  }
}

class ChatConversation {
  final ChatPartner partner;
  final String lastMessage;
  final String? lastMessageAt;
  final int unreadCount;

  ChatConversation({
    required this.partner,
    required this.lastMessage,
    this.lastMessageAt,
    this.unreadCount = 0,
  });

  factory ChatConversation.fromJson(Map<String, dynamic> json) {
    return ChatConversation(
      partner: ChatPartner.fromJson(json['partner'] ?? {}),
      lastMessage: json['last_message'] ?? '',
      lastMessageAt: json['last_message_at'],
      unreadCount: json['unread_count'] ?? 0,
    );
  }
}

class ChatMessage {
  final int id;
  final int inUserId;
  final int outUserId;
  final String message;
  final String? createdAt;
  final bool seen;

  ChatMessage({
    required this.id,
    required this.inUserId,
    required this.outUserId,
    required this.message,
    this.createdAt,
    this.seen = false,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] ?? 0,
      inUserId: json['in_user_id'] ?? 0,
      outUserId: json['out_user_id'] ?? 0,
      message: json['message'] ?? '',
      createdAt: json['created_at'],
      seen: json['seen'] == true || json['seen'] == 1,
    );
  }
}
