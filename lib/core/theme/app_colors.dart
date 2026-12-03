import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primaryOrange = Color(0xFFE86A2A);
  static const Color darkBurntOrange = Color(0xFFA94416);

  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFF9F5);

  static const Color primaryText = Color(0xFF2B211C);
  static const Color secondaryText = Color(0xFF756A64);

  static const Color border = Color(0xFFF1D8C9);

  static const Color success = Color(0xFF4F9D69);
  static const Color error = Color(0xFFC94C4C);

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Colors.transparent;

  static const MaterialColor primaryOrangeSwatch = MaterialColor(
    0xFFE86A2A,
    <int, Color>{
      50: Color(0xFFFFF5F0),
      100: Color(0xFFFDE1D3),
      200: Color(0xFFF9C6A7),
      300: Color(0xFFF4A777),
      400: Color(0xFFEE834D),
      500: Color(0xFFE86A2A),
      600: Color(0xFFD85F22),
      700: Color(0xFFB84F1A),
      800: Color(0xFF963F14),
      900: Color(0xFF7A2F0E),
    },
  );
}
