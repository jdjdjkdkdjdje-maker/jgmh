import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/favorites_repository.dart';
import '../models/product.dart';

final favoritesRepositoryProvider = Provider<FavoritesRepository>((ref) => FavoritesRepository());

/// Sevimli mahsulotlar ro'yxatini backend bilan sinxron boshqaradi.
class FavoritesNotifier extends StateNotifier<AsyncValue<List<Product>>> {
  final FavoritesRepository _repo;
  FavoritesNotifier(this._repo) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final favorites = await _repo.getFavorites();
      state = AsyncValue.data(favorites);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  bool isFavorite(String productId) =>
      (state.value ?? []).any((p) => p.id == productId);

  Future<void> toggle(Product product) async {
    final isNowFavorite = await _repo.toggle(product.id);
    final current = <Product>[...(state.value ?? [])];
    if (isNowFavorite) {
      current.add(product);
    } else {
      current.removeWhere((p) => p.id == product.id);
    }
    state = AsyncValue.data(current);
  }
}

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, AsyncValue<List<Product>>>(
  (ref) => FavoritesNotifier(ref.watch(favoritesRepositoryProvider)),
);
