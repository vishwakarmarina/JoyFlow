import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/app_shortcut_model.dart';
import '../services/app_shortcuts_service.dart';
import '../theme/colors.dart';

class AppPickerScreen extends StatefulWidget {
  const AppPickerScreen({super.key, required this.initiallySelected});
  final List<String> initiallySelected;

  @override
  State<AppPickerScreen> createState() => _AppPickerScreenState();
}

class _AppPickerScreenState extends State<AppPickerScreen> {
  final _service = AppShortcutsService();
  List<InstalledApp> _apps = [];
  List<InstalledApp> _filtered = [];
  late Set<String> _selected;
  bool _loading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selected = widget.initiallySelected.toSet();
    _loadApps();
  }

  Future<void> _loadApps() async {
    final apps = await _service.getInstalledApps();
    setState(() {
      _apps = apps;
      _filtered = apps;
      _loading = false;
    });
  }

  void _filter(String query) {
    setState(() {
      _query = query;
      _filtered = _apps.where((a) => a.appName.toLowerCase().contains(query.toLowerCase())).toList();
    });
  }

  void _toggle(InstalledApp app) {
    setState(() {
      if (_selected.contains(app.packageName)) {
        _selected.remove(app.packageName);
      } else {
        if (_selected.length >= AppShortcutsService.maxShortcuts) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('You can only select up to ${AppShortcutsService.maxShortcuts} apps')),
          );
          return;
        }
        _selected.add(app.packageName);
      }
    });
  }

  void _save() {
    Navigator.of(context).pop(_selected.toList());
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
                  const Text('Select Apps', style: TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Text('${_selected.length}/${AppShortcutsService.maxShortcuts}', style: const TextStyle(color: AppColors.purpleLight, fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 16),
                  TextButton(
                    onPressed: _save,
                    child: const Text('Done'),
                  ),
                ],
              ),
            ),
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
                        onChanged: _filter,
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
                      itemCount: _filtered.length,
                      itemBuilder: (context, i) {
                        final app = _filtered[i];
                        final isSelected = _selected.contains(app.packageName);
                        Uint8List? iconBytes;
                        try {
                          iconBytes = base64Decode(app.iconBase64);
                        } catch (_) {}

                        return ListTile(
                          onTap: () => _toggle(app),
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
                          trailing: isSelected
                              ? const Icon(Icons.check_circle_rounded, color: AppColors.purple)
                              : const Icon(Icons.circle_outlined, color: AppColors.textTertiary),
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