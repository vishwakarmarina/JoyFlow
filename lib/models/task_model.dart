class Task {
  Task({
    required this.id,
    required this.title,
    required this.dateTime,
    this.done = false,
    this.priority = TaskPriority.medium,
  });

  final String id;
  String title;
  DateTime dateTime;
  bool done;
  TaskPriority priority;

  String get timeLabel {
    final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'dateTime': dateTime.toIso8601String(),
        'done': done,
        'priority': priority.name,
      };

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      dateTime: DateTime.parse(json['dateTime'] as String),
      done: json['done'] as bool,
      priority: TaskPriority.values.firstWhere(
        (p) => p.name == json['priority'],
        orElse: () => TaskPriority.medium,
      ),
    );
  }
}

enum TaskPriority { low, medium, high }