import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_shortcut_model.dart';

class AppShortcutsService {
  static const _channel = MethodChannel('com.example.joyflow/apps');
  static const _storageKey = 'joyflow_selected_app_shortcuts';
  static const maxShortcuts = 5;

  static List<InstalledApp>? _cachedApps;
  static Future<List<InstalledApp>>? _pendingFetch;

  Future<List<InstalledApp>> getInstalledApps({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedApps != null) return _cachedApps!;
    if (_pendingFetch != null) return _pendingFetch!;

    _pendingFetch = _fetchApps();
    final apps = await _pendingFetch!;
    _cachedApps = apps;
    _pendingFetch = null;
    return apps;
  }

  Future<List<InstalledApp>> _fetchApps() async {
    final result = await _channel.invokeMethod<List<dynamic>>('getInstalledApps');
    if (result == null) return [];
    return result
        .map((e) => InstalledApp.fromMap(e as Map<dynamic, dynamic>))
        .toList();
  }

  Future<bool> launchApp(String packageName) async {
    final result = await _channel.invokeMethod<bool>('launchApp', {'packageName': packageName});
    return result ?? false;
  }

  Future<List<String>> loadSelectedPackages() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.cast<String>();
  }

  Future<void> saveSelectedPackages(List<String> packageNames) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(packageNames));
  }
}