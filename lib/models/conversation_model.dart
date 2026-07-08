import 'message_model.dart';

class Conversation {
  Conversation({
    required this.id,
    required this.name,
    required this.isGroup,
    this.favorite = false,
    this.muted = false,
    List<ChatMessage>? messages,
  }) : messages = messages ?? [];

  final String id;
  String name;
  bool isGroup;
  bool favorite;
  bool muted;
  List<ChatMessage> messages;

  ChatMessage? get lastMessage => messages.isEmpty ? null : messages.last;

  int get unreadCount => 0;

  String get lastMessagePreview {
    if (messages.isEmpty) return 'No messages yet';
    final last = messages.last;
    return last.isMe ? 'You: ${last.text}' : last.text;
  }

  String get lastMessageTimeLabel => lastMessage?.timeLabel ?? '';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'isGroup': isGroup,
        'favorite': favorite,
        'muted': muted,
        'messages': messages.map((m) => m.toJson()).toList(),
      };

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] as String,
      name: json['name'] as String,
      isGroup: json['isGroup'] as bool,
      favorite: json['favorite'] as bool? ?? false,
      muted: json['muted'] as bool? ?? false,
      messages: (json['messages'] as List<dynamic>? ?? [])
          .map((m) => ChatMessage.fromJson(m as Map<String, dynamic>))
          .toList(),
    );
  }
}