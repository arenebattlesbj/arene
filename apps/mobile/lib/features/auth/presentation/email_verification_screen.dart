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

class EmailVerificationScreen extends ConsumerStatefulWidget {
  const EmailVerificationScreen({super.key, this.email, this.signupDraft});

  final String? email;
  final SignupDraft? signupDraft;

  @override
  ConsumerState<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState
    extends ConsumerState<EmailVerificationScreen> {
  late final TextEditingController _emailController = TextEditingController(
    text: widget.signupDraft?.email ?? widget.email ?? '',
  );
  final _codeController = TextEditingController();
  String? _emailError;
  String? _codeError;
  Timer? _resendTimer;
  var _resendSeconds = 0;

  @override
  void initState() {
    super.initState();
    if (_emailController.text.isNotEmpty) _startResendCountdown();
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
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

  Future<void> _resend() async {
    final email = _emailController.text.trim();
    if (!_isValidEmail(email)) {
      setState(() => _emailError = 'Saisis une adresse e-mail valide.');
      return;
    }
    final sent = await ref
        .read(authSessionProvider.notifier)
        .resendVerificationCode(email);
    if (sent && mounted) {
      _codeController.clear();
      _startResendCountdown();
    }
  }

  void _startResendCountdown() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 60);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds -= 1);
      }
    });
  }

  void _changeAddress() {
    final draft = widget.signupDraft;
    context.go(
      '/inscription',
      extra: SignupDraft(
        pseudo: draft?.pseudo ?? '',
        email: _emailController.text,
        password: draft?.password ?? '',
        phone: draft?.phone ?? '',
      ),
    );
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
              if (widget.signupDraft?.codeSentMessage == true) ...[
                const SizedBox(height: AreneTokens.space8),
                const Text(
                  'Un nouveau code vient de t’être envoyé.',
                  textAlign: TextAlign.center,
                ),
              ],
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
              const SizedBox(height: AreneTokens.space8),
              OutlinedButton(
                onPressed: session.isLoading || _resendSeconds > 0
                    ? null
                    : () => unawaited(_resend()),
                child: Text(
                  _resendSeconds > 0
                      ? 'Renvoyer le code (${_resendSeconds}s)'
                      : 'Renvoyer le code',
                ),
              ),
              TextButton(
                onPressed: session.isLoading ? null : _changeAddress,
                child: const Text('Changer d’adresse'),
              ),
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
