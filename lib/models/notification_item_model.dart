class NotificationItem {
  NotificationItem({
    required this.packageName,
    required this.title,
    required this.text,
    required this.timestamp,
  });

  final String packageName;
  final String title;
  final String text;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => {
        'packageName': packageName,
        'title': title,
        'text': text,
        'timestamp': timestamp.toIso8601String(),
      };

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      packageName: json['packageName'] as String,
      title: json['title'] as String,
      text: json['text'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  factory NotificationItem.fromPlatformMap(Map<dynamic, dynamic> map) {
    final rawTimestamp = map['timestamp'] as int? ?? DateTime.now().millisecondsSinceEpoch;
    return NotificationItem(
      packageName: map['packageName'] as String? ?? '',
      title: map['title'] as String? ?? '',
      text: map['text'] as String? ?? '',
      timestamp: DateTime.fromMillisecondsSinceEpoch(rawTimestamp),
    );
  }
}