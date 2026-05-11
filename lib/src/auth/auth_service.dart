import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

import '../core/config.dart';
import '../core/signing_interface.dart';

/// Authentication service for Polymarket API
///
/// Handles L1 (wallet) and L2 (HMAC) authentication
class AuthService {
  final Dio dio;
  final PolymarketConfig config;
  final SigningInterface signingInterface;

  ApiCredentials? _credentials;
  int _nonce = 0;

  AuthService({
    required this.dio,
    required this.config,
    required this.signingInterface,
  });

  bool get isAuthenticated => _credentials != null;
  ApiCredentials? get credentials => _credentials;

  /// Authenticate with Polymarket API
  Future<ApiCredentials> authenticate() async {
    if (_credentials != null) return _credentials!;

    // Derive API credentials using L1 authentication
    _credentials = await deriveApiCredentials();
    return _credentials!;
  }

  /// Derive API credentials using wallet signature
  Future<ApiCredentials> deriveApiCredentials() async {
    final walletAddress = await signingInterface.getAddress();
    final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final nonce = _nonce++;

    // Build L1 auth headers
    final headers = await _buildL1AuthHeaders(
      walletAddress: walletAddress,
      timestamp: timestamp,
      nonce: nonce,
    );

    try {
      final response = await dio.get(
        '/auth/derive-api-key',
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        final credentials = ApiCredentials.fromJson(response.data);
        _credentials = credentials;
        return credentials;
      }

      throw Exception('Failed to derive API credentials: ${response.statusCode}');
    } catch (e) {
      throw Exception('Authentication failed: $e');
    }
  }

  /// Build L1 authentication headers
  Future<Map<String, String>> _buildL1AuthHeaders({
    required String walletAddress,
    required int timestamp,
    required int nonce,
  }) async {
    // Build the message to sign
    final message = _buildAuthMessage(timestamp, nonce);

    // Sign the message
    final signature = await signingInterface.signMessage(message);

    return {
      'POLY-ADDRESS': walletAddress,
      'POLY-SIGNATURE': signature,
      'POLY-TIMESTAMP': timestamp.toString(),
      'POLY-NONCE': nonce.toString(),
    };
  }

  /// Build L2 authentication headers for API requests
  Map<String, String> buildL2AuthHeaders({
    required String method,
    required String path,
    String? body,
  }) {
    if (_credentials == null) {
      throw Exception('Not authenticated. Call authenticate() first.');
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final message = _buildL2Message(method, path, body ?? '', timestamp);
    final signature = _signWithHmac(message, _credentials!.secret);

    return {
      'POLY-API-KEY': _credentials!.apiKey,
      'POLY-SIGNATURE': signature,
      'POLY-TIMESTAMP': timestamp.toString(),
      'POLY-PASSPHRASE': _credentials!.passphrase,
    };
  }

  String _buildAuthMessage(int timestamp, int nonce) {
    return 'Sign this message to authenticate with Polymarket.\n\nTimestamp: $timestamp\nNonce: $nonce';
  }

  String _buildL2Message(String method, String path, String body, int timestamp) {
    return '$timestamp$method$path$body';
  }

  String _signWithHmac(String message, String secret) {
    final key = base64.decode(secret);
    final bytes = utf8.encode(message);
    final hmac = Hmac(sha256, key);
    final digest = hmac.convert(bytes);
    return base64.encode(digest.bytes);
  }

  /// Clear stored credentials
  void clearCredentials() {
    _credentials = null;
  }
}

/// API credentials for Polymarket
class ApiCredentials {
  final String apiKey;
  final String secret;
  final String passphrase;

  ApiCredentials({
    required this.apiKey,
    required this.secret,
    required this.passphrase,
  });

  factory ApiCredentials.fromJson(Map<String, dynamic> json) {
    return ApiCredentials(
      apiKey: json['apiKey'] ?? json['api_key'] ?? '',
      secret: json['secret'] ?? '',
      passphrase: json['passphrase'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'apiKey': apiKey,
        'secret': secret,
        'passphrase': passphrase,
      };

  bool get isValid => apiKey.isNotEmpty && secret.isNotEmpty && passphrase.isNotEmpty;
}