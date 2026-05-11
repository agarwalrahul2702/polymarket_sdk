import 'dart:convert';
import 'dart:math';
import 'package:dio/dio.dart';

import '../core/config.dart';
import '../core/signing_interface.dart';
import '../auth/auth_service.dart';
import '../models/order.dart';
import '../utils/eip712_builder.dart';
import '../utils/constants.dart';

/// Service for trading operations
class TradingService {
  final Dio dio;
  final PolymarketConfig config;
  final SigningInterface signingInterface;
  final AuthService authService;

  final Random _random = Random.secure();

  TradingService({
    required this.dio,
    required this.config,
    required this.signingInterface,
    required this.authService,
  });

  /// Create an order (prepares for signing)
  Future<OrderRequest> createOrder(CreateOrderParams params) async {
    // Ensure authenticated
    if (!authService.isAuthenticated) {
      await authService.authenticate();
    }

    // Generate salt for order uniqueness
    final salt = _generateSalt();

    // Create order request
    final order = OrderRequest(
      tokenId: params.tokenId,
      price: params.price,
      size: params.size,
      side: params.side.apiValue,
      orderType: params.orderType.apiValue,
      expiration: params.expiration != null
          ? params.expiration!.millisecondsSinceEpoch ~/ 1000
          : 0,
      salt: salt,
      nonce: 0, // Exchange nonce, typically 0
      feeRateBps: 0, // No fee for V2
      negRisk: false, // Standard markets
      timestamp: DateTime.now().millisecondsSinceEpoch,
      metadata: PolymarketConstants.zeroBytes32,
      builder: PolymarketConstants.builderCode,
    );

    return order;
  }

  /// Sign an order
  Future<SignedOrder> signOrder(OrderRequest order) async {
    final walletAddress = await signingInterface.getAddress();

    // Build EIP-712 typed data
    final typedData = EIP712Builder.buildOrderTypedData(
      order: order,
      owner: walletAddress,
      chainId: config.chainId,
    );

    // Request signing from app
    final signature = await signingInterface.signTypedData(
      TypedDataRequest(
        domain: typedData['domain'],
        types: typedData['types'],
        message: typedData['message'],
        primaryType: 'Order',
        description: 'Sign ${order.side} order: ${order.size} USDC at ${order.price}',
      ),
    );

    return SignedOrder(
      order: order,
      signature: signature,
      maker: walletAddress,
      signer: walletAddress,
    );
  }

  /// Create and sign order in one call
  Future<SignedOrder> createAndSignOrder(CreateOrderParams params) async {
    final order = await createOrder(params);
    return await signOrder(order);
  }

  /// Submit a signed order to CLOB
  Future<OrderResponse> submitOrder(SignedOrder signedOrder) async {
    // Build L2 auth headers
    const path = '/order';
    final payload = signedOrder.toApiPayload();
    final body = jsonEncode(payload);

    final headers = authService.buildL2AuthHeaders(
      method: 'POST',
      path: path,
      body: body,
    );

    try {
      final response = await dio.post(
        path,
        data: body,
        options: Options(headers: headers),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return OrderResponse.fromJson(response.data);
      }

      throw Exception('Failed to submit order: ${response.statusCode}');
    } catch (e) {
      if (config.throwOnError) rethrow;
      throw Exception('Order submission failed: $e');
    }
  }

  /// Cancel an order
  Future<void> cancelOrder(String orderId) async {
    final path = '/order/$orderId';

    final headers = authService.buildL2AuthHeaders(
      method: 'DELETE',
      path: path,
    );

    try {
      final response = await dio.delete(
        path,
        options: Options(headers: headers),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to cancel order: ${response.statusCode}');
      }
    } catch (e) {
      if (config.throwOnError) rethrow;
      throw Exception('Order cancellation failed: $e');
    }
  }

  /// Cancel all orders
  Future<void> cancelAllOrders() async {
    const path = '/cancel-all';

    final headers = authService.buildL2AuthHeaders(
      method: 'POST',
      path: path,
    );

    try {
      final response = await dio.post(
        path,
        options: Options(headers: headers),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to cancel all orders: ${response.statusCode}');
      }
    } catch (e) {
      if (config.throwOnError) rethrow;
      throw Exception('Cancel all orders failed: $e');
    }
  }

  /// Get open orders
  Future<List<OpenOrder>> getOpenOrders({
    String? market,
    String? assetId,
  }) async {
    const path = '/data/orders';

    final headers = authService.buildL2AuthHeaders(
      method: 'GET',
      path: path,
    );

    try {
      final response = await dio.get(
        path,
        queryParameters: {
          if (market != null) 'market': market,
          if (assetId != null) 'asset_id': assetId,
        },
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List? ?? [];
        return data.map((json) => OpenOrder.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      if (config.throwOnError) rethrow;
      return [];
    }
  }

  /// Generate a random salt for order uniqueness
  int _generateSalt() {
    // Generate a large random number within safe integer range
    return _random.nextInt(2147483646) + 1;
  }

  /// Check if user needs to approve tokens
  Future<bool> checkApproval({
    required String spender,
    required double amount,
  }) async {
    // This would check on-chain allowance
    // For now, return true to indicate approval needed
    return true;
  }

  /// Prepare approval transaction
  Future<ApprovalRequest> prepareApproval({
    required String spender,
  }) async {
    return ApprovalRequest(
      title: 'Token Approval',
      description: 'Approve Polymarket to spend your USDC',
      details: {
        'spender': spender,
        'token': 'USDC',
        'amount': 'Unlimited',
      },
      type: ApprovalType.approval,
    );
  }
}