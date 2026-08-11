import 'package:dio/dio.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';
import '../../models/category_model.dart';
import '../../models/product.dart';

/// Kategoriyalar, brendlar va mahsulotlarni backenddan olib keluvchi repository.
class CatalogRepository {
  final Dio _dio = DioClient.instance.dio;

  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await _dio.get(ApiEndpoints.categories);
      final list = response.data['data'] as List;
      return list
          .asMap()
          .entries
          .map((e) => CategoryModel.fromJson(e.value as Map<String, dynamic>, index: e.key))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<({List<Product> items, int total, int totalPages})> getProducts({
    int page = 1,
    int limit = 20,
    String? categoryId,
    String? search,
    bool? hasDiscount,
    bool? isFeatured,
  }) async {
    try {
      final response = await _dio.get(ApiEndpoints.products, queryParameters: {
        'page': page,
        'limit': limit,
        if (categoryId != null) 'categoryId': categoryId,
        if (search != null && search.isNotEmpty) 'search': search,
        if (hasDiscount != null) 'hasDiscount': hasDiscount,
        if (isFeatured != null) 'isFeatured': isFeatured,
      });
      final data = response.data['data'];
      final items = (data['items'] as List)
          .map((json) => Product.fromJson(json as Map<String, dynamic>))
          .toList();
      return (items: items, total: data['meta']['total'] as int, totalPages: data['meta']['totalPages'] as int);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Product> getProductById(String id) async {
    try {
      final response = await _dio.get(ApiEndpoints.productById(id));
      return Product.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<Product>> getRelatedProducts(String productId) async {
    try {
      final response = await _dio.get(ApiEndpoints.productRelated(productId));
      final list = response.data['data'] as List;
      return list.map((json) => Product.fromJson(json as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getBanners() async {
    try {
      final response = await _dio.get(ApiEndpoints.banners);
      return (response.data['data'] as List).cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
