import 'package:equatable/equatable.dart';

/// Order side
enum OrderSide {
  buy,
  sell;

  String get apiValue => name.toUpperCase();
}

/// Order type
enum OrderType {
  gtc, // Good Till Cancelled
  fok, // Fill Or Kill
  ioc, // Immediate Or Cancel
  gtd; // Good Till Date

  String get apiValue => name.toUpperCase();
}

/// Parameters for creating an order
class CreateOrderParams {
  final String tokenId;
  final OrderSide side;
  final double size; // USDC amount for buy, shares for sell
  final double price; // Price per share (0.00 to 1.00)
  final OrderType orderType;
  final DateTime? expiration;

  CreateOrderParams({
    required this.tokenId,
    required this.side,
    required this.size,
    required this.price,
    this.orderType = OrderType.gtc,
    this.expiration,
  }) {
    assert(price >= 0 && price <= 1, 'Price must be between 0 and 1');
    assert(size > 0, 'Size must be positive');
  }

  Map<String, dynamic> toJson() => {
        'token_id': tokenId,
        'side': side.apiValue,
        'size': size.toString(),
        'price': price.toString(),
        'order_type': orderType.apiValue,
        if (expiration != null) 'expiration': expiration!.millisecondsSinceEpoch ~/ 1000,
      };
}

/// Order request to be signed
class OrderRequest extends Equatable {
  final String tokenId;
  final double price;
  final double size;
  final String side;
  final String orderType;
  final int expiration;
  final int salt;
  final int nonce;
  final int feeRateBps;
  final bool negRisk;
  final int timestamp;
  final String metadata;
  final String builder;

  const OrderRequest({
    required this.tokenId,
    required this.price,
    required this.size,
    required this.side,
    required this.orderType,
    required this.expiration,
    required this.salt,
    required this.nonce,
    required this.feeRateBps,
    required this.negRisk,
    required this.timestamp,
    required this.metadata,
    required this.builder,
  });

  factory OrderRequest.fromJson(Map<String, dynamic> json) {
    return OrderRequest(
      tokenId: json['tokenId'] ?? '',
      price: double.tryParse(json['price']?.toString() ?? '') ?? 0,
      size: double.tryParse(json['size']?.toString() ?? '') ?? 0,
      side: json['side'] ?? 'BUY',
      orderType: json['orderType'] ?? 'GTC',
      expiration: json['expiration'] ?? 0,
      salt: json['salt'] ?? 0,
      nonce: json['nonce'] ?? 0,
      feeRateBps: json['feeRateBps'] ?? 0,
      negRisk: json['negRisk'] ?? false,
      timestamp: json['timestamp'] ?? DateTime.now().millisecondsSinceEpoch,
      metadata: json['metadata'] ?? '0x0000000000000000000000000000000000000000000000000000000000000000',
      builder: json['builder'] ?? '0x0000000000000000000000000000000000000000000000000000000000000000',
    );
  }

  Map<String, dynamic> toJson() => {
        'tokenId': tokenId,
        'price': price,
        'size': size,
        'side': side,
        'orderType': orderType,
        'expiration': expiration,
        'salt': salt,
        'nonce': nonce,
        'feeRateBps': feeRateBps,
        'negRisk': negRisk,
        'timestamp': timestamp,
        'metadata': metadata,
        'builder': builder,
      };

  @override
  List<Object> get props => [
        tokenId,
        price,
        size,
        side,
        orderType,
        salt,
        timestamp,
      ];
}

/// Signed order ready for submission
class SignedOrder {
  final OrderRequest order;
  final String signature;
  final String maker;
  final String signer;

  SignedOrder({
    required this.order,
    required this.signature,
    required this.maker,
    required this.signer,
  });

  Map<String, dynamic> toApiPayload() => {
        'order': {
          ...order.toJson(),
          'maker': maker,
          'signer': signer,
          'signature': signature,
        },
        'orderType': order.orderType,
      };
}

/// Order response from API
class OrderResponse extends Equatable {
  final String id;
  final String status;
  final String? errorCode;
  final String? errorMessage;
  final DateTime createdAt;
  final Map<String, dynamic>? metadata;

  const OrderResponse({
    required this.id,
    required this.status,
    this.errorCode,
    this.errorMessage,
    required this.createdAt,
    this.metadata,
  });

  bool get isSuccess => status == 'LIVE' || status == 'MATCHED';
  bool get isError => errorCode != null;

  factory OrderResponse.fromJson(Map<String, dynamic> json) {
    return OrderResponse(
      id: json['id'] ?? '',
      status: json['status'] ?? '',
      errorCode: json['errorCode'] ?? json['error_code'],
      errorMessage: json['errorMessage'] ?? json['error_message'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      metadata: json['metadata'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'status': status,
        'errorCode': errorCode,
        'errorMessage': errorMessage,
        'createdAt': createdAt.toIso8601String(),
        'metadata': metadata,
      };

  @override
  List<Object?> get props => [id, status, errorCode];
}

/// Open order
class OpenOrder extends Equatable {
  final String id;
  final String assetId;
  final String side;
  final double price;
  final double size;
  final double originalSize;
  final double sizeMatched;
  final String status;
  final DateTime createdAt;

  const OpenOrder({
    required this.id,
    required this.assetId,
    required this.side,
    required this.price,
    required this.size,
    required this.originalSize,
    required this.sizeMatched,
    required this.status,
    required this.createdAt,
  });

  double get percentFilled => originalSize > 0 ? (sizeMatched / originalSize) * 100 : 0;
  bool get isPartiallyFilled => sizeMatched > 0 && sizeMatched < originalSize;
  bool get isFullyFilled => sizeMatched >= originalSize;

  factory OpenOrder.fromJson(Map<String, dynamic> json) {
    return OpenOrder(
      id: json['id'] ?? '',
      assetId: json['asset_id'] ?? json['assetId'] ?? '',
      side: json['side'] ?? '',
      price: double.tryParse(json['price']?.toString() ?? '') ?? 0,
      size: double.tryParse(json['size']?.toString() ?? '') ?? 0,
      originalSize: double.tryParse(json['original_size']?.toString() ?? json['originalSize']?.toString() ?? '') ?? 0,
      sizeMatched: double.tryParse(json['size_matched']?.toString() ?? json['sizeMatched']?.toString() ?? '') ?? 0,
      status: json['status'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : json['createdAt'] != null
              ? DateTime.parse(json['createdAt'])
              : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'assetId': assetId,
        'side': side,
        'price': price,
        'size': size,
        'originalSize': originalSize,
        'sizeMatched': sizeMatched,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
      };

  @override
  List<Object> get props => [id, assetId, side, price, size, status];
}