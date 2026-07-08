import 'package:flutter/material.dart';
import '../models/profile_model.dart';
import '../models/app_settings_model.dart';
import '../services/settings_storage_service.dart';
import '../theme/colors.dart';
import '../widgets/glass_card.dart';
import 'profile_edit_screen.dart';
import 'storage_detail_screen.dart';
import 'activity_feed_screen.dart';


class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _storage = SettingsStorageService();
  Profile? _profile;
  AppSettings? _settings;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final profile = await _storage.loadProfile();
    final settings = await _storage.loadSettings();
    setState(() {
      _profile = profile;
      _settings = settings;
      _loading = false;
    });
  }

  Future<void> _editProfile() async {
    final updated = await Navigator.of(context).push<Profile>(
      MaterialPageRoute(builder: (context) => ProfileEditScreen(profile: _profile!)),
    );
    if (updated != null) setState(() => _profile = updated);
  }

  Future<void> _toggleNotifications(bool value) async {
    setState(() => _settings!.notificationsEnabled = value);
    await _storage.saveSettings(_settings!);
  }

  Future<void> _toggleSync(bool value) async {
    setState(() => _settings!.syncEnabled = value);
    await _storage.saveSettings(_settings!);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _profile == null || _settings == null) {
      return const Center(child: CircularProgressIndicator(color: AppColors.purple));
    }

    return Container(
      color: AppColors.background,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        children: [
          const Text('Settings', style: TextStyle(color: AppColors.white, fontSize: 24, fontWeight: FontWeight.w700)),
          const SizedBox(height: 18),
          GlassCard(
            borderRadius: 16,
            blur: 0,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            onTap: _editProfile,
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.surfaceElevated,
                  child: Icon(Icons.person, color: AppColors.textTertiary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_profile!.name, style: const TextStyle(color: AppColors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 3),
                      Text(_profile!.email, style: const TextStyle(color: AppColors.textTertiary, fontSize: 12)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _SectionLabel('General'),
          const SizedBox(height: 10),
          GlassCard(
            borderRadius: 16,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _ToggleRow(
                  icon: Icons.notifications_none_rounded,
                  label: 'Notifications',
                  value: _settings!.notificationsEnabled,
                  onChanged: _toggleNotifications,
                ),
                const Divider(color: AppColors.divider, height: 1),
                _ToggleRow(
                  icon: Icons.sync_rounded,
                  label: 'Sync',
                  value: _settings!.syncEnabled,
                  onChanged: _toggleSync,
                  isLast: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _SectionLabel('Account'),
          const SizedBox(height: 10),
          GlassCard(
            borderRadius: 16,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _NavRow(icon: Icons.person_outline_rounded, label: 'Profile', onTap: _editProfile),
                const Divider(color: AppColors.divider, height: 1),
                _NavRow(
                  icon: Icons.folder_open_rounded,
                  label: 'Storage',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const StorageDetailScreen()),
                  ),
                ),
                const Divider(color: AppColors.divider, height: 1),
                _NavRow(
                  icon: Icons.notifications_active_outlined,
                  label: 'Activity Feed',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const ActivityFeedScreen()),
                  ),
                  isLast: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _SectionLabel('About'),
          const SizedBox(height: 10),
          GlassCard(
            borderRadius: 16,
            padding: EdgeInsets.zero,
            child: Column(
              children: const [
                _NavRow(icon: Icons.info_outline_rounded, label: 'About JoyFlow', trailing: 'Version 1.0.0', isLast: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: const TextStyle(color: AppColors.textTertiary, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.3));
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
    this.isLast = false,
  });

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: const TextStyle(color: AppColors.white, fontSize: 14, fontWeight: FontWeight.w500))),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.icon,
    required this.label,
    this.trailing,
    this.onTap,
    this.isLast = false,
  });

  final IconData icon;
  final String label;
  final String? trailing;
  final VoidCallback? onTap;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: AppColors.textSecondary, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: const TextStyle(color: AppColors.white, fontSize: 14, fontWeight: FontWeight.w500))),
            if (trailing != null) ...[
              Text(trailing!, style: const TextStyle(color: AppColors.textTertiary, fontSize: 13)),
              const SizedBox(width: 6),
            ],
            const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary, size: 18),
          ],
        ),
      ),
    );
  }
}