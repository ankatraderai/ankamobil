// GENERATED CODE - DO NOT MODIFY BY HAND
// To regenerate, run: flutter pub run build_runner build

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/scalping_service.dart';
import '../services/position_service.dart';
import '../services/strategy_service.dart';
import '../services/risk_service.dart';
import '../services/mcp_service.dart';
import '../services/mcp_tools_service.dart';
import '../services/analysis_service.dart';
import '../services/backtest_service.dart';
import '../services/optimization_service.dart';
import '../services/execution_service.dart';
import '../services/alert_service.dart';
import '../services/ai_bot_service.dart';
import '../services/comprehensive_analysis_service.dart';
import '../services/futures_service.dart';
import '../services/websocket_service.dart';
import '../services/market_data_service.dart';
import '../services/technical_indicators_service.dart';
import '../services/account_portfolio_service.dart';
import '../services/enhanced_technical_indicators_service.dart';
import '../services/integrated_analysis_service.dart';
import '../services/matp_api_client.dart';
import '../services/matp_delivery_service.dart';
import '../services/access_level_service.dart';
import '../services/pattern_recognition_service.dart';
import '../services/funding_rate_service.dart';
import 'dart:developer' as developer;

part 'services_provider.g.dart';

/// Provider for Dio HTTP client
///
/// Configured with:
/// - Base URL (API Gateway)
/// - Connect timeout: 10s
/// - Receive timeout: 30s
/// - Send timeout: 30s
/// - JSON content type
/// - Logging interceptor (debug mode)
@riverpod
Dio dio(DioRef ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.apiBaseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      sendTimeout: ApiConfig.sendTimeout,
      headers: ApiConfig.defaultHeaders,
    ),
  );

  // Add optimized interceptor for logging (only errors and important info)
  if (ApiConfig.enableErrorLogging) {
    dio.interceptors.add(
      LogInterceptor(
        requestBody: false, // Disable verbose request body logging
        responseBody: false, // Disable verbose response body logging
        error: true, // Keep error logging
        requestHeader: false, // Disable header logging
        responseHeader: false, // Disable header logging
        request: false, // Disable request logging
        logPrint: (obj) {
          // Only log errors and important info
          if (obj.toString().contains('ERROR') ||
              obj.toString().contains('403') ||
              obj.toString().contains('401') ||
              obj.toString().contains('500')) {
            developer.log('[API] $obj', name: 'ApiClient');
          }
        },
      ),
    );
  }

  return dio;
}

/// Provider for API client
///
/// Creates ApiClient with custom error handling and retry logic
@riverpod
ApiClient apiClient(ApiClientRef ref) {
  final client = ApiClient();
  // Configurar baseUrl después de la creación
  client.dio.options.baseUrl = ApiConfig.apiBaseUrl;

  // Agregar interceptor para autenticación automática
  client.dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Intentar obtener el token de autenticación
        try {
          final authService = AuthService.instance;
          final token = await authService.getAccessToken();

          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
            developer.log('[ApiClient] Token added to request: ${options.path}',
                name: 'ApiClient');
          } else {
            developer.log(
                '[ApiClient] No token available for request: ${options.path}',
                name: 'ApiClient');
          }
        } catch (e) {
          developer.log('[ApiClient] Error getting token: $e',
              name: 'ApiClient');
        }

        handler.next(options);
      },
      onError: (error, handler) async {
        // Si el token expiró (401), intentar refresh automático
        if (error.response?.statusCode == 401) {
          developer.log('[ApiClient] Token expired, attempting refresh...',
              name: 'ApiClient');

          try {
            final authService = AuthService.instance;
            final refreshed = await authService.refreshToken();

            if (refreshed) {
              // Reintentar la request original con el nuevo token
              final token = await authService.getAccessToken();
              if (token != null) {
                error.requestOptions.headers['Authorization'] = 'Bearer $token';
                developer.log('[ApiClient] Retrying request with new token',
                    name: 'ApiClient');

                final response = await client.dio.fetch(error.requestOptions);
                handler.resolve(response);
                return;
              }
            }
          } catch (refreshError) {
            developer.log('[ApiClient] Token refresh failed: $refreshError',
                name: 'ApiClient');
          }
        }

        handler.next(error);
      },
    ),
  );

  return client;
}

/// Provider for Scalping Service
///
/// Handles all scalping-related API calls:
/// - System control (start/stop)
/// - Status and metrics
/// - Health check
@riverpod
ScalpingService scalpingService(ScalpingServiceRef ref) {
  final client = ref.watch(apiClientProvider);
  return ScalpingService(client);
}

/// Provider for Position Service
///
/// Manages position-related operations:
/// - Get open positions
/// - Get position history
/// - Close positions
/// - Update SL/TP
/// - Move to breakeven
/// - Enable trailing stop
@riverpod
PositionService positionService(PositionServiceRef ref) {
  final client = ref.watch(apiClientProvider);
  return PositionService(client);
}

