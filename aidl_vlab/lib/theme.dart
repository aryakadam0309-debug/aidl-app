import 'package:flutter/material.dart';

/// Brand palette from the redesign proposal (section 3.8).
class AppColors {
  static const maroon = Color(0xFF990000);
  static const maroonDark = Color(0xFF6B0000);
  static const maroonLight = Color(0xFFC23B3B);
  static const blush = Color(0xFFFBE9E7);
  static const cream = Color(0xFFFAF7F2);
  static const card = Colors.white;
  static const ink = Color(0xFF1C1B1F);
  static const muted = Color(0xFF6E6A67);
  static const line = Color(0xFFEDE6DD);

  static const right = Color(0xFF1E9E5A);
  static const rightBg = Color(0xFFE8F6EE);
  static const wrong = Color(0xFFD93025);
  static const wrongBg = Color(0xFFFDECEA);
  static const tip = Color(0xFF1A73E8);
  static const tipBg = Color(0xFFE8F0FE);
  static const gold = Color(0xFFE8A317);

  /// Canvas background for simulations — a deep navy so plots pop.
  static const simBg = Color(0xFF0F1424);
  static const simGrid = Color(0xFF1E2640);

  /// Categorical palette used across simulations.
  static const classes = [
    Color(0xFFFF5D73), // rose
    Color(0xFF3DD6D0), // teal
    Color(0xFFFFC145), // amber
    Color(0xFF8B7CFF), // violet
    Color(0xFF6BD968), // green
    Color(0xFFFF8A3D), // orange
  ];

  static const levelColors = {'Beginner': Color(0xFF1E9E5A), 'Intermediate': Color(0xFFE8A317), 'Advanced': Color(0xFFD93025)};
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.maroon, primary: AppColors.maroon, surface: AppColors.cream);
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.cream,
    textTheme: base.textTheme
        .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink)
        .copyWith(
          headlineMedium: base.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
          titleLarge: base.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2),
          bodyLarge: base.textTheme.bodyLarge?.copyWith(fontSize: 16, height: 1.5),
          bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: 15, height: 1.45),
        ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.cream,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.maroon,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 52),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.maroon,
        minimumSize: const Size(48, 52),
        side: const BorderSide(color: AppColors.maroon, width: 1.4),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: AppColors.maroon,
      thumbColor: AppColors.maroon,
      inactiveTrackColor: AppColors.line,
      trackHeight: 4,
    ),
    chipTheme: base.chipTheme.copyWith(
      side: const BorderSide(color: AppColors.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.blush,
      elevation: 0,
      height: 70,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontSize: 12,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          color: s.contains(WidgetState.selected) ? AppColors.maroon : AppColors.muted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(color: s.contains(WidgetState.selected) ? AppColors.maroon : AppColors.muted),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.line, space: 1),
  );
}
