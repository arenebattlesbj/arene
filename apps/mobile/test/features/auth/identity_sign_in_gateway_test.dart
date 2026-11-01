import 'package:arene_mobile/features/auth/data/identity_sign_in_gateway.dart';
import 'package:arene_mobile/features/auth/domain/auth_session.dart';
import 'package:arene_mobile/core/network/api_failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('signale explicitement que Google n’est pas configuré', () async {
    final gateway = NativeIdentitySignInGateway(googleServerClientId: '');

    await expectLater(
      gateway.acquireToken(SocialProvider.google),
      throwsA(
        isA<ApiFailure>().having(
          (failure) => failure.message,
          'message',
          contains('Google'),
        ),
      ),
    );
  });

  test('signale explicitement que Facebook n’est pas configuré', () async {
    final gateway = NativeIdentitySignInGateway(
      facebookAppId: '',
      facebookClientToken: '',
    );

    await expectLater(
      gateway.acquireToken(SocialProvider.facebook),
      throwsA(
        isA<ApiFailure>().having(
          (failure) => failure.message,
          'message',
          contains('Facebook'),
        ),
      ),
    );
  });
}