/// Provider for Strategy Service
///
/// Handles strategy configuration and control:
/// - List strategies
/// - Start/Stop strategies
/// - Update strategy config
/// - Get strategy performance
@riverpod
StrategyService strategyService(StrategyServiceRef ref) {
  final client = ref.watch(apiClientProvider);
  return StrategyService(client);
}

/// Provider for Risk Service
///
/// Manages risk parameters and monitoring:
/// - Get/Update risk limits
/// - Get exposure
/// - Risk Sentinel state
/// - Kill switch activation/deactivation
@riverpod
RiskService riskService(RiskServiceRef ref) {
  final client = ref.watch(apiClientProvider);
  return RiskService(client);
}

/// Provider for WebSocket Service
///
/// Manages WebSocket connection for real-time updates:
/// - Position updates
/// - Metrics updates
/// - Alerts
/// - Kill switch events
///
/// Auto-reconnection with exponential backoff
@riverpod
WebSocketService websocketService(WebsocketServiceRef ref) {
  final service = WebSocketService(url: ApiConfig.wsBaseUrl);

  // Ensure cleanup on provider disposal
  ref.onDispose(() {
    service.disconnect();
  });

  return service;
}

/// Provider for Analysis Service
///
/// Handles multi-timeframe market analysis:
/// - Technical indicators (RSI, MACD, Bollinger)
/// - Signal generation
/// - Consensus analysis across timeframes
@riverpod
AnalysisService analysisService(AnalysisServiceRef ref) {
  final client = ref.watch(apiClientProvider);
  return AnalysisService(client);
}

/// Provider for Backtest Service
///
/// Manages strategy backtesting:
/// - Run backtests with historical data
/// - Get performance metrics
/// - Trade history and equity curves
@riverpod
BacktestService backtestService(BacktestServiceRef ref) {
  final client = ref.watch(apiClientProvider);
  return BacktestService(client);
}

/// Provider for Optimization Service
///
/// Manages parameter optimization:
/// - Run parameter optimizations
/// - Get optimization results
/// - Apply optimal parameters
/// - Manage optimization history
@riverpod
OptimizationService optimizationService(OptimizationServiceRef ref) {
  final client = ref.watch(apiClientProvider);
  return OptimizationService(client);
}

/// Provider for Execution Service
///
/// Handles execution statistics and performance:
/// - Latency statistics
/// - Execution history
/// - Queue management
/// - Performance metrics
/// - Metrics export
@riverpod
ExecutionService executionService(ExecutionServiceRef ref) {
  final client = ref.watch(apiClientProvider);
  return ExecutionService(client);
}

/// Provider for Alert Service
///
/// Manages alert system:
/// - Configure alert rules
/// - Get alert history
/// - Acknowledge/dismiss alerts
/// - Get active alerts
/// - Test alert configuration
@riverpod
AlertService alertService(AlertServiceRef ref) {
  return AlertService();
}

/// Provider for AI Bot Service
///
/// Manages AI trading bot operations:
/// - Bot control (start/stop/pause/resume)
/// - Status monitoring
/// - Configuration management
/// - Position tracking
/// - Market analysis with AI
/// - Emergency stop
@riverpod
AIBotService aiBotService(AiBotServiceRef ref) {
  final dio = ref.watch(dioProvider);
  return AIBotService(dio);
}

/// Provider for Comprehensive Analysis Service
///
/// Provides detailed market analysis with AI:
/// - Current price and 24h statistics
/// - Technical analysis (RSI, MACD, Bollinger, EMAs)
/// - Multi-timeframe analysis (1m, 5m, 15m, 1h)
/// - Recent movement analysis
/// - Key support/resistance levels
/// - Trading recommendations (BUY/SELL/WAIT)
/// - Market scenarios and risk evaluation
@riverpod
ComprehensiveAnalysisService comprehensiveAnalysisService(
  ComprehensiveAnalysisServiceRef ref,
) {
  final dio = ref.watch(dioProvider);
  return ComprehensiveAnalysisService(dio);
}

/// Provider for Futures Service
///
/// Handles futures trading operations on KuCoin:
/// - Get open futures positions
/// - Close positions (single/all/filtered)
/// - Stop loss and take profit management
/// - Mark and index price retrieval
/// - Symbol conversion helpers (spot <-> futures)
@riverpod
FuturesService futuresService(FuturesServiceRef ref) {
  final dio = ref.watch(dioProvider);
  return FuturesService(dio);
}

/// Provider for MCP Service
///
/// Provides access to Trading MCP backend via JSON-RPC 2.0:
/// - 96+ MCP tools available
/// - AI Bot management via REST
/// - Real-time WebSocket integration
/// - Advanced trading features
/// - Portfolio analysis and risk management
@riverpod
MCPService mcpService(McpServiceRef ref) {
  return MCPService();
}

