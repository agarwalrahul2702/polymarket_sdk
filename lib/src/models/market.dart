import 'package:equatable/equatable.dart';

/// Represents a Polymarket prediction market
class Market extends Equatable {
  final String id;
  final String question;
  final String conditionId;
  final String slug;
  final String? description;
  final String? icon;
  final List<String> outcomes;
  final List<String> outcomeTokens;
  final List<String> clobTokenIds;
  final double? volume;
  final double? liquidity;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool active;
  final bool closed;
  final bool resolved;
  final String? resolution;
  final Map<String, dynamic>? metadata;

  const Market({
    required this.id,
    required this.question,
    required this.conditionId,
    required this.slug,
    this.description,
    this.icon,
    required this.outcomes,
    required this.outcomeTokens,
    required this.clobTokenIds,
    this.volume,
    this.liquidity,
    this.startDate,
    this.endDate,
    required this.active,
    required this.closed,
    required this.resolved,
    this.resolution,
    this.metadata,
  });

  /// Get YES token ID (first in clobTokenIds)
  String get yesTokenId => clobTokenIds.isNotEmpty ? clobTokenIds[0] : '';

  /// Get NO token ID (second in clobTokenIds)
  String get noTokenId => clobTokenIds.length > 1 ? clobTokenIds[1] : '';

  /// Check if market is binary (YES/NO)
  bool get isBinary => outcomes.length == 2;

  /// Check if market is open for trading
  bool get isOpen => active && !closed && !resolved;

  factory Market.fromJson(Map<String, dynamic> json) {
    return Market(
      id: json['id'] ?? '',
      question: json['question'] ?? '',
      conditionId: json['condition_id'] ?? json['conditionId'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'],
      icon: json['icon'],
      outcomes: List<String>.from(json['outcomes'] ?? []),
      outcomeTokens: List<String>.from(json['outcome_tokens'] ?? json['outcomeTokens'] ?? []),
      clobTokenIds: List<String>.from(json['clob_token_ids'] ?? json['clobTokenIds'] ?? []),
      volume: double.tryParse(json['volume']?.toString() ?? ''),
      liquidity: double.tryParse(json['liquidity']?.toString() ?? ''),
      startDate: json['start_date'] != null ? DateTime.parse(json['start_date']) : null,
      endDate: json['end_date'] != null ? DateTime.parse(json['end_date']) : null,
      active: json['active'] ?? false,
      closed: json['closed'] ?? false,
      resolved: json['resolved'] ?? false,
      resolution: json['resolution'],
      metadata: json['metadata'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'question': question,
        'conditionId': conditionId,
        'slug': slug,
        'description': description,
        'icon': icon,
        'outcomes': outcomes,
        'outcomeTokens': outcomeTokens,
        'clobTokenIds': clobTokenIds,
        'volume': volume,
        'liquidity': liquidity,
        'startDate': startDate?.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'active': active,
        'closed': closed,
        'resolved': resolved,
        'resolution': resolution,
        'metadata': metadata,
      };

  @override
  List<Object?> get props => [
        id,
        conditionId,
        slug,
        question,
        outcomes,
        outcomeTokens,
        clobTokenIds,
        active,
        closed,
        resolved,
      ];
}

/// Represents a market outcome
class MarketOutcome {
  final String id;
  final String name;
  final double price;
  final double volume;

  const MarketOutcome({
    required this.id,
    required this.name,
    required this.price,
    required this.volume,
  });
}

/// Market category
enum MarketCategory {
  politics,
  sports,
  crypto,
  popCulture,
  business,
  science,
  other,
}