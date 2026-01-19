import 'dart:developer' as developer;
import '../models/technical_indicators.dart';
import '../services/mcp_service.dart';

/// Enhanced service for fetching comprehensive technical indicators using MCP tools
///
/// This service provides access to all available technical indicators from the backend:
/// - RSI, MACD, Bollinger Bands (existing)
/// - EMA, SMA, ATR (new)
/// - Stochastic, ADX, CCI, Williams %R (new)
///
/// Uses MCP tools documented in backend requirements:
/// - calculate_rsi, calculate_macd, calculate_bollinger_bands
/// - calculate_ema, calculate_sma, calculate_atr
/// - calculate_stochastic, calculate_adx, calculate_cci, calculate_williams_r
class EnhancedTechnicalIndicatorsService {
  final MCPService _mcpService;

  EnhancedTechnicalIndicatorsService(this._mcpService);

  /// Get comprehensive technical indicators for a symbol
  ///
  /// Fetches all available indicators in parallel for better performance
  /// Returns TechnicalIndicators with all available data
  Future<TechnicalIndicators> getComprehensiveIndicators({
    required String symbol,
    required String timeframe,
    String exchange = 'kucoin',
  }) async {
    try {
      developer.log(
        'Fetching comprehensive indicators for $symbol ($timeframe)',
        name: 'EnhancedTechnicalIndicators',
      );

      // Get current price first
      final tickerResult = await _mcpService.callTool(
        toolName: 'get_ticker',
        arguments: {
          'exchange': exchange,
          'pair': symbol,
        },
      );

      final currentPrice = (tickerResult['last'] as num?)?.toDouble() ?? 0.0;

      // Fetch all indicators in parallel for better performance
      final futures = await Future.wait([
        _fetchRSI(symbol, timeframe, exchange),
        _fetchMACD(symbol, timeframe, exchange),
        _fetchBollingerBands(symbol, timeframe, exchange),
        _fetchEMA(symbol, timeframe, exchange),
        _fetchSMA(symbol, timeframe, exchange),
        _fetchATR(symbol, timeframe, exchange),
        _fetchStochastic(symbol, timeframe, exchange),
        _fetchADX(symbol, timeframe, exchange),
        _fetchCCI(symbol, timeframe, exchange),
        _fetchWilliamsR(symbol, timeframe, exchange),
      ]);

      return TechnicalIndicators(
        rsi: futures[0] as double?,
        macd: futures[1] as MACD?,
        bollingerBands: futures[2] as BollingerBands?,
        ema: futures[3] as double?,
        sma: futures[4] as double?,
        atr: futures[5] as double?,
        stochastic: futures[6] as Map<String, double>?,
        adx: futures[7] as double?,
        cci: futures[8] as double?,
        williamsR: futures[9] as double?,
        currentPrice: currentPrice,
        timestamp: DateTime.now(),
        symbol: symbol,
        timeframe: timeframe,
      );
    } catch (e) {
      developer.log(
        'Error fetching comprehensive indicators for $symbol: $e',
        name: 'EnhancedTechnicalIndicators',
        error: e,
      );
      rethrow;
    }
  }

  /// Fetch RSI indicator
  Future<double?> _fetchRSI(
      String symbol, String timeframe, String exchange) async {
    try {
      final result = await _mcpService.callTool(
        toolName: 'calculate_rsi',
        arguments: {
          'exchange': exchange,
          'pair': symbol,
          'period': 14,
        },
      );
      return (result['rsi'] as num?)?.toDouble();
    } catch (e) {
      developer.log('Error fetching RSI: $e',
          name: 'EnhancedTechnicalIndicators');
      return null;
    }
  }

  /// Fetch MACD indicator
  Future<MACD?> _fetchMACD(
      String symbol, String timeframe, String exchange) async {
    try {
      final result = await _mcpService.callTool(
        toolName: 'calculate_macd',
        arguments: {
          'exchange': exchange,
          'pair': symbol,
          'fast_period': 12,
          'slow_period': 26,
          'signal_period': 9,
        },
      );

      return MACD(
        macd: (result['macd'] as num?)?.toDouble() ?? 0.0,
        signal: (result['signal'] as num?)?.toDouble() ?? 0.0,
        histogram: (result['histogram'] as num?)?.toDouble() ?? 0.0,
        trend: result['trend']?.toString() ?? 'neutral',
      );
    } catch (e) {
      developer.log('Error fetching MACD: $e',
          name: 'EnhancedTechnicalIndicators');
      return null;
    }
  }

  /// Fetch Bollinger Bands indicator
  Future<BollingerBands?> _fetchBollingerBands(
      String symbol, String timeframe, String exchange) async {
    try {
      final result = await _mcpService.callTool(
        toolName: 'calculate_bollinger_bands',
        arguments: {
          'exchange': exchange,
          'pair': symbol,
          'period': 20,
          'std_dev': 2.0,
        },
      );

      final upper = (result['upper'] as num?)?.toDouble() ?? 0.0;
      final middle = (result['middle'] as num?)?.toDouble() ?? 0.0;
      final lower = (result['lower'] as num?)?.toDouble() ?? 0.0;

      // Calculate bandwidth and %B
      final bandwidth = middle != 0 ? (upper - lower) / middle : 0.0;
      final currentPrice =
          (result['current_price'] as num?)?.toDouble() ?? middle;
      final percentB =
          (upper - lower) != 0 ? (currentPrice - lower) / (upper - lower) : 0.5;

      return BollingerBands(
        upper: upper,
        middle: middle,
        lower: lower,
        bandwidth: bandwidth,
        percentB: percentB,
      );
    } catch (e) {
      developer.log('Error fetching Bollinger Bands: $e',
          name: 'EnhancedTechnicalIndicators');
      return null;
    }
  }

