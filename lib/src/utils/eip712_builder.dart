import '../models/order.dart';
import 'constants.dart';

/// EIP-712 typed data builder for Polymarket orders
class EIP712Builder {
  /// Build EIP-712 typed data for order signing
  static Map<String, dynamic> buildOrderTypedData({
    required OrderRequest order,
    required String owner,
    required int chainId,
  }) {
    final domain = _buildDomain(chainId, order.negRisk);
    final types = _getOrderTypes();
    final message = _buildOrderMessage(order, owner);

    return {
      'domain': domain,
      'types': types,
      'message': message,
      'primaryType': 'Order',
    };
  }

  /// Build EIP-712 domain
  static Map<String, dynamic> _buildDomain(int chainId, bool negRisk) {
    return {
      'name': 'Polymarket CTF Exchange',
      'version': '2', // V2 only
      'chainId': chainId,
      'verifyingContract': negRisk
          ? PolymarketConstants.negRiskCtfExchangeV2
          : PolymarketConstants.ctfExchangeV2,
    };
  }

  /// Get order types for V2
  static Map<String, dynamic> _getOrderTypes() {
    return {
      'EIP712Domain': [
        {'name': 'name', 'type': 'string'},
        {'name': 'version', 'type': 'string'},
        {'name': 'chainId', 'type': 'uint256'},
        {'name': 'verifyingContract', 'type': 'address'},
      ],
      'Order': [
        {'name': 'salt', 'type': 'uint256'},
        {'name': 'maker', 'type': 'address'},
        {'name': 'signer', 'type': 'address'},
        {'name': 'tokenId', 'type': 'uint256'},
        {'name': 'makerAmount', 'type': 'uint256'},
        {'name': 'takerAmount', 'type': 'uint256'},
        {'name': 'side', 'type': 'uint8'},
        {'name': 'signatureType', 'type': 'uint8'},
        {'name': 'timestamp', 'type': 'uint256'},
        {'name': 'metadata', 'type': 'bytes32'},
        {'name': 'builder', 'type': 'bytes32'},
      ],
    };
  }

  /// Build order message for signing
  static Map<String, dynamic> _buildOrderMessage(OrderRequest order, String owner) {
    // Calculate maker and taker amounts based on side
    final isBuy = order.side == 'BUY';
    final makerAmount = isBuy
        ? _toWei(order.size, 6) // USDC amount (6 decimals)
        : _toWei(order.size * order.price, 6); // Shares * price

    final takerAmount = isBuy
        ? _toWei(order.size / order.price, 6) // Shares to receive
        : _toWei(order.size, 6); // USDC to receive

    return {
      'salt': order.salt,
      'maker': owner,
      'signer': owner,
      'tokenId': order.tokenId,
      'makerAmount': makerAmount.toString(),
      'takerAmount': takerAmount.toString(),
      'side': isBuy ? 0 : 1, // 0 for BUY, 1 for SELL
      'signatureType': 0, // EOA signature
      'timestamp': order.timestamp,
      'metadata': order.metadata,
      'builder': order.builder,
    };
  }

  /// Convert amount to wei (with decimals)
  static BigInt _toWei(double amount, int decimals) {
    final multiplier = BigInt.from(10).pow(decimals);
    return BigInt.from((amount * multiplier.toDouble()).floor());
  }

  /// Build approval typed data
  static Map<String, dynamic> buildApprovalTypedData({
    required String owner,
    required String spender,
    required BigInt value,
    required int nonce,
    required int deadline,
    required int chainId,
  }) {
    return {
      'domain': {
        'name': 'USD Coin',
        'version': '2',
        'chainId': chainId,
        'verifyingContract': PolymarketConstants.pUSD,
      },
      'types': {
        'EIP712Domain': [
          {'name': 'name', 'type': 'string'},
          {'name': 'version', 'type': 'string'},
          {'name': 'chainId', 'type': 'uint256'},
          {'name': 'verifyingContract', 'type': 'address'},
        ],
        'Permit': [
          {'name': 'owner', 'type': 'address'},
          {'name': 'spender', 'type': 'address'},
          {'name': 'value', 'type': 'uint256'},
          {'name': 'nonce', 'type': 'uint256'},
          {'name': 'deadline', 'type': 'uint256'},
        ],
      },
      'message': {
        'owner': owner,
        'spender': spender,
        'value': value.toString(),
        'nonce': nonce,
        'deadline': deadline,
      },
      'primaryType': 'Permit',
    };
  }
}