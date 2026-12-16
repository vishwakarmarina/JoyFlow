import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/app_shortcut_model.dart';
import '../services/app_shortcuts_service.dart';
import '../screens/app_picker_screen.dart';
import '../theme/colors.dart';
import 'glass_card.dart';

class AppShortcutsBox extends StatefulWidget {
  const AppShortcutsBox({super.key});

  @override
  State<AppShortcutsBox> createState() => _AppShortcutsBoxState();
}

class _AppShortcutsBoxState extends State<AppShortcutsBox> {
  final _service = AppShortcutsService();
  List<InstalledApp> _allApps = [];
  List<String> _selectedPackages = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final selected = await _service.loadSelectedPackages();
    final allApps = await _service.getInstalledApps();
    setState(() {
      _selectedPackages = selected;
      _allApps = allApps;
      _loading = false;
    });
  }

  List<InstalledApp> get _selectedApps {
    return _selectedPackages
        .map((pkg) => _allApps.where((a) => a.packageName == pkg).firstOrNull)
        .whereType<InstalledApp>()
        .toList();
  }

  Future<void> _openPicker() async {
    final result = await Navigator.of(context).push<List<String>>(
      MaterialPageRoute(builder: (context) => AppPickerScreen(initiallySelected: _selectedPackages)),
    );
    if (result == null) return;
    setState(() => _selectedPackages = result);
    await _service.saveSelectedPackages(result);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox(height: 90, child: Center(child: CircularProgressIndicator(color: AppColors.purple)));
    }

    final apps = _selectedApps;

    return GlassCard(
      borderRadius: 18,
      blur: 0,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('My Apps', style: TextStyle(color: AppColors.white, fontSize: 14, fontWeight: FontWeight.w600)),
              GestureDetector(
                onTap: _openPicker,
                child: const Text('Edit', style: TextStyle(color: AppColors.purpleLight, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (apps.isEmpty)
            GestureDetector(
              onTap: _openPicker,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border, style: BorderStyle.solid),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.add_rounded, color: AppColors.textTertiary, size: 20),
                    SizedBox(height: 4),
                    Text('Add up to 5 apps', style: TextStyle(color: AppColors.textTertiary, fontSize: 12)),
                  ],
                ),
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: apps.map((app) {
                Uint8List? iconBytes;
                try {
                  iconBytes = base64Decode(app.iconBase64);
                } catch (_) {}

                return GestureDetector(
                  onTap: () => _service.launchApp(app.packageName),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: iconBytes != null
                            ? Image.memory(iconBytes, width: 44, height: 44)
                            : Container(
                                width: 44,
                                height: 44,
                                color: AppColors.card,
                                child: const Icon(Icons.apps_rounded, color: AppColors.textTertiary),
                              ),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        width: 50,
                        child: Text(
                          app.appName,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppColors.textTertiary, fontSize: 10),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}