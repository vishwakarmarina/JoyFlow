import 'package:flutter/material.dart';
import '../services/screen_time_service.dart';
import '../theme/colors.dart';

Future<void> showScreenTimeDialog(BuildContext context) {
  return showDialog(
    context: context,
    barrierColor: Colors.black.withOpacity(0.75),
    builder: (context) => const _ScreenTimeDialogContent(),
  );
}

class _ScreenTimeDialogContent extends StatefulWidget {
  const _ScreenTimeDialogContent();

  @override
  State<_ScreenTimeDialogContent> createState() => _ScreenTimeDialogContentState();
}

class _ScreenTimeDialogContentState extends State<_ScreenTimeDialogContent> {
  final _service = ScreenTimeService();
  bool _loading = true;
  bool _hasAccess = false;
  int _minutes = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final access = await _service.hasUsageAccess();
    if (access) {
      final minutes = await _service.getScreenTimeTodayMinutes();
      setState(() {
        _hasAccess = true;
        _minutes = minutes;
        _loading = false;
      });
    } else {
      setState(() {
        _hasAccess = false;
        _loading = false;
      });
    }
  }

  String get _formattedTime {
    final hours = _minutes ~/ 60;
    final mins = _minutes % 60;
    if (hours == 0) return '${mins}m';
    return '${hours}h ${mins}m';
  }

  Color get _levelColor {
    final level = ScreenTimeCategorizer.categorize(_minutes);
    switch (level) {
      case UsageLevel.good:
        return AppColors.success;
      case UsageLevel.moderate:
        return AppColors.warning;
      case UsageLevel.high:
        return AppColors.error;
    }
  }

  String get _levelLabel {
    return ScreenTimeCategorizer.label(ScreenTimeCategorizer.categorize(_minutes));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: AppColors.black,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
        ),
        child: _loading
            ? const SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator(color: AppColors.purple)),
              )
            : !_hasAccess
                ? _PermissionContent(
                    onGrant: () async {
                      await _service.openUsageAccessSettings();
                    },
                    onRefresh: _load,
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.glassPurpleFill,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.hourglass_bottom_rounded, color: AppColors.purpleLight, size: 22),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        "Today's Screen Time",
                        style: TextStyle(color: AppColors.textTertiary, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _formattedTime,
                        style: const TextStyle(color: AppColors.white, fontSize: 34, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: _levelColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _levelLabel,
                          style: TextStyle(color: _levelColor, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: TextButton.styleFrom(
                            backgroundColor: AppColors.glassFill,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Close', style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}

class _PermissionContent extends StatelessWidget {
  const _PermissionContent({required this.onGrant, required this.onRefresh});
  final VoidCallback onGrant;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.lock_outline_rounded, color: AppColors.purpleLight, size: 28),
        const SizedBox(height: 16),
        const Text(
          'Usage Access Needed',
          style: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        const Text(
          'To show your screen time, JoyFlow needs permission. Find JoyFlow in the list and enable it.',
          style: TextStyle(color: AppColors.textTertiary, fontSize: 13, height: 1.5),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(onPressed: onGrant, child: const Text('Open Settings')),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: TextButton(onPressed: onRefresh, child: const Text("I've enabled it — Refresh")),
        ),
      ],
    );
  }
}