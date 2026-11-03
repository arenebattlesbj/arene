import 'package:arene_api_client/arene_api_client.dart';
import 'package:dio/dio.dart';

import '../../../core/network/api_failure.dart';

abstract interface class PasswordRecoveryGateway {
  Future<void> requestCode(String email);

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });
}

class ApiPasswordRecoveryGateway implements PasswordRecoveryGateway {
  ApiPasswordRecoveryGateway({required this.api});

  final AuthentificationApi api;

  @override
  Future<void> requestCode(String email) => _request(() async {
    final response = await api.authControllerForgotPassword(
      forgotPasswordDto: ForgotPasswordDto(email: email),
    );
    if (response.data == null) {
      throw const ApiFailure('Le serveur a renvoyé une réponse vide.');
    }
  });

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) => _request(
    () => api.authControllerResetPassword(
      resetPasswordDto: ResetPasswordDto(
        email: email,
        code: code,
        newPassword: newPassword,
      ),
    ),
  );

  static Future<T> _request<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }
}
