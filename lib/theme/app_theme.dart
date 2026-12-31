import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const Color cream = Color(0xFFF7F2E6);
  static const Color forestGreen = Color(0xFF23473D);
  static const Color terracotta = Color(0xFF9B533A);
  static const Color ink = Color(0xFF263F38);
  static const Color mutedGreen = Color(0xFF587267);
  static const Color border = Color(0xFFDCD6C9);
  static const Color surface = Color(0xFFFCF9F1);

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.light(
      primary: forestGreen,
      onPrimary: cream,
      secondary: terracotta,
      onSecondary: cream,
      surface: cream,
      onSurface: ink,
      outline: border,
    ),
    scaffoldBackgroundColor: cream,
    textTheme: const TextTheme(
      displaySmall: TextStyle(
        color: ink,
        fontFamily: 'serif',
        fontSize: 40,
        height: 1.08,
        fontWeight: FontWeight.w400,
      ),
      headlineSmall: TextStyle(
        color: ink,
        fontFamily: 'serif',
        fontSize: 28,
        height: 1.15,
        fontWeight: FontWeight.w400,
      ),
      titleLarge: TextStyle(
        color: ink,
        fontFamily: 'serif',
        fontSize: 22,
        height: 1.2,
        fontWeight: FontWeight.w400,
      ),
      bodyLarge: TextStyle(
        color: mutedGreen,
        fontSize: 15,
        height: 1.45,
      ),
      bodyMedium: TextStyle(
        color: mutedGreen,
        fontSize: 14,
        height: 1.4,
      ),
      labelSmall: TextStyle(
        color: terracotta,
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.6,
        height: 1.3,
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: border),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: forestGreen,
        foregroundColor: cream,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: forestGreen,
        minimumSize: const Size.fromHeight(52),
        side: const BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
  );
}
