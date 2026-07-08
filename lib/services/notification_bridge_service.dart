import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/notification_item_model.dart';

class NotificationBridgeService {
  static const _channel = MethodChannel('com.example.joyflow/notifications');
  static const _storageKey = 'joyflow_activity_feed';

  final _listeners = <void Function(NotificationItem)>[];

  NotificationBridgeService() {
    _channel.setMethodCallHandler(_handleMethodCall);
  }

  Future<dynamic> _handleMethodCall(MethodCall call) async {
    if (call.method == 'onNotificationReceived') {
      final map = call.arguments as Map<dynamic, dynamic>;
      final item = NotificationItem.fromPlatformMap(map);

      await _appendToStorage(item);

      for (final listener in _listeners) {
        listener(item);
      }
    }
  }

  void addListener(void Function(NotificationItem) listener) {
    _listeners.add(listener);
  }

  void removeListener(void Function(NotificationItem) listener) {
    _listeners.remove(listener);
  }

  Future<bool> isNotificationAccessGranted() async {
    final result = await _channel.invokeMethod<bool>('isNotificationAccessGranted');
    return result ?? false;
  }

  Future<void> openNotificationSettings() async {
    await _channel.invokeMethod('openNotificationSettings');
  }

  Future<List<NotificationItem>> loadFeed() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    final items = decoded.map((n) => NotificationItem.fromJson(n as Map<String, dynamic>)).toList();
    items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return items;
  }

  Future<void> _appendToStorage(NotificationItem item) async {
    final existing = await loadFeed();
    existing.insert(0, item);
    final trimmed = existing.take(200).toList();

    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(trimmed.map((n) => n.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  Future<void> clearFeed() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}