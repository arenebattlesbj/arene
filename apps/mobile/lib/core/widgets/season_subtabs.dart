import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../design/arene_palette.dart';
import '../design/tokens.dart';

class SeasonSubtabs extends StatelessWidget {
  const SeasonSubtabs({super.key, required this.selected});

  final String selected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: AreneTokens.space12),
      child: Row(
        children: [
          for (final entry in const [
            ('En cours', '/duels'),
            ('Saison', '/saison'),
            ('Classement', '/classement'),
          ])
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AreneTokens.space2,
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
                  onTap: () => context.go(entry.$2),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: AreneTokens.space8,
                    ),
                    decoration: BoxDecoration(
                      color: selected == entry.$1
                          ? palette.activeTabBackground
                          : palette.card,
                      borderRadius: BorderRadius.circular(
                        AreneTokens.radiusPill,
                      ),
                      border: Border.all(
                        color: selected == entry.$1
                            ? palette.activeTabBackground
                            : palette.line,
                      ),
                    ),
                    child: Text(
                      entry.$1,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: selected == entry.$1
                            ? palette.activeTabForeground
                            : palette.secondaryText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
