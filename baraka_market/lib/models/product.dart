/// Mahsulot modeli - barcha kerakli maydonlar bilan.
class Product {
  final String id;
  final String name;
  final String categoryId;
  final String brand;
  final List<String> imageUrls;
  final String? videoUrl;
  final double price;
  final double? oldPrice;
  final int? discountPercent;
  final String description;
  final String composition;
  final String manufacturer;
  final double? weightKg;
  final double? volumeL;
  final int? caloriesPer100g;
  final String? expiryInfo;
  final String barcode;
  final double rating;
  final int reviewCount;
  final String unit; // kg, l, dona
  final bool isFavorite;

  const Product({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.brand,
    required this.imageUrls,
    this.videoUrl,
    required this.price,
    this.oldPrice,
    this.discountPercent,
    required this.description,
    required this.composition,
    required this.manufacturer,
    this.weightKg,
    this.volumeL,
    this.caloriesPer100g,
    this.expiryInfo,
    required this.barcode,
    this.rating = 0,
    this.reviewCount = 0,
    this.unit = 'kg',
    this.isFavorite = false,
  });

  Product copyWith({bool? isFavorite}) {
    return Product(
      id: id,
      name: name,
      categoryId: categoryId,
      brand: brand,
      imageUrls: imageUrls,
      videoUrl: videoUrl,
      price: price,
      oldPrice: oldPrice,
      discountPercent: discountPercent,
      description: description,
      composition: composition,
      manufacturer: manufacturer,
      weightKg: weightKg,
      volumeL: volumeL,
      caloriesPer100g: caloriesPer100g,
      expiryInfo: expiryInfo,
      barcode: barcode,
      rating: rating,
      reviewCount: reviewCount,
      unit: unit,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  /// Backend (NestJS) javobidan Product obyektini yaratadi.
  factory Product.fromJson(Map<String, dynamic> json) {
    final images = (json['images'] as List?)
            ?.map((img) => img['url'] as String)
            .toList() ??
        const <String>[];

    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      categoryId: json['categoryId'] as String? ?? json['category']?['id'] as String? ?? '',
      brand: json['brand']?['name'] as String? ?? '',
      imageUrls: images.isNotEmpty ? images : const ['placeholder'],
      videoUrl: (json['videos'] as List?)?.isNotEmpty == true
          ? json['videos'][0]['url'] as String
          : null,
      price: double.parse(json['price'].toString()),
      oldPrice: json['oldPrice'] != null ? double.parse(json['oldPrice'].toString()) : null,
      discountPercent: json['discountPercent'] as int?,
      description: json['description'] as String? ?? '',
      composition: json['composition'] as String? ?? '',
      manufacturer: json['manufacturer'] as String? ?? '',
      weightKg: json['weightKg'] != null ? double.parse(json['weightKg'].toString()) : null,
      volumeL: json['volumeL'] != null ? double.parse(json['volumeL'].toString()) : null,
      caloriesPer100g: json['caloriesPer100g'] as int?,
      expiryInfo: json['expiryInfo'] as String?,
      barcode: json['barcode'] as String? ?? '',
      rating: json['ratingAvg'] != null ? double.parse(json['ratingAvg'].toString()) : 0,
      reviewCount: json['reviewCount'] as int? ?? 0,
      unit: json['unit']?['shortName'] as String? ?? 'kg',
    );
  }
}
