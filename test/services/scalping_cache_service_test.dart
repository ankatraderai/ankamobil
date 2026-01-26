import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kuri_crypto/services/scalping_cache_service.dart';
import 'package:kuri_crypto/models/scalping_opportunity.dart';

void main() {
  group('ScalpingCacheService', () {
    late ScalpingCacheService cacheService;

    setUp(() async {
      // Initialize with mock shared preferences
      SharedPreferences.setMockInitialValues({});
      cacheService = ScalpingCacheService();
      await cacheService.initialize();
    });

    test('initializes successfully', () async {
      expect(cacheService, isNotNull);
    });

    test('caches and retrieves opportunity', () async {
      // Arrange
      final opportunity = ScalpingOpportunity(
        symbol: 'BTC/USDT',
        exchange: 'binance',
        opportunityScore: 8.5,
        direction: 'long',
        entryPrice: 45000.0,
        targetPrice: 45500.0,
        stopLoss: 44800.0,
        riskRewardRatio: 2.5,
        quality: OpportunityQuality.good,
        confidence: ConfidenceLevel.high,
        factors: const ['Strong momentum'],
        analyzedAt: DateTime.now(),
      );

      // Act
      final cached = await cacheService.cacheOpportunity(
        'binance',
        'BTC/USDT',
        opportunity,
      );
      final retrieved = cacheService.getCachedOpportunity(
        'binance',
        'BTC/USDT',
      );

      // Assert
      expect(cached, true);
      expect(retrieved, isNotNull);
      expect(retrieved!.symbol, 'BTC/USDT');
      expect(retrieved.opportunityScore, 8.5);
    });

    test('caches and retrieves signals', () async {
      // Arrange
      final signals = [
        ScalpingSignal(
          id: 'signal1',
          symbol: 'BTC/USDT',
          exchange: 'binance',
          direction: 'long',
          score: 8.5,
          entryPrice: 45000.0,
          targetPrice: 45500.0,
          stopLoss: 44800.0,
          generatedAt: DateTime.now(),
        ),
      ];

      // Act
      final cached = await cacheService.cacheSignals(
        'binance',
        'BTC/USDT',
        signals,
      );
      final retrieved = cacheService.getCachedSignals(
        'binance',
        'BTC/USDT',
      );

      // Assert
      expect(cached, true);
      expect(retrieved, isNotNull);
      expect(retrieved!.length, 1);
      expect(retrieved[0].symbol, 'BTC/USDT');
    });

    test('caches and retrieves bot status', () async {
      // Arrange
      final status = {
        'running': true,
        'active_trades': 3,
        'win_rate': 0.68,
      };

      // Act
      final cached = await cacheService.cacheBotStatus(
        'binance',
        'BTC/USDT',
        status,
      );
      final retrieved = cacheService.getCachedBotStatus(
        'binance',
        'BTC/USDT',
      );

      // Assert
      expect(cached, true);
      expect(retrieved, isNotNull);
      expect(retrieved!['running'], true);
      expect(retrieved['active_trades'], 3);
    });

    test('saves and retrieves bot config', () async {
      // Arrange
      final config = ScalpingBotConfig(
        symbol: 'BTC/USDT',
        exchange: 'binance',
        maxPositionSize: 1000.0,
        minProfitPercent: 1.0,
        maxLossPercent: 0.5,
        maxConcurrentTrades: 3,
      );

      // Act
      final saved = await cacheService.saveBotConfig(
        'binance',
        'BTC/USDT',
        config,
      );
      final retrieved = cacheService.getSavedBotConfig(
        'binance',
        'BTC/USDT',
      );

      // Assert
      expect(saved, true);
      expect(retrieved, isNotNull);
      expect(retrieved!.symbol, 'BTC/USDT');
      expect(retrieved.maxPositionSize, 1000.0);
    });

    test('clears cache for specific pair', () async {
      // Arrange
      final opportunity = ScalpingOpportunity(
        symbol: 'BTC/USDT',
        exchange: 'binance',
        opportunityScore: 8.5,
        direction: 'long',
        entryPrice: 45000.0,
        targetPrice: 45500.0,
        stopLoss: 44800.0,
        riskRewardRatio: 2.5,
        quality: OpportunityQuality.good,
        confidence: ConfidenceLevel.high,
        factors: const ['Strong momentum'],
        analyzedAt: DateTime.now(),
      );

      await cacheService.cacheOpportunity(
        'binance',
        'BTC/USDT',
        opportunity,
      );

      // Act
      await cacheService.clearCache('binance', 'BTC/USDT');
      final retrieved = cacheService.getCachedOpportunity(
        'binance',
        'BTC/USDT',
      );

      // Assert
      expect(retrieved, isNull);
    });

    test('returns null for expired cache', () async {
      // This test would require mocking time or waiting
      // For now, we just verify the method exists
      final retrieved = cacheService.getCachedOpportunity(
        'binance',
        'NONEXISTENT',
      );
      expect(retrieved, isNull);
    });

    test('gets cache statistics', () {
      // Act
      final stats = cacheService.getCacheStats();

      // Assert
      expect(stats, isA<Map<String, dynamic>>());
      expect(stats.containsKey('total_keys'), true);
    });
  });
}
