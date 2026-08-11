import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/order_provider.dart';
import '../../models/order_model.dart';

/// Buyurtma holatini kuzatish sahifasi. `orderByIdProvider` orqali serverdan
/// yuklaydi; real-vaqt yangilanishlar uchun `OrderSocketService` ulanishi mumkin.
class OrderTrackingScreen extends ConsumerWidget {
  final String orderId;
  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderByIdProvider(orderId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buyurtma holati'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go('/home')),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(orderByIdProvider(orderId)),
          ),
        ],
      ),
      body: orderAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Xatolik: $e')),
        data: (order) => _OrderTrackingBody(order: order),
      ),
    );
  }
}

class _OrderTrackingBody extends StatelessWidget {
  final OrderModel order;
  const _OrderTrackingBody({required this.order});

  static const _statusLabels = {
    OrderStatus.pending: 'Buyurtma qabul qilindi',
    OrderStatus.accepted: 'Tasdiqlandi',
    OrderStatus.preparing: 'Tayyorlanmoqda',
    OrderStatus.onTheWay: "Kuryer yo'lda",
    OrderStatus.delivered: 'Yetkazib berildi',
    OrderStatus.cancelled: 'Bekor qilindi',
    OrderStatus.returned: 'Qaytarildi',
  };

  static const _flow = [
    OrderStatus.pending,
    OrderStatus.accepted,
    OrderStatus.preparing,
    OrderStatus.onTheWay,
    OrderStatus.delivered,
  ];

  @override
  Widget build(BuildContext context) {
    final currentIndex = _flow.indexOf(order.status);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(14)),
            child: Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: const Icon(Icons.check, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_statusLabels[order.status] ?? '', style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text('#${order.orderNumber}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          for (int i = 0; i < _flow.length; i++)
            _StatusStep(
              title: _statusLabels[_flow[i]]!,
              isDone: currentIndex >= 0 && i <= currentIndex,
              isLast: i == _flow.length - 1,
            ),
          if (order.courierName != null) ...[
            const SizedBox(height: 20),
            const Text('Kuryer haqida', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(14)),
              child: Row(
                children: [
                  const CircleAvatar(radius: 22, backgroundColor: AppColors.primaryLight, child: Icon(Icons.person, color: AppColors.primary)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(order.courierName!, style: const TextStyle(fontWeight: FontWeight.w700)),
                        if (order.courierRating != null)
                          Row(children: [
                            const Icon(Icons.star, size: 14, color: Colors.amber),
                            const SizedBox(width: 2),
                            Text('${order.courierRating}', style: const TextStyle(fontSize: 12)),
                          ]),
                      ],
                    ),
                  ),
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(20)),
                    child: const Icon(Icons.phone, color: AppColors.primary, size: 18),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          if (order.status == OrderStatus.pending || order.status == OrderStatus.accepted)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52), side: const BorderSide(color: AppColors.border)),
                onPressed: () {},
                child: const Text('Buyurtmani bekor qilish', style: TextStyle(color: AppColors.error)),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusStep extends StatelessWidget {
  final String title;
  final bool isDone;
  final bool isLast;

  const _StatusStep({required this.title, required this.isDone, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Icon(
                isDone ? Icons.check_circle : Icons.circle_outlined,
                color: isDone ? AppColors.primary : AppColors.textMuted,
                size: 20,
              ),
              if (!isLast)
                Expanded(child: Container(width: 2, color: isDone ? AppColors.primary : AppColors.border)),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: isDone ? AppColors.textPrimary : AppColors.textMuted)),
            ),
          ),
        ],
      ),
    );
  }
}
