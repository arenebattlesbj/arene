import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiFailure implements Exception {
  final String message;
  final int? statusCode;
  final Object? cause;

  const ApiFailure(this.message, {this.statusCode, this.cause});

  factory ApiFailure.fromDio(DioException error) {
    if (error.error case final ApiFailure failure) return failure;
    // Journal d'essai (logcat, étiquette ARENE_RESEAU) : la route, le type et la cause
    // technique seulement ; jamais le corps, les en-têtes ni les jetons.
    debugPrint(
      'ARENE_RESEAU ${error.requestOptions.method} ${error.requestOptions.path} '
      '${error.type.name} ${error.response?.statusCode ?? '-'} ${error.error ?? error.message ?? ''}',
    );

    final statusCode = error.response?.statusCode;
    final message = _serverMessage(error.response?.data);
    if (message != null && message.isNotEmpty) {
      return ApiFailure(message, statusCode: statusCode, cause: error);
    }

    final translated = switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        'La connexion prend trop de temps. Réessaie.',
      DioExceptionType.connectionError =>
        'Impossible de se connecter. Vérifie ta connexion.',
      DioExceptionType.cancel => 'La requête a été annulée.',
      _ => switch (statusCode) {
        400 => 'Les informations envoyées sont invalides.',
        401 => 'Ta session a expiré. Reconnecte-toi.',
        403 => 'Tu n’as pas accès à cette action.',
        404 => 'Cette information est introuvable.',
        409 => 'Cette action n’est pas possible pour le moment.',
        429 => 'Trop de tentatives. Réessaie dans un instant.',
        _ when statusCode != null && statusCode >= 500 =>
          'Une erreur est survenue. Réessaie.',
        _ => 'Une erreur est survenue. Réessaie.',
      },
    };
    return ApiFailure(translated, statusCode: statusCode, cause: error);
  }

  static String? _serverMessage(Object? data) {
    if (data is! Map<String, dynamic>) return null;
    final value = data['message'];
    if (value is String) return value;
    if (value is List<Object?>) {
      final messages = value
          .whereType<String>()
          .where((text) => text.isNotEmpty)
          .toList();
      if (messages.isNotEmpty) return messages.join('\n');
    }
    return null;
  }

  @override
  String toString() => message;
}

String areneErrorMessage(Object error) {
  final message = error is ApiFailure ? error.message : error.toString();
  final isTechnical = RegExp(
    r'\b(serveur|server|api|http|exception|stack trace|données|idempotence|uuid)\b',
    caseSensitive: false,
  ).hasMatch(message);
  return isTechnical || message.contains('ARENE_API_BASE_URL')
      ? 'Une erreur est survenue. Réessaie.'
      : message;
}
