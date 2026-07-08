class InstalledApp {
  InstalledApp({
    required this.packageName,
    required this.appName,
    required this.iconBase64,
  });

  final String packageName;
  final String appName;
  final String iconBase64;

  factory InstalledApp.fromMap(Map<dynamic, dynamic> map) {
    return InstalledApp(
      packageName: map['packageName'] as String? ?? '',
      appName: map['appName'] as String? ?? '',
      iconBase64: map['icon'] as String? ?? '',
    );
  }
}