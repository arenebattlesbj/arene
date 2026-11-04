import 'package:flutter/services.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/network/api_failure.dart';
import '../domain/auth_session.dart';

const bool facebookSignInEnabled = bool.fromEnvironment(
  'ARENE_FACEBOOK_ENABLED',
);

abstract interface class IdentitySignInGateway {
  Future<String?> acquireToken(SocialProvider provider);
}

class NativeIdentitySignInGateway implements IdentitySignInGateway {
  static const _googleServerClientId = String.fromEnvironment(
    'ARENE_GOOGLE_SERVER_CLIENT_ID',
  );
  static const _facebookAppId = String.fromEnvironment('ARENE_FACEBOOK_APP_ID');
  static const _facebookClientToken = String.fromEnvironment(
    'ARENE_FACEBOOK_CLIENT_TOKEN',
  );

  NativeIdentitySignInGateway({
    String googleServerClientId = _googleServerClientId,
    String facebookAppId = _facebookAppId,
    String facebookClientToken = _facebookClientToken,
  }) : _configuredGoogleServerClientId = googleServerClientId,
       _configuredFacebookAppId = facebookAppId,
       _configuredFacebookClientToken = facebookClientToken;

  final String _configuredGoogleServerClientId;
  final String _configuredFacebookAppId;
  final String _configuredFacebookClientToken;
  Future<void>? _googleInitialization;

  @override
  Future<String?> acquireToken(SocialProvider provider) => switch (provider) {
    SocialProvider.google => _googleToken(),
    SocialProvider.facebook => _facebookToken(),
  };

  Future<String?> _googleToken() async {
    if (_configuredGoogleServerClientId.isEmpty) {
      throw const ApiFailure(
        'La connexion Google n’est pas configurée sur cette installation.',
      );
    }

    try {
      _googleInitialization ??= GoogleSignIn.instance.initialize(
        serverClientId: _configuredGoogleServerClientId,
      );
      await _googleInitialization;
      final account = await GoogleSignIn.instance.authenticate();
      final token = account.authentication.idToken;
      if (token == null || token.isEmpty) {
        throw const ApiFailure(
          'Google n’a pas fourni de jeton d’identification.',
        );
      }
      return token;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      throw const ApiFailure(
        'La connexion Google a échoué. Vérifie sa configuration et réessaie.',
      );
    }
  }

  Future<String?> _facebookToken() async {
    if (_configuredFacebookAppId.isEmpty ||
        _configuredFacebookClientToken.isEmpty) {
      throw const ApiFailure(
        'La connexion Facebook n’est pas configurée sur cette installation.',
      );
    }

    try {
      final result = await FacebookAuth.instance.login();
      if (result.status == LoginStatus.cancelled) return null;
      if (result.status != LoginStatus.success) {
        throw const ApiFailure('La connexion Facebook a échoué. Réessaie.');
      }
      final token = result.accessToken?.tokenString;
      if (token == null || token.isEmpty) {
        throw const ApiFailure('Facebook n’a pas fourni de jeton d’accès.');
      }
      return token;
    } on PlatformException {
      throw const ApiFailure(
        'La connexion Facebook a échoué. Vérifie sa configuration et réessaie.',
      );
    } on MissingPluginException {
      throw const ApiFailure(
        'La connexion Facebook n’est pas disponible sur cet appareil.',
      );
    }
  }
}
