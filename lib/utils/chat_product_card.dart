import 'dart:convert';

class ChatProductCardData {
  final String id;
  final String name;
  final String price;
  final String image;
  final String url;

  const ChatProductCardData({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    required this.url,
  });

  factory ChatProductCardData.fromJson(Map<String, dynamic> json) {
    return ChatProductCardData(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Listing').toString(),
      price: (json['price'] ?? '').toString(),
      image: (json['image'] ?? '').toString(),
      url: (json['url'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'image': image,
        'url': url,
      };
}

class ParsedChatMessage {
  final ChatProductCardData? productCard;
  final String text;

  const ParsedChatMessage({
    required this.productCard,
    required this.text,
  });
}

const String _productCardPrefix = '[[PRODUCT_CARD:';
final RegExp _productCardRegex = RegExp(r'^\[\[PRODUCT_CARD:([\s\S]*?)\]\]\s*');

String encodeProductCardMessage({
  required String id,
  required String name,
  String price = '',
  String image = '',
  String url = '',
  required String messageText,
}) {
  if (name.trim().isEmpty && image.trim().isEmpty) {
    return messageText;
  }
  final payload = {
    'id': id,
    'name': name.trim().isNotEmpty ? name.trim() : 'Listing',
    'price': price,
    'image': image,
    'url': url,
  };
  final encoded = '$_productCardPrefix${jsonEncode(payload)}]]';
  return messageText.isNotEmpty ? '$encoded\n$messageText' : encoded;
}

ParsedChatMessage parseProductCardMessage(String rawText) {
  final match = _productCardRegex.firstMatch(rawText);
  if (match == null) {
    return ParsedChatMessage(productCard: null, text: rawText);
  }
  try {
    final jsonStr = match.group(1) ?? '';
    final decoded = jsonDecode(jsonStr);
    if (decoded is Map<String, dynamic>) {
      final card = ChatProductCardData.fromJson(decoded);
      final text = rawText.substring(match.end);
      return ParsedChatMessage(productCard: card, text: text);
    }
  } catch (_) {}
  return ParsedChatMessage(productCard: null, text: rawText);
}

String getPlainMessagePreview(String rawText) {
  final parsed = parseProductCardMessage(rawText);
  if (parsed.text.trim().isNotEmpty) return parsed.text.trim();
  if (parsed.productCard != null && parsed.productCard!.name.isNotEmpty) {
    return 'Enquiry: ${parsed.productCard!.name}';
  }
  return '';
}
