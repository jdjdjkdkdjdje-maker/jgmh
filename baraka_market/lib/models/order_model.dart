enum OrderStatus { pending, accepted, preparing, onTheWay, delivered, cancelled, returned }

OrderStatus orderStatusFromString(String value) {
  switch (value) {
    case 'PENDING':
      return OrderStatus.pending;
    case 'ACCEPTED':
      return OrderStatus.accepted;
    case 'PREPARING':
      return OrderStatus.preparing;
    case 'ON_THE_WAY':
      return OrderStatus.onTheWay;
    case 'DELIVERED':
      return OrderStatus.delivered;
    case 'CANCELLED':
      return OrderStatus.cancelled;
    case 'RETURNED':
      return OrderStatus.returned;
    default:
      return OrderStatus.pending;
  }
}

class OrderStatusStep {
  final String title;
  final String time;
  final bool isDone;
  final String? subtitle;

  const OrderStatusStep({
    required this.title,
    required this.time,
    required this.isDone,
    this.subtitle,
  });
}

class OrderModel {
  final String id;
  final String orderNumber;
  final OrderStatus status;
  final String? address;
  final double total;
  final String? courierName;
  final double? courierRating;
  final List<Map<String, dynamic>> statusHistory;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.status,
    this.address,
    required this.total,
    this.courierName,
    this.courierRating,
    this.statusHistory = const [],
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      orderNumber: json['orderNumber'] as String,
      status: orderStatusFromString(json['status'] as String),
      address: json['address']?['addressLine'] as String?,
      total: double.parse(json['total'].toString()),
      courierName: json['courier']?['fullName'] as String?,
      courierRating: json['courier']?['rating'] != null
          ? double.parse(json['courier']['rating'].toString())
          : null,
      statusHistory: (json['statusHistory'] as List?)?.cast<Map<String, dynamic>>() ?? [],
    );
  }
}
