import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/address_repository.dart';
import '../models/address.dart';

final addressRepositoryProvider = Provider<AddressRepository>((ref) => AddressRepository());

final addressesProvider = FutureProvider.autoDispose<List<Address>>((ref) {
  return ref.watch(addressRepositoryProvider).getAddresses();
});

final selectedAddressProvider = StateProvider<Address?>((ref) => null);
