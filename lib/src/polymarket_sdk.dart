import 'package:dio/dio.dart';

import 'core/config.dart';
import 'core/signing_interface.dart';
import 'auth/auth_service.dart';
import 'markets/market_service.dart';
import 'trading/trading_service.dart';
import 'positions/position_service.dart';
import 'realtime/realtime_service.dart';

/// Main Polymarket SDK client
///
/// Provides secure access to Polymarket V2 CLOB API with delegated signing.
/// The SDK never handles private keys - all signing operations are delegated
/// to the host application through the [SigningInterface].
class PolymarketSDK {
  final PolymarketConfig config;
  final SigningInterface signingInterface;

  late final Dio _dio;
  late final AuthService auth;
  late final MarketService markets;
  late final TradingService trading;
  late final PositionService positions;
  late final RealtimeService realtime;

  /// Create a new Polymarket SDK instance
  ///
  /// Example:
  /// ```dart
  /// final sdk = PolymarketSDK(
  ///   config: PolymarketConfig.production(),
  ///   signingInterface: MySigningImplementation(),
  /// );
  /// ```
  PolymarketSDK({
    required this.config,
    required this.signingInterface,
  }) {
    _initializeServices();
  }

  void _initializeServices() {
    // Initialize HTTP client
    _dio = Dio(BaseOptions(
      baseUrl: config.host,
      connectTimeout: config.requestTimeout,
      receiveTimeout: config.requestTimeout,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ));

    if (config.enableLogging) {
      _dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
      ));
    }

    // Initialize services
    auth = AuthService(
      dio: _dio,
      config: config,
      signingInterface: signingInterface,
    );

    markets = MarketService(
      dio: _dio,
      config: config,
    );

    trading = TradingService(
      dio: _dio,
      config: config,
      signingInterface: signingInterface,
      authService: auth,
    );

    positions = PositionService(
      dio: _dio,
      config: config,
      authService: auth,
    );

    realtime = RealtimeService(
      config: config,
      authService: auth,
    );
  }

  /// Initialize the SDK and authenticate
  Future<void> initialize() async {
    await auth.authenticate();
  }

  /// Clean up resources
  void dispose() {
    realtime.dispose();
    _dio.close();
  }

  /// Get current wallet address
  Future<String> getWalletAddress() async {
    return await signingInterface.getAddress();
  }

  /// Check if SDK is authenticated
  bool get isAuthenticated => auth.isAuthenticated;

  /// Get API credentials (if authenticated)
  ApiCredentials? get credentials => auth.credentials;
}