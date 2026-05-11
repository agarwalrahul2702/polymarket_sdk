/// Signing interface for secure transaction signing
/// The SDK never handles private keys - all signing is delegated to the host app
abstract class SigningInterface {
  /// Sign EIP-712 typed data for orders and approvals
  /// The app should show approval UI before signing
  Future<String> signTypedData(TypedDataRequest request);

  /// Get the current wallet address
  Future<String> getAddress();

  /// Sign a plain message (used for authentication)
  Future<String> signMessage(String message);

  /// Check if user has approved the operation (optional)
  Future<bool> requestApproval(ApprovalRequest request) async => true;
}

/// Request for EIP-712 typed data signing
class TypedDataRequest {
  final Map<String, dynamic> domain;
  final Map<String, dynamic> types;
  final Map<String, dynamic> message;
  final String primaryType;
  final String? description;

  TypedDataRequest({
    required this.domain,
    required this.types,
    required this.message,
    required this.primaryType,
    this.description,
  });

  /// Get a human-readable description for approval UI
  String get readableDescription {
    if (description != null) return description!;

    if (primaryType == 'Order') {
      final size = message['makerAmount'] ?? message['size'] ?? '0';
      final price = message['price'] ?? '0';
      final side = message['side'] ?? 'BUY';
      return 'Sign $side order: $size USDC at $price';
    }

    if (primaryType == 'Permit') {
      final spender = message['spender'] ?? 'unknown';
      final value = message['value'] ?? 'unlimited';
      return 'Approve $spender to spend $value';
    }

    return 'Sign $primaryType transaction';
  }

  Map<String, dynamic> toJson() => {
        'domain': domain,
        'types': types,
        'message': message,
        'primaryType': primaryType,
      };
}

/// Request for user approval
class ApprovalRequest {
  final String title;
  final String description;
  final Map<String, dynamic> details;
  final ApprovalType type;

  ApprovalRequest({
    required this.title,
    required this.description,
    required this.details,
    required this.type,
  });
}

enum ApprovalType {
  order,
  approval,
  redemption,
  cancellation,
}

/// Exception thrown when user cancels the operation
class UserCancelledException implements Exception {
  final String message;
  UserCancelledException([this.message = 'User cancelled the operation']);

  @override
  String toString() => message;
}

/// Exception thrown when signing fails
class SigningException implements Exception {
  final String message;
  final dynamic error;

  SigningException(this.message, [this.error]);

  @override
  String toString() => 'SigningException: $message${error != null ? ' ($error)' : ''}';
}