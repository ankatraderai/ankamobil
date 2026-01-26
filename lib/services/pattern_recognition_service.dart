/// Pattern Recognition Service
///
/// Service for detecting technical patterns, support/resistance levels,
/// and generating trading signals
library;

import 'dart:developer' as developer;
import '../models/pattern_detection.dart';
import 'mcp_service.dart';

/// Service for pattern recognition and signal generation
class PatternRecognitionService {
  final MCPService _mcpService;

  PatternRecognitionService(this._mcpService);

  /// Detect technical patterns on a chart
  ///
  /// Calls the MCP tool `detect_patterns` to identify chart patterns
  /// like head and shoulders, double tops/bottoms, triangles, etc.
  ///
  /// Parameters:
  /// - [exchange]: Exchange name (e.g., 'kucoin', 'binance')
  /// - [pair]: Trading pair symbol (e.g., 'BTC-USDT')
  /// - [timeframe]: Chart timeframe (e.g., '1h', '4h', '1d')
  /// - [lookbackPeriods]: Number of periods to analyze (optional)
  ///
  /// Returns list of detected [PatternDetection]
  ///
  /// Example:
  /// ```dart
  /// final patterns = await patternService.detectPatterns(
  ///   exchange: 'kucoin',
  ///   pair: 'BTC-USDT',
  ///   timeframe: '4h',
  /// );
  /// for (var pattern in patterns) {
  ///   print('Found ${pattern.patternType} with ${pattern.confidence}% confidence');
  /// }
  /// ```
  Future<List<PatternDetection>> detectPatterns({
    required String exchange,
    required String pair,
    required String timeframe,
    int? lookbackPeriods,
  }) async {
    try {
      developer.log(
        'Detecting patterns for $pair on $exchange ($timeframe)',
        name: 'PatternRecognitionService',
      );

      final arguments = <String, dynamic>{
        'exchange': exchange,
        'pair': pair,
        'timeframe': timeframe,
      };

      if (lookbackPeriods != null) {
        arguments['lookback_periods'] = lookbackPeriods;
      }

      final result = await _mcpService.callTool(
        toolName: 'detect_patterns',
        arguments: arguments,
      );

      final patternsData = result['patterns'] as List? ?? [];
      final patterns = patternsData
          .map((p) => PatternDetection.fromJsonSafe(p as Map<String, dynamic>))
          .toList();

      developer.log(
        'Detected ${patterns.length} patterns',
        name: 'PatternRecognitionService',
      );

      return patterns;
    } catch (e) {
      developer.log(
        'Error detecting patterns: $e',
        name: 'PatternRecognitionService',
        error: e,
      );
      rethrow;
    }
  }

  /// Detect support and resistance levels
  ///
  /// Calls the MCP tool `detect_support_resistance` to identify key
  /// price levels where price tends to bounce or reverse.
  ///
  /// Parameters:
  /// - [exchange]: Exchange name
  /// - [pair]: Trading pair symbol
  /// - [timeframe]: Chart timeframe
  /// - [lookbackPeriods]: Number of periods to analyze (optional)
  /// - [minTouches]: Minimum touches to consider a level valid (optional)
  ///
  /// Returns list of [SupportResistanceLevel]
  ///
  /// Example:
  /// ```dart
  /// final levels = await patternService.detectLevels(
  ///   exchange: 'kucoin',
  ///   pair: 'BTC-USDT',
  ///   timeframe: '1d',
  ///   minTouches: 3,
  /// );
  /// for (var level in levels) {
  ///   print('${level.type.displayName} at ${level.price}');
  /// }
  /// ```
  Future<List<SupportResistanceLevel>> detectLevels({
    required String exchange,
    required String pair,
    required String timeframe,
    int? lookbackPeriods,
    int? minTouches,
  }) async {
    try {
      developer.log(
        'Detecting support/resistance levels for $pair on $exchange ($timeframe)',
        name: 'PatternRecognitionService',
      );

      final arguments = <String, dynamic>{
        'exchange': exchange,
        'pair': pair,
        'timeframe': timeframe,
      };

      if (lookbackPeriods != null) {
        arguments['lookback_periods'] = lookbackPeriods;
      }
      if (minTouches != null) {
        arguments['min_touches'] = minTouches;
      }

      final result = await _mcpService.callTool(
        toolName: 'detect_support_resistance',
        arguments: arguments,
      );

      final levelsData = result['levels'] as List? ?? [];
      final levels = levelsData
          .map(
              (l) => SupportResistanceLevel.fromJson(l as Map<String, dynamic>))
          .toList();

      developer.log(
        'Detected ${levels.length} support/resistance levels',
        name: 'PatternRecognitionService',
      );

      return levels;
    } catch (e) {
      developer.log(
        'Error detecting support/resistance levels: $e',
        name: 'PatternRecognitionService',
        error: e,
      );
      rethrow;
    }
  }

