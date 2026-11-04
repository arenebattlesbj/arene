import 'dart:convert';

import 'package:arene_api_client/arene_api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/network/arene_network_client.dart';
import '../../../core/network/token_store.dart';
import '../domain/auth_session.dart';
import 'identity_sign_in_gateway.dart';

abstract interface class AuthGateway {
  Future<AuthFlowResult> login(String identifier, String password);
  Future<void> register({
    required String pseudo,
    required String email,
    required String password,
    String? phone,
  });
  Future<void> resendVerificationCode(String email);
  Future<AuthenticatedUser> verifyEmail(String email, String code);
  Future<AuthFlowResult> verifyLoginChallenge(String challengeId, String code);
  Future<AuthFlowResult> signInWithProvider(SocialProvider provider);
  Future<AuthenticatedUser> currentUser();
  Future<void> logout();
}

class ApiAuthGateway implements AuthGateway {
  ApiAuthGateway({
    required this.client,
    required this.tokenStore,
    required this.deviceKey,
    required this.identitySignInGateway,
  });

  final AreneNetworkClient client;
  final TokenStore tokenStore;
  final String deviceKey;
  final IdentitySignInGateway identitySignInGateway;

  AuthentificationApi get _authApi => client.api.getAuthentificationApi();

  @override
  Future<AuthFlowResult> login(String identifier, String password) async {
    late final Map<String, Object?> response;
    try {
      final body = LoginDto(
        identifier: identifier,
        password: password,
        deviceKey: deviceKey,
        platform: _platform,
      ).toJson();
      response = await _postSignIn('/auth/connexion', body);
    } on DioException catch (error) {
      final data = error.response?.data;
      if (error.response?.statusCode == 403 &&
          data is Map &&
          data['code'] == 'EMAIL_NOT_VERIFIED' &&
          data['email'] is String) {
        return AuthFlowResult.verificationRequired(data['email'] as String);
      }
      throw ApiFailure.fromDio(error);
    }
    return _completeLogin(response);
  }

  @override
  Future<void> register({
    required String pseudo,
    required String email,
    required String password,
    String? phone,
  }) => _request(() async {
    final response = await _authApi.authControllerRegister(
      registerDto: RegisterDto(
        email: email,
        password: password,
        pseudo: pseudo,
        phone: phone,
        deviceKey: deviceKey,
      ),
    );
    _requireResponse(response.data);
  });

  @override
  Future<void> resendVerificationCode(String email) => _request(() async {
    final response = await client.dio.post<Object?>(
      '/auth/verification/renvoyer',
      data: {'email': email},
    );
    if (response.statusCode != 202) {
      throw const ApiFailure('La demande de renvoi n’a pas été acceptée.');
    }
  });

  @override
  Future<AuthenticatedUser> verifyEmail(String email, String code) =>
      _request(() async {
        final response = await _authApi.authControllerVerify(
          verificationDto: VerificationDto(email: email, code: code),
        );
        return _persistAndLoadUser(_requireResponse(response.data));
      });

  @override
  Future<AuthFlowResult> verifyLoginChallenge(
    String challengeId,
    String code,
  ) => _request(() async {
    final response = await _authApi.authControllerVerifyLoginChallenge(
      loginChallengeDto: LoginChallengeDto(
        challengeId: challengeId,
        code: code,
      ),
    );
    return AuthFlowResult.authenticated(
      await _persistAndLoadUser(_requireResponse(response.data)),
    );
  });

  @override
  Future<AuthFlowResult> signInWithProvider(SocialProvider provider) async {
    final token = await identitySignInGateway.acquireToken(provider);
    if (token == null) return const AuthFlowResult.cancelled();

    return _request(() async {
      final socialLoginDto = SocialLoginDto(
        token: token,
        deviceKey: deviceKey,
        platform: _socialPlatform,
      );
      final path = switch (provider) {
        SocialProvider.google => '/auth/google',
        SocialProvider.facebook => '/auth/facebook',
      };
      return _completeLogin(
        await _postSignIn(path, socialLoginDto.toJson()),
      );
    });
  }

  @override
  Future<AuthenticatedUser> currentUser() => _request(() async {
    final response = await client.api.getCompteApi().meControllerMe();
    final user = _requireResponse(response.data);
    return AuthenticatedUser(
      id: user.id,
      email: user.email,
      pseudo: user.pseudo,
      roles: user.roles.map((role) => role.value).toList(growable: false),
    );
  });

  @override
  Future<void> logout() => client.logout();

  /// Connexion, Google et Facebook répondent soit des jetons, soit un défi de
  /// double vérification. Le client généré fusionne ces deux formes en un seul
  /// modèle aux champs tous obligatoires et rejette donc chaque réponse valide :
  /// on lit la réponse nous-mêmes.
  Future<Map<String, Object?>> _postSignIn(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await client.dio.post<Object?>(
      path,
      data: jsonEncode(body),
      options: Options(contentType: Headers.jsonContentType),
    );
    final data = response.data;
    if (data is! Map) {
      throw const ApiFailure('Le serveur a renvoyé une réponse vide.');
    }
    return Map<String, Object?>.from(data);
  }

  Future<AuthFlowResult> _completeLogin(Map<String, Object?> response) async {
    if (response['requiresTwoFactor'] == true) {
      final challengeId = response['challengeId'];
      final emailMasked = response['emailMasked'];
      if (challengeId is! String ||
          challengeId.isEmpty ||
          emailMasked is! String ||
          emailMasked.isEmpty) {
        throw const ApiFailure(
          'Le serveur a renvoyé un défi de connexion incomplet.',
        );
      }
      return AuthFlowResult.challenge(
        PendingLoginChallenge(
          challengeId: challengeId,
          emailMasked: emailMasked,
        ),
      );
    }
    final accessToken = response['accessToken'];
    final refreshToken = response['refreshToken'];
    final expiresIn = response['expiresIn'];
    if (accessToken is! String || refreshToken is! String || expiresIn is! int) {
      throw const ApiFailure(
        'Le serveur a renvoyé des jetons de session invalides.',
      );
    }
    return AuthFlowResult.authenticated(
      await _persistAndLoadUser(
        AuthTokensResponse(
          accessToken: accessToken,
          refreshToken: refreshToken,
          expiresIn: expiresIn,
        ),
      ),
    );
  }

  Future<AuthenticatedUser> _persistAndLoadUser(
    AuthTokensResponse response,
  ) async {
    if (response.accessToken.isEmpty || response.refreshToken.isEmpty) {
      throw const ApiFailure(
        'Le serveur a renvoyé des jetons de session invalides.',
      );
    }
    await tokenStore.saveTokens(
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
    );
    return currentUser();
  }

  static T _requireResponse<T>(T? value) {
    if (value == null) {
      throw const ApiFailure('Le serveur a renvoyé une réponse vide.');
    }
    return value;
  }

  static Future<T> _request<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  static LoginDtoPlatformEnum get _platform {
    if (kIsWeb) return LoginDtoPlatformEnum.web;
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => LoginDtoPlatformEnum.android,
      TargetPlatform.iOS => LoginDtoPlatformEnum.ios,
      _ => LoginDtoPlatformEnum.web,
    };
  }

  static SocialLoginDtoPlatformEnum get _socialPlatform {
    if (kIsWeb) return SocialLoginDtoPlatformEnum.web;
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => SocialLoginDtoPlatformEnum.android,
      TargetPlatform.iOS => SocialLoginDtoPlatformEnum.ios,
      _ => SocialLoginDtoPlatformEnum.web,
    };
  }
}
