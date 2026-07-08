import 'package:flutter/material.dart';
import '../services/settings_storage_service.dart';
import '../theme/colors.dart';
import '../widgets/glass_card.dart';

class StorageDetailScreen extends StatefulWidget {
  const StorageDetailScreen({super.key});

  @override
  State<StorageDetailScreen> createState() => _StorageDetailScreenState();
}

class _StorageDetailScreenState extends State<StorageDetailScreen> {
  final _storage = SettingsStorageService();
  double _usageKb = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final kb = await _storage.calculateStorageUsageKb();
    setState(() {
      _usageKb = kb;
      _loading = false;
    });
  }

  String get _usageLabel {
    if (_usageKb < 1024) return '${_usageKb.toStringAsFixed(1)} KB';
    return '${(_usageKb / 1024).toStringAsFixed(2)} MB';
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
                  const Text('Storage', style: TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.purple))
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                      children: [
                        GlassCard(
                          tinted: true,
                          borderRadius: 20,
                          child: Column(
                            children: [
                              const Icon(Icons.folder_open_rounded, color: AppColors.purpleLight, size: 30),
                              const SizedBox(height: 10),
                              Text(_usageLabel, style: const TextStyle(color: AppColors.white, fontSize: 24, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              const Text('Local data used', style: TextStyle(color: AppColors.textTertiary, fontSize: 12)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text('This includes your tasks, events, conversations, notes, and settings stored on this device.',
                            style: TextStyle(color: AppColors.textTertiary, fontSize: 12, height: 1.5)),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}