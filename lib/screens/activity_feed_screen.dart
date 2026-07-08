import 'package:flutter/material.dart';
import '../models/notification_item_model.dart';
import '../services/notification_bridge_service.dart';
import '../theme/colors.dart';
import '../widgets/glass_card.dart';

class ActivityFeedScreen extends StatefulWidget {
  const ActivityFeedScreen({super.key});

  @override
  State<ActivityFeedScreen> createState() => _ActivityFeedScreenState();
}

class _ActivityFeedScreenState extends State<ActivityFeedScreen> {
  final _service = NotificationBridgeService();
  List<NotificationItem> _items = [];
  bool _loading = true;
  bool _permissionGranted = false;

  @override
  void initState() {
    super.initState();
    _service.addListener(_onNewNotification);
    _init();
  }

  @override
  void dispose() {
    _service.removeListener(_onNewNotification);
    super.dispose();
  }

  Future<void> _init() async {
    final granted = await _service.isNotificationAccessGranted();
    final items = await _service.loadFeed();
    setState(() {
      _permissionGranted = granted;
      _items = items;
      _loading = false;
    });
  }

  void _onNewNotification(NotificationItem item) {
    setState(() => _items.insert(0, item));
  }

  Future<void> _openSettings() async {
    await _service.openNotificationSettings();
  }

  Future<void> _clearFeed() async {
    await _service.clearFeed();
    setState(() => _items = []);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.white, size: 18),
                  ),
                  const Text('Activity Feed', style: TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  if (_items.isNotEmpty)
                    IconButton(
                      onPressed: _clearFeed,
                      icon: const Icon(Icons.delete_outline_rounded, color: AppColors.textTertiary, size: 20),
                    ),
                ],
              ),
            ),
            if (_loading)
              const Expanded(child: Center(child: CircularProgressIndicator(color: AppColors.purple)))
            else if (!_permissionGranted)
              Expanded(child: _PermissionPrompt(onGrant: _openSettings, onRefresh: _init))
            else if (_items.isEmpty)
              const Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.notifications_none_rounded, color: AppColors.textTertiary, size: 32),
                      SizedBox(height: 10),
                      Text('No activity yet', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                      SizedBox(height: 4),
                      Text('Notifications will appear here as they arrive', style: TextStyle(color: AppColors.textTertiary, fontSize: 12)),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  itemCount: _items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => _FeedTile(item: _items[i]),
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
          const Icon(Icons.notifications_active_outlined, color: AppColors.purpleLight, size: 40),
          const SizedBox(height: 16),
          const Text('Notification Access Needed', style: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          const Text(
            'To show activity here, JoyFlow needs permission to read device notifications. This opens Android Settings — find JoyFlow in the list and enable it.',
            style: TextStyle(color: AppColors.textTertiary, fontSize: 13, height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onGrant,
              child: const Text('Open Settings'),
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: onRefresh,
            child: const Text("I've enabled it — Refresh"),
          ),
        ],
      ),
    );
  }
}

class _FeedTile extends StatelessWidget {
  const _FeedTile({required this.item});
  final NotificationItem item;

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
    return GlassCard(
      borderRadius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.title.isEmpty ? item.packageName : item.title,
                  style: const TextStyle(color: AppColors.white, fontSize: 14, fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(_timeLabel, style: const TextStyle(color: AppColors.textTertiary, fontSize: 11)),
            ],
          ),
          if (item.text.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(item.text, style: const TextStyle(color: AppColors.textTertiary, fontSize: 13, height: 1.4)),
          ],
        ],
      ),
    );
  }
}