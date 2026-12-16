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

class _RootShellState extends State<RootShell> with SingleTickerProviderStateMixin {
  static const _tabLogo = ResizeImage(
    AssetImage('assets/images/joyflow_tab_logo.png'),
    width: 192,
    height: 192,
  );

  int _index = 0;
  bool _logoPrecacheStarted = false;
  late final AnimationController _tabTransitionController;
  late final Animation<double> _overlayOpacity;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;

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
    _tabTransitionController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    _overlayOpacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0, end: 1)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 10,
      ),
      TweenSequenceItem(tween: ConstantTween<double>(1), weight: 75),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1, end: 0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 15,
      ),
    ]).animate(_tabTransitionController);
    _logoOpacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0, end: 1)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 18,
      ),
      TweenSequenceItem(tween: ConstantTween<double>(1), weight: 64),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1, end: 0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 18,
      ),
    ]).animate(_tabTransitionController);
    _logoScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.96, end: 1)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1, end: 0.98)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 70,
      ),
    ]).animate(_tabTransitionController);
    GlobalAudioService.instance.init();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_logoPrecacheStarted) return;
    _logoPrecacheStarted = true;
    precacheImage(_tabLogo, context);
  }

  @override
  void dispose() {
    _tabTransitionController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _index) return;
    setState(() => _index = index);
    _tabTransitionController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: IndexedStack(index: _index, children: _screens),
                ),
                const AmbientMiniPlayer(),
              ],
            ),
          ),
          bottomNavigationBar: BottomNav(
            currentIndex: _index,
            onTap: _selectTab,
          ),
        ),
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _tabTransitionController,
            child: Image(
              image: _tabLogo,
              width: 56,
              height: 56,
              filterQuality: FilterQuality.medium,
            ),
            builder: (context, child) {
              if (!_tabTransitionController.isAnimating) {
                return const SizedBox.shrink();
              }
              return AbsorbPointer(
                child: Opacity(
                  opacity: _overlayOpacity.value,
                  child: ColoredBox(
                    color: Colors.black,
                    child: Center(
                      child: Opacity(
                        opacity: _logoOpacity.value,
                        child: Transform.scale(
                          scale: _logoScale.value,
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}