  /// Fetch EMA indicator
  Future<double?> _fetchEMA(
      String symbol, String timeframe, String exchange) async {
    try {
      final result = await _mcpService.callTool(
        toolName: 'calculate_ema',
        arguments: {
          'exchange': exchange,
          'pair': symbol,
          'period': 20,
        },
      );
      return (result['ema'] as num?)?.toDouble();
    } catch (e) {
      developer.log('Error fetching EMA: $e',
          name: 'EnhancedTechnicalIndicators');
      return null;
    }
  }

  /// Fetch SMA indicator
  Future<double?> _fetchSMA(
      String symbol, String timeframe, String exchange) async {
    try {
      final result = await _mcpService.callTool(
        toolName: 'calculate_sma',
        arguments: {
          'exchange': exchange,
          'pair': symbol,
          'period': 20,
        },
      );
      return (result['sma'] as num?)?.toDouble();
    } catch (e) {
      developer.log('Error fetching SMA: $e',
          name: 'EnhancedTechnicalIndicators');
      return null;
    }
  }

  /// Fetch ATR indicator
  Future<double?> _fetchATR(
      String symbol, String timeframe, String exchange) async {
    try {
      final result = await _mcpService.callTool(
        toolName: 'calculate_atr',
        arguments: {
          'exchange': exchange,
          'pair': symbol,
          'period': 14,
        },
      );
      return (result['atr'] as num?)?.toDouble();
    } catch (e) {
      developer.log('Error fetching ATR: $e',
          name: 'EnhancedTechnicalIndicators');
      return null;
    }
  }

  /// Fetch Stochastic indicator
  Future<Map<String, double>?> _fetchStochastic(
      String symbol, String timeframe, String exchange) async {
    try {
      final result = await _mcpService.callTool(
        toolName: 'calculate_stochastic',
        arguments: {
          'exchange': exchange,
          'pair': symbol,
          'k_period': 14,
          'd_period': 3,
        },
      );

      return {
        'k': (result['k'] as num?)?.toDouble() ?? 0.0,
        'd': (result['d'] as num?)?.toDouble() ?? 0.0,
      };
    } catch (e) {
      developer.log('Error fetching Stochastic: $e',
          name: 'EnhancedTechnicalIndicators');
      return null;
    }
  }

  /// Fetch ADX indicator
  Future<double?> _fetchADX(
      String symbol, String timeframe, String exchange) async {
    try {
      final result = await _mcpService.callTool(
        toolName: 'calculate_adx',
        arguments: {
          'exchange': exchange,
          'pair': symbol,
          'period': 14,
        },
      );
      return (result['adx'] as num?)?.toDouble();
    } catch (e) {
      developer.log('Error fetching ADX: $e',
          name: 'EnhancedTechnicalIndicators');
      return null;
    }
  }

  /// Fetch CCI indicator
  Future<double?> _fetchCCI(
      String symbol, String timeframe, String exchange) async {
    try {
      final result = await _mcpService.callTool(
        toolName: 'calculate_cci',
        arguments: {
          'exchange': exchange,
          'pair': symbol,
          'period': 20,
        },
      );
      return (result['cci'] as num?)?.toDouble();
    } catch (e) {
      developer.log('Error fetching CCI: $e',
          name: 'EnhancedTechnicalIndicators');
      return null;
    }
  }

  /// Fetch Williams %R indicator
  Future<double?> _fetchWilliamsR(
      String symbol, String timeframe, String exchange) async {
    try {
      final result = await _mcpService.callTool(
        toolName: 'calculate_williams_r',
        arguments: {
          'exchange': exchange,
          'pair': symbol,
          'period': 14,
        },
      );
      return (result['williams_r'] as num?)?.toDouble();
    } catch (e) {
      developer.log('Error fetching Williams %R: $e',
          name: 'EnhancedTechnicalIndicators');
      return null;
    }
  }

  /// Get multiple EMAs for different periods
  Future<Map<int, double>> getMultipleEMAs({
    required String symbol,
    required List<int> periods,
    String exchange = 'kucoin',
  }) async {
    try {
      final result = await _mcpService.callTool(
        toolName: 'calculate_multiple_emas',
        arguments: {
          'exchange': exchange,
          'pair': symbol,
          'periods': periods,
        },
      );

      final emas = result['emas'] as Map<String, dynamic>;
      return emas.map(
        (key, value) => MapEntry(int.parse(key), (value as num).toDouble()),
      );
    } catch (e) {
      developer.log('Error fetching multiple EMAs: $e',
          name: 'EnhancedTechnicalIndicators');
      return {};
    }
  }

  /// Get complete analysis using MCP tool
  Future<Map<String, dynamic>> getCompleteAnalysis({
    required String symbol,
    String exchange = 'kucoin',
  }) async {
    try {
      return await _mcpService.callTool(
        toolName: 'get_complete_analysis',
        arguments: {
          'exchange': exchange,
          'pair': symbol,
        },
      );
    } catch (e) {
      developer.log('Error fetching complete analysis: $e',
          name: 'EnhancedTechnicalIndicators');
      rethrow;
    }
  }
}
