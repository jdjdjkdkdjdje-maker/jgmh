import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/order_repository.dart';
import '../models/order_model.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) => OrderRepository());

final ordersListProvider = FutureProvider.autoDispose<List<OrderModel>>((ref) {
  return ref.watch(orderRepositoryProvider).getOrders();
});

final orderByIdProvider = FutureProvider.family.autoDispose<OrderModel, String>((ref, id) {
  return ref.watch(orderRepositoryProvider).getOrderById(id);
});

/// Checkout jarayonida yaratilgan so'nggi buyurtma - order tracking sahifasida ishlatiladi.
final lastCreatedOrderProvider = StateProvider<OrderModel?>((ref) => null);
