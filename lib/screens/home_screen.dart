import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/task_storage_service.dart';
import '../services/onboarding_storage_service.dart';
import '../theme/colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/search_box.dart';
import '../widgets/new_task_sheet.dart';
import 'notes_screen.dart';
import 'activity_feed_screen.dart';
import 'joy_ambients_screen.dart';
import '../widgets/app_shortcuts_box.dart';
import '../services/quote_service.dart';
import '../widgets/quote_dialog.dart';
import '../widgets/screen_time_dialog.dart';
import '../models/notification_item_model.dart';
import '../services/notification_bridge_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = TaskStorageService();
  final _onboardingStorage = OnboardingStorageService();
  final _notificationService = NotificationBridgeService();
  List<Task> _tasks = [];
  List<NotificationItem> _recentMessages = [];
  String _userName = '';
  bool _loading = true;

  @override
void initState() {
  super.initState();
  _loadTasks();
  _loadUserName();
  _loadRecentMessages();
}

Future<void> _loadRecentMessages() async {
  final items = await _notificationService.loadFeed();
  setState(() => _recentMessages = items.take(1).toList());
}

  Future<void> _loadTasks() async {
    final tasks = await _storage.loadTasks();
    setState(() {
      _tasks = tasks;
      _loading = false;
    });
  }

  Future<void> _loadUserName() async {
    final name = await _onboardingStorage.getUserName();
    setState(() => _userName = name);
  }

  List<Task> get _todayTasks {
    final now = DateTime.now();
    final list = _tasks.where((t) =>
        t.dateTime.year == now.year &&
        t.dateTime.month == now.month &&
        t.dateTime.day == now.day).toList();
    list.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return list;
  }

  Future<void> _toggleTask(Task task) async {
    setState(() => task.done = !task.done);
    await _storage.saveTasks(_tasks);
  }

  Future<void> _addTask() async {
    final newTask = await showNewTaskSheet(context);
    if (newTask == null) return;
    setState(() => _tasks.add(newTask));
    await _storage.saveTasks(_tasks);
  }

  Future<void> _editTask(Task task) async {
    final updated = await showNewTaskSheet(context, existingTask: task);
    if (updated == null) return;
    await _storage.saveTasks(_tasks);
    setState(() {});
  }

  Future<void> _deleteTask(Task task) async {
    setState(() => _tasks.removeWhere((t) => t.id == task.id));
    await _storage.saveTasks(_tasks);
  }

  void _showTaskActions(Task task) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceElevated,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit_outlined, color: AppColors.purpleLight),
                title: const Text('Edit Task', style: TextStyle(color: AppColors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _editTask(task);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                title: const Text('Delete Task', style: TextStyle(color: AppColors.error)),
                onTap: () {
                  Navigator.pop(context);
                  _deleteTask(task);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.purple));
    }

    final todayTasks = _todayTasks;
    final completedTodayCount = todayTasks.where((task) => task.done).length;
    final progressPercent = todayTasks.isEmpty
        ? 0
        : (completedTodayCount / todayTasks.length * 100).round();

    return Container(
      color: AppColors.background,
      child: RefreshIndicator(
        color: AppColors.purple,
        backgroundColor: AppColors.surfaceElevated,
        onRefresh: _loadTasks,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          children: [
            _TopBar(),
            const SizedBox(height: 24),
            const Text('Good Morning,', style: TextStyle(color: AppColors.purpleLight, fontSize: 22, fontWeight: FontWeight.w600)),
            Row(
              children: [
                Text('$_userName ', style: const TextStyle(color: AppColors.white, fontSize: 26, fontWeight: FontWeight.w700)),
                const Text('👋', style: TextStyle(fontSize: 22)),
              ],
            ),
            const SizedBox(height: 6),
            const Text("Let's make today productive", style: TextStyle(color: AppColors.textTertiary, fontSize: 14)),
            const SizedBox(height: 20),
            const SearchBox(hint: 'Search anything...'),
            const SizedBox(height: 20),
            _FocusCard(
  totalTasks: todayTasks.length,
  completedTasks: completedTodayCount,
  progressPercent: progressPercent,
),
const SizedBox(height: 20),
const AppShortcutsBox(),
const SizedBox(height: 20),
GlassCard(
  borderRadius: 16,
  blur: 0,
  onTap: () => Navigator.of(context).push(
    MaterialPageRoute(builder: (context) => const ActivityFeedScreen()),
  ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AppColors.glassPurpleFill, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.notifications_active_outlined, color: AppColors.purpleLight, size: 18),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text('Activity Feed', style: TextStyle(color: AppColors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Today's Tasks", style: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w600)),
                Text('${todayTasks.length} total', style: const TextStyle(color: AppColors.textTertiary, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 12),
            if (todayTasks.isEmpty)
              GlassCard(
                borderRadius: 16,
                blur: 0,
                child: Column(
                  children: const [
                    Icon(Icons.event_available_outlined, color: AppColors.textTertiary, size: 28),
                    SizedBox(height: 8),
                    Text('No tasks for today', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              )
            else
              ...todayTasks.map((task) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _TaskTile(
                      task: task,
                      onToggle: () => _toggleTask(task),
                      onLongPress: () => _showTaskActions(task),
                    ),
                  )),
            const SizedBox(height: 24),
            const Text('Quick Actions', style: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _QuickAction(icon: Icons.add_rounded, label: 'New Task', onTap: _addTask)),
                const SizedBox(width: 10),
                Expanded(child: _QuickAction(icon: Icons.hourglass_bottom_rounded, label: 'Screen Time', onTap: () {
  showScreenTimeDialog(context);
})),
                const SizedBox(width: 10),
                Expanded(child: _QuickAction(icon: Icons.note_alt_outlined, label: 'New Note', onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => const NotesScreen()));
                })),
                const SizedBox(width: 10),
                Expanded(child: _QuickAction(icon: Icons.spa_outlined, label: 'JoyAmbients', onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => const JoyAmbientsScreen()));
                })),
              ],
            ),
            const SizedBox(height: 24),
Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: const [
    Text('Messages', style: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w600)),
    Text('See all', style: TextStyle(color: AppColors.purpleLight, fontSize: 13, fontWeight: FontWeight.w600)),
  ],
),
const SizedBox(height: 12),
_MessagePreview(item: _recentMessages.isNotEmpty ? _recentMessages.first : null),
const SizedBox(height: 20),
            _ProductivityCard(progressPercent: progressPercent, todayTasks: todayTasks),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.glassPurpleFill,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.bolt_rounded, color: AppColors.purpleLight, size: 20),
        ),
        const SizedBox(width: 8),
        const Text('JoyFlow', style: TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w700)),
        const Spacer(),
        GestureDetector(
          onTap: () {
            final quote = QuoteService().getTodayQuote();
            showQuoteDialog(context, quote);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.purple,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.format_quote_rounded, color: AppColors.white, size: 14),
                SizedBox(width: 6),
                Text('Quotes', style: TextStyle(color: AppColors.white, fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        const CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.surfaceElevated,
          child: Icon(Icons.person, color: AppColors.textTertiary, size: 18),
        ),
      ],
    );
  }
}

