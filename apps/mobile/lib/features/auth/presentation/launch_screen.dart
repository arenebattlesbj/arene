import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/arene_palette.dart';
import '../../../core/design/arene_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/neon_button.dart';
import '../auth_session_provider.dart';
import 'auth_widgets.dart';

class LaunchScreen extends ConsumerWidget {
  const LaunchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Une session enregistrée est en cours de vérification : pas de boutons
    // d'inscription pendant ce temps, l'application ouvrira l'accueil.
    final restoring = ref.watch(
      authSessionProvider.select(
        (session) => session.isLoading && session.user == null,
      ),
    );
    final logoSize = MediaQuery.sizeOf(context).width * .2;
    return Scaffold(
      body: AuthBackground(
        launch: true,
        child: Padding(
          padding: const EdgeInsets.all(AreneTokens.space24),
          child: Column(
            children: [
              const Spacer(),
              AuthLogoHeader(logoSize: logoSize, logoGlow: true),
              const SizedBox(height: AreneTokens.space16),
              Text(
                'Le réseau social où le public décide',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: AreneColors.ivory),
              ),
              const Spacer(),
              if (restoring)
                const SizedBox(
                  height: AreneTokens.buttonHeight * 2 + AreneTokens.space12,
                  child: Center(
                    child: CircularProgressIndicator(
                      semanticsLabel: 'Ouverture de ta session',
                    ),
                  ),
                )
              else ...[
                NeonButton(
                  label: 'Commencer',
                  onPressed: () => context.push('/inscription'),
                ),
                const SizedBox(height: AreneTokens.space12),
                SizedBox(
                  height: AreneTokens.buttonHeight,
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => context.push('/connexion'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AreneColors.ivory,
                      backgroundColor: AreneColors.abyss.withValues(alpha: .64),
                      side: BorderSide(color: context.palette.line),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      'Se connecter',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              Text(
                'Talents · Duels · Communautés',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: AreneColors.ivory),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
