import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'messages_screen.dart';
import 'planner_screen.dart';
import 'settings_screen.dart';

import '../widgets/bottom_nav.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int currentIndex = 0;

  final List<Widget> pages = const [
    HomeScreen(),
    MessagesScreen(),
    PlannerScreen(),
    SettingsScreen(),
    SettingsScreen(), // Temporary AI placeholder
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],

      bottomNavigationBar: BottomNav(
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
      ),
    );
  }
}