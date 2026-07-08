import 'package:flutter/painting.dart';

class AppColors {
  AppColors._();

  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);
  static const Color purple = Color(0xFF6D5DF6);

  static const Color purpleLight = Color(0xFF9C90FF);
  static const Color purpleDark = Color(0xFF4A3FD1);
  static const Color purpleMuted = Color(0xFF352F73);

  static const Color background = black;
  static const Color surface = Color(0xFF0A0A0A);
  static const Color surfaceElevated = Color(0xFF121212);
  static const Color card = surfaceElevated;

  static const Color glassFill = Color(0x14FFFFFF);
  static const Color glassFillStrong = Color(0x24FFFFFF);
  static const Color glassBorder = Color(0x26FFFFFF);
  static const Color glassPurpleFill = Color(0x1F6D5DF6);
  static const Color glassPurpleBorder = Color(0x4D6D5DF6);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xB3FFFFFF);
  static const Color textTertiary = Color(0x66FFFFFF);
  static const Color textDisabled = Color(0x33FFFFFF);

  static const Color border = Color(0x1AFFFFFF);
  static const Color divider = Color(0x0DFFFFFF);

  static const Color success = Color(0xFF34D399);
  static const Color warning = Color(0xFFFBBF24);
  static const Color error = Color(0xFFF87171);
  static const Color info = purpleLight;

  static const LinearGradient purpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [purple, purpleDark],
  );

  static const LinearGradient glassGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [glassFillStrong, glassFill],
  );

  static const LinearGradient backgroundGlow = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1A1330), black],
  );
}