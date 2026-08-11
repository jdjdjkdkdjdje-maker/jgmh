import 'package:dio/dio.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';
import '../../models/address.dart';

class AddressRepository {
  final Dio _dio = DioClient.instance.dio;

  Future<List<Address>> getAddresses() async {
    try {
      final response = await _dio.get(ApiEndpoints.addresses);
      final list = response.data['data'] as List;
      return list.map((json) => Address.fromJson(json as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Address> createAddress({
    required String title,
    required String cityId,
    String? districtId,
    required String addressLine,
    String? entrance,
    String? floor,
    String? apartment,
    double? latitude,
    double? longitude,
    bool isDefault = false,
  }) async {
    try {
      final response = await _dio.post(ApiEndpoints.addresses, data: {
        'title': title,
        'cityId': cityId,
        if (districtId != null) 'districtId': districtId,
        'addressLine': addressLine,
        if (entrance != null) 'entrance': entrance,
        if (floor != null) 'floor': floor,
        if (apartment != null) 'apartment': apartment,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        'isDefault': isDefault,
      });
      return Address.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> deleteAddress(String id) async {
    try {
      await _dio.delete(ApiEndpoints.addressById(id));
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
