import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../theme/colors.dart';

Future<Event?> showNewEventSheet(BuildContext context, DateTime selectedDate, {Event? existingEvent}) {
  return showModalBottomSheet<Event>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _NewEventSheet(selectedDate: selectedDate, existingEvent: existingEvent),
  );
}

class _NewEventSheet extends StatefulWidget {
  const _NewEventSheet({required this.selectedDate, this.existingEvent});
  final DateTime selectedDate;
  final Event? existingEvent;

  @override
  State<_NewEventSheet> createState() => _NewEventSheetState();
}

class _NewEventSheetState extends State<_NewEventSheet> {
  late final TextEditingController _titleController;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late EventCategory _category;

  bool get _isEditing => widget.existingEvent != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existingEvent;
    _titleController = TextEditingController(text: e?.title ?? '');
    _startTime = e?.startTime ?? const TimeOfDay(hour: 9, minute: 0);
    _endTime = e?.endTime ?? const TimeOfDay(hour: 10, minute: 0);
    _category = e?.category ?? EventCategory.meeting;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.purple,
              onPrimary: AppColors.white,
              surface: AppColors.surfaceElevated,
              onSurface: AppColors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startTime = picked;
      } else {
        _endTime = picked;
      }
    });
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    if (_isEditing) {
      widget.existingEvent!.title = title;
      widget.existingEvent!.startTime = _startTime;
      widget.existingEvent!.endTime = _endTime;
      widget.existingEvent!.category = _category;
      Navigator.of(context).pop(widget.existingEvent);
    } else {
      final event = Event(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        date: widget.selectedDate,
        startTime: _startTime,
        endTime: _endTime,
        category: _category,
      );
      Navigator.of(context).pop(event);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        decoration: const BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),
            Text(_isEditing ? 'Edit Event' : 'New Event', style: const TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: _titleController,
                autofocus: true,
                style: const TextStyle(color: AppColors.white, fontSize: 14),
                cursorColor: AppColors.purple,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  hintText: 'Event title...',
                  hintStyle: TextStyle(color: AppColors.textTertiary),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _pickTime(isStart: true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.schedule_rounded, color: AppColors.textTertiary, size: 16),
                          const SizedBox(width: 6),
                          Text(_startTime.format(context), style: const TextStyle(color: AppColors.white, fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _pickTime(isStart: false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.schedule_rounded, color: AppColors.textTertiary, size: 16),
                          const SizedBox(width: 6),
                          Text(_endTime.format(context), style: const TextStyle(color: AppColors.white, fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<EventCategory>(
              initialValue: _category,
              dropdownColor: AppColors.surfaceElevated,
              style: const TextStyle(color: AppColors.white, fontSize: 14),
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textTertiary),
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.card,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
              items: EventCategory.values.map((c) {
                return DropdownMenuItem(value: c, child: Text(c.name[0].toUpperCase() + c.name.substring(1)));
              }).toList(),
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                child: Text(_isEditing ? 'Save Changes' : 'Add Event'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}