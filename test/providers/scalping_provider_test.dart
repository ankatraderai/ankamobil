import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:kuri_crypto/providers/scalping_provider.dart';
import 'package:kuri_crypto/providers/services_provider.dart';
import 'package:kuri_crypto/services/mcp_service.dart';
import 'package:kuri_crypto/models/scalping_opportunity.dart';

// Generate mocks
@GenerateMocks([McpService])
import 'scalping_provider_test.mocks.dart';

void main() {
  group('ScalpingOpportunityProvider', () {
    late MockMcpService mockMcpService;
    late ProviderContainer container;

    setUp(() {
      mockMcpService = MockMcpService();
      container = ProviderContainer(
        overrides: [
          mcpServiceProvider.overrideWithValue(mockMcpService),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('fetches opportunity successfully', () async {
      // Arrange
      final mockData = {
        'opportunity': {
          'symbol': 'BTC/USDT',
          'exchange': 'binance',
          'opportunity_score': 8.5,
          'direction': 'long',
          'entry_price': 45000.0,
          'target_price': 45500.0,
          'stop_loss': 44800.0,
          'risk_reward_ratio': 2.5,
          'confidence_level': 'high',
          'factors': ['Strong momentum', 'Volume spike'],
        }
      };

      when(mockMcpService.analyzeScalpingOpportunity(
        exchange: anyNamed('exchange'),
        pair: anyNamed('pair'),
      )).thenAnswer((_) async => mockData);

      // Act
      final params = const ScalpingOpportunityParams(
        exchange: 'binance',
        pair: 'BTC/USDT',
      );
      final provider = scalpingOpportunityProviderProvider(params);
      final result = await container.read(provider.future);

      // Assert
      expect(result, isNotNull);
      expect(result!.symbol, 'BTC/USDT');
      expect(result.opportunityScore, 8.5);
      expect(result.direction, 'long');
      expect(result.isGoodOpportunity, true);
    });

    test('handles null opportunity data', () async {
      // Arrange
      when(mockMcpService.analyzeScalpingOpportunity(
        exchange: anyNamed('exchange'),
        pair: anyNamed('pair'),
      )).thenAnswer((_) async => {'opportunity': null});

      // Act
      final params = const ScalpingOpportunityParams(
        exchange: 'binance',
        pair: 'BTC/USDT',
      );
      final provider = scalpingOpportunityProviderProvider(params);
      final result = await container.read(provider.future);

      // Assert
      expect(result, isNull);
    });

    test('handles errors correctly', () async {
      // Arrange
      when(mockMcpService.analyzeScalpingOpportunity(
        exchange: anyNamed('exchange'),
        pair: anyNamed('pair'),
      )).thenThrow(Exception('Network error'));

      // Act & Assert
      final params = const ScalpingOpportunityParams(
        exchange: 'binance',
        pair: 'BTC/USDT',
      );
      final provider = scalpingOpportunityProviderProvider(params);

      expect(
        () => container.read(provider.future),
        throwsException,
      );
    });

    test('identifies excellent opportunity', () async {
      // Arrange
      final mockData = {
        'opportunity': {
          'symbol': 'BTC/USDT',
          'exchange': 'binance',
          'opportunity_score': 9.5,
          'direction': 'long',
          'entry_price': 45000.0,
          'target_price': 45500.0,
          'stop_loss': 44800.0,
          'risk_reward_ratio': 2.5,
          'confidence_level': 'high',
          'factors': ['Strong momentum'],
        }
      };

      when(mockMcpService.analyzeScalpingOpportunity(
        exchange: anyNamed('exchange'),
        pair: anyNamed('pair'),
      )).thenAnswer((_) async => mockData);

      // Act
      final params = const ScalpingOpportunityParams(
        exchange: 'binance',
        pair: 'BTC/USDT',
      );
      final provider = scalpingOpportunityProviderProvider(params);
      final result = await container.read(provider.future);

      // Assert
      expect(result!.isExcellentOpportunity, true);
      expect(result.quality, OpportunityQuality.excellent);
    });
  });

  group('ScalpingSignalsProvider', () {
    late MockMcpService mockMcpService;
    late ProviderContainer container;

    setUp(() {
      mockMcpService = MockMcpService();
      container = ProviderContainer(
        overrides: [
          mcpServiceProvider.overrideWithValue(mockMcpService),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('fetches signals successfully', () async {
      // Arrange
      final mockData = {
        'signals': [
          {
            'id': 'signal1',
            'symbol': 'BTC/USDT',
            'exchange': 'binance',
            'direction': 'long',
            'score': 8.5,
            'entry_price': 45000.0,
            'target_price': 45500.0,
            'stop_loss': 44800.0,
            'generated_at': DateTime.now().toIso8601String(),
          },
          {
            'id': 'signal2',
            'symbol': 'BTC/USDT',
            'exchange': 'binance',
            'direction': 'short',
            'score': 7.5,
            'entry_price': 45000.0,
            'target_price': 44500.0,
            'stop_loss': 45200.0,
            'generated_at': DateTime.now().toIso8601String(),
          },
        ]
      };

      when(mockMcpService.getScalpingSignals(
        exchange: anyNamed('exchange'),
        pair: anyNamed('pair'),
        minScore: anyNamed('minScore'),
      )).thenAnswer((_) async => mockData);

      // Act
      final params = const ScalpingSignalsParams(
        exchange: 'binance',
        pair: 'BTC/USDT',
      );
      final provider = scalpingSignalsProviderProvider(params);
      final result = await container.read(provider.future);

      // Assert
      expect(result.length, 2);
      expect(result[0].direction, 'long');
      expect(result[1].direction, 'short');
    });

    test('handles empty signals list', () async {
      // Arrange
      when(mockMcpService.getScalpingSignals(
        exchange: anyNamed('exchange'),
        pair: anyNamed('pair'),
        minScore: anyNamed('minScore'),
      )).thenAnswer((_) async => {'signals': []});

      // Act
      final params = const ScalpingSignalsParams(
        exchange: 'binance',
        pair: 'BTC/USDT',
      );
      final provider = scalpingSignalsProviderProvider(params);
      final result = await container.read(provider.future);

      // Assert
      expect(result, isEmpty);
    });
  });

  group('ScalpingBotStatusProvider', () {
    late MockMcpService mockMcpService;
    late ProviderContainer container;

    setUp(() {
      mockMcpService = MockMcpService();
      container = ProviderContainer(
        overrides: [
          mcpServiceProvider.overrideWithValue(mockMcpService),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('fetches bot status successfully', () async {
      // Arrange
      final mockData = {
        'running': true,
        'uptime': '2h 30m',
        'active_trades': 3,
        'total_trades': 47,
        'win_rate': 0.68,
        'total_pnl': 1245.50,
      };

      when(mockMcpService.getScalpingBotStatus(
        exchange: anyNamed('exchange'),
        pair: anyNamed('pair'),
      )).thenAnswer((_) async => mockData);

      // Act
      final params = const ScalpingBotParams(
        exchange: 'binance',
        pair: 'BTC/USDT',
      );
      final provider = scalpingBotStatusProviderProvider(params);
      final result = await container.read(provider.future);

      // Assert
      expect(result['running'], true);
      expect(result['active_trades'], 3);
      expect(result['win_rate'], 0.68);
    });

    test('starts bot successfully', () async {
      // Arrange
      when(mockMcpService.startScalpingBot(
        exchange: anyNamed('exchange'),
        pair: anyNamed('pair'),
        maxPositionSize: anyNamed('maxPositionSize'),
        minProfitPercent: anyNamed('minProfitPercent'),
        maxLossPercent: anyNamed('maxLossPercent'),
      )).thenAnswer((_) async => {'success': true});

      when(mockMcpService.getScalpingBotStatus(
        exchange: anyNamed('exchange'),
        pair: anyNamed('pair'),
      )).thenAnswer((_) async => {'running': true});

      // Act
      final params = const ScalpingBotParams(
        exchange: 'binance',
        pair: 'BTC/USDT',
      );
      final provider = scalpingBotStatusProviderProvider(params);
      final notifier = container.read(provider.notifier);

      final config = ScalpingBotConfig(
        symbol: 'BTC/USDT',
        exchange: 'binance',
        maxPositionSize: 1000.0,
        minProfitPercent: 1.0,
        maxLossPercent: 0.5,
        maxConcurrentTrades: 3,
      );

      await notifier.start(config: config);

      // Assert
      verify(mockMcpService.startScalpingBot(
        exchange: 'binance',
        pair: 'BTC/USDT',
        maxPositionSize: 1000.0,
        minProfitPercent: 1.0,
        maxLossPercent: 0.5,
      )).called(1);
    });
  });

  group('ScalpingTradeExecutionProvider', () {
    late MockMcpService mockMcpService;
    late ProviderContainer container;

    setUp(() {
      mockMcpService = MockMcpService();
      container = ProviderContainer(
        overrides: [
          mcpServiceProvider.overrideWithValue(mockMcpService),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('executes trade successfully', () async {
      // Arrange
      final mockResult = {
        'success': true,
        'order_id': 'order123',
        'executed_price': 45000.0,
      };

      when(mockMcpService.executeScalpingTrade(
        exchange: anyNamed('exchange'),
        pair: anyNamed('pair'),
        direction: anyNamed('direction'),
        amount: anyNamed('amount'),
        entryPrice: anyNamed('entryPrice'),
        targetPrice: anyNamed('targetPrice'),
        stopLoss: anyNamed('stopLoss'),
      )).thenAnswer((_) async => mockResult);

      // Act
      final provider = scalpingTradeExecutionProviderProvider;
      final notifier = container.read(provider.notifier);

      await notifier.executeTrade(
        exchange: 'binance',
        pair: 'BTC/USDT',
        direction: 'long',
        entryPrice: 45000.0,
        targetPrice: 45500.0,
        stopLoss: 44800.0,
        positionSize: 100.0,
      );

      // Assert
      final result = container.read(provider).value;
      expect(result?['success'], true);
      expect(result?['order_id'], 'order123');
    });

    test('handles trade execution error', () async {
      // Arrange
      when(mockMcpService.executeScalpingTrade(
        exchange: anyNamed('exchange'),
        pair: anyNamed('pair'),
        direction: anyNamed('direction'),
        amount: anyNamed('amount'),
        entryPrice: anyNamed('entryPrice'),
        targetPrice: anyNamed('targetPrice'),
        stopLoss: anyNamed('stopLoss'),
      )).thenThrow(Exception('Insufficient balance'));

      // Act & Assert
      final provider = scalpingTradeExecutionProviderProvider;
      final notifier = container.read(provider.notifier);

      expect(
        () => notifier.executeTrade(
          exchange: 'binance',
          pair: 'BTC/USDT',
          direction: 'long',
          entryPrice: 45000.0,
          targetPrice: 45500.0,
          stopLoss: 44800.0,
          positionSize: 100.0,
        ),
        throwsException,
      );
    });
  });
}
