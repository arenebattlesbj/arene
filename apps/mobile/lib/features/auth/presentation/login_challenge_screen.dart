import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/arene_text_field.dart';
import '../../../core/widgets/neon_button.dart';
import '../auth_session_provider.dart';
import '../domain/auth_session.dart';
import 'auth_widgets.dart';

class LoginChallengeScreen extends ConsumerStatefulWidget {
  const LoginChallengeScreen({super.key, this.challenge});

  final PendingLoginChallenge? challenge;

  @override
  ConsumerState<LoginChallengeScreen> createState() =>
      _LoginChallengeScreenState();
}

class _LoginChallengeScreenState extends ConsumerState<LoginChallengeScreen> {
  final _codeController = TextEditingController();
  String? _codeError;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _verify() {
    final challenge = widget.challenge;
    if (challenge == null) return;

    final code = _codeController.text.trim();
    setState(() {
      _codeError = RegExp(r'^\d{6}$').hasMatch(code)
          ? null
          : 'Saisis le code à 6 chiffres.';
    });
    if (_codeError == null) unawaited(_submit(challenge, code));
  }

  Future<void> _submit(PendingLoginChallenge challenge, String code) async {
    await ref
        .read(authSessionProvider.notifier)
        .verifyLoginChallenge(challenge, code);
    if (!mounted) return;
    if (ref.read(authSessionProvider).user != null) {
      context.go('/accueil');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authSessionProvider);
    final challenge = widget.challenge;
    return Scaffold(
      body: AuthBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AreneTokens.space16,
            AreneTokens.space8,
            AreneTokens.space16,
            AreneTokens.space16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthBackButton(),
              const AuthLogoHeader(title: 'Vérification en deux étapes'),
              const SizedBox(height: AreneTokens.space16),
              Text(
                challenge == null
                    ? 'Cette vérification n’est plus disponible. Reconnecte-toi.'
                    : 'Un code a été envoyé à ${challenge.emailMasked}.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (challenge != null) ...[
                const SizedBox(height: AreneTokens.space16),
                AreneTextField(
                  label: 'Code de vérification',
                  icon: Icons.lock_outline,
                  controller: _codeController,
                  keyboardType: TextInputType.number,
                ),
                _ChallengeFieldError(message: _codeError),
                const SizedBox(height: AreneTokens.space16),
                NeonButton(
                  label: session.isLoading
                      ? 'Vérification…'
                      : 'Valider le code',
                  onPressed: _verify,
                ),
                AuthStatusMessage(message: session.errorMessage),
              ] else ...[
                const SizedBox(height: AreneTokens.space16),
                NeonButton(
                  label: 'Se connecter',
                  onPressed: () => context.go('/connexion'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ChallengeFieldError extends StatelessWidget {
  const _ChallengeFieldError({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(
        top: AreneTokens.space4,
        left: AreneTokens.space12,
      ),
      child: Text(
        message!,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: AreneColors.error),
      ),
    );
  }
}
