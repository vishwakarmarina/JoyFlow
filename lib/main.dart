import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'services/onboarding_storage_service.dart';
import 'services/global_audio_service.dart';
import 'screens/onboarding_screen.dart';
import 'screens/home_screen.dart';
import 'screens/messages_screen.dart';
import 'screens/planner_screen.dart';
import 'screens/ai_screen.dart';
import 'screens/settings_screen.dart';
import 'widgets/bottom_nav.dart';
import 'widgets/ambient_mini_player.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const JoyFlowApp());
}

class JoyFlowApp extends StatelessWidget {
  const JoyFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
  title: 'JoyFlow',
  debugShowCheckedModeBanner: false,
  theme: AppTheme.darkTheme,
  scrollBehavior: const AppScrollBehavior(),
  home: const AppEntryPoint(),
);
  }
}

class AppEntryPoint extends StatefulWidget {
  const AppEntryPoint({super.key});

  @override
  State<AppEntryPoint> createState() => _AppEntryPointState();
}

class _AppEntryPointState extends State<AppEntryPoint> {
  final _onboardingStorage = OnboardingStorageService();
  bool _loading = true;
  bool _hasCompletedOnboarding = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final completed = await _onboardingStorage.hasCompletedOnboarding();
    setState(() {
      _hasCompletedOnboarding = completed;
      _loading = false;
    });
  }

  void _onOnboardingComplete() {
    setState(() => _hasCompletedOnboarding = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFF000000),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF6D5DF6))),
      );
    }

    if (!_hasCompletedOnboarding) {
      return OnboardingScreen(onComplete: _onOnboardingComplete);
    }

    return const RootShell();
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    MessagesScreen(),
    PlannerScreen(),
    AiScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    GlobalAudioService.instance.init();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: IndexedStack(
                  key: ValueKey(_index),
                  index: _index,
                  children: _screens,
                ),
              ),
            ),
            const AmbientMiniPlayer(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}