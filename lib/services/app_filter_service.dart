import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AppFilterService {
  static const _hiddenKey = 'joyflow_hidden_message_apps';

  Future<Set<String>> loadHiddenPackages() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_hiddenKey);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.cast<String>().toSet();
  }

  Future<void> saveHiddenPackages(Set<String> hidden) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_hiddenKey, jsonEncode(hidden.toList()));
  }
}