  /// Generate trading signals based on patterns and levels
  ///
  /// Calls the MCP tool `generate_signals` to create actionable
  /// trading signals from detected patterns and support/resistance levels.
  ///
  /// Parameters:
  /// - [exchange]: Exchange name
  /// - [pair]: Trading pair symbol
  /// - [timeframe]: Chart timeframe
  /// - [minConfidence]: Minimum confidence level (0.0-1.0, optional)
  /// - [includePatterns]: Include pattern-based signals (optional)
  /// - [includeLevels]: Include level-based signals (optional)
  ///
  /// Returns list of [TradingSignal]
  ///
  /// Example:
  /// ```dart
  /// final signals = await patternService.generateSignals(
  ///   exchange: 'kucoin',
  ///   pair: 'BTC-USDT',
  ///   timeframe: '4h',
  ///   minConfidence: 0.7,
  /// );
  /// for (var signal in signals) {
  ///   print('${signal.direction.displayName} signal at ${signal.entryPrice}');
  /// }
  /// ```
  Future<List<TradingSignal>> generateSignals({
    required String exchange,
    required String pair,
    required String timeframe,
    double? minConfidence,
    bool? includePatterns,
    bool? includeLevels,
  }) async {
    try {
      developer.log(
        'Generating trading signals for $pair on $exchange ($timeframe)',
        name: 'PatternRecognitionService',
      );

      final arguments = <String, dynamic>{
        'exchange': exchange,
        'pair': pair,
        'timeframe': timeframe,
      };

      if (minConfidence != null) {
        arguments['min_confidence'] = minConfidence;
      }
      if (includePatterns != null) {
        arguments['include_patterns'] = includePatterns;
      }
      if (includeLevels != null) {
        arguments['include_levels'] = includeLevels;
      }

      final result = await _mcpService.callTool(
        toolName: 'generate_signals',
        arguments: arguments,
      );

      final signalsData = result['signals'] as List? ?? [];
      final signals = signalsData
          .map((s) => TradingSignal.fromJson(s as Map<String, dynamic>))
          .toList();

      developer.log(
        'Generated ${signals.length} trading signals',
        name: 'PatternRecognitionService',
      );

      return signals;
    } catch (e) {
      developer.log(
        'Error generating trading signals: $e',
        name: 'PatternRecognitionService',
        error: e,
      );
      rethrow;
    }
  }

  /// Get pattern details by ID
  ///
  /// Retrieves detailed information about a specific pattern.
  ///
  /// Parameters:
  /// - [patternId]: Unique pattern identifier
  ///
  /// Returns [PatternDetection] with full details
  Future<PatternDetection> getPatternDetails({
    required String patternId,
  }) async {
    try {
      developer.log(
        'Getting pattern details: $patternId',
        name: 'PatternRecognitionService',
      );

      final result = await _mcpService.callTool(
        toolName: 'get_pattern_details',
        arguments: {
          'pattern_id': patternId,
        },
      );

      final pattern = PatternDetection.fromJsonSafe(
        result['pattern'] as Map<String, dynamic>,
      );

      developer.log(
        'Pattern details retrieved: ${pattern.patternType}',
        name: 'PatternRecognitionService',
      );

      return pattern;
    } catch (e) {
      developer.log(
        'Error getting pattern details: $e',
        name: 'PatternRecognitionService',
        error: e,
      );
      rethrow;
    }
  }

  /// Subscribe to pattern completion notifications
  ///
  /// Sets up notifications for when a pattern completes or invalidates.
  ///
  /// Parameters:
  /// - [exchange]: Exchange name
  /// - [pair]: Trading pair symbol
  /// - [patternTypes]: List of pattern types to monitor (optional)
  /// - [minConfidence]: Minimum confidence level (optional)
  ///
  /// Returns subscription ID
  Future<String> subscribeToPatternNotifications({
    required String exchange,
    required String pair,
    List<String>? patternTypes,
    double? minConfidence,
  }) async {
    try {
      developer.log(
        'Subscribing to pattern notifications for $pair on $exchange',
        name: 'PatternRecognitionService',
      );

      final arguments = <String, dynamic>{
        'exchange': exchange,
        'pair': pair,
      };

      if (patternTypes != null && patternTypes.isNotEmpty) {
        arguments['pattern_types'] = patternTypes;
      }
      if (minConfidence != null) {
        arguments['min_confidence'] = minConfidence;
      }

      final result = await _mcpService.callTool(
        toolName: 'subscribe_pattern_notifications',
        arguments: arguments,
      );

      final subscriptionId =
          result['subscription_id'] as String? ?? result['id'] as String;

      developer.log(
        'Pattern notification subscription created: $subscriptionId',
        name: 'PatternRecognitionService',
      );

      return subscriptionId;
    } catch (e) {
      developer.log(
        'Error subscribing to pattern notifications: $e',
        name: 'PatternRecognitionService',
        error: e,
      );
      rethrow;
    }
  }

