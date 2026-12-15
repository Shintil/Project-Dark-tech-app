import 'package:material_ui/material_ui.dart';

class AppColors {
  static const background = Color(0xFFEFF2F0); // page
  static const card = Color(0xFFE3E7E5); // light cards
  static const ink = Color(0xFF14232A); // headings
  static const muted = Color(0xFF55646A); // body text
  static const teal = Color(0xFF0F5E6E); // buttons, brand
  static const dark = Color(0xFF0B2C34); // dark section
  static const mint = Color(0xFFA8D5BA); // accents
  static const orange = Color(0xFFF26B3A); // highlight
}

ThemeData buildTheme() {
  final base = ThemeData().textTheme;
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.teal,
      primary: AppColors.teal,
      secondary: AppColors.orange,
      surface: AppColors.background,
    ),
    textTheme: base.apply(
      bodyColor: AppColors.muted,
      displayColor: AppColors.ink,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        shape: const StadiumBorder(), // pill shape
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
  );
}