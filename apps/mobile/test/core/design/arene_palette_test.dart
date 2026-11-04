import 'package:arene_mobile/core/design/arene_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('le contraste des textes respecte WCAG dans les deux thèmes', () {
    for (final palette in [ArenePalette.nuit, ArenePalette.clair]) {
      for (final foreground in [
        palette.text,
        palette.secondaryText,
        palette.actionText,
        palette.goldText,
      ]) {
        for (final background in [
          palette.background,
          palette.card,
          palette.cardRelief,
        ]) {
          expect(
            _contrastRatio(foreground, background),
            greaterThanOrEqualTo(4.5),
            reason:
                'Contraste ${foreground.toString()} sur ${background.toString()}',
          );
        }
      }
    }
  });
}

double _contrastRatio(Color first, Color second) {
  final luminance1 = first.computeLuminance();
  final luminance2 = second.computeLuminance();
  final lighter = luminance1 > luminance2 ? luminance1 : luminance2;
  final darker = luminance1 > luminance2 ? luminance2 : luminance1;
  return (lighter + 0.05) / (darker + 0.05);
}
