import 'package:dio/dio.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/secure_storage_service.dart';

class AuthRepository {
  final Dio _dio = DioClient.instance.dio;

  Future<int> sendOtp({required String phone, required String purpose}) async {
    try {
      final response = await _dio.post(ApiEndpoints.sendOtp, data: {'phone': phone, 'purpose': purpose});
      return response.data['data']['expiresInSeconds'] as int;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// OTP'ni tasdiqlaydi, tokenlarni xavfsiz saqlaydi va foydalanuvchi ma'lumotini qaytaradi.
  Future<Map<String, dynamic>> verifyOtp({
    required String phone,
    required String code,
    required String purpose,
    String? firstName,
  }) async {
    try {
      final response = await _dio.post(ApiEndpoints.verifyOtp, data: {
        'phone': phone,
        'code': code,
        'purpose': purpose,
        if (firstName != null) 'firstName': firstName,
      });
      final data = response.data['data'];
      await SecureStorageService.instance.saveTokens(
        accessToken: data['accessToken'],
        refreshToken: data['refreshToken'],
      );
      return data['user'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> logout() async {
    final refreshToken = await SecureStorageService.instance.getRefreshToken();
    try {
      if (refreshToken != null) {
        await _dio.post(ApiEndpoints.logout, data: {'refreshToken': refreshToken});
      }
    } finally {
      await SecureStorageService.instance.clearTokens();
    }
  }

  Future<bool> hasSession() => SecureStorageService.instance.hasValidSession();
}
