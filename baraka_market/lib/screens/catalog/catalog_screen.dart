import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/product_provider.dart';
import '../../widgets/app_bottom_nav.dart';

/// Kategoriyalar ro'yxati sahifasi.
class CatalogScreen extends ConsumerWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Kategoriyalar')),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
      body: categoriesAsync.when(
        data: (categories) => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: categories.length,
          separatorBuilder: (_, __) => const SizedBox(height: 4),
          itemBuilder: (context, index) {
            final category = categories[index];
            return ListTile(
              onTap: () => context.push('/category-products/${category.id}'),
              contentPadding: const EdgeInsets.symmetric(vertical: 4),
              leading: Container(
                width: 42, height: 42,
                decoration: BoxDecoration(
                  color: category.iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(category.icon, color: category.iconColor, size: 22),
              ),
              title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Xatolik yuz berdi: $e')),
      ),
    );
  }
}
