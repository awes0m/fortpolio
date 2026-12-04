import 'package:flutter/material.dart';

class AppTheme {
  static const Color _primaryOrange = Color(0xFFFF7A18);
  static const Color _secondaryCyan = Color(0xFF00C2FF);

  static ThemeData get dark {
    const surface = Color(0xFF171A21);
    const background = Color(0xFF0E0F12);

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: _primaryOrange,
        secondary: _secondaryCyan,
        surface: surface,
        onPrimary: Colors.black,
        onSecondary: Colors.black,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: _primaryOrange,
        unselectedLabelColor: Colors.white60,
        indicatorColor: _primaryOrange,
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontWeight: FontWeight.bold),
        titleMedium: TextStyle(fontWeight: FontWeight.w600),
      ),
      useMaterial3: true,
    );
  }

  static ThemeData get light {
    const surface = Color(0xFFFFFFFF);
    const background = Color(0xFFF4F6FA);

    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.light(
        primary: Color(0xFFE8650A),
        secondary: Color(0xFF0094CC),
        surface: surface,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: Color(0xFF16181D),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 3,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: Color(0xFFE8650A),
        unselectedLabelColor: Color(0xFF5E6573),
        indicatorColor: Color(0xFFE8650A),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xFF16181D),
        ),
        titleMedium: TextStyle(
          fontWeight: FontWeight.w600,
          color: Color(0xFF16181D),
        ),
      ),
      useMaterial3: true,
    );
  }
}
