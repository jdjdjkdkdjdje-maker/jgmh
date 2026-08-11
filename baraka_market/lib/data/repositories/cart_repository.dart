import 'package:dio/dio.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';
import '../../models/cart_item.dart';

class CartRepository {
  final Dio _dio = DioClient.instance.dio;

  Future<List<CartItem>> getCart() async {
    try {
      final response = await _dio.get(ApiEndpoints.cart);
      final items = response.data['data']['items'] as List;
      return items.map((json) => CartItem.fromJson(json as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<CartItem>> addItem(String productId, {int quantity = 1}) async {
    try {
      final response = await _dio.post(ApiEndpoints.cartItems, data: {
        'productId': productId,
        'quantity': quantity,
      });
      final items = response.data['data']['items'] as List;
      return items.map((json) => CartItem.fromJson(json as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<CartItem>> updateQuantity(String productId, int quantity) async {
    try {
      final response = await _dio.put(ApiEndpoints.cartItem(productId), data: {'quantity': quantity});
      final items = response.data['data']['items'] as List;
      return items.map((json) => CartItem.fromJson(json as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<CartItem>> removeItem(String productId) async {
    try {
      final response = await _dio.delete(ApiEndpoints.cartItem(productId));
      final items = response.data['data']['items'] as List;
      return items.map((json) => CartItem.fromJson(json as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> clearCart() async {
    try {
      await _dio.delete(ApiEndpoints.cart);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
