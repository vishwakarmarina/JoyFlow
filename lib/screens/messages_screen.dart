import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/notification_item_model.dart';
import '../models/app_shortcut_model.dart';
import '../services/notification_bridge_service.dart';
import '../services/app_filter_service.dart';
import '../services/app_shortcuts_service.dart';
import '../theme/colors.dart';
import 'app_filter_screen.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final _notificationService = NotificationBridgeService();
  final _filterService = AppFilterService();
  final _appsService = AppShortcutsService();

  List<NotificationItem> _items = [];
  Set<String> _hiddenPackages = {};
  Map<String, InstalledApp> _appLookup = {};
  bool _loading = true;
  bool _permissionGranted = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _notificationService.addListener(_onNewNotification);
    _init();
  }

  @override
  void dispose() {
    _notificationService.removeListener(_onNewNotification);
    super.dispose();
  }

  Future<void> _init() async {
    final granted = await _notificationService.isNotificationAccessGranted();
    final items = await _notificationService.loadFeed();
    final hidden = await _filterService.loadHiddenPackages();
    final apps = await _appsService.getInstalledApps();

    setState(() {
      _permissionGranted = granted;
      _items = items;
      _hiddenPackages = hidden;
      _appLookup = {for (final a in apps) a.packageName: a};
      _loading = false;
    });
  }

  void _onNewNotification(NotificationItem item) {
    setState(() => _items.insert(0, item));
  }

  Future<void> _openSettings() async {
    await _notificationService.openNotificationSettings();
  }

  Future<void> _openFilter() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const AppFilterScreen()),
    );
    final hidden = await _filterService.loadHiddenPackages();
    setState(() => _hiddenPackages = hidden);
  }

  List<NotificationItem> get _visibleItems {
    var list = _items.where((i) => !_hiddenPackages.contains(i.packageName)).toList();
    if (_query.trim().isNotEmpty) {
      list = list.where((i) =>
          i.title.toLowerCase().contains(_query.toLowerCase()) ||
          i.text.toLowerCase().contains(_query.toLowerCase())).toList();
    }
    return list;
  }

  String _appNameFor(String packageName) {
    return _appLookup[packageName]?.appName ?? packageName;
  }

  Uint8List? _iconFor(String packageName) {
    final base64Icon = _appLookup[packageName]?.iconBase64;
    if (base64Icon == null) return null;
    try {
      return base64Decode(base64Icon);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Messages', style: TextStyle(color: AppColors.white, fontSize: 24, fontWeight: FontWeight.w700)),
                  GestureDetector(
                    onTap: _openFilter,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                      child: const Icon(Icons.tune_rounded, color: AppColors.textSecondary, size: 18),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_permissionGranted)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border, width: 1),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      const Icon(Icons.search_rounded, color: AppColors.textTertiary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          onChanged: (v) => setState(() => _query = v),
                          cursorColor: AppColors.purple,
                          style: const TextStyle(color: AppColors.white, fontSize: 14),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 14),
                            hintText: 'Search messages...',
                            hintStyle: TextStyle(color: AppColors.textTertiary, fontSize: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            if (_loading)
              const Expanded(child: Center(child: CircularProgressIndicator(color: AppColors.purple)))
            else if (!_permissionGranted)
              Expanded(child: _PermissionPrompt(onGrant: _openSettings, onRefresh: _init))
            else if (_visibleItems.isEmpty)
              const Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.mail_outline_rounded, color: AppColors.textTertiary, size: 32),
                      SizedBox(height: 10),
                      Text('No messages yet', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                      SizedBox(height: 4),
                      Text('Messages from your apps will appear here', style: TextStyle(color: AppColors.textTertiary, fontSize: 12)),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.purple,
                  backgroundColor: AppColors.surfaceElevated,
                  onRefresh: _init,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    itemCount: _visibleItems.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final item = _visibleItems[i];
                      return _MessageTile(
                        item: item,
                        appName: _appNameFor(item.packageName),
                        iconBytes: _iconFor(item.packageName),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PermissionPrompt extends StatelessWidget {
  const _PermissionPrompt({required this.onGrant, required this.onRefresh});
  final VoidCallback onGrant;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.mail_lock_outlined, color: AppColors.purpleLight, size: 40),
          const SizedBox(height: 16),
          const Text('Notification Access Needed', style: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          const Text(
            'To show real messages here, JoyFlow needs permission to read device notifications.',
            style: TextStyle(color: AppColors.textTertiary, fontSize: 13, height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(onPressed: onGrant, child: const Text('Open Settings')),
          ),
          const SizedBox(height: 10),
          TextButton(onPressed: onRefresh, child: const Text("I've enabled it — Refresh")),
        ],
      ),
    );
  }
}

class _MessageTile extends StatelessWidget {
  const _MessageTile({required this.item, required this.appName, required this.iconBytes});
  final NotificationItem item;
  final String appName;
  final Uint8List? iconBytes;

  String get _timeLabel {
    final now = DateTime.now();
    final diff = now.difference(item.timestamp);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          iconBytes != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.memory(iconBytes!, width: 38, height: 38),
                )
              : Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(color: AppColors.surfaceElevated, borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.apps_rounded, color: AppColors.textTertiary, size: 18),
                ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title.isEmpty ? appName : item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.white, fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(_timeLabel, style: const TextStyle(color: AppColors.textTertiary, fontSize: 11)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(appName, style: const TextStyle(color: AppColors.purpleLight, fontSize: 11, fontWeight: FontWeight.w500)),
                if (item.text.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textTertiary, fontSize: 13, height: 1.4),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}