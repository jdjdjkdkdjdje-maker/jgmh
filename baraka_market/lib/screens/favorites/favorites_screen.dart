import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/favorites_provider.dart';
import '../../widgets/product_card.dart';
import '../../widgets/app_bottom_nav.dart';

/// Sevimli mahsulotlar sahifasi.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Sevimlilar (${favoritesAsync.value?.length ?? 0})'),
        automaticallyImplyLeading: false,
        centerTitle: false,
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
      body: favoritesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Xatolik: $e')),
        data: (favorites) => favorites.isEmpty
            ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.favorite_border, size: 64, color: AppColors.textMuted),
                    SizedBox(height: 12),
                    Text("Sevimlilar ro'yxati bo'sh", style: TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              )
            : GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.68,
                ),
                itemCount: favorites.length,
                itemBuilder: (context, index) => ProductCard(product: favorites[index], width: double.infinity),
              ),
      ),
    );
  }
}
