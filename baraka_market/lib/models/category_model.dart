import 'package:flutter/material.dart';

class CategoryModel {
  final String id;
  final String name;
  final IconData icon;
  final Color iconColor;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.iconColor,
  });

  /// Backenddan keladigan `icon` (string nom, masalan "eco") ni IconData'ga aylantiradi.
  static const Map<String, IconData> _iconMap = {
    'eco': Icons.eco,
    'grass': Icons.grass,
    'set_meal': Icons.set_meal,
    'icecream': Icons.icecream,
    'bakery_dining': Icons.bakery_dining,
    'grain': Icons.grain,
    'local_drink': Icons.local_drink,
    'cake': Icons.cake,
    'cleaning_services': Icons.cleaning_services,
  };

  static const List<Color> _palette = [
    Color(0xFFFF9800),
    Color(0xFF4CAF50),
    Color(0xFFE53935),
    Color(0xFF42A5F5),
    Color(0xFFB08968),
    Color(0xFFEC407A),
    Color(0xFF26A69A),
    Color(0xFF78909C),
  ];

  factory CategoryModel.fromJson(Map<String, dynamic> json, {int index = 0}) {
    return CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: _iconMap[json['icon']] ?? Icons.category,
      iconColor: _palette[index % _palette.length],
    );
  }
}
