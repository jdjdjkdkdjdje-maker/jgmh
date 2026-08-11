import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../storage/secure_storage_service.dart';
import 'api_endpoints.dart';

/// Ilova bo'ylab ishlatiluvchi yagona Dio instansi.
/// - Har bir so'rovga avtomatik JWT access token qo'shadi
/// - 401 kelsa, refresh token orqali tokenni yangilab, so'rovni qayta yuboradi
/// - Refresh ham muvaffaqiyatsiz bo'lsa, sessiyani tozalaydi (login sahifasiga qaytariladi)
class DioClient {
  DioClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await SecureStorageService.instance.getAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401 && !_isAuthEndpoint(error.requestOptions.path)) {
            final refreshed = await _tryRefreshToken();
            if (refreshed) {
              try {
                final response = await _retry(error.requestOptions);
                return handler.resolve(response);
              } catch (_) {
                // fallthrough to onLogout below
              }
            }
            await SecureStorageService.instance.clearTokens();
            onUnauthorized?.call();
          }
          handler.next(error);
        },
      ),
    );

    if (const bool.fromEnvironment('dart.vm.product') == false) {
      _dio.interceptors.add(PrettyDioLogger(requestBody: true, responseBody: true, error: true));
    }
  }

  static final DioClient instance = DioClient._internal();
  late final Dio _dio;

  /// Refresh token ham yaroqsiz bo'lganda chaqiriladi - odatda login sahifasiga yo'naltirish uchun.
  void Function()? onUnauthorized;

  Dio get dio => _dio;

  bool _isAuthEndpoint(String path) =>
      path.contains('/auth/otp') || path.contains('/auth/refresh');

  Future<bool> _tryRefreshToken() async {
    final refreshToken = await SecureStorageService.instance.getRefreshToken();
    if (refreshToken == null) return false;

    try {
      final response = await Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl)).post(
        ApiEndpoints.refreshToken,
        data: {'refreshToken': refreshToken},
      );
      final data = response.data['data'];
      await SecureStorageService.instance.saveTokens(
        accessToken: data['accessToken'],
        refreshToken: data['refreshToken'],
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Response<dynamic>> _retry(RequestOptions requestOptions) {
    final options = Options(method: requestOptions.method, headers: requestOptions.headers);
    return _dio.request<dynamic>(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }
}
