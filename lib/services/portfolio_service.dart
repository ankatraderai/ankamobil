import 'package:dio/dio.dart';
import 'package:kuri_crypto/models/rebalancing_plan.dart';
import '../models/models.dart';
import '../config/api_config.dart';
import 'api_exception.dart';
import 'mcp_service.dart';
import '../utils/logging_service.dart';

/// Service for portfolio management operations
class PortfolioService {
  final Dio _dio;
  final MCPService? _mcpService;

  PortfolioService(this._dio, {MCPService? mcpService})
      : _mcpService = mcpService;

  /// Get complete portfolio with all assets
  Future<Portfolio> getPortfolio() async {
    // Use MCP service if available
    if (_mcpService != null) {
      try {
        final result = await _mcpService!.callTool(
          toolName: 'get_portfolio',
          arguments: {'exchange': 'kucoin'},
        );

        // Transform MCP response to Portfolio model
        return _transformMCPPortfolio(result);
      } catch (e) {
        // Fall back to REST API if MCP fails
        LoggingService.warning(
            'MCP portfolio fetch failed, falling back to REST: $e');
      }
    }

    // Fallback to REST API
    try {
      final response = await _dio.get(
        '${ApiConfig.gatewayBaseUrl}/portfolio',
      );

      return Portfolio.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Transform MCP response to Portfolio model
  Portfolio _transformMCPPortfolio(Map<String, dynamic> mcpData) {
    final holdings = mcpData['holdings'] as Map<String, dynamic>? ?? {};
    final totalValue = (mcpData['total_value_usd'] as num?)?.toDouble() ?? 0.0;
    final pnl = (mcpData['pnl'] as num?)?.toDouble() ?? 0.0;

    // Convert holdings to assets
    final assets = <Asset>[];

    holdings.forEach((symbol, data) {
      if (data is Map<String, dynamic>) {
        final amount = (data['amount'] as num?)?.toDouble() ?? 0.0;
        final valueUsd = (data['value_usd'] as num?)?.toDouble() ?? 0.0;
        final avgPrice = (data['avg_price'] as num?)?.toDouble() ?? 0.0;

        // Skip if amount is zero or negligible
        if (amount > 0.0000001) {
          final currentPrice =
              (avgPrice > 0 ? avgPrice : (amount > 0 ? valueUsd / amount : 0.0))
                  .toDouble();
          final allocation =
              totalValue > 0 ? (valueUsd / totalValue) * 100 : 0.0;

          assets.add(Asset(
            symbol: symbol,
            quantity: amount,
            currentPrice: currentPrice,
            value: valueUsd,
            allocation: allocation,
            exchange: 'kucoin',
            averageBuyPrice: avgPrice > 0 ? avgPrice : null,
          ));
        }
      }
    });

    return Portfolio(
      id: 'mcp-portfolio',
      totalValue: totalValue,
      change24h: 0.0, // MCP doesn't provide this yet
      totalPnl: pnl,
      assets: assets,
      lastUpdated: DateTime.now(),
    );
  }

  /// Get all assets in portfolio
  Future<List<Asset>> getAssets() async {
    try {
      final portfolio = await getPortfolio();
      final assets = List<Asset>.from(portfolio.assets);

      // Sort by value descending
      assets.sort((a, b) => b.value.compareTo(a.value));

      return assets;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get performance data for specified time period
  Future<PerformanceData> getPerformance(TimePeriod period) async {
    try {
      final response = await _dio.get(
        '${ApiConfig.gatewayBaseUrl}/portfolio/performance',
        queryParameters: {
          'period': period.value,
        },
      );

      return PerformanceData.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Assess portfolio risk
  Future<RiskAssessment> assessRisk() async {
    try {
      final response = await _dio.get(
        '${ApiConfig.gatewayBaseUrl}/portfolio/risk',
      );

      return RiskAssessment.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Generate rebalancing plan based on target allocations
  Future<RebalancingPlan> generateRebalancingPlan(
      Map<String, double> targetAllocations) async {
    try {
      final response = await _dio.post(
        '${ApiConfig.gatewayBaseUrl}/portfolio/rebalance',
        data: {
          'target_allocations': targetAllocations,
        },
      );

      return RebalancingPlan.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  ApiException _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      return ApiException(
        message: data['error'] ?? data['message'] ?? 'Unknown error',
        details: data['details'],
        statusCode: e.response!.statusCode,
      );
    }
    return ApiException(
      message: 'Network error: ${e.message}',
      statusCode: null,
    );
  }
}

/// Time period enum for performance queries
enum TimePeriod {
  day('1D'),
  week('1W'),
  month('1M'),
  threeMonths('3M'),
  year('1Y'),
  all('ALL');

  final String value;
  const TimePeriod(this.value);
}
