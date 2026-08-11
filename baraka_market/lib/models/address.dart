/// Yetkazib berish manzili modeli (backend Address bilan mos).
class Address {
  final String id;
  final String title;
  final String cityId;
  final String cityName;
  final String? districtId;
  final String? districtName;
  final String addressLine;
  final String? entrance;
  final String? floor;
  final String? apartment;
  final double? latitude;
  final double? longitude;
  final bool isDefault;

  const Address({
    required this.id,
    required this.title,
    required this.cityId,
    required this.cityName,
    this.districtId,
    this.districtName,
    required this.addressLine,
    this.entrance,
    this.floor,
    this.apartment,
    this.latitude,
    this.longitude,
    this.isDefault = false,
  });

  String get fullAddress => '$cityName, ${districtName != null ? '$districtName, ' : ''}$addressLine';

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'] as String,
      title: json['title'] as String,
      cityId: json['cityId'] as String,
      cityName: json['city']?['name'] as String? ?? '',
      districtId: json['districtId'] as String?,
      districtName: json['district']?['name'] as String?,
      addressLine: json['addressLine'] as String,
      entrance: json['entrance'] as String?,
      floor: json['floor'] as String?,
      apartment: json['apartment'] as String?,
      latitude: json['latitude'] != null ? double.parse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.parse(json['longitude'].toString()) : null,
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }
}
