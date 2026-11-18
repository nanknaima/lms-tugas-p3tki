import 'package:dio/dio.dart';
import 'constants.dart';
import 'storage/secure_storage.dart';

/// Client HTTP tunggal (shared API) dipakai di seluruh fitur Guru & Murid.
/// Menyisipkan Authorization header otomatis + auto-refresh token saat 401,
/// persis seperti lib/api.ts di web (satu backend, dua implementasi client).
class ApiClient {
  ApiClient._internal() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Accept': 'application/json'},
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await SecureStorage.instance.accessToken;
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        handler.next(options);
      },
      onError: (DioException error, handler) async {
        if (error.response?.statusCode == 401) {
          final refreshed = await _tryRefreshToken();
          if (refreshed) {
            final retryRequest = await _retry(error.requestOptions);
            return handler.resolve(retryRequest);
          }
          await SecureStorage.instance.clear();
          // TODO: trigger navigasi ke halaman login (mis. lewat GoRouter refreshListenable / event bus)
        }
        handler.next(error);
      },
    ));
  }

  static final ApiClient instance = ApiClient._internal();
  late final Dio _dio;

  Dio get dio => _dio;

  Future<bool> _tryRefreshToken() async {
    final refreshToken = await SecureStorage.instance.refreshToken;
    if (refreshToken == null) return false;

    try {
      final res = await Dio(BaseOptions(baseUrl: AppConstants.apiBaseUrl)).post(
        '/auth/refresh',
        options: Options(headers: {'Authorization': 'Bearer $refreshToken'}),
      );
      final data = res.data['data'];
      await SecureStorage.instance.saveTokens(
        access: data['access_token'],
        refresh: data['refresh_token'],
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Response> _retry(RequestOptions requestOptions) {
    final options = Options(method: requestOptions.method, headers: requestOptions.headers);
    return _dio.request(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }
}
