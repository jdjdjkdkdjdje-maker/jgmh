import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/cart_repository.dart';
import '../models/cart_item.dart';

final cartRepositoryProvider = Provider<CartRepository>((ref) => CartRepository());

/// Savatchani backend bilan sinxron holda boshqaruvchi notifier.
/// Har bir amal (qo'shish/o'zgartirish/o'chirish) darhol API'ga yuboriladi
/// va serverdan qaytgan yangilangan ro'yxat bilan state yangilanadi.
class CartNotifier extends StateNotifier<AsyncValue<List<CartItem>>> {
  final CartRepository _repo;
  CartNotifier(this._repo) : super(const AsyncValue.loading()) {
    loadCart();
  }

  Future<void> loadCart() async {
    state = const AsyncValue.loading();
    try {
      final items = await _repo.getCart();
      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> add(String productId, {int quantity = 1}) async {
    final items = await _repo.addItem(productId, quantity: quantity);
    state = AsyncValue.data(items);
  }

  Future<void> increment(String productId) async {
    final current = state.value ?? [];
    final item = current.firstWhere((i) => i.product.id == productId);
    final items = await _repo.updateQuantity(productId, item.quantity + 1);
    state = AsyncValue.data(items);
  }

  Future<void> decrement(String productId) async {
    final current = state.value ?? [];
    final item = current.firstWhere((i) => i.product.id == productId);
    if (item.quantity <= 1) return;
    final items = await _repo.updateQuantity(productId, item.quantity - 1);
    state = AsyncValue.data(items);
  }

  Future<void> remove(String productId) async {
    final items = await _repo.removeItem(productId);
    state = AsyncValue.data(items);
  }

  Future<void> clear() async {
    await _repo.clearCart();
    state = const AsyncValue.data([]);
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, AsyncValue<List<CartItem>>>(
  (ref) => CartNotifier(ref.watch(cartRepositoryProvider)),
);

final cartTotalProvider = Provider<double>((ref) {
  final items = ref.watch(cartProvider).value ?? [];
  return items.fold(0, (sum, item) => sum + item.totalPrice);
});

final cartCountProvider = Provider<int>((ref) {
  return (ref.watch(cartProvider).value ?? []).length;
});
