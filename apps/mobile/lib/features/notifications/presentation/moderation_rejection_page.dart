import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/arene_palette.dart';
import '../../../core/design/arene_colors.dart';
import '../../../core/design/arene_text.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/neon_button.dart';

class ModerationRejectionPage extends StatelessWidget {
  const ModerationRejectionPage({super.key, required this.reason});

  final String? reason;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.palette.background,
    appBar: AppBar(
      leading: const BackButton(),
      title: Text(
        'Pourquoi ma publication a été refusée',
        style: AreneText.titleMedium.copyWith(
          fontSize: 14,
          fontFamily: AreneText.family,
        ),
      ),
    ),
    body: Padding(
      padding: const EdgeInsets.all(AreneTokens.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.info_outline, color: AreneColors.error, size: 40),
          const SizedBox(height: AreneTokens.space16),
          Text(
            "Ta publication n'a pas été acceptée.",
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AreneTokens.space12),
          Container(
            padding: const EdgeInsets.all(AreneTokens.space16),
            decoration: BoxDecoration(
              color: context.palette.card,
              borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
              border: Border.all(color: context.palette.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Motif de refus',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: AreneTokens.space8),
                Text(
                  reason ?? 'Le motif de refus n’est pas disponible.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const Spacer(),
          NeonButton(
            label: 'Publier autre chose',
            onPressed: () => context.go('/publier'),
          ),
        ],
      ),
    ),
  );
}
