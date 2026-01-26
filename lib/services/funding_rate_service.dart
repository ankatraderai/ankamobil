/// Funding Rate Service
///
/// Service for retrieving funding rate information and managing alerts
library;

import 'dart:developer' as developer;
import '../models/funding_rate.dart';
import 'mcp_service.dart';

/// Service for funding rate operations
class FundingRateService {
  final MCPService _mcpService;

  FundingRateService(this._mcpService);

  /// Get funding rate for a trading pair
  ///
  /// Calls the MCP tool `get_funding_rate` to retrieve current and predicted
  /// funding rates for perpetual futures contracts.
  ///
  /// Parameters:
  /// - [exchange]: Exchange name (e.g., 'kucoin', 'binance')
  /// - [pair]: Trading pair symbol (e.g., 'BTC-USDT')
  ///
  /// Returns [FundingRate] with current rate, predicted rate, and timing info
  ///
  /// Example:
  /// ```dart
  /// final fundingRate = await fundingRateService.getFundingRate(
  ///   exchange: 'kucoin',
  ///   pair: 'BTC-USDT',
  /// );
  /// print('Current rate: ${fundingRate.currentRatePercent}%');
  /// ```
  Future<FundingRate> getFundingRate({
    required String exchange,
    required String pair,
  }) async {
    try {
      developer.log(
        'Getting funding rate for $pair on $exchange',
        name: 'FundingRateService',
      );

      final result = await _mcpService.callTool(
        toolName: 'get_funding_rate',
        arguments: {
          'exchange': exchange,
          'pair': pair,
        },
      );

      final fundingRate = FundingRate.fromJsonSafe(result);

      developer.log(
        'Funding rate retrieved: ${fundingRate.currentRatePercent}%',
        name: 'FundingRateService',
      );

      return fundingRate;
    } catch (e) {
      developer.log(
        'Error getting funding rate: $e',
        name: 'FundingRateService',
        error: e,
      );
      rethrow;
    }
  }

  /// Create a funding rate alert
  ///
  /// Calls the MCP tool `create_funding_rate_alert` to set up notifications
  /// when funding rate crosses a threshold.
  ///
  /// Parameters:
  /// - [exchange]: Exchange name
  /// - [pair]: Trading pair symbol
  /// - [threshold]: Alert threshold (as decimal, e.g., 0.0001 for 0.01%)
  /// - [type]: Alert type (above, below, or absolute)
  ///
  /// Returns alert ID if successful
  ///
  /// Example:
  /// ```dart
  /// final alertId = await fundingRateService.createFundingRateAlert(
  ///   exchange: 'kucoin',
  ///   pair: 'BTC-USDT',
  ///   threshold: 0.0005, // 0.05%
  ///   type: FundingAlertType.absolute,
  /// );
  /// ```
  Future<String> createFundingRateAlert({
    required String exchange,
    required String pair,
    required double threshold,
    FundingAlertType type = FundingAlertType.absolute,
  }) async {
    try {
      developer.log(
        'Creating funding rate alert for $pair on $exchange (threshold: $threshold)',
        name: 'FundingRateService',
      );

      final result = await _mcpService.callTool(
        toolName: 'create_funding_rate_alert',
        arguments: {
          'exchange': exchange,
          'pair': pair,
          'threshold': threshold,
          'type': type.value,
        },
      );

      final alertId = result['alert_id'] as String? ?? result['id'] as String;

      developer.log(
        'Funding rate alert created: $alertId',
        name: 'FundingRateService',
      );

      return alertId;
    } catch (e) {
      developer.log(
        'Error creating funding rate alert: $e',
        name: 'FundingRateService',
        error: e,
      );
      rethrow;
    }
  }

  /// Get all funding rate alerts for a user
  ///
  /// Retrieves list of active funding rate alerts.
  ///
  /// Parameters:
  /// - [exchange]: Optional exchange filter
  /// - [pair]: Optional pair filter
  ///
  /// Returns list of [FundingRateAlert]
  Future<List<FundingRateAlert>> getFundingRateAlerts({
    String? exchange,
    String? pair,
  }) async {
    try {
      developer.log(
        'Getting funding rate alerts',
        name: 'FundingRateService',
      );

      final arguments = <String, dynamic>{};
      if (exchange != null) arguments['exchange'] = exchange;
      if (pair != null) arguments['pair'] = pair;

      final result = await _mcpService.callTool(
        toolName: 'get_funding_rate_alerts',
        arguments: arguments,
      );

      final alertsData = result['alerts'] as List? ?? [];
      final alerts = alertsData
          .map((a) => FundingRateAlert.fromJson(a as Map<String, dynamic>))
          .toList();

      developer.log(
        'Retrieved ${alerts.length} funding rate alerts',
        name: 'FundingRateService',
      );

      return alerts;
    } catch (e) {
      developer.log(
        'Error getting funding rate alerts: $e',
        name: 'FundingRateService',
        error: e,
      );
      rethrow;
    }
  }

