import 'package:dio/dio.dart';

import '../core/config.dart';
import '../models/market.dart';
import '../models/orderbook.dart';
import '../models/price.dart';

/// Service for fetching market data (no authentication required)
class MarketService {
  final Dio dio;
  final PolymarketConfig config;

  late final Dio _gammaDio;
  late final Dio _dataDio;

  MarketService({
    required this.dio,
    required this.config,
  }) {
    _gammaDio = Dio(BaseOptions(baseUrl: config.gammaApiUrl));
    _dataDio = Dio(BaseOptions(baseUrl: config.dataApiUrl));
  }

  /// Get active markets
  Future<List<Market>> getActiveMarkets({
    int limit = 50,
    int offset = 0,
    String? tag,
  }) async {
    try {
      final response = await _gammaDio.get('/markets', queryParameters: {
        'limit': limit,
        'offset': offset,
        if (tag != null) 'tag': tag,
        'active': true,
      });

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data ?? [];
        return data.map((json) => Market.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      if (config.throwOnError) rethrow;
      return [];
    }
  }

  /// Get market by condition ID
  Future<Market?> getMarketByConditionId(String conditionId) async {
    try {
      final response = await _gammaDio.get('/markets', queryParameters: {
        'condition_id': conditionId,
      });

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> data = response.data;
        if (data.isNotEmpty) {
          return Market.fromJson(data.first);
        }
      }
      return null;
    } catch (e) {
      if (config.throwOnError) rethrow;
      return null;
    }
  }

  /// Get market by slug
  Future<Market?> getMarketBySlug(String slug) async {
    try {
      final response = await _gammaDio.get('/events/slug/$slug');

      if (response.statusCode == 200 && response.data != null) {
        return Market.fromJson(response.data);
      }
      return null;
    } catch (e) {
      if (config.throwOnError) rethrow;
      return null;
    }
  }

  /// Search markets
  Future<List<Market>> searchMarkets({
    required String query,
    int limit = 20,
  }) async {
    try {
      final response = await _gammaDio.get('/public-search', queryParameters: {
        'q': query,
        'limit_per_type': limit,
        'type': 'events',
        'events_status': 'active',
      });

      if (response.statusCode == 200) {
        final eventsJson = response.data['events'] as List<dynamic>?;
        if (eventsJson != null) {
          return eventsJson.map((e) => Market.fromJson(e)).toList();
        }
      }
      return [];
    } catch (e) {
      if (config.throwOnError) rethrow;
      return [];
    }
  }

  /// Get orderbook for a token
  Future<OrderBook?> getOrderbook(String tokenId) async {
    try {
      final response = await dio.get('/book', queryParameters: {
        'token_id': tokenId,
      });

      if (response.statusCode == 200 && response.data != null) {
        return OrderBook.fromJson(response.data);
      }
      return null;
    } catch (e) {
      if (config.throwOnError) rethrow;
      return null;
    }
  }

  /// Get price for a token
  Future<double?> getPrice(String tokenId, OrderSide side) async {
    try {
      final response = await dio.get('/price', queryParameters: {
        'token_id': tokenId,
        'side': side.name.toUpperCase(),
      });

      if (response.statusCode == 200 && response.data != null) {
        return double.tryParse(response.data['price']?.toString() ?? '');
      }
      return null;
    } catch (e) {
      if (config.throwOnError) rethrow;
      return null;
    }
  }

  /// Get midpoint price for a token
  Future<double?> getMidpoint(String tokenId) async {
    try {
      final response = await dio.get('/midpoint', queryParameters: {
        'token_id': tokenId,
      });

      if (response.statusCode == 200 && response.data != null) {
        return double.tryParse(response.data['midpoint']?.toString() ?? '');
      }
      return null;
    } catch (e) {
      if (config.throwOnError) rethrow;
      return null;
    }
  }

  /// Get price history
  Future<PriceHistory?> getPriceHistory({
    required String tokenId,
    String interval = 'max',
    int? startTs,
    int? endTs,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'market': tokenId,
        'interval': interval,
      };

      if (startTs != null) queryParams['startTs'] = startTs;
      if (endTs != null) queryParams['endTs'] = endTs;

      final response = await _dataDio.get('/prices-history', queryParameters: queryParams);

      if (response.statusCode == 200 && response.data != null) {
        return PriceHistory.fromJson(response.data);
      }
      return null;
    } catch (e) {
      if (config.throwOnError) rethrow;
      return null;
    }
  }
}