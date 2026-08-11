import 'package:dio/dio.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';
import '../../models/product.dart';

class FavoritesRepository {
  final Dio _dio = DioClient.instance.dio;

  Future<List<Product>> getFavorites() async {
    try {
      final response = await _dio.get(ApiEndpoints.favorites);
      final list = response.data['data'] as List;
      return list
          .map((json) => Product.fromJson(json['product'] as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Sevimlilarga qo'shadi yoki olib tashlaydi, natijadagi holatni qaytaradi.
  Future<bool> toggle(String productId) async {
    try {
      final response = await _dio.post(ApiEndpoints.favoriteToggle(productId));
      return response.data['data']['isFavorite'] as bool;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
