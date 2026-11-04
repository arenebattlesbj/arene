import 'package:flutter/material.dart';

import 'arene_colors.dart';

@immutable
class ArenePalette extends ThemeExtension<ArenePalette> {
  const ArenePalette({
    required this.background,
    required this.card,
    required this.cardRelief,
    required this.line,
    required this.text,
    required this.secondaryText,
    required this.icon,
    required this.activeTabBackground,
    required this.activeTabForeground,
    required this.followButtonBackground,
    required this.followButtonForeground,
    required this.secondaryButtonBackground,
    required this.secondaryButtonForeground,
    required this.secondaryButtonBorder,
    required this.actionText,
    required this.goldText,
    required this.bottomBar,
    required this.campForeground,
  });

  static const nuit = ArenePalette(
    background: Color(0xFF020C18),
    card: Color(0xFF0A1D31),
    cardRelief: Color(0xFF0D2540),
    line: Color(0x12FFFFFF),
    text: Color(0xFFF5F7FA),
    secondaryText: Color(0xFF93A4B8),
    icon: Color(0xFF93A4B8),
    activeTabBackground: AreneColors.action,
    activeTabForeground: Color(0xFFFFFFFF),
    followButtonBackground: AreneColors.action,
    followButtonForeground: Color(0xFFFFFFFF),
    secondaryButtonBackground: Color(0x00000000),
    secondaryButtonForeground: Color(0xFFF5F7FA),
    secondaryButtonBorder: AreneColors.action,
    actionText: AreneColors.action,
    goldText: Color(0xFFFFC23D),
    bottomBar: Color(0xFF071A2C),
    campForeground: Color(0xFF020C18),
  );

  static const clair = ArenePalette(
    background: Color(0xFFF3F5F8),
    card: Color(0xFFFFFFFF),
    cardRelief: Color(0xFFEEF2F6),
    line: Color(0xFFE3E8EE),
    text: Color(0xFF0B1A2B),
    secondaryText: Color(0xFF5B6B7F),
    icon: Color(0xFF0B1A2B),
    activeTabBackground: Color(0xFF0B1A2B),
    activeTabForeground: Color(0xFFFFFFFF),
    followButtonBackground: AreneColors.action,
    followButtonForeground: Color(0xFFFFFFFF),
    secondaryButtonBackground: Color(0xFF0B1A2B),
    secondaryButtonForeground: Color(0xFFFFFFFF),
    secondaryButtonBorder: Color(0xFF0B1A2B),
    actionText: Color(0xFFC2410C),
    goldText: Color(0xFF8A5A00),
    bottomBar: Color(0xFFFFFFFF),
    campForeground: Color(0xFF020C18),
  );

  final Color background;
  final Color card;
  final Color cardRelief;
  final Color line;
  final Color text;
  final Color secondaryText;
  final Color icon;
  final Color activeTabBackground;
  final Color activeTabForeground;
  final Color followButtonBackground;
  final Color followButtonForeground;
  final Color secondaryButtonBackground;
  final Color secondaryButtonForeground;
  final Color secondaryButtonBorder;
  final Color actionText;
  final Color goldText;
  final Color bottomBar;
  final Color campForeground;

  @override
  ArenePalette copyWith({
    Color? background,
    Color? card,
    Color? cardRelief,
    Color? line,
    Color? text,
    Color? secondaryText,
    Color? icon,
    Color? activeTabBackground,
    Color? activeTabForeground,
    Color? followButtonBackground,
    Color? followButtonForeground,
    Color? secondaryButtonBackground,
    Color? secondaryButtonForeground,
    Color? secondaryButtonBorder,
    Color? actionText,
    Color? goldText,
    Color? bottomBar,
    Color? campForeground,
  }) => ArenePalette(
    background: background ?? this.background,
    card: card ?? this.card,
    cardRelief: cardRelief ?? this.cardRelief,
    line: line ?? this.line,
    text: text ?? this.text,
    secondaryText: secondaryText ?? this.secondaryText,
    icon: icon ?? this.icon,
    activeTabBackground: activeTabBackground ?? this.activeTabBackground,
    activeTabForeground: activeTabForeground ?? this.activeTabForeground,
    followButtonBackground:
        followButtonBackground ?? this.followButtonBackground,
    followButtonForeground:
        followButtonForeground ?? this.followButtonForeground,
    secondaryButtonBackground:
        secondaryButtonBackground ?? this.secondaryButtonBackground,
    secondaryButtonForeground:
        secondaryButtonForeground ?? this.secondaryButtonForeground,
    secondaryButtonBorder: secondaryButtonBorder ?? this.secondaryButtonBorder,
    actionText: actionText ?? this.actionText,
    goldText: goldText ?? this.goldText,
    bottomBar: bottomBar ?? this.bottomBar,
    campForeground: campForeground ?? this.campForeground,
  );

  @override
  ArenePalette lerp(ThemeExtension<ArenePalette>? other, double t) {
    if (other is! ArenePalette) return this;
    return ArenePalette(
      background: Color.lerp(background, other.background, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardRelief: Color.lerp(cardRelief, other.cardRelief, t)!,
      line: Color.lerp(line, other.line, t)!,
      text: Color.lerp(text, other.text, t)!,
      secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
      icon: Color.lerp(icon, other.icon, t)!,
      activeTabBackground: Color.lerp(
        activeTabBackground,
        other.activeTabBackground,
        t,
      )!,
      activeTabForeground: Color.lerp(
        activeTabForeground,
        other.activeTabForeground,
        t,
      )!,
      followButtonBackground: Color.lerp(
        followButtonBackground,
        other.followButtonBackground,
        t,
      )!,
      followButtonForeground: Color.lerp(
        followButtonForeground,
        other.followButtonForeground,
        t,
      )!,
      secondaryButtonBackground: Color.lerp(
        secondaryButtonBackground,
        other.secondaryButtonBackground,
        t,
      )!,
      secondaryButtonForeground: Color.lerp(
        secondaryButtonForeground,
        other.secondaryButtonForeground,
        t,
      )!,
      secondaryButtonBorder: Color.lerp(
        secondaryButtonBorder,
        other.secondaryButtonBorder,
        t,
      )!,
      actionText: Color.lerp(actionText, other.actionText, t)!,
      goldText: Color.lerp(goldText, other.goldText, t)!,
      bottomBar: Color.lerp(bottomBar, other.bottomBar, t)!,
      campForeground: Color.lerp(campForeground, other.campForeground, t)!,
    );
  }
}

extension ArenePaletteContext on BuildContext {
  ArenePalette get palette =>
      Theme.of(this).extension<ArenePalette>() ?? ArenePalette.nuit;
}