class _FocusCard extends StatelessWidget {
  const _FocusCard({
    required this.totalTasks,
    required this.completedTasks,
    required this.progressPercent,
  });

  final int totalTasks;
  final int completedTasks;
  final int progressPercent;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      tinted: true,
      borderRadius: 22,
      blur: 0,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Your Main Focus', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 6),
                const Text('Product Launch', style: TextStyle(color: AppColors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(
                  totalTasks == 0
                      ? 'No tasks scheduled yet'
                      : '$completedTasks of $totalTasks tasks done today',
                  style: const TextStyle(color: AppColors.textTertiary, fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text('🔥', style: TextStyle(fontSize: 11)),
                      SizedBox(width: 4),
                      Text('High Priority', style: TextStyle(color: AppColors.warning, fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 64,
            height: 64,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 64,
                  height: 64,
                  child: CircularProgressIndicator(
                    value: progressPercent / 100,
                    strokeWidth: 5,
                    backgroundColor: AppColors.glassFill,
                    valueColor: const AlwaysStoppedAnimation(AppColors.purple),
                  ),
                ),
                Text('$progressPercent%', style: const TextStyle(color: AppColors.white, fontSize: 14, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.task, required this.onToggle, required this.onLongPress});
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: onLongPress,
      child: GlassCard(
        borderRadius: 16,
        blur: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        onTap: onToggle,
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: task.done ? AppColors.purple : Colors.transparent,
                border: Border.all(color: task.done ? AppColors.purple : AppColors.border, width: 1.5),
              ),
              child: task.done ? const Icon(Icons.check_rounded, size: 14, color: AppColors.white) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                task.title,
                style: TextStyle(
                  color: task.done ? AppColors.textTertiary : AppColors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  decoration: task.done ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            Text(task.timeLabel, style: const TextStyle(color: AppColors.textTertiary, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 16,
      blur: 0,
      padding: const EdgeInsets.symmetric(vertical: 14),
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.glassPurpleFill,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.purpleLight, size: 18),
          ),
          const SizedBox(height: 8),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _MessagePreview extends StatelessWidget {
  const _MessagePreview({required this.item});
  final NotificationItem? item;

  String _timeLabel(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    if (item == null) {
      return GlassCard(
        borderRadius: 16,
        blur: 0,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        child: const Center(
          child: Text('No recent messages', style: TextStyle(color: AppColors.textTertiary, fontSize: 13)),
        ),
      );
    }

    return GlassCard(
      borderRadius: 16,
      blur: 0,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          const CircleAvatar(radius: 20, backgroundColor: AppColors.surfaceElevated, child: Icon(Icons.mail_outline_rounded, color: AppColors.textTertiary, size: 18)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item!.title.isEmpty ? item!.packageName : item!.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.white, fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  item!.text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textTertiary, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(_timeLabel(item!.timestamp), style: const TextStyle(color: AppColors.textTertiary, fontSize: 11)),
        ],
      ),
    );
  }
}

class _ProductivityCard extends StatelessWidget {
  const _ProductivityCard({required this.progressPercent, required this.todayTasks});
  final int progressPercent;
  final List<Task> todayTasks;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      tinted: true,
      borderRadius: 22,
      blur: 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('Your Productivity', style: TextStyle(color: AppColors.white, fontSize: 15, fontWeight: FontWeight.w600)),
              Row(
                children: [
                  Text('Today', style: TextStyle(color: AppColors.textTertiary, fontSize: 12)),
                  Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textTertiary, size: 16),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text('$progressPercent%', style: const TextStyle(color: AppColors.white, fontSize: 32, fontWeight: FontWeight.w800)),
          const Text('Productivity Score', style: TextStyle(color: AppColors.textTertiary, fontSize: 12)),
          const SizedBox(height: 14),
          SizedBox(
            height: 50,
            child: CustomPaint(painter: _SparklinePainter(progressPercent: progressPercent), size: const Size(double.infinity, 50)),
          ),
        ],
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({required this.progressPercent});
  final int progressPercent;

  @override
  void paint(Canvas canvas, Size size) {
    final level = 1 - (progressPercent / 100).clamp(0.0, 1.0);
    final points = [0.6, 0.5, 0.55, 0.45, 0.5, 0.4, level];

    final path = Path();
    for (int i = 0; i < points.length; i++) {
      final x = size.width * i / (points.length - 1);
      final y = size.height * points[i];
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final linePaint = Paint()
      ..color = AppColors.purpleLight
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);

    final lastX = size.width;
    final lastY = size.height * points.last;
    canvas.drawCircle(Offset(lastX, lastY), 4, Paint()..color = AppColors.white);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) => oldDelegate.progressPercent != progressPercent;
}