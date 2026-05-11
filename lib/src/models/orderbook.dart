/// Order book for a market
class OrderBook {
  final String assetId;
  final List<OrderBookLevel> bids;
  final List<OrderBookLevel> asks;
  final DateTime timestamp;

  OrderBook({
    required this.assetId,
    required this.bids,
    required this.asks,
    required this.timestamp,
  });

  /// Best bid price
  double? get bestBid => bids.isNotEmpty ? bids.first.price : null;

  /// Best ask price
  double? get bestAsk => asks.isNotEmpty ? asks.first.price : null;

  /// Bid-ask spread
  double? get spread {
    if (bestBid != null && bestAsk != null) {
      return bestAsk! - bestBid!;
    }
    return null;
  }

  /// Mid price
  double? get midPrice {
    if (bestBid != null && bestAsk != null) {
      return (bestBid! + bestAsk!) / 2;
    }
    return null;
  }

  factory OrderBook.fromJson(Map<String, dynamic> json) {
    final bids = (json['bids'] as List?)
            ?.map((e) => OrderBookLevel.fromJson(e))
            .toList() ??
        [];
    final asks = (json['asks'] as List?)
            ?.map((e) => OrderBookLevel.fromJson(e))
            .toList() ??
        [];

    return OrderBook(
      assetId: json['asset_id'] ?? '',
      bids: bids,
      asks: asks,
      timestamp: DateTime.now(),
    );
  }
}

/// Single level in the order book
class OrderBookLevel {
  final double price;
  final double size;

  OrderBookLevel({
    required this.price,
    required this.size,
  });

  factory OrderBookLevel.fromJson(Map<String, dynamic> json) {
    return OrderBookLevel(
      price: double.tryParse(json['price']?.toString() ?? '') ?? 0,
      size: double.tryParse(json['size']?.toString() ?? '') ?? 0,
    );
  }
}