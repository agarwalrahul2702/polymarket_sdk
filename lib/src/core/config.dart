/// Polymarket SDK Configuration
class PolymarketConfig {
  /// CLOB API base URL
  final String host;

  /// Polygon chain ID (137 for mainnet)
  final int chainId;

  /// WebSocket URLs
  final String marketWebSocketUrl;
  final String userWebSocketUrl;

  /// Gamma API for market data
  final String gammaApiUrl;

  /// Data API for additional market info
  final String dataApiUrl;

  /// Enable debug logging
  final bool enableLogging;

  /// Request timeout in milliseconds
  final Duration requestTimeout;

  /// WebSocket reconnect configuration
  final int maxReconnectAttempts;
  final Duration reconnectDelay;

  /// Error handling configuration
  final bool throwOnError;

  PolymarketConfig({
    this.host = 'https://clob.polymarket.com',
    this.chainId = 137,
    this.marketWebSocketUrl = 'wss://ws-subscriptions-clob.polymarket.com/ws/market',
    this.userWebSocketUrl = 'wss://ws-subscriptions-clob.polymarket.com/ws/user',
    this.gammaApiUrl = 'https://gamma-api.polymarket.com',
    this.dataApiUrl = 'https://data-api.polymarket.com',
    this.enableLogging = false,
    this.requestTimeout = const Duration(seconds: 30),
    this.maxReconnectAttempts = 5,
    this.reconnectDelay = const Duration(seconds: 2),
    this.throwOnError = false,
  });

  /// Production configuration
  factory PolymarketConfig.production() => PolymarketConfig();

  /// Development configuration with logging
  factory PolymarketConfig.development() => PolymarketConfig(
        enableLogging: true,
        throwOnError: true,
      );

  /// Custom configuration
  PolymarketConfig copyWith({
    String? host,
    int? chainId,
    String? marketWebSocketUrl,
    String? userWebSocketUrl,
    String? gammaApiUrl,
    String? dataApiUrl,
    bool? enableLogging,
    Duration? requestTimeout,
    int? maxReconnectAttempts,
    Duration? reconnectDelay,
    bool? throwOnError,
  }) {
    return PolymarketConfig(
      host: host ?? this.host,
      chainId: chainId ?? this.chainId,
      marketWebSocketUrl: marketWebSocketUrl ?? this.marketWebSocketUrl,
      userWebSocketUrl: userWebSocketUrl ?? this.userWebSocketUrl,
      gammaApiUrl: gammaApiUrl ?? this.gammaApiUrl,
      dataApiUrl: dataApiUrl ?? this.dataApiUrl,
      enableLogging: enableLogging ?? this.enableLogging,
      requestTimeout: requestTimeout ?? this.requestTimeout,
      maxReconnectAttempts: maxReconnectAttempts ?? this.maxReconnectAttempts,
      reconnectDelay: reconnectDelay ?? this.reconnectDelay,
      throwOnError: throwOnError ?? this.throwOnError,
    );
  }
}

/// Polymarket network configuration
enum PolymarketNetwork {
  polygon(137),
  mumbai(80001); // Testnet

  final int chainId;
  const PolymarketNetwork(this.chainId);
}