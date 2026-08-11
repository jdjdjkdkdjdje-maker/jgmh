import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

/// Rasm o'rniga mos ranglar/ikonlar bilan ko'rsatiladigan placeholder.
/// Real loyihada CachedNetworkImage bilan almashtiriladi.
class ProductImagePlaceholder extends StatelessWidget {
  final String seed;
  final double height;
  final double? width;

  const ProductImagePlaceholder({
    super.key,
    required this.seed,
    this.height = 120,
    this.width,
  });

  static const Map<String, (IconData, Color)> _map = {
    'banana': (Icons.emoji_food_beverage, Color(0xFFFFC107)),
    'tomato': (Icons.circle, Color(0xFFE53935)),
    'grapes_green': (Icons.grain, Color(0xFF8BC34A)),
    'apple': (Icons.circle, Color(0xFFE53935)),
    'grapes': (Icons.grain, Color(0xFF7B1FA2)),
    'orange': (Icons.circle, Color(0xFFFF9800)),
    'milk': (Icons.local_drink, Color(0xFF42A5F5)),
  };

  @override
  Widget build(BuildContext context) {
    final entry = _map[seed] ?? (Icons.shopping_basket, AppColors.primary);
    return Container(
      height: height,
      width: width,
      color: entry.$2.withOpacity(0.12),
      alignment: Alignment.center,
      child: Icon(entry.$1, size: height * 0.45, color: entry.$2),
    );
  }
}
