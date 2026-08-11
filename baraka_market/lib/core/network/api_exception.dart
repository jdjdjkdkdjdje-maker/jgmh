import 'package:dio/dio.dart';

/// Backend xato javoblarini foydalanuvchiga tushunarli xabarga aylantiruvchi exception.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? errorCode;

  ApiException({required this.message, this.statusCode, this.errorCode});

  factory ApiException.fromDioError(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return ApiException(message: 'Internet aloqasi sekin yoki mavjud emas');
    }
    if (error.type == DioExceptionType.connectionError) {
      return ApiException(message: 'Serverga ulanib bo\'lmadi. Internetni tekshiring');
    }

    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final message = data['message'];
      return ApiException(
        message: message is List ? message.join(', ') : (message?.toString() ?? 'Noma\'lum xatolik'),
        statusCode: error.response?.statusCode,
        errorCode: data['errorCode']?.toString(),
      );
    }

    return ApiException(
      message: 'Noma\'lum xatolik yuz berdi',
      statusCode: error.response?.statusCode,
    );
  }

  @override
  String toString() => message;
}
