/// Order side for price queries
enum OrderSide {
  buy,
  sell;

  String get apiValue => name.toUpperCase();
}

/// Price history data
class PriceHistory {
  final List<PricePoint> history;
  final String interval;

  PriceHistory({
    required this.history,
    required this.interval,
  });

  factory PriceHistory.fromJson(Map<String, dynamic> json) {
    final historyData = json['history'] as List? ?? [];
    final history = historyData
        .map((e) => PricePoint.fromJson(e as Map<String, dynamic>))
        .toList();

    return PriceHistory(
      history: history,
      interval: json['interval'] ?? 'max',
    );
  }
}

/// Single price point in history
class PricePoint {
  final DateTime timestamp;
  final double price;
  final double? volume;

  PricePoint({
    required this.timestamp,
    required this.price,
    this.volume,
  });

  factory PricePoint.fromJson(Map<String, dynamic> json) {
    return PricePoint(
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        (json['t'] ?? json['timestamp'] ?? 0) * 1000,
      ),
      price: double.tryParse(json['p']?.toString() ?? json['price']?.toString() ?? '') ?? 0,
      volume: double.tryParse(json['v']?.toString() ?? json['volume']?.toString() ?? ''),
    );
  }
}