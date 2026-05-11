import 'package:flutter_test/flutter_test.dart';
import 'package:polymarket_sdk/polymarket_sdk.dart';

void main() {
  group('PolymarketSDK', () {
    test('can be instantiated', () {
      final sdk = PolymarketSDK(
        config: PolymarketConfig.development(),
        signingInterface: MockSigningInterface(),
      );

      expect(sdk, isNotNull);
      expect(sdk.config, isNotNull);
      expect(sdk.signingInterface, isNotNull);
    });

    test('config has correct defaults', () {
      final config = PolymarketConfig();

      expect(config.host, 'https://clob.polymarket.com');
      expect(config.chainId, 137);
      expect(config.enableLogging, false);
      expect(config.throwOnError, false);
    });

    test('development config enables logging', () {
      final config = PolymarketConfig.development();

      expect(config.enableLogging, true);
      expect(config.throwOnError, true);
    });
  });
}

class MockSigningInterface extends SigningInterface {
  @override
  Future<String> getAddress() async {
    return '0x0000000000000000000000000000000000000000';
  }

  @override
  Future<String> signMessage(String message) async {
    return '0xmock_signature';
  }

  @override
  Future<String> signTypedData(TypedDataRequest request) async {
    return '0xmock_typed_signature';
  }
}
