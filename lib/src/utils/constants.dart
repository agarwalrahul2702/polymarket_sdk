/// Constants for Polymarket SDK
class PolymarketConstants {
  // Network
  static const int polygonChainId = 137;
  static const int mumbaiChainId = 80001;

  // Contract addresses (Polygon mainnet)
  static const String ctfExchangeV2 = '0xE111180000d2663C0091e4f400237545B87B996B';
  static const String negRiskCtfExchangeV2 = '0xe2222d279d744050d28e00520010520000310F59';
  static const String negRiskAdapter = '0xd91E80cF2E7be2e162c6513ceD06f1dD0dA35296';
  static const String conditionalTokens = '0x4D97DCd97eC945f40cF65F87097ACe5EA0476045';

  // Collateral tokens
  static const String pUSD = '0xC011a7E12a19f7B1f670d46F03B03f3342E82DFB'; // V2 collateral
  static const String usdce = '0x2791Bca1f2de4661ED88A30C99A7a9449Aa84174'; // V1 (deprecated)

  // Zero bytes32 for metadata and builder fields
  static const String zeroBytes32 = '0x0000000000000000000000000000000000000000000000000000000000000000';

  // Builder code (0xPPL)
  static const String builderCode = '0x307850504c00000000000000000000000000000000000000000000000000000'; // "0xPPL"

  // API endpoints
  static const String clobApiV2 = 'https://clob.polymarket.com';
  static const String gammaApi = 'https://gamma-api.polymarket.com';
  static const String dataApi = 'https://data-api.polymarket.com';

  // WebSocket endpoints
  static const String marketWsUrl = 'wss://ws-subscriptions-clob.polymarket.com/ws/market';
  static const String userWsUrl = 'wss://ws-subscriptions-clob.polymarket.com/ws/user';

  // Order constraints
  static const double minOrderSize = 0.01; // Minimum order size in USDC
  static const double minPrice = 0.001; // Minimum price (0.1 cent)
  static const double maxPrice = 0.999; // Maximum price (99.9 cents)
  static const double defaultTickSize = 0.001; // Default price tick size

  // Timeouts
  static const Duration defaultTimeout = Duration(seconds: 30);
  static const Duration orderTimeout = Duration(seconds: 60);

  // WebSocket
  static const Duration wsPingInterval = Duration(seconds: 30);
  static const int wsMaxReconnectAttempts = 5;
  static const Duration wsReconnectDelay = Duration(seconds: 2);

  // Position thresholds
  static const double positionClearThreshold = 0.0001; // Positions smaller than this are considered zero
}