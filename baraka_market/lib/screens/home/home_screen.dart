import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/product_provider.dart';
import '../../widgets/product_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../models/category_model.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final discountedAsync = ref.watch(discountedProductsProvider);
    final featuredAsync = ref.watch(featuredProductsProvider);

    return Scaffold(
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(categoriesProvider);
            ref.invalidate(discountedProductsProvider);
            ref.invalidate(featuredProductsProvider);
          },
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 34, height: 34,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                alignment: Alignment.center,
                                child: const Text('B', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                              ),
                              const SizedBox(width: 8),
                              const Text('Baraka Market', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                            ],
                          ),
                          Row(
                            children: [
                              IconButton(icon: const Icon(Icons.favorite_border), onPressed: () => context.push('/favorites')),
                              IconButton(icon: const Icon(Icons.ios_share), onPressed: () {}),
                            ],
                          ),
                        ],
                      ),
                      const Row(
                        children: [
                          Icon(Icons.location_on, size: 16, color: AppColors.primary),
                          SizedBox(width: 2),
                          Text('Toshkent, Chilonzor', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          Icon(Icons.keyboard_arrow_down, size: 16),
                        ],
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () => context.push('/search'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.search, color: AppColors.textMuted, size: 20),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text('Mahsulot yoki kategoriya qidirish', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                              ),
                              Icon(Icons.mic_none, color: AppColors.textMuted, size: 20),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primaryDark, AppColors.primary],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Yangi yil chegirmalari',
                                style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                            const Text("30% gacha chegirma", style: TextStyle(color: Colors.white70, fontSize: 13)),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                              child: const Text('Batafsil', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.primaryDark)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 78,
                        child: categoriesAsync.when(
                          data: (categories) => ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: categories.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 16),
                            itemBuilder: (context, index) => _CategoryQuickItem(category: categories[index]),
                          ),
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (e, _) => Center(child: Text('Xatolik: $e', style: const TextStyle(fontSize: 12))),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(child: SectionHeader(title: 'Aksiyalar', onSeeAll: () => context.push('/catalog'))),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 220,
                  child: discountedAsync.when(
                    data: (products) => ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      itemCount: products.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) => ProductCard(product: products[index]),
                    ),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text('Xatolik: $e', style: const TextStyle(fontSize: 12))),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: SectionHeader(title: 'Tavsiya etilganlar', onSeeAll: () => context.push('/catalog'))),
              featuredAsync.when(
                data: (products) => SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.68,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => ProductCard(product: products[index], width: double.infinity),
                      childCount: products.length,
                    ),
                  ),
                ),
                loading: () => const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
                error: (e, _) => SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(child: Text('Xatolik: $e')),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryQuickItem extends StatelessWidget {
  final CategoryModel category;
  const _CategoryQuickItem({required this.category});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/category-products/${category.id}'),
      child: SizedBox(
        width: 64,
        child: Column(
          children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                color: category.iconColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(category.icon, color: category.iconColor),
            ),
            const SizedBox(height: 6),
            Text(category.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
