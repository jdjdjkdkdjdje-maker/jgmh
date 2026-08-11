import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/product_provider.dart';
import '../../widgets/product_card.dart';

/// Qidiruv sahifasi: oxirgi qidiruvlar va natijalar.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  static const _recentSearches = ['Banan', 'Sut', 'Pomidor', 'Olma'];

  @override
  void dispose() {
    // Sahifadan chiqishda qidiruvni tozalash - boshqa ekranlarga ta'sir qilmasin
    Future.microtask(() => ref.read(searchQueryProvider.notifier).state = '');
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final productsAsync = ref.watch(productsProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Mahsulot qidiring',
            border: InputBorder.none,
            prefixIcon: Icon(Icons.search, color: AppColors.textMuted),
          ),
          onChanged: (value) => ref.read(searchQueryProvider.notifier).state = value,
        ),
      ),
      body: query.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Siz qidirganlar', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      TextButton(onPressed: () {}, child: const Text('Tozalash')),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _recentSearches
                        .map((term) => ActionChip(
                              label: Text(term),
                              onPressed: () {
                                _controller.text = term;
                                ref.read(searchQueryProvider.notifier).state = term;
                              },
                              backgroundColor: AppColors.primaryLight,
                              side: BorderSide.none,
                            ))
                        .toList(),
                  ),
                ],
              ),
            )
          : productsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Xatolik: $e')),
              data: (results) => results.isEmpty
                  ? const Center(child: Text('Hech narsa topilmadi'))
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.68,
                      ),
                      itemCount: results.length,
                      itemBuilder: (context, index) => ProductCard(product: results[index], width: double.infinity),
                    ),
            ),
    );
  }
}
