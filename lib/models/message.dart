import 'user.dart';

class Message {
  final int id;
  final int loadId;
  final int senderId;
  final String content;
  final DateTime createdAt;
  
  // Mesajı gönderenin adını/resmini göstermek için opsiyonel nesne
  final User? sender;

  Message({
    required this.id,
    required this.loadId,
    required this.senderId,
    required this.content,
    required this.createdAt,
    this.sender,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] ?? 0,
      loadId: json['loadId'] ?? 0,
      senderId: json['senderId'] ?? 0,
      content: json['content'] ?? '',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      sender: json['sender'] != null ? User.fromJson(json['sender']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'loadId': loadId,
      'senderId': senderId,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}