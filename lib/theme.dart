import 'package:flutter/material.dart';

/// Tema terang & gelap KopiNusa (UAS: ditambah mode gelap).
class AppTheme {
  static const brown = Color(0xFF4E342E);
  static const gold = Color(0xFFD7A86E);
  static const cream = Color(0xFFFFF3E0);

  static ThemeData light() => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: brown),
        scaffoldBackgroundColor: cream,
        appBarTheme: const AppBarTheme(
          backgroundColor: brown,
          foregroundColor: Colors.white,
        ),
      );

  static ThemeData dark() => ThemeData(
        useMaterial3: true,
        colorScheme:
            ColorScheme.fromSeed(seedColor: brown, brightness: Brightness.dark),
        scaffoldBackgroundColor: const Color(0xFF1B1412),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF2B1F1B),
          foregroundColor: Colors.white,
        ),
      );
}

/// Warna yang menyesuaikan mode terang/gelap.
extension AppColors on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get cardBg => isDark ? const Color(0xFF2B211E) : Colors.white;
  Color get subtleText => isDark ? Colors.white70 : Colors.grey.shade700;
}
