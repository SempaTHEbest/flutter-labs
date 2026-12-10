import 'package:flutter/material.dart';

class Brand {
  static const teal = Color(0xFF0F766E);
  static const tealDark = Color(0xFF0B4F4A);
  static const amber = Color(0xFFE8A33D);
  static const paper = Color(0xFFF6F4EE);
  static const ink = Color(0xFF1F2328);
  static const missed = Color(0xFFB42318);
}

const habitColors = <Color>[
  Color(0xFF0F766E),
  Color(0xFF2563EB),
  Color(0xFF7C3AED),
  Color(0xFFDB2777),
  Color(0xFFDC2626),
  Color(0xFFEA580C),
  Color(0xFFCA8A04),
  Color(0xFF16A34A),
];

const habitIcons = <IconData>[
  Icons.check_circle_outline,
  Icons.fitness_center,
  Icons.directions_run,
  Icons.self_improvement,
  Icons.menu_book,
  Icons.local_drink,
  Icons.coffee,
  Icons.bedtime,
  Icons.school,
  Icons.code,
  Icons.music_note,
  Icons.brush,
  Icons.eco,
  Icons.smoke_free,
  Icons.savings,
  Icons.pets,
];

IconData habitIcon(int i) => habitIcons[i.clamp(0, habitIcons.length - 1)];

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: Brand.teal,
    primary: Brand.teal,
    secondary: Brand.amber,
    surface: Brand.paper,
    error: Brand.missed,
  );
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: Brand.paper,
    appBarTheme: const AppBarTheme(
      backgroundColor: Brand.paper,
      foregroundColor: Brand.ink,
      centerTitle: false,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE4E1D8)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}
