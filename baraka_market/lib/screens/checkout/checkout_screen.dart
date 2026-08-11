import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/cart_provider.dart';
import '../../providers/address_provider.dart';
import '../../providers/order_provider.dart';

final _priceFormat = NumberFormat.decimalPattern('uz');

enum DeliveryMethodUi { courier, pickup }
enum PaymentMethodUi { online, cash }

final deliveryMethodProvider = StateProvider<DeliveryMethodUi>((ref) => DeliveryMethodUi.courier);
final paymentMethodProvider = StateProvider<PaymentMethodUi>((ref) => PaymentMethodUi.online);

/// Buyurtma berish sahifasi: manzil, vaqt, yetkazib berish va to'lov usuli.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  bool _isSubmitting = false;

  Future<void> _submitOrder() async {
    final delivery = ref.read(deliveryMethodProvider);
    final payment = ref.read(paymentMethodProvider);
    final address = ref.read(selectedAddressProvider);

    if (delivery == DeliveryMethodUi.courier && address == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Iltimos, yetkazib berish manzilini tanlang')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final order = await ref.read(orderRepositoryProvider).createOrder(
            addressId: delivery == DeliveryMethodUi.courier ? address?.id : null,
            deliveryMethod: delivery == DeliveryMethodUi.courier ? 'COURIER' : 'PICKUP',
            paymentMethod: payment == PaymentMethodUi.online ? 'ONLINE_CLICK' : 'CASH',
          );
      ref.read(lastCreatedOrderProvider.notifier).state = order;
      await ref.read(cartProvider.notifier).loadCart();
      if (mounted) context.go('/order-tracking/${order.id}');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Xatolik: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = ref.watch(cartTotalProvider);
    final delivery = ref.watch(deliveryMethodProvider);
    final payment = ref.watch(paymentMethodProvider);
    final addressesAsync = ref.watch(addressesProvider);
    final selectedAddress = ref.watch(selectedAddressProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Buyurtma berish')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Yetkazib berish manzili', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 8),
            addressesAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text('Manzillarni yuklashda xatolik: $e'),
              data: (addresses) {
                if (addresses.isEmpty) {
                  return _Tile(
                    leading: Icons.add_location_alt_outlined,
                    title: 'Manzil qo\'shish',
                    onTap: () => context.push('/addresses/new'),
                  );
                }
                final current = selectedAddress ?? addresses.first;
                if (selectedAddress == null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    ref.read(selectedAddressProvider.notifier).state = current;
                  });
                }
                return _Tile(
                  leading: Icons.location_on_outlined,
                  title: '${current.title}: ${current.fullAddress}',
                  onTap: () => _showAddressPicker(context, addresses),
                );
              },
            ),
            const SizedBox(height: 20),
            const Text('Yetkazib berish usuli', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 8),
            _OptionTile(
              title: 'Kuryer orqali',
              trailing: 'Bepul',
              selected: delivery == DeliveryMethodUi.courier,
              onTap: () => ref.read(deliveryMethodProvider.notifier).state = DeliveryMethodUi.courier,
            ),
            _OptionTile(
              title: "O'zi olib ketish",
              trailing: 'Bepul',
              selected: delivery == DeliveryMethodUi.pickup,
              onTap: () => ref.read(deliveryMethodProvider.notifier).state = DeliveryMethodUi.pickup,
            ),
            const SizedBox(height: 20),
            const Text("To'lov usuli", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 8),
            _OptionTile(
              title: 'Onlayn to\'lov',
              subtitle: 'Click, Payme, UzCard',
              selected: payment == PaymentMethodUi.online,
              onTap: () => ref.read(paymentMethodProvider.notifier).state = PaymentMethodUi.online,
            ),
            _OptionTile(
              title: "Naqd to'lov",
              selected: payment == PaymentMethodUi.cash,
              onTap: () => ref.read(paymentMethodProvider.notifier).state = PaymentMethodUi.cash,
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Jami:', style: TextStyle(fontSize: 15)),
                Text("${_priceFormat.format(total)} so'm", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitOrder,
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20, width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text("To'lov qilish"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddressPicker(BuildContext context, List addresses) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: addresses
              .map<Widget>((a) => ListTile(
                    title: Text(a.title),
                    subtitle: Text(a.fullAddress),
                    onTap: () {
                      ref.read(selectedAddressProvider.notifier).state = a;
                      Navigator.pop(context);
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData leading;
  final String title;
  final VoidCallback onTap;
  const _Tile({required this.leading, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            Icon(leading, color: AppColors.primary, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
            const Icon(Icons.chevron_right, color: AppColors.textMuted, size: 18),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? trailing;
  final bool selected;
  final VoidCallback onTap;
  const _OptionTile({required this.title, this.subtitle, this.trailing, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: selected ? AppColors.primary : AppColors.border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(selected ? Icons.check_circle : Icons.circle_outlined, color: selected ? AppColors.primary : AppColors.textMuted, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  if (subtitle != null) Text(subtitle!, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                ],
              ),
            ),
            if (trailing != null) Text(trailing!, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
