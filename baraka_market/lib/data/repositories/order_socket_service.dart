import 'package:socket_io_client/socket_io_client.dart' as io;
import '../../core/network/api_endpoints.dart';

/// Buyurtma holati va kuryer joylashuvini real vaqtda kuzatish uchun WebSocket ulanishi.
/// Backend: OrdersGateway ('orders' namespace).
class OrderSocketService {
  io.Socket? _socket;

  void connect({
    required String userId,
    required void Function(String orderId, String status) onStatusUpdate,
    required void Function(String orderId, double lat, double lng) onCourierLocation,
  }) {
    _socket = io.io(
      ApiEndpoints.socketUrl,
      io.OptionBuilder().setTransports(['websocket']).disableAutoConnect().build(),
    );

    _socket!.connect();
    _socket!.onConnect((_) {
      _socket!.emit('joinOrderRoom', userId);
    });

    _socket!.on('orderStatusUpdated', (data) {
      onStatusUpdate(data['orderId'] as String, data['status'] as String);
    });

    _socket!.on('courierLocationUpdated', (data) {
      onCourierLocation(
        data['orderId'] as String,
        (data['latitude'] as num).toDouble(),
        (data['longitude'] as num).toDouble(),
      );
    });
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }
}
