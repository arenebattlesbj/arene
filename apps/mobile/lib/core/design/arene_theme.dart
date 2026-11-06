import 'package:flutter/material.dart';

import 'arene_palette.dart';
import 'arene_colors.dart';
import 'arene_text.dart';
import 'tokens.dart';

ThemeData areneTheme([ArenePalette palette = ArenePalette.nuit]) {
  final isDark = identical(palette, ArenePalette.nuit);
  final scheme = ColorScheme(
    brightness: isDark ? Brightness.dark : Brightness.light,
    primary: AreneColors.action,
    onPrimary: palette.followButtonForeground,
    secondary: AreneColors.campB,
    onSecondary: palette.text,
    error: AreneColors.error,
    onError: AreneColors.abyss,
    surface: palette.card,
    onSurface: palette.text,
    outline: palette.line,
  );

  return ThemeData(
    brightness: scheme.brightness,
    useMaterial3: true,
    fontFamily: AreneText.family,
    colorScheme: scheme,
    scaffoldBackgroundColor: palette.background,
    textTheme: AreneText.theme.apply(
      bodyColor: palette.text,
      displayColor: palette.text,
    ),
    dividerColor: palette.line,
    extensions: [palette],
    appBarTheme: AppBarTheme(
      backgroundColor: palette.background,
      foregroundColor: palette.text,
      iconTheme: IconThemeData(color: palette.icon),
      titleTextStyle: AreneText.titleLarge.copyWith(
        color: palette.text,
        fontFamily: AreneText.family,
      ),
    ),
    cardTheme: CardThemeData(
      color: palette.card,
      elevation: isDark ? 0 : 2,
      shadowColor: const Color(0x140B1A2B),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.cardRelief,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AreneTokens.space16,
        vertical: AreneTokens.space16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
        borderSide: BorderSide(color: palette.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
        borderSide: BorderSide(color: palette.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
        borderSide: const BorderSide(color: AreneColors.action),
      ),
    ),
  );
}

ThemeData areneThemeNuit() => areneTheme(ArenePalette.nuit);

ThemeData areneThemeClair() => areneTheme(ArenePalette.clair);
