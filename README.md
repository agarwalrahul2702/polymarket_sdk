# Polymarket Flutter SDK

A secure Flutter SDK for Polymarket V2 CLOB API with delegated signing. The SDK provides complete access to Polymarket's prediction markets while maintaining maximum security - private keys never leave your application.

## Features

- 🔐 **Secure Architecture** - Private keys never handled by SDK
- ✅ **V2 Only** - Clean, modern API without legacy support
- 📡 **Real-time Updates** - WebSocket support for live prices and positions
- 💰 **Complete Trading** - Full order lifecycle management
- 🎯 **Type Safe** - Fully typed Dart models
- 🆓 **100% Free** - All Polymarket APIs are free to use

## Installation

Add to your `pubspec.yaml`:

```yaml
dependencies:
  polymarket_sdk:
    git:
      url: https://github.com/0xPPL/polymarket-flutter-sdk.git
      ref: main
```

## Quick Start

### 1. Initialize the SDK

```dart
import 'package:polymarket_sdk/polymarket_sdk.dart';

final sdk = PolymarketSDK(
  config: PolymarketConfig.production(),
  signingInterface: YourSigningImplementation(),
);
```

### 2. Implement Signing Interface

The SDK never handles private keys. You must provide a signing interface:

```dart
class YourSigningImplementation extends SigningInterface {
  @override
  Future<String> signTypedData(TypedDataRequest request) async {
    // Show approval UI to user
    final approved = await showApprovalDialog(request.readableDescription);
    if (!approved) throw UserCancelledException();

    // Sign with your wallet solution
    return await yourWallet.signTypedData(request.toJson());
  }

  @override
  Future<String> getAddress() async {
    return yourWallet.address;
  }

  @override
  Future<String> signMessage(String message) async {
    return await yourWallet.signMessage(message);
  }
}
```

### 3. Fetch Markets (No Auth Required)

```dart
// Get active markets
final markets = await sdk.markets.getActiveMarkets();

// Search markets
final results = await sdk.markets.searchMarkets(query: 'election');

// Get orderbook
final orderbook = await sdk.markets.getOrderbook(tokenId);

// Get price
final price = await sdk.markets.getPrice(tokenId, OrderSide.buy);
```

### 4. Trading (Requires Auth)

```dart
// Authenticate first
await sdk.auth.authenticate();

// Create and sign an order
final order = await sdk.trading.createOrder(
  CreateOrderParams(
    tokenId: market.yesTokenId,
    side: OrderSide.buy,
    size: 100.0, // 100 USDC
    price: 0.65, // 65 cents
  ),
);

// Sign the order (calls your signing interface)
final signedOrder = await sdk.trading.signOrder(order);

// Submit to CLOB
final response = await sdk.trading.submitOrder(signedOrder);

// Or use combined method
final response = await sdk.trading.createAndSignOrder(params);
```

### 5. Real-time Updates

```dart
// Subscribe to price updates
sdk.realtime.subscribeToMarket(
  tokenId,
  (PriceUpdate update) {
    print('New price: ${update.price}');
  },
);

// Subscribe to user events
sdk.realtime.subscribeToUser(
  onOrderUpdate: (order) {
    print('Order ${order.orderId}: ${order.status}');
  },
  onPositionUpdate: (position) {
    print('Position updated: ${position.size}');
  },
);
```

## Architecture

```
Your App
    ↓
Signing Interface (You implement)
    ↓
Polymarket SDK (This package)
    ↓
Polymarket CLOB API
```

The SDK acts as a secure bridge between your app and Polymarket:
- **SDK prepares** all transaction data
- **Your app signs** with private keys
- **SDK submits** signed transactions

## API Reference

### PolymarketSDK

Main SDK class with service modules:

- `auth` - Authentication service
- `markets` - Market data service
- `trading` - Trading operations
- `positions` - Position management
- `realtime` - WebSocket subscriptions

### Services

#### AuthService
- `authenticate()` - Authenticate with API
- `deriveApiCredentials()` - Get API credentials

#### MarketService
- `getActiveMarkets()` - Fetch active markets
- `getMarketBySlug()` - Get market by slug
- `searchMarkets()` - Search markets
- `getOrderbook()` - Get order book
- `getPrice()` - Get current price
- `getMidpoint()` - Get mid price

#### TradingService
- `createOrder()` - Create order request
- `signOrder()` - Sign order
- `submitOrder()` - Submit signed order
- `cancelOrder()` - Cancel order
- `getOpenOrders()` - Get open orders

## Security

### Private Key Handling
- ❌ SDK never stores private keys
- ❌ SDK never receives private keys
- ✅ All signing via callbacks to your app
- ✅ You control the wallet implementation

### Best Practices
1. Always validate signing requests before approval
2. Show clear UI for transaction approval
3. Implement proper error handling
4. Use secure wallet solutions

## Configuration

```dart
final config = PolymarketConfig(
  host: 'https://clob.polymarket.com',
  chainId: 137, // Polygon
  enableLogging: true,
  throwOnError: true,
  requestTimeout: Duration(seconds: 30),
);
```

## Error Handling

```dart
try {
  final order = await sdk.trading.createAndSignOrder(params);
} on UserCancelledException {
  // User rejected signing
} on SigningException catch (e) {
  // Signing failed
} on PolymarketException catch (e) {
  // API error
}
```

## Examples

See the [example](example/) directory for a complete demo application.

## Requirements

- Flutter >=3.0.0
- Dart >=3.0.0

## Dependencies

- `dio` - HTTP client
- `web_socket_channel` - WebSocket support
- `crypto` - Cryptographic utilities
- `json_annotation` - JSON serialization

## License

MIT

## Support

For issues and questions, please open an issue on [GitHub](https://github.com/0xPPL/polymarket-flutter-sdk).

---

Built with ❤️ by 0xPPL
