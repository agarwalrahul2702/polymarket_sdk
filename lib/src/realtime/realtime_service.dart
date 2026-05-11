import 'dart:async';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../core/config.dart';
import '../auth/auth_service.dart';

/// Service for real-time WebSocket updates
class RealtimeService {
  final PolymarketConfig config;
  final AuthService authService;

  WebSocketChannel? _marketChannel;
  WebSocketChannel? _userChannel;

  final _priceController = StreamController<PriceUpdate>.broadcast();
  final _orderController = StreamController<OrderUpdate>.broadcast();
  final _positionController = StreamController<PositionUpdate>.broadcast();

  RealtimeService({
    required this.config,
    required this.authService,
  });

  /// Subscribe to market prices
  void subscribeToMarket(String tokenId, Function(PriceUpdate) callback) {
    _connectMarketWebSocket();
    _priceController.stream.listen((update) {
      if (update.tokenId == tokenId) {
        callback(update);
      }
    });
  }

  /// Subscribe to user events
  void subscribeToUser({
    Function(OrderUpdate)? onOrderUpdate,
    Function(PositionUpdate)? onPositionUpdate,
  }) {
    _connectUserWebSocket();

    if (onOrderUpdate != null) {
      _orderController.stream.listen(onOrderUpdate);
    }

    if (onPositionUpdate != null) {
      _positionController.stream.listen(onPositionUpdate);
    }
  }

  void _connectMarketWebSocket() {
    // Connect to market WebSocket
  }

  void _connectUserWebSocket() {
    // Connect to user WebSocket with auth
  }

  void dispose() {
    _marketChannel?.sink.close();
    _userChannel?.sink.close();
    _priceController.close();
    _orderController.close();
    _positionController.close();
  }
}

/// Price update event
class PriceUpdate {
  final String tokenId;
  final double price;
  final DateTime timestamp;

  PriceUpdate({
    required this.tokenId,
    required this.price,
    required this.timestamp,
  });
}

/// Order update event
class OrderUpdate {
  final String orderId;
  final String status;
  final Map<String, dynamic> data;

  OrderUpdate({
    required this.orderId,
    required this.status,
    required this.data,
  });
}

/// Position update event
class PositionUpdate {
  final String tokenId;
  final double size;
  final Map<String, dynamic> data;

  PositionUpdate({
    required this.tokenId,
    required this.size,
    required this.data,
  });
}