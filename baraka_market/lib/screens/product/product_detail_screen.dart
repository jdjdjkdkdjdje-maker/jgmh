import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/product_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/cart_provider.dart';
import '../../models/product.dart';
import '../../widgets/product_image_placeholder.dart';
import '../../widgets/product_card.dart';

final _priceFormat = NumberFormat.decimalPattern('uz');

/// Mahsulot batafsil sahifasi: rasm, narx, tavsif, o'xshash mahsulotlar.
class ProductDetailScreen extends ConsumerStatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productByIdProvider(widget.productId));

    return productAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Xatolik: $e'))),
      data: (product) => Scaffold(
        body: _buildContent(context, product),
        bottomSheet: _buildBottomBar(context, product),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Product product) {
    final isFavorite = ref.watch(favoritesProvider).valueOrNull?.any((p) => p.id == product.id) ?? false;
    final relatedAsync = ref.watch(relatedProductsProvider(product.id));

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).maybePop()),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? AppColors.discount : null),
                      onPressed: () => ref.read(favoritesProvider.notifier).toggle(product),
                    ),
                    IconButton(icon: const Icon(Icons.ios_share), onPressed: () {}),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      ProductImagePlaceholder(seed: product.imageUrls.first, height: 260, width: double.infinity),
                      if (product.discountPercent != null)
                        Positioned(
                          top: 12, left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: AppColors.discount, borderRadius: BorderRadius.circular(20)),
                            child: Text('-${product.discountPercent}%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                          ),
                        ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text('1 ${product.unit}', style: const TextStyle(color: AppColors.textSecondary)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 18),
                            const SizedBox(width: 4),
                            Text('${product.rating} (${product.reviewCount}+)', style: const TextStyle(fontWeight: FontWeight.w600)),
                            const Spacer(),
                            Text('Mahsulot kodi: ${product.barcode}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text("${_priceFormat.format(product.price)} so'm",
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.primary)),
                            if (product.oldPrice != null) ...[
                              const SizedBox(width: 8),
                              Text("${_priceFormat.format(product.oldPrice)} so'm",
                                  style: const TextStyle(
                                      color: AppColors.textMuted, decoration: TextDecoration.lineThrough)),
                            ],
                          ],
                        ),
                        const SizedBox(height: 20),
                        const Text('Tavsif', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                        const SizedBox(height: 6),
                        Text(product.description, style: const TextStyle(color: AppColors.textSecondary, height: 1.4)),
                        const SizedBox(height: 12),
                        _InfoRow(label: 'Tarkibi', value: product.composition),
                        _InfoRow(label: 'Ishlab chiqaruvchi', value: product.manufacturer),
                        if (product.caloriesPer100g != null)
                          _InfoRow(label: 'Kaloriyasi', value: '${product.caloriesPer100g} kkal/100g'),
                        if (product.expiryInfo != null)
                          _InfoRow(label: 'Amal qilish muddati', value: product.expiryInfo!),
                        const SizedBox(height: 20),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("O'xshash mahsulotlar", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                            Text('Barchasi >', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 190,
                          child: relatedAsync.when(
                            data: (related) => ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: related.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 10),
                              itemBuilder: (context, index) => ProductCard(product: related[index], width: 130),
                            ),
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (e, _) => const SizedBox.shrink(),
                          ),
                        ),
                        const SizedBox(height: 90),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, Product product) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, -2))],
      ),
      child: Row(
        children: [
          _QuantitySelector(
            quantity: quantity,
            onIncrement: () => setState(() => quantity++),
            onDecrement: () => setState(() => quantity = quantity > 1 ? quantity - 1 : 1),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () async {
                await ref.read(cartProvider.notifier).add(product.id, quantity: quantity);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Savatchaga qo'shildi"), duration: Duration(seconds: 1)),
                  );
                }
              },
              child: const Text("Savatchaga qo'shish"),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 150, child: Text(label, style: const TextStyle(color: AppColors.textSecondary))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

class _QuantitySelector extends StatelessWidget {
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  const _QuantitySelector({required this.quantity, required this.onIncrement, required this.onDecrement});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          IconButton(icon: const Icon(Icons.remove, size: 18), onPressed: onDecrement),
          Text('$quantity', style: const TextStyle(fontWeight: FontWeight.w700)),
          IconButton(icon: const Icon(Icons.add, size: 18), onPressed: onIncrement),
        ],
      ),
    );
  }
}
