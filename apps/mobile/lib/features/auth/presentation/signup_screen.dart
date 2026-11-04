import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/arene_text_field.dart';
import '../../../core/widgets/neon_button.dart';
import '../auth_session_provider.dart';
import '../data/identity_sign_in_gateway.dart';
import '../domain/auth_input.dart';
import '../domain/auth_session.dart';
import 'auth_widgets.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key, this.initialDraft});

  final SignupDraft? initialDraft;

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  late final _nameController = TextEditingController(
    text: widget.initialDraft?.pseudo ?? '',
  );
  late final _emailController = TextEditingController(
    text: widget.initialDraft?.email ?? '',
  );
  late final _passwordController = TextEditingController(
    text: widget.initialDraft?.password ?? '',
  );
  late final _phoneController = TextEditingController(
    text: widget.initialDraft?.phone ?? '',
  );
  String? _nameError;
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _signup() {
    final pseudo = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    setState(() {
      _nameError = _isValidPseudo(pseudo) ? null : 'Le pseudo doit contenir 3 à 24 lettres, chiffres, points ou tirets bas.';
      _emailError = _isValidEmail(email)
          ? null
          : 'Saisis une adresse e-mail valide.';
      _passwordError = password.length >= 8
          ? null
          : 'Le mot de passe doit contenir au moins 8 caractères.';
    });

    if (_nameError == null && _emailError == null && _passwordError == null) {
      unawaited(_submitSignup(pseudo, email, password));
    }
  }

  Future<void> _submitSignup(
    String pseudo,
    String email,
    String password,
  ) async {
    final phone = _phoneController.text.trim();
    await ref
        .read(authSessionProvider.notifier)
        .register(
          pseudo: pseudo,
          email: email,
          password: password,
          phone: phone.isEmpty ? null : normalizeAuthPhone(phone),
        );
    if (!mounted) return;

    final session = ref.read(authSessionProvider);
    if (session.pendingEmail != null) {
      context.push(
        '/verification-email',
        extra: SignupDraft(
          pseudo: pseudo,
          email: email,
          password: password,
          phone: phone,
        ),
      );
    }
  }

  Future<void> _signInWith(SocialProvider provider) async {
    await ref.read(authSessionProvider.notifier).signInWithProvider(provider);
    if (!mounted) return;

    final session = ref.read(authSessionProvider);
    if (session.user != null) {
      context.go('/accueil');
    } else if (session.pendingChallenge case final challenge?) {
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
              const AuthLogoHeader(title: 'Créer un compte'),
              const SizedBox(height: AreneTokens.space16),
              AreneTextField(
                label: 'Pseudo',
                icon: Icons.person_outline,
                controller: _nameController,
              ),
              _FieldError(message: _nameError),
              const SizedBox(height: AreneTokens.space8),
              AreneTextField(
                label: 'E-mail',
                icon: Icons.mail_outline,
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
              ),
              _FieldError(message: _emailError),
              const SizedBox(height: AreneTokens.space8),
              AreneTextField(
                label: 'Mot de passe',
                icon: Icons.lock_outline,
                controller: _passwordController,
                obscureText: true,
              ),
              _FieldError(message: _passwordError),
              const SizedBox(height: AreneTokens.space8),
              AreneTextField(
                label: 'Téléphone (facultatif)',
                icon: Icons.phone_outlined,
                controller: _phoneController,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: AreneTokens.space16),
              NeonButton(
                label: session.isLoading ? 'Création…' : 'Créer mon compte',
                onPressed: _signup,
              ),
              AuthStatusMessage(message: session.errorMessage),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AreneTokens.space8),
                child: AuthDivider(),
              ),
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
              const SizedBox(height: AreneTokens.space12),
              const AuthFooterLink(
                prefix: 'Déjà un compte ? ',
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

bool _isValidPseudo(String value) =>
    RegExp(r'^[A-Za-z0-9._]{3,24}$').hasMatch(value);
