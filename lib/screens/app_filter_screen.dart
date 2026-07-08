import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/app_shortcut_model.dart';
import '../services/app_shortcuts_service.dart';
import '../services/app_filter_service.dart';
import '../theme/colors.dart';

class AppFilterScreen extends StatefulWidget {
  const AppFilterScreen({super.key});

  @override
  State<AppFilterScreen> createState() => _AppFilterScreenState();
}

class _AppFilterScreenState extends State<AppFilterScreen> {
  final _appsService = AppShortcutsService();
  final _filterService = AppFilterService();
  List<InstalledApp> _apps = [];
  Set<String> _hidden = {};
  bool _loading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final apps = await _appsService.getInstalledApps();
    final hidden = await _filterService.loadHiddenPackages();
    setState(() {
      _apps = apps;
      _hidden = hidden;
      _loading = false;
    });
  }

  List<InstalledApp> get _filteredApps {
    if (_query.isEmpty) return _apps;
    return _apps.where((a) => a.appName.toLowerCase().contains(_query.toLowerCase())).toList();
  }

  Future<void> _toggle(String packageName) async {
    setState(() {
      if (_hidden.contains(packageName)) {
        _hidden.remove(packageName);
      } else {
        _hidden.add(packageName);
      }
    });
    await _filterService.saveHiddenPackages(_hidden);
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
                  const Text('Filter Apps', style: TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Turn off any app you don\'t want to see messages from',
                style: const TextStyle(color: AppColors.textTertiary, fontSize: 13),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded, color: AppColors.textTertiary, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        onChanged: (v) => setState(() => _query = v),
                        style: const TextStyle(color: AppColors.white, fontSize: 14),
                        cursorColor: AppColors.purple,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 14),
                          hintText: 'Search apps...',
                          hintStyle: TextStyle(color: AppColors.textTertiary, fontSize: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.purple))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      itemCount: _filteredApps.length,
                      itemBuilder: (context, i) {
                        final app = _filteredApps[i];
                        final isShown = !_hidden.contains(app.packageName);
                        Uint8List? iconBytes;
                        try {
                          iconBytes = base64Decode(app.iconBase64);
                        } catch (_) {}

                        return ListTile(
                          leading: iconBytes != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.memory(iconBytes, width: 36, height: 36),
                                )
                              : Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(8)),
                                  child: const Icon(Icons.apps_rounded, color: AppColors.textTertiary, size: 18),
                                ),
                          title: Text(app.appName, style: const TextStyle(color: AppColors.white, fontSize: 14, fontWeight: FontWeight.w500)),
                          trailing: Switch(
                            value: isShown,
                            onChanged: (_) => _toggle(app.packageName),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}