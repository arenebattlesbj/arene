import 'package:flutter/material.dart';

import '../design/arene_palette.dart';
import '../design/tokens.dart';

class CampIdentityPill extends StatelessWidget {
  const CampIdentityPill({super.key, required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final foreground = context.palette.campForeground;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AreneTokens.space8,
        vertical: AreneTokens.space4,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.flag, size: AreneTokens.emblemSize, color: foreground),
          const SizedBox(width: AreneTokens.space4),
          Flexible(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}
