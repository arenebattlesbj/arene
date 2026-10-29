import 'package:flutter/material.dart';

/// Palette « nuit de stade » (D-017) : interface sombre et neutre, la couleur appartient aux camps.
abstract final class AreneColors {
  static const night = Color(0xFF10121B);
  static const surface = Color(0xFF1A1D2A);
  static const line = Color(0xFF2C3042);
  static const ivory = Color(0xFFF5F0E6);
  static const muted = Color(0xFFA3A6B5);
  static const campA = Color(0xFFF29A38);
  static const campB = Color(0xFF4BA3F2);
  static const gold = Color(0xFFF2C14E);
  static const success = Color(0xFF3FBF8F);
  static const error = Color(0xFFFF6B5E);
}

ThemeData areneTheme() {
  final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: AreneColors.night,
    colorScheme: base.colorScheme.copyWith(
      primary: AreneColors.ivory,
      onPrimary: AreneColors.night,
      surface: AreneColors.surface,
      onSurface: AreneColors.ivory,
      outline: AreneColors.line,
      error: AreneColors.error,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(backgroundColor: AreneColors.ivory, foregroundColor: AreneColors.night),
    ),
  );
}
