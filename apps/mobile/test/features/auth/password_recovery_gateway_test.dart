import 'dart:convert';
import 'dart:typed_data';

import 'package:arene_mobile/core/network/api_failure.dart';
import 'package:arene_mobile/features/auth/data/password_recovery_gateway.dart';
import 'package:arene_api_client/arene_api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestAdapter implements HttpClientAdapter {
  _TestAdapter(this.respond);

  final Future<ResponseBody> Function(RequestOptions options) respond;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => respond(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(int status, Object body) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

void main() {
  test(
    'demande un code avec le DTO prévu et accepte la réponse neutre',
    () async {
      RequestOptions? request;
      final api = AreneApiClient(
        dio: Dio(BaseOptions(baseUrl: 'https://api.arene.test'))
          ..httpClientAdapter = _TestAdapter((options) async {
            request = options;
            return _jsonResponse(202, {
              'message': 'Si ce compte existe, un code sera envoyé.',
            });
          }),
      ).getAuthentificationApi();
      final gateway = ApiPasswordRecoveryGateway(api: api);

      await gateway.requestCode('nova@example.com');

      expect(request?.path, '/auth/mot-de-passe-oublie');
      expect(jsonDecode(request!.data as String), {
        'email': 'nova@example.com',
      });
    },
  );

  test('réinitialise avec le code et le nouveau mot de passe', () async {
    RequestOptions? request;
    final api = AreneApiClient(
      dio: Dio(BaseOptions(baseUrl: 'https://api.arene.test'))
        ..httpClientAdapter = _TestAdapter((options) async {
          request = options;
          return ResponseBody.fromBytes(
            const <int>[],
            204,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }),
    ).getAuthentificationApi();
    final gateway = ApiPasswordRecoveryGateway(api: api);

    await gateway.resetPassword(
      email: 'nova@example.com',
      code: '482915',
      newPassword: 'nouveau-secret-123',
    );

    expect(request?.path, '/auth/nouveau-mot-de-passe');
    expect(jsonDecode(request!.data as String), {
      'email': 'nova@example.com',
      'code': '482915',
      'newPassword': 'nouveau-secret-123',
    });
  });

  test('traduit une erreur serveur sans la masquer', () async {
    final api = AreneApiClient(
      dio: Dio(BaseOptions(baseUrl: 'https://api.arene.test'))
        ..httpClientAdapter = _TestAdapter((options) async {
          return _jsonResponse(400, {'message': 'Code invalide ou expiré.'});
        }),
    ).getAuthentificationApi();
    final gateway = ApiPasswordRecoveryGateway(api: api);

    await expectLater(
      gateway.resetPassword(
        email: 'nova@example.com',
        code: '000000',
        newPassword: 'nouveau-secret-123',
      ),
      throwsA(
        isA<ApiFailure>()
            .having((failure) => failure.statusCode, 'statusCode', 400)
            .having(
              (failure) => failure.message,
              'message',
              'Code invalide ou expiré.',
            ),
      ),
    );
  });
}
