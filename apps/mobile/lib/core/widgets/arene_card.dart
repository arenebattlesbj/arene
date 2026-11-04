import 'package:flutter/material.dart';

import '../design/arene_colors.dart';
import '../design/arene_palette.dart';
import '../design/tokens.dart';

class AreneCard extends StatelessWidget {
  const AreneCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AreneTokens.space12),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: context.palette.card,
        borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
        boxShadow: Theme.of(context).brightness == Brightness.light
            ? const [
                BoxShadow(
                  color: AreneColors.cardShadow,
                  blurRadius: 14,
                  offset: Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: child,
    );
  }
}
