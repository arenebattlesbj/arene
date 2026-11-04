import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/widgets/arene_text_field.dart';
import '../../../core/widgets/neon_button.dart';
import '../auth_session_provider.dart';
import 'auth_widgets.dart';

class PasswordRecoveryScreen extends ConsumerStatefulWidget {
  const PasswordRecoveryScreen({super.key});

  @override
  ConsumerState<PasswordRecoveryScreen> createState() =>
      _PasswordRecoveryScreenState();
}

class _PasswordRecoveryScreenState
    extends ConsumerState<PasswordRecoveryScreen> {
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _emailError;
  String? _codeError;
  String? _passwordError;
  String? _requestError;
  String? _submittedEmail;
  var _codeRequested = false;
  var _isLoading = false;
  var _isComplete = false;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _requestCode() async {
    final email = _emailController.text.trim();
    setState(() {
      _emailError = _isValidEmail(email)
          ? null
          : 'Saisis une adresse e-mail valide.';
      _requestError = null;
    });
    if (_emailError != null) return;

    await _runRequest(() async {
      await ref.read(passwordRecoveryGatewayProvider).requestCode(email);
      if (!mounted) return;
      setState(() {
        _submittedEmail = email;
        _codeRequested = true;
      });
    });
  }

  Future<void> _resendCode() async {
    final email = _submittedEmail;
    if (email == null) return;
    await _runRequest(
      () => ref.read(passwordRecoveryGatewayProvider).requestCode(email),
    );
  }

  Future<void> _runRequest(Future<void> Function() request) async {
    setState(() {
      _isLoading = true;
      _requestError = null;
    });
    try {
      await request();
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _requestError = areneErrorMessage(failure));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _submittedEmail;
    if (email == null) return;

    final code = _codeController.text.trim();
    final password = _passwordController.text;
    setState(() {
      _codeError = code.isEmpty ? 'Saisis le code reçu par e-mail.' : null;
      _passwordError = password.length >= 8
          ? null
          : 'Le mot de passe doit contenir au moins 8 caractères.';
      _requestError = null;
    });
    if (_codeError != null || _passwordError != null) return;

    await _runRequest(() async {
      await ref
          .read(passwordRecoveryGatewayProvider)
          .resetPassword(email: email, code: code, newPassword: password);
      if (mounted) setState(() => _isComplete = true);
    });
  }

  void _changeEmail() {
    setState(() {
      _codeRequested = false;
      _submittedEmail = null;
      _requestError = null;
      _codeError = null;
      _passwordError = null;
      _codeController.clear();
      _passwordController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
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
              const AuthLogoHeader(
                title: 'Récupérer mon mot de passe',
                logoGlow: true,
              ),
              const SizedBox(height: AreneTokens.space24),
              if (_isComplete)
                _buildComplete()
              else if (_codeRequested)
                _buildCodeForm()
              else
                _buildEmailForm(),
              if (_requestError case final error?)
                Padding(
                  padding: const EdgeInsets.only(top: AreneTokens.space12),
                  child: Text(
                    error,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: AreneColors.error),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmailForm() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'Saisis l’adresse e-mail de ton compte. Si un compte correspondant '
        'existe, les instructions seront envoyées si le service e-mail est disponible.',
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: AreneTokens.space16),
      AreneTextField(
        label: 'Adresse e-mail',
        icon: Icons.mail_outline,
        controller: _emailController,
        keyboardType: TextInputType.emailAddress,
      ),
      _FieldError(message: _emailError),
      const SizedBox(height: AreneTokens.space16),
      NeonButton(
        label: _isLoading ? 'Envoi…' : 'Envoyer le code',
        onPressed: _isLoading ? null : () => unawaited(_requestCode()),
      ),
    ],
  );

  Widget _buildCodeForm() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Si un compte vérifié avec mot de passe utilise '
        '${_submittedEmail ?? 'cette adresse'} et que le service e-mail est disponible, '
        'un code peut être envoyé. Vérifie ta boîte e-mail, puis saisis-le ici.',
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: AreneTokens.space16),
      AreneTextField(
        label: 'Code reçu par e-mail',
        icon: Icons.mark_email_read_outlined,
        controller: _codeController,
        keyboardType: TextInputType.number,
      ),
      _FieldError(message: _codeError),
      const SizedBox(height: AreneTokens.space12),
      AreneTextField(
        label: 'Nouveau mot de passe',
        icon: Icons.lock_outline,
        controller: _passwordController,
        obscureText: true,
      ),
      _FieldError(message: _passwordError),
      const SizedBox(height: AreneTokens.space16),
      NeonButton(
        label: _isLoading ? 'Vérification…' : 'Changer le mot de passe',
        onPressed: _isLoading ? null : () => unawaited(_resetPassword()),
      ),
      Align(
        alignment: Alignment.center,
        child: TextButton(
          onPressed: _isLoading ? null : () => unawaited(_resendCode()),
          child: const Text('Renvoyer le code'),
        ),
      ),
      Align(
        alignment: Alignment.center,
        child: TextButton(
          onPressed: _isLoading ? null : _changeEmail,
          child: const Text('Changer d’adresse e-mail'),
        ),
      ),
    ],
  );

  Widget _buildComplete() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'Ton mot de passe a été changé. Tu peux maintenant te connecter.',
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: AreneTokens.space16),
      NeonButton(
        label: 'Retour à la connexion',
        onPressed: () => context.go('/connexion'),
      ),
    ],
  );
}

class _FieldError extends StatelessWidget {
  const _FieldError({this.message});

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
