import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

class ConversationStorageService {
  static const _key = 'joyflow_conversations';

  Future<List<Conversation>> loadConversations() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);

    if (raw == null || raw.isEmpty) {
      final seeded = _seedConversations();
      await saveConversations(seeded);
      return seeded;
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((c) => Conversation.fromJson(c as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveConversations(List<Conversation> conversations) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(conversations.map((c) => c.toJson()).toList());
    await prefs.setString(_key, encoded);
  }

  List<Conversation> _seedConversations() {
    final now = DateTime.now();
    return [
      Conversation(
        id: '1',
        name: 'Sarah Johnson',
        isGroup: false,
        favorite: true,
        messages: [
          ChatMessage(id: 'm1', text: 'Hey! Can you share the latest designs?', isMe: false, timestamp: now.subtract(const Duration(hours: 2))),
        ],
      ),
      Conversation(
        id: '2',
        name: 'Design Team',
        isGroup: true,
        messages: [
          ChatMessage(id: 'm2', text: "Looks good! Let's proceed.", isMe: false, timestamp: now.subtract(const Duration(hours: 3))),
        ],
      ),
      Conversation(
        id: '3',
        name: 'Michael Chen',
        isGroup: false,
        messages: [
          ChatMessage(id: 'm3', text: 'Thanks for the update!', isMe: false, timestamp: now.subtract(const Duration(days: 1))),
        ],
      ),
      Conversation(
        id: '4',
        name: 'Marketing Team',
        isGroup: true,
        muted: true,
        messages: [
          ChatMessage(id: 'm4', text: 'New campaign is live 🚀', isMe: false, timestamp: now.subtract(const Duration(days: 1))),
        ],
      ),
      Conversation(
        id: '5',
        name: 'David Wilson',
        isGroup: false,
        messages: [
          ChatMessage(id: 'm5', text: 'Can we reschedule our meeting?', isMe: false, timestamp: now.subtract(const Duration(days: 2))),
        ],
      ),
    ];
  }
}