  /// Delete a funding rate alert
  ///
  /// Removes an existing funding rate alert.
  ///
  /// Parameters:
  /// - [alertId]: ID of the alert to delete
  ///
  /// Returns true if successful
  Future<bool> deleteFundingRateAlert({
    required String alertId,
  }) async {
    try {
      developer.log(
        'Deleting funding rate alert: $alertId',
        name: 'FundingRateService',
      );

      final result = await _mcpService.callTool(
        toolName: 'delete_funding_rate_alert',
        arguments: {
          'alert_id': alertId,
        },
      );

      final success = result['success'] as bool? ?? true;

      developer.log(
        'Funding rate alert deleted: $alertId',
        name: 'FundingRateService',
      );

      return success;
    } catch (e) {
      developer.log(
        'Error deleting funding rate alert: $e',
        name: 'FundingRateService',
        error: e,
      );
      rethrow;
    }
  }

  /// Update a funding rate alert
  ///
  /// Modifies an existing funding rate alert.
  ///
  /// Parameters:
  /// - [alertId]: ID of the alert to update
  /// - [threshold]: New threshold value (optional)
  /// - [type]: New alert type (optional)
  /// - [isActive]: Enable/disable alert (optional)
  ///
  /// Returns updated [FundingRateAlert]
  Future<FundingRateAlert> updateFundingRateAlert({
    required String alertId,
    double? threshold,
    FundingAlertType? type,
    bool? isActive,
  }) async {
    try {
      developer.log(
        'Updating funding rate alert: $alertId',
        name: 'FundingRateService',
      );

      final arguments = <String, dynamic>{
        'alert_id': alertId,
      };

      if (threshold != null) arguments['threshold'] = threshold;
      if (type != null) arguments['type'] = type.value;
      if (isActive != null) arguments['is_active'] = isActive;

      final result = await _mcpService.callTool(
        toolName: 'update_funding_rate_alert',
        arguments: arguments,
      );

      final alert = FundingRateAlert.fromJson(
        result['alert'] as Map<String, dynamic>,
      );

      developer.log(
        'Funding rate alert updated: $alertId',
        name: 'FundingRateService',
      );

      return alert;
    } catch (e) {
      developer.log(
        'Error updating funding rate alert: $e',
        name: 'FundingRateService',
        error: e,
      );
      rethrow;
    }
  }

  /// Get historical funding rates
  ///
  /// Retrieves historical funding rate data for analysis.
  ///
  /// Parameters:
  /// - [exchange]: Exchange name
  /// - [pair]: Trading pair symbol
  /// - [startTime]: Start of time range (optional)
  /// - [endTime]: End of time range (optional)
  /// - [limit]: Maximum number of records (optional, default 100)
  ///
  /// Returns list of historical [FundingRate] data
  Future<List<FundingRate>> getHistoricalFundingRates({
    required String exchange,
    required String pair,
    DateTime? startTime,
    DateTime? endTime,
    int limit = 100,
  }) async {
    try {
      developer.log(
        'Getting historical funding rates for $pair on $exchange',
        name: 'FundingRateService',
      );

      final arguments = <String, dynamic>{
        'exchange': exchange,
        'pair': pair,
        'limit': limit,
      };

      if (startTime != null) {
        arguments['start_time'] = startTime.toIso8601String();
      }
      if (endTime != null) {
        arguments['end_time'] = endTime.toIso8601String();
      }

      final result = await _mcpService.callTool(
        toolName: 'get_historical_funding_rates',
        arguments: arguments,
      );

      final ratesData = result['rates'] as List? ?? [];
      final rates = ratesData
          .map((r) => FundingRate.fromJsonSafe(r as Map<String, dynamic>))
          .toList();

      developer.log(
        'Retrieved ${rates.length} historical funding rates',
        name: 'FundingRateService',
      );

      return rates;
    } catch (e) {
      developer.log(
        'Error getting historical funding rates: $e',
        name: 'FundingRateService',
        error: e,
      );
      rethrow;
    }
  }

  /// Calculate average funding rate over a period
  ///
  /// Helper method to calculate average funding rate from historical data.
  ///
  /// Parameters:
  /// - [exchange]: Exchange name
  /// - [pair]: Trading pair symbol
  /// - [days]: Number of days to analyze (default 7)
  ///
  /// Returns average funding rate as decimal
  Future<double> getAverageFundingRate({
    required String exchange,
    required String pair,
    int days = 7,
  }) async {
    try {
      final endTime = DateTime.now();
      final startTime = endTime.subtract(Duration(days: days));

      final rates = await getHistoricalFundingRates(
        exchange: exchange,
        pair: pair,
        startTime: startTime,
        endTime: endTime,
        limit: days * 3, // 3 funding periods per day (8h intervals)
      );

      if (rates.isEmpty) return 0.0;

      final sum = rates.fold<double>(
        0.0,
        (sum, rate) => sum + rate.currentRate,
      );

      return sum / rates.length;
    } catch (e) {
      developer.log(
        'Error calculating average funding rate: $e',
        name: 'FundingRateService',
        error: e,
      );
      rethrow;
    }
  }
}