  /// Unsubscribe from pattern notifications
  ///
  /// Removes a pattern notification subscription.
  ///
  /// Parameters:
  /// - [subscriptionId]: ID of the subscription to remove
  ///
  /// Returns true if successful
  Future<bool> unsubscribeFromPatternNotifications({
    required String subscriptionId,
  }) async {
    try {
      developer.log(
        'Unsubscribing from pattern notifications: $subscriptionId',
        name: 'PatternRecognitionService',
      );

      final result = await _mcpService.callTool(
        toolName: 'unsubscribe_pattern_notifications',
        arguments: {
          'subscription_id': subscriptionId,
        },
      );

      final success = result['success'] as bool? ?? true;

      developer.log(
        'Pattern notification unsubscribed: $subscriptionId',
        name: 'PatternRecognitionService',
      );

      return success;
    } catch (e) {
      developer.log(
        'Error unsubscribing from pattern notifications: $e',
        name: 'PatternRecognitionService',
        error: e,
      );
      rethrow;
    }
  }

  /// Get pattern statistics
  ///
  /// Retrieves statistics about pattern detection accuracy and performance.
  ///
  /// Parameters:
  /// - [exchange]: Exchange name (optional)
  /// - [pair]: Trading pair symbol (optional)
  /// - [timeframe]: Chart timeframe (optional)
  /// - [startDate]: Start of analysis period (optional)
  /// - [endDate]: End of analysis period (optional)
  ///
  /// Returns pattern statistics
  Future<Map<String, dynamic>> getPatternStatistics({
    String? exchange,
    String? pair,
    String? timeframe,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      developer.log(
        'Getting pattern statistics',
        name: 'PatternRecognitionService',
      );

      final arguments = <String, dynamic>{};

      if (exchange != null) arguments['exchange'] = exchange;
      if (pair != null) arguments['pair'] = pair;
      if (timeframe != null) arguments['timeframe'] = timeframe;
      if (startDate != null) {
        arguments['start_date'] = startDate.toIso8601String();
      }
      if (endDate != null) {
        arguments['end_date'] = endDate.toIso8601String();
      }

      final result = await _mcpService.callTool(
        toolName: 'get_pattern_statistics',
        arguments: arguments,
      );

      developer.log(
        'Pattern statistics retrieved',
        name: 'PatternRecognitionService',
      );

      return result;
    } catch (e) {
      developer.log(
        'Error getting pattern statistics: $e',
        name: 'PatternRecognitionService',
        error: e,
      );
      rethrow;
    }
  }

  /// Validate a pattern
  ///
  /// Checks if a pattern is still valid based on current price action.
  ///
  /// Parameters:
  /// - [patternId]: Pattern identifier
  ///
  /// Returns validation result with status and details
  Future<Map<String, dynamic>> validatePattern({
    required String patternId,
  }) async {
    try {
      developer.log(
        'Validating pattern: $patternId',
        name: 'PatternRecognitionService',
      );

      final result = await _mcpService.callTool(
        toolName: 'validate_pattern',
        arguments: {
          'pattern_id': patternId,
        },
      );

      developer.log(
        'Pattern validation completed',
        name: 'PatternRecognitionService',
      );

      return result;
    } catch (e) {
      developer.log(
        'Error validating pattern: $e',
        name: 'PatternRecognitionService',
        error: e,
      );
      rethrow;
    }
  }

  /// Get recommended patterns for a trading pair
  ///
  /// Returns patterns that are most relevant for current market conditions.
  ///
  /// Parameters:
  /// - [exchange]: Exchange name
  /// - [pair]: Trading pair symbol
  /// - [timeframe]: Chart timeframe
  /// - [limit]: Maximum number of patterns to return (optional)
  ///
  /// Returns list of recommended [PatternDetection]
  Future<List<PatternDetection>> getRecommendedPatterns({
    required String exchange,
    required String pair,
    required String timeframe,
    int limit = 5,
  }) async {
    try {
      developer.log(
        'Getting recommended patterns for $pair on $exchange',
        name: 'PatternRecognitionService',
      );

      final result = await _mcpService.callTool(
        toolName: 'get_recommended_patterns',
        arguments: {
          'exchange': exchange,
          'pair': pair,
          'timeframe': timeframe,
          'limit': limit,
        },
      );

      final patternsData = result['patterns'] as List? ?? [];
      final patterns = patternsData
          .map((p) => PatternDetection.fromJsonSafe(p as Map<String, dynamic>))
          .toList();

      developer.log(
        'Retrieved ${patterns.length} recommended patterns',
        name: 'PatternRecognitionService',
      );

      return patterns;
    } catch (e) {
      developer.log(
        'Error getting recommended patterns: $e',
        name: 'PatternRecognitionService',
        error: e,
      );
      rethrow;
    }
  }
}
