import 'package:arene_api_client/arene_api_client.dart';
import 'package:dio/dio.dart';

import 'api_failure.dart';
import 'token_store.dart';

class AreneNetworkClient {
  static const _retryKey = 'arene.auth.retried';

  final Dio dio;
  final Dio _refreshDio;
  final TokenStore _tokenStore;
  final String _deviceKey;
  final AreneApiClient api;
  Future<_SessionTokens>? _refreshInProgress;

  factory AreneNetworkClient({
    required String baseUrl,
    required TokenStore tokenStore,
    required String deviceKey,
    Dio? dio,
    Dio? refreshDio,
  }) {
    final requestDio = dio ?? Dio(_options(baseUrl));
    return AreneNetworkClient._(
      dio: requestDio,
      refreshDio: refreshDio ?? Dio(_options(baseUrl)),
      tokenStore: tokenStore,
      deviceKey: deviceKey,
    );
  }

  AreneNetworkClient._({
    required Dio dio,
    required this._refreshDio,
    required this._tokenStore,
    required this._deviceKey,
  }) : dio = dio,
       api = AreneApiClient(dio: dio, interceptors: []) {
    api.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _attachAccessToken,
        onError: _retryAfterRefresh,
      ),
    );
  }

  static BaseOptions _options(String baseUrl) => BaseOptions(
    baseUrl: baseUrl,
    contentType: Headers.jsonContentType,
    responseType: ResponseType.json,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
  );

  Future<void> _attachAccessToken(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_isPublicAuthPath(options.path) || options.extra['skipAuth'] == true) {
      handler.next(options);
      return;
    }
    final token = await _tokenStore.readAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  Future<void> _retryAfterRefresh(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final request = error.requestOptions;
    if (error.response?.statusCode != 401 ||
        request.extra[_retryKey] == true ||
        _isPublicAuthPath(request.path) ||
        request.extra['skipAuth'] == true) {
      handler.next(error);
      return;
    }

    final refreshToken = await _tokenStore.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      handler.next(error);
      return;
    }

    try {
      final tokens = await _refreshSession();
      await _tokenStore.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      request.extra[_retryKey] = true;
      request.headers.remove('Authorization');
      handler.resolve(await dio.fetch<dynamic>(request));
    } on DioException catch (refreshError) {
      if (refreshError.response?.statusCode == 401 ||
          refreshError.response?.statusCode == 403) {
        await _tokenStore.clear();
      }
      handler.reject(
        DioException(
          requestOptions: request,
          type: refreshError.type,
          error: ApiFailure.fromDio(refreshError),
          response: refreshError.response,
        ),
      );
    } on ApiFailure catch (failure) {
      handler.reject(
        DioException(
          requestOptions: request,
          error: failure,
          type: DioExceptionType.unknown,
        ),
      );
    } catch (error) {
      handler.reject(
        DioException(
          requestOptions: request,
          error: error,
          type: DioExceptionType.unknown,
        ),
      );
    }
  }

  Future<_SessionTokens> _refreshSession() {
    final activeRefresh = _refreshInProgress;
    if (activeRefresh != null) return activeRefresh;

    late final Future<_SessionTokens> refresh;
    refresh = _performRefresh().whenComplete(() {
      if (identical(_refreshInProgress, refresh)) _refreshInProgress = null;
    });
    _refreshInProgress = refresh;
    return refresh;
  }

  Future<_SessionTokens> _performRefresh() async {
    final refreshToken = await _tokenStore.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      throw const ApiFailure(
        'Ta session a expiré. Reconnecte-toi.',
        statusCode: 401,
      );
    }
    final response = await _refreshDio.post<Map<String, dynamic>>(
      '/auth/renouveler',
      data: {'refreshToken': refreshToken, 'deviceKey': _deviceKey},
    );
    final data = response.data;
    final accessToken = data?['accessToken'];
    final nextRefreshToken = data?['refreshToken'];
    if (accessToken is! String ||
        accessToken.isEmpty ||
        nextRefreshToken is! String ||
        nextRefreshToken.isEmpty) {
      throw const ApiFailure(
        'Le serveur a renvoyé une réponse de renouvellement invalide.',
      );
    }
    return _SessionTokens(accessToken, nextRefreshToken);
  }

  Future<void> logout() async {
    final refreshToken = await _tokenStore.readRefreshToken();
    await _tokenStore.clear();
    if (refreshToken == null || refreshToken.isEmpty) return;
    try {
      await _refreshDio.post<void>(
        '/auth/deconnexion',
        data: {'refreshToken': refreshToken},
      );
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  static bool _isPublicAuthPath(String path) => path.startsWith('/auth/');
}

class _SessionTokens {
  final String accessToken;
  final String refreshToken;

  const _SessionTokens(this.accessToken, this.refreshToken);
}
