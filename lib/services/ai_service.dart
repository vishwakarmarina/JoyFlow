import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AiService {
  static const _workerUrl = 'https://joyflow-ai-proxy.joyflow-navin.workers.dev/chat';

  Future<String> sendMessage(String message) async {
    try {
      final response = await http.post(
        Uri.parse(_workerUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'message': message}),
      );

      if (kDebugMode) {
        print('AI Response status: ${response.statusCode}');
        print('AI Response body: ${response.body}');
      }

      if (response.body.isEmpty) {
        return 'Error: Empty response from server (status ${response.statusCode})';
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode != 200) {
        return 'Error: ${data['error'] ?? 'Something went wrong'}';
      }

      return data['reply'] as String? ?? 'Sorry, I could not generate a response.';
    } catch (e) {
      if (kDebugMode) {
        print('AI Service exception: $e');
      }
      return 'Connection error: $e';
    }
  }
}