/// Provider for Market Data Service
///
/// Wrapper tipo-seguro para herramientas MCP de datos de mercado:
/// - get_ticker: Ticker actual con precio, bid, ask, volumen, cambios 24h
/// - get_candles: Datos históricos OHLCV (Open, High, Low, Close, Volume)
/// - get_orderbook: Libro de órdenes con bids/asks y análisis de liquidez
/// - get_24h_stats: Estadísticas de 24 horas
/// - get_multiple_tickers: Múltiples tickers en paralelo
/// - get_mark_price: Precio de referencia para futures
///
/// Incluye métodos de conveniencia para:
/// - Análisis de spread y liquidez
/// - Cálculo de slippage esperado
/// - Verificación de liquidez disponible
/// - Detección de tendencias
@riverpod
MarketDataService marketDataService(MarketDataServiceRef ref) {
  final mcpService = ref.watch(mcpServiceProvider);
  return MarketDataService(mcpService);
}

/// Provider for Technical Indicators Service
///
/// Wrapper tipo-seguro para herramientas MCP de indicadores técnicos:
/// - RSI (Relative Strength Index): Oscilador de momentum (0-100)
/// - MACD (Moving Average Convergence Divergence): Indicador de tendencia
/// - Bollinger Bands: Bandas de volatilidad
/// - EMA/SMA: Medias móviles exponenciales y simples
/// - ATR (Average True Range): Medida de volatilidad
/// - Stochastic Oscillator: Oscilador de momentum
/// - ADX (Average Directional Index): Fuerza de tendencia
/// - CCI (Commodity Channel Index): Indicador de momentum
/// - Williams %R: Oscilador de momentum
///
/// Incluye métodos para:
/// - Análisis técnico individual de cada indicador
/// - Cálculo de múltiples EMAs en paralelo
/// - Análisis técnico completo combinando múltiples indicadores
@riverpod
TechnicalIndicatorsService technicalIndicatorsService(
  TechnicalIndicatorsServiceRef ref,
) {
  final mcpService = ref.watch(mcpServiceProvider);
  return TechnicalIndicatorsService(mcpService);
}

/// Provider for Account & Portfolio Service
///
/// Wrapper tipo-seguro para herramientas MCP de gestión de cuenta:
/// - account_info: Información de cuenta con permisos y comisiones
/// - get_account_balances: Todos los balances de activos
/// - get_balance: Balance de un activo específico
/// - get_portfolio: Composición del portafolio con análisis
/// - portfolio_analysis: Análisis de diversificación y riesgo
///
/// Incluye métodos para:
/// - Obtener información de cuenta y permisos
/// - Gestionar balances de activos
/// - Analizar composición del portafolio
/// - Calcular métricas de diversificación
/// - Verificar disponibilidad de fondos
@riverpod
AccountPortfolioService accountPortfolioService(
  AccountPortfolioServiceRef ref,
) {
  final mcpService = ref.watch(mcpServiceProvider);
  return AccountPortfolioService(mcpService);
}

/// Provider for Integrated Analysis Service
///
/// Servicio que integra múltiples fuentes de datos para análisis completo:
/// - Market Data (ticker, candles, orderbook)
/// - Technical Indicators (RSI, MACD, Bollinger Bands)
/// - Generación de señales de trading
///
/// Funcionalidades:
/// - Análisis completo de mercado combinando múltiples indicadores
/// - Generación de señales BUY/SELL/HOLD con niveles de confianza
/// - Análisis rápido para escaneo de múltiples pares
/// - Búsqueda de oportunidades de compra
/// - Análisis de condiciones de mercado (volatilidad, momentum)
///
/// Depende de MarketDataService y TechnicalIndicatorsService
@riverpod
IntegratedAnalysisService integratedAnalysisService(
  IntegratedAnalysisServiceRef ref,
) {
  final marketDataService = ref.watch(marketDataServiceProvider);
  final technicalIndicatorsService =
      ref.watch(technicalIndicatorsServiceProvider);
  return IntegratedAnalysisService(
    marketDataService,
    technicalIndicatorsService,
  );
}

/// Provider for MATP API Client
///
/// Specialized API client for MATP system with Kong Gateway integration:
/// - JWT token management integrated with main auth system
/// - Progressive access level handling (Level 1-4)
/// - Enhanced error handling and resilience
/// - Rate limiting and circuit breaker patterns
/// - Automatic token refresh and retry logic
///
/// Features:
/// - Automatic token synchronization with AuthService
/// - Kong Gateway specific configuration (port 10000)
/// - MATP-specific error handling (access levels, rate limits)
/// - Enhanced retry service with circuit breaker
/// - Rate limit service with priority queuing
@riverpod
MATPApiClient matpApiClient(MatpApiClientRef ref) {
  final client = MATPApiClient();

  // Set up automatic token synchronization with AuthService
  _setupMATPTokenSync(client);

  developer.log('MATP API Client initialized with auth integration',
      name: 'MATPApiClient');

  return client;
}

/// Sets up automatic token synchronization between AuthService and MATP API Client
void _setupMATPTokenSync(MATPApiClient matpClient) {
  // Sync tokens immediately when client is created
  matpClient.syncWithAuthService();
}

/// Provider for MATP Delivery Service
///
/// High-level service for MATP delivery operations with automatic authentication:
/// - Taxi ride management (create, get, list, update)
/// - Driver availability and location services
/// - Pricing estimation and surge zone information
/// - Progressive access level validation (Level 1-4)
/// - Integrated with main authentication system
///
/// Features:
/// - Automatic JWT token management via MATP API Client
/// - Access level validation for each operation
/// - Enhanced error handling with MATP-specific exceptions
/// - Rate limiting and circuit breaker patterns
/// - Comprehensive logging for debugging
@riverpod
MATPDeliveryService matpDeliveryService(MatpDeliveryServiceRef ref) {
  final matpClient = ref.watch(matpApiClientProvider);
  return MATPDeliveryService(matpClient);
}

/// Provider for Access Level Service
///
/// Service for managing user access levels and providing upgrade guidance:
/// - Current access level information (Level 1-4)
/// - Feature access validation
/// - Upgrade step recommendations
/// - User-friendly access restriction messages
///
/// Features:
/// - Real-time access level checking
/// - Progressive upgrade guidance
/// - Feature-specific access validation
/// - Clear upgrade paths and benefits
@riverpod
AccessLevelService accessLevelService(AccessLevelServiceRef ref) {
  return AccessLevelService();
}

/// Provider for Enhanced Technical Indicators Service
///
/// Comprehensive service for fetching all available technical indicators using MCP tools:
/// - RSI, MACD, Bollinger Bands (existing indicators)
/// - EMA, SMA, ATR (moving averages and volatility)
/// - Stochastic, ADX, CCI, Williams %R (momentum and trend indicators)
///
/// Features:
/// - Parallel fetching of all indicators for better performance
/// - Comprehensive TechnicalIndicators model with all data
/// - Error handling for individual indicator failures
/// - Support for multiple timeframes and exchanges
/// - Integration with existing MCP tools service
///
/// Uses MCP tools documented in backend requirements:
/// - calculate_rsi, calculate_macd, calculate_bollinger_bands
/// - calculate_ema, calculate_sma, calculate_atr
/// - calculate_stochastic, calculate_adx, calculate_cci, calculate_williams_r
@riverpod
EnhancedTechnicalIndicatorsService enhancedTechnicalIndicatorsService(
  EnhancedTechnicalIndicatorsServiceRef ref,
) {
  final mcpService = ref.watch(mcpServiceProvider);
  return EnhancedTechnicalIndicatorsService(mcpService);
}

/// Provider for MCP Tools Service
///
/// High-level interface to all verified MCP tools for:
/// - Technical analysis (RSI, MACD, Bollinger Bands, EMA, SMA, etc.)
/// - Backtesting and optimization tools
/// - Account management and portfolio analysis
/// - Risk assessment and position sizing
/// - Market data retrieval (tickers, candles, orderbooks)
///
/// This service provides direct access to 80+ MCP tools with
/// type-safe interfaces and comprehensive error handling.
@riverpod
MCPToolsService mcpToolsService(McpToolsServiceRef ref) {
  final mcpService = ref.watch(mcpServiceProvider);
  return MCPToolsService(mcpService);
}

/// Provider for Pattern Recognition Service
///
/// Service for detecting technical patterns, support/resistance levels,
/// and generating trading signals:
/// - Pattern detection (head and shoulders, double tops/bottoms, triangles)
/// - Support and resistance level identification
/// - Trading signal generation from patterns and levels
/// - Pattern validation and statistics
/// - Pattern completion notifications
///
/// Uses MCP tools for advanced pattern recognition and analysis.
@riverpod
PatternRecognitionService patternRecognitionService(
  PatternRecognitionServiceRef ref,
) {
  final mcpService = ref.watch(mcpServiceProvider);
  return PatternRecognitionService(mcpService);
}

/// Provider for Funding Rate Service
///
/// Service for managing funding rates in futures trading:
/// - Get current funding rates for trading pairs
/// - Create funding rate alerts
/// - Get historical funding rate data
/// - Analyze funding rate trends
///
/// Uses MCP tools for funding rate data and alert management.
@riverpod
FundingRateService fundingRateService(FundingRateServiceRef ref) {
  final mcpService = ref.watch(mcpServiceProvider);
  return FundingRateService(mcpService);
}
