import 'package:dio/dio.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';
import '../../models/order_model.dart';

class OrderRepository {
  final Dio _dio = DioClient.instance.dio;

  Future<OrderModel> createOrder({
    String? addressId,
    required String deliveryMethod, // COURIER | PICKUP
    String? deliverySlotId,
    required String paymentMethod, // ONLINE_CLICK | ONLINE_PAYME | ONLINE_UZCARD | CASH | WALLET
    String? couponCode,
    String? comment,
  }) async {
    try {
      final response = await _dio.post(ApiEndpoints.orders, data: {
        if (addressId != null) 'addressId': addressId,
        'deliveryMethod': deliveryMethod,
        if (deliverySlotId != null) 'deliverySlotId': deliverySlotId,
        'paymentMethod': paymentMethod,
        if (couponCode != null) 'couponCode': couponCode,
        if (comment != null) 'comment': comment,
      });
      return OrderModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<OrderModel>> getOrders({int page = 1, int limit = 20}) async {
    try {
      final response = await _dio.get(ApiEndpoints.orders, queryParameters: {'page': page, 'limit': limit});
      final items = response.data['data']['items'] as List;
      return items.map((json) => OrderModel.fromJson(json as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<OrderModel> getOrderById(String id) async {
    try {
      final response = await _dio.get(ApiEndpoints.orderById(id));
      return OrderModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> cancelOrder(String id, {String? reason}) async {
    try {
      await _dio.patch(ApiEndpoints.orderCancel(id), data: {if (reason != null) 'reason': reason});
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
