import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/arene_text_field.dart';
import '../../../core/widgets/neon_button.dart';
import '../auth_session_provider.dart';
import '../domain/auth_input.dart';
import '../domain/auth_session.dart';
import '../data/identity_sign_in_gateway.dart';
import 'auth_widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _identityController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _identityError;
  String? _passwordError;

  @override
  void dispose() {
    _identityController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() {
    final identity = _identityController.text.trim();
    final password = _passwordController.text;
    final isEmail = _isValidEmail(identity);
    final isPhone = isValidAuthPhone(identity);

    setState(() {
      _identityError = isEmail || isPhone
          ? null
          : 'Saisis un e-mail ou un numéro valide.';
      _passwordError = password.length >= 8
          ? null
          : 'Le mot de passe doit contenir au moins 8 caractères.';
    });

    if (_identityError == null && _passwordError == null) {
      unawaited(
        _submitLogin(
          isEmail ? identity : normalizeAuthPhone(identity),
          password,
        ),
      );
    }
  }

  Future<void> _submitLogin(String identity, String password) async {
    await ref.read(authSessionProvider.notifier).login(identity, password);
    if (!mounted) return;

    final session = ref.read(authSessionProvider);
    if (session.user != null) {
      _passwordController.clear();
      context.go('/accueil');
    } else if (session.pendingChallenge case final challenge?) {
      _passwordController.clear();
      context.push('/verification-connexion', extra: challenge);
    } else if (session.pendingEmail case final email?) {
      _passwordController.clear();
      context.push(
        '/verification-email',
        extra: SignupDraft(email: email, codeSentMessage: true),
      );
    }
  }

  Future<void> _signInWith(SocialProvider provider) async {
    await ref.read(authSessionProvider.notifier).signInWithProvider(provider);
    if (!mounted) return;

    final session = ref.read(authSessionProvider);
    if (session.user != null) {
      _passwordController.clear();
      context.go('/accueil');
    } else if (session.pendingChallenge case final challenge?) {
      _passwordController.clear();
      context.push('/verification-connexion', extra: challenge);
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
              const AuthLogoHeader(title: 'Se connecter', logoGlow: true),
              const SizedBox(height: AreneTokens.space24),
              AreneTextField(
                label: 'E-mail ou numéro de téléphone',
                icon: Icons.mail_outline,
                controller: _identityController,
                keyboardType: TextInputType.emailAddress,
              ),
              _FieldError(message: _identityError),
              const SizedBox(height: AreneTokens.space12),
              AreneTextField(
                label: 'Mot de passe',
                icon: Icons.lock_outline,
                controller: _passwordController,
                obscureText: true,
              ),
              _FieldError(message: _passwordError),
              const SizedBox(height: AreneTokens.space16),
              NeonButton(
                label: session.isLoading ? 'Connexion…' : 'Se connecter',
                onPressed: _login,
              ),
              AuthStatusMessage(message: session.errorMessage),
              Align(
                alignment: Alignment.center,
                child: TextButton(
                  onPressed: () => context.push('/mot-de-passe-oublie'),
                  style: TextButton.styleFrom(
                    foregroundColor: AreneColors.ivory,
                    textStyle: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.normal),
                  ),
                  child: const Text('Mot de passe oublié ?'),
                ),
              ),
              const AuthDivider(),
              const SizedBox(height: AreneTokens.space12),
              BrandSignInButton(
                brand: SignInBrand.google,
                onPressed: () => unawaited(_signInWith(SocialProvider.google)),
              ),
              if (facebookSignInEnabled) ...[
                const SizedBox(height: AreneTokens.space8),
                BrandSignInButton(
                  brand: SignInBrand.facebook,
                  onPressed: () =>
                      unawaited(_signInWith(SocialProvider.facebook)),
                ),
              ],
              const SizedBox(height: AreneTokens.space16),
              const AuthFooterLink(
                prefix: 'Pas encore de compte ? ',
                label: "S'inscrire",
                location: '/inscription',
              ),
            ],
          ),
        ),
      ),
    );
  }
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
