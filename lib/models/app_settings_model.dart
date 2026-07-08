class AppSettings {
  AppSettings({
    this.notificationsEnabled = true,
    this.syncEnabled = true,
    this.language = 'English',
  });

  bool notificationsEnabled;
  bool syncEnabled;
  String language;

  Map<String, dynamic> toJson() => {
        'notificationsEnabled': notificationsEnabled,
        'syncEnabled': syncEnabled,
        'language': language,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      syncEnabled: json['syncEnabled'] as bool? ?? true,
      language: json['language'] as String? ?? 'English',
    );
  }
}