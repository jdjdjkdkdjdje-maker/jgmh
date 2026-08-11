import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/catalog_repository.dart';
import '../models/product.dart';
import '../models/category_model.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) => CatalogRepository());

/// Kategoriyalar - ilova ishga tushganda bir marta yuklanadi, keshda saqlanadi.
final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) {
  return ref.watch(catalogRepositoryProvider).getCategories();
});

final selectedCategoryProvider = StateProvider<String?>((ref) => null);
final searchQueryProvider = StateProvider<String>((ref) => '');
final currentPageProvider = StateProvider<int>((ref) => 1);

/// Tanlangan kategoriya/qidiruvga mos mahsulotlar - filtrlar o'zgarganda avtomatik qayta yuklanadi.
final productsProvider = FutureProvider.autoDispose<List<Product>>((ref) async {
  final category = ref.watch(selectedCategoryProvider);
  final query = ref.watch(searchQueryProvider);
  final result = await ref.watch(catalogRepositoryProvider).getProducts(
        categoryId: category,
        search: query.isEmpty ? null : query,
      );
  return result.items;
});

final featuredProductsProvider = FutureProvider.autoDispose<List<Product>>((ref) async {
  final result = await ref.watch(catalogRepositoryProvider).getProducts(isFeatured: true, limit: 10);
  return result.items;
});

final discountedProductsProvider = FutureProvider.autoDispose<List<Product>>((ref) async {
  final result = await ref.watch(catalogRepositoryProvider).getProducts(hasDiscount: true, limit: 10);
  return result.items;
});

final productByIdProvider = FutureProvider.family.autoDispose<Product, String>((ref, id) {
  return ref.watch(catalogRepositoryProvider).getProductById(id);
});

final relatedProductsProvider = FutureProvider.family.autoDispose<List<Product>, String>((ref, id) {
  return ref.watch(catalogRepositoryProvider).getRelatedProducts(id);
});

final bannersProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  return ref.watch(catalogRepositoryProvider).getBanners();
});
