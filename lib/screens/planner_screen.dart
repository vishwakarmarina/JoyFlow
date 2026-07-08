import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../services/event_storage_service.dart';
import '../theme/colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/new_event_sheet.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  final _storage = EventStorageService();
  List<Event> _events = [];
  bool _loading = true;

  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    final events = await _storage.loadEvents();
    setState(() {
      _events = events;
      _loading = false;
    });
  }

  List<DateTime> get _weekDays {
    final startOfWeek = _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
    return List.generate(7, (i) => DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day + i));
  }

  List<Event> get _selectedDayEvents {
    final list = _events.where((e) =>
        e.date.year == _selectedDate.year &&
        e.date.month == _selectedDate.month &&
        e.date.day == _selectedDate.day).toList();
    list.sort((a, b) {
      final aMinutes = a.startTime.hour * 60 + a.startTime.minute;
      final bMinutes = b.startTime.hour * 60 + b.startTime.minute;
      return aMinutes.compareTo(bMinutes);
    });
    return list;
  }

  void _prevWeek() {
    setState(() => _selectedDate = _selectedDate.subtract(const Duration(days: 7)));
  }

  void _nextWeek() {
    setState(() => _selectedDate = _selectedDate.add(const Duration(days: 7)));
  }

  Future<void> _addEvent() async {
    final newEvent = await showNewEventSheet(context, _selectedDate);
    if (newEvent == null) return;
    setState(() => _events.add(newEvent));
    await _storage.saveEvents(_events);
  }

  Future<void> _editEvent(Event event) async {
    final updated = await showNewEventSheet(context, event.date, existingEvent: event);
    if (updated == null) return;
    await _storage.saveEvents(_events);
    setState(() {});
  }

  Future<void> _deleteEvent(Event event) async {
    setState(() => _events.removeWhere((e) => e.id == event.id));
    await _storage.saveEvents(_events);
  }

  String get _monthLabel {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[_selectedDate.month - 1]} ${_selectedDate.year}';
  }

  String get _selectedDateLabel {
    const weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${weekdays[_selectedDate.weekday - 1]}, ${_selectedDate.day} ${months[_selectedDate.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.purple));
    }

    final dayEvents = _selectedDayEvents;

    return Container(
      color: AppColors.background,
      child: RefreshIndicator(
        color: AppColors.purple,
        backgroundColor: AppColors.surfaceElevated,
        onRefresh: _loadEvents,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Planner', style: TextStyle(color: AppColors.white, fontSize: 24, fontWeight: FontWeight.w700)),
                GestureDetector(
                  onTap: _addEvent,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AppColors.purple, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.add_rounded, color: AppColors.white, size: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: _prevWeek,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    child: const Icon(Icons.chevron_left_rounded, color: AppColors.textTertiary),
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _selectedDate = DateTime.now()),
                  child: Text(_monthLabel, style: const TextStyle(color: AppColors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                ),
                GestureDetector(
                  onTap: _nextWeek,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    child: const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: _weekDays.map((day) {
                final selected = day.year == _selectedDate.year &&
                    day.month == _selectedDate.month &&
                    day.day == _selectedDate.day;
                const labels = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];

                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedDate = day),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.purple : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        children: [
                          Text(
                            labels[day.weekday - 1],
                            style: TextStyle(
                              color: selected ? AppColors.white : AppColors.textTertiary,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${day.day}',
                            style: TextStyle(
                              color: selected ? AppColors.white : AppColors.textSecondary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_selectedDateLabel, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500)),
                GestureDetector(
                  onTap: () => setState(() => _selectedDate = DateTime.now()),
                  child: const Text('Today', style: TextStyle(color: AppColors.purpleLight, fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (dayEvents.isEmpty)
              GlassCard(
                borderRadius: 16,
                child: Column(
                  children: const [
                    Icon(Icons.event_note_outlined, color: AppColors.textTertiary, size: 28),
                    SizedBox(height: 8),
                    Text('No events for this day', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              )
            else
              ...dayEvents.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _EventRow(
                      event: e,
                      onDelete: () => _deleteEvent(e),
                      onEdit: () => _editEvent(e),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({required this.event, required this.onDelete, required this.onEdit});
  final Event event;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 46,
            child: Text(event.startLabel, style: const TextStyle(color: AppColors.textTertiary, fontSize: 12)),
          ),
          Column(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(shape: BoxShape.circle, color: event.color),
              ),
              Expanded(child: Container(width: 1.5, color: AppColors.border)),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onLongPress: () => _showActions(context),
              child: GlassCard(
                borderRadius: 14,
                blur: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                onTap: onEdit,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.title, style: const TextStyle(color: AppColors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(event.timeRangeLabel, style: const TextStyle(color: AppColors.textTertiary, fontSize: 12)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showActions(BuildContext context) {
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
                title: const Text('Edit Event', style: TextStyle(color: AppColors.white)),
                onTap: () {
                  Navigator.pop(context);
                  onEdit();
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                title: const Text('Delete Event', style: TextStyle(color: AppColors.error)),
                onTap: () {
                  Navigator.pop(context);
                  onDelete();
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}