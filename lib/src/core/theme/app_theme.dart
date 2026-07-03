import 'package:flutter/material.dart';

ThemeData buildAppTheme() {
  const mist = Color(0xFFF6F1EA);
  const pearl = Color(0xFFFFFCF8);
  const espresso = Color(0xFF201512);
  const terracotta = Color(0xFFC8734A);
  const blush = Color(0xFFE8C6AF);
  const cocoa = Color(0xFF7A5746);
  const olive = Color(0xFF6D7651);

  final scheme = ColorScheme.fromSeed(
    seedColor: terracotta,
    brightness: Brightness.light,
    surface: pearl,
    primary: terracotta,
    secondary: cocoa,
  );

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: mist,
    useMaterial3: true,
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
          fontSize: 38,
          fontWeight: FontWeight.w800,
          color: espresso,
          height: 1.05),
      headlineMedium: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          color: espresso,
          height: 1.1),
      headlineSmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: espresso,
          height: 1.15),
      titleLarge:
          TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: espresso),
      titleMedium:
          TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: espresso),
      bodyLarge: TextStyle(fontSize: 16, color: espresso, height: 1.4),
      bodyMedium: TextStyle(fontSize: 14, color: espresso, height: 1.45),
      labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: espresso,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: const TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: espresso,
      ),
    ),
    cardTheme: CardThemeData(
      color: pearl,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: BorderSide(color: terracotta.withValues(alpha: 0.12)),
      ),
      margin: EdgeInsets.zero,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: terracotta,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: espresso,
        side: BorderSide(color: terracotta.withValues(alpha: 0.22)),
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: cocoa,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      labelStyle: TextStyle(color: cocoa.withValues(alpha: 0.86)),
      hintStyle: TextStyle(color: cocoa.withValues(alpha: 0.62)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: terracotta.withValues(alpha: 0.18)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: terracotta, width: 1.4),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: pearl,
      selectedColor: blush,
      disabledColor: pearl,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: terracotta.withValues(alpha: 0.14)),
      ),
      labelStyle: const TextStyle(color: espresso, fontWeight: FontWeight.w600),
      secondaryLabelStyle:
          const TextStyle(color: espresso, fontWeight: FontWeight.w700),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    ),
    tabBarTheme: TabBarThemeData(
      dividerColor: Colors.transparent,
      indicator: BoxDecoration(
        color: blush.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(16),
      ),
      labelColor: espresso,
      unselectedLabelColor: cocoa,
      labelStyle: const TextStyle(fontWeight: FontWeight.w700),
      unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
    ),
    iconTheme: const IconThemeData(color: olive),
    dividerTheme: DividerThemeData(
      color: terracotta.withValues(alpha: 0.12),
    ),
  );
}
