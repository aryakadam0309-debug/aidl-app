import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'labs_screen.dart';
import 'profile_screen.dart';
import 'progress_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  static void switchTab(BuildContext context, int index) => context.findAncestorStateOfType<_AppShellState>()?.select(index);

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;
  String? labsFilter;

  void select(int i, {String? filter}) => setState(() {
    index = i;
    labsFilter = filter;
  });

  @override
  Widget build(BuildContext context) {
    final pages = [const HomeScreen(), const LabsScreen(), const ProgressScreen(), const ProfileScreen()];
    return Scaffold(
      body: Stack(
        children: [
          for (var i = 0; i < pages.length; i++)
            AnimatedOpacity(
              duration: const Duration(milliseconds: 220),
              opacity: index == i ? 1 : 0,
              child: IgnorePointer(
                ignoring: index != i,
                child: TickerMode(enabled: index == i, child: pages[i]),
              ),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 20, offset: Offset(0, -4))],
        ),
        child: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: select,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.science_outlined), selectedIcon: Icon(Icons.science_rounded), label: 'Labs'),
            NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights_rounded), label: 'Progress'),
            NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
