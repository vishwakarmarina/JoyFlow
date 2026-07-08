import 'package:flutter/material.dart';

class Event {
  Event({
    required this.id,
    required this.title,
    required this.date,
    required this.startTime,
    required this.endTime,
    this.category = EventCategory.personal,
  });

  final String id;
  String title;
  DateTime date;
  TimeOfDay startTime;
  TimeOfDay endTime;
  EventCategory category;

  Color get color {
    switch (category) {
      case EventCategory.meeting:
        return const Color(0xFF6D5DF6);
      case EventCategory.focus:
        return const Color(0xFF34D399);
      case EventCategory.personal:
        return const Color(0xFFFBBF24);
    }
  }

  String get timeRangeLabel => '${_formatTime(startTime)} - ${_formatTime(endTime)}';

  String get startLabel {
    final hour = startTime.hour.toString().padLeft(2, '0');
    final minute = startTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static String _formatTime(TimeOfDay t) {
    final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'date': date.toIso8601String(),
        'startHour': startTime.hour,
        'startMinute': startTime.minute,
        'endHour': endTime.hour,
        'endMinute': endTime.minute,
        'category': category.name,
      };

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] as String,
      title: json['title'] as String,
      date: DateTime.parse(json['date'] as String),
      startTime: TimeOfDay(hour: json['startHour'] as int, minute: json['startMinute'] as int),
      endTime: TimeOfDay(hour: json['endHour'] as int, minute: json['endMinute'] as int),
      category: EventCategory.values.firstWhere(
        (c) => c.name == json['category'],
        orElse: () => EventCategory.personal,
      ),
    );
  }
}

enum EventCategory { meeting, focus, personal }