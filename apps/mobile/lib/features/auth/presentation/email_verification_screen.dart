import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/arene_text_field.dart';
import '../../../core/widgets/neon_button.dart';
import '../auth_session_provider.dart';
import 'auth_widgets.dart';

class EmailVerificationScreen extends ConsumerStatefulWidget {
  const EmailVerificationScreen({super.key, this.email});

  final String? email;

  @override
  ConsumerState<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState
    extends ConsumerState<EmailVerificationScreen> {
  late final TextEditingController _emailController = TextEditingController(
    text: widget.email ?? '',
  );
  final _codeController = TextEditingController();
  String? _emailError;
  String? _codeError;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _verify() {
    final email = _emailController.text.trim();
    final code = _codeController.text.trim();
    setState(() {
      _emailError = _isValidEmail(email)
          ? null
          : 'Saisis une adresse e-mail valide.';
      _codeError = RegExp(r'^\d{6}$').hasMatch(code)
          ? null
          : 'Saisis le code à 6 chiffres.';
    });
    if (_emailError == null && _codeError == null) {
      unawaited(_submit(email, code));
    }
  }

  Future<void> _submit(String email, String code) async {
    await ref.read(authSessionProvider.notifier).verifyEmail(email, code);
    if (!mounted) return;
    if (ref.read(authSessionProvider).user != null) {
      context.go('/accueil');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authSessionProvider);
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
              const AuthLogoHeader(title: 'Vérifier ton e-mail'),
              const SizedBox(height: AreneTokens.space16),
              Text(
                'Saisis le code à 6 chiffres envoyé à ton adresse e-mail.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AreneTokens.space16),
              AreneTextField(
                label: 'E-mail',
                icon: Icons.mail_outline,
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
              ),
              _VerificationFieldError(message: _emailError),
              const SizedBox(height: AreneTokens.space12),
              AreneTextField(
                label: 'Code de vérification',
                icon: Icons.lock_outline,
                controller: _codeController,
                keyboardType: TextInputType.number,
              ),
              _VerificationFieldError(message: _codeError),
              const SizedBox(height: AreneTokens.space16),
              NeonButton(
                label: session.isLoading
                    ? 'Vérification…'
                    : 'Vérifier mon compte',
                onPressed: _verify,
              ),
              AuthStatusMessage(message: session.errorMessage),
              const SizedBox(height: AreneTokens.space16),
              const AuthFooterLink(
                prefix: 'Tu as déjà un compte ? ',
                label: 'Se connecter',
                location: '/connexion',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VerificationFieldError extends StatelessWidget {
  const _VerificationFieldError({this.message});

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

bool _isValidEmail(String value) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
