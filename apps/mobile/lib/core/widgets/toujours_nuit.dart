import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../design/arene_palette.dart';
import '../design/arene_theme.dart';

/// Moments de spectacle et médias en plein écran : toujours en thème Nuit,
/// quel que soit le thème choisi (D-042).
class ToujoursNuit extends StatelessWidget {
  const ToujoursNuit({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: ArenePalette.nuit.background,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
    child: Theme(data: areneThemeNuit(), child: child),
  );
}
