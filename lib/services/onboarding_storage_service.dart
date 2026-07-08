import 'package:shared_preferences/shared_preferences.dart';

class OnboardingStorageService {
  static const _completedKey = 'joyflow_onboarding_completed';
  static const _nameKey = 'joyflow_user_name';

  Future<bool> hasCompletedOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_completedKey) ?? false;
  }

  Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_nameKey) ?? 'there';
  }

  Future<void> completeOnboarding(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, name.trim());
    await prefs.setBool(_completedKey, true);
  }

  Future<void> updateName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, name.trim());
  }
}