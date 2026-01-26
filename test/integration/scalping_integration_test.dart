import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuri_crypto/screens/scalping_screen.dart';
import 'package:kuri_crypto/providers/scalping_provider.dart';
import 'package:kuri_crypto/providers/selected_symbol_provider.dart';
import 'package:kuri_crypto/models/scalping_opportunity.dart';

void main() {
  group('Scalping Screen Integration Tests', () {
    testWidgets('complete scalping workflow', (tester) async {
      // Setup mock data
      final mockOpportunity = ScalpingOpportunity(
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

      final mockBotStatus = {
        'running': false,
        'uptime': null,
        'active_trades': 0,
        'total_trades': 0,
        'win_rate': 0.0,
        'total_pnl': 0.0,
      };

      final mockMetrics = {
        'total_trades': 0,
        'active_trades': 0,
        'win_rate': 0.0,
        'total_pnl': 0.0,
        'daily_pnl': 0.0,
        'avg_profit': 0.0,
        'avg_loss': 0.0,
        'avg_duration_seconds': 0,
        'last_trade_time': null,
        'running': false,
      };

      // Build app with mocked providers
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            selectedSymbolProvider.overrideWith((ref) => 'BTC/USDT'),
            selectedExchangeProvider.overrideWith((ref) => 'binance'),
            scalpingOpportunityProviderProvider(
              const ScalpingOpportunityParams(
                exchange: 'binance',
                pair: 'BTC/USDT',
              ),
            ).overrideWith((ref) => AsyncValue.data(mockOpportunity)),
            scalpingBotStatusProviderProvider(
              const ScalpingBotParams(
                exchange: 'binance',
                pair: 'BTC/USDT',
              ),
            ).overrideWith((ref) => AsyncValue.data(mockBotStatus)),
            scalpingBotMetricsProviderProvider(
              const ScalpingBotParams(
                exchange: 'binance',
                pair: 'BTC/USDT',
              ),
            ).overrideWith((ref) => AsyncValue.data(mockMetrics)),
          ],
          child: const MaterialApp(
            home: ScalpingScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify screen loaded
      expect(find.text('Scalping - BTC/USDT'), findsOneWidget);

      // Verify opportunity section
      expect(find.text('Opportunity Analysis'), findsOneWidget);
      expect(find.text('8.5'), findsOneWidget);

      // Verify bot control section
      expect(find.text('Scalping Bot'), findsOneWidget);
      expect(find.text('STOPPED'), findsOneWidget);

      // Verify metrics section
      expect(find.text('Performance Metrics'), findsOneWidget);

      // Test refresh button
      final refreshButton = find.byIcon(Icons.refresh).first;
      await tester.tap(refreshButton);
      await tester.pumpAndSettle();

      // Verify refresh worked (no errors)
      expect(find.byType(ScalpingScreen), findsOneWidget);
    });

    testWidgets('displays running bot state correctly', (tester) async {
      final mockBotStatus = {
        'running': true,
        'uptime': '2h 30m',
        'active_trades': 3,
        'total_trades': 47,
        'win_rate': 0.68,
        'total_pnl': 1245.50,
      };

      final mockMetrics = {
        'total_trades': 47,
        'active_trades': 3,
        'win_rate': 0.68,
        'total_pnl': 1245.50,
        'daily_pnl': 234.50,
        'avg_profit': 45.20,
        'avg_loss': -22.10,
        'avg_duration_seconds': 204,
        'last_trade_time': DateTime.now().toIso8601String(),
        'running': true,
      };

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            selectedSymbolProvider.overrideWith((ref) => 'BTC/USDT'),
            selectedExchangeProvider.overrideWith((ref) => 'binance'),
            scalpingBotStatusProviderProvider(
              const ScalpingBotParams(
                exchange: 'binance',
                pair: 'BTC/USDT',
              ),
            ).overrideWith((ref) => AsyncValue.data(mockBotStatus)),
            scalpingBotMetricsProviderProvider(
              const ScalpingBotParams(
                exchange: 'binance',
                pair: 'BTC/USDT',
              ),
            ).overrideWith((ref) => AsyncValue.data(mockMetrics)),
          ],
          child: const MaterialApp(
            home: ScalpingScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify running state
      expect(find.text('RUNNING'), findsOneWidget);
      expect(find.text('2h 30m'), findsOneWidget);
      expect(find.text('47'), findsOneWidget);
      expect(find.text('68%'), findsOneWidget);
    });

    testWidgets('handles error states gracefully', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            selectedSymbolProvider.overrideWith((ref) => 'BTC/USDT'),
            selectedExchangeProvider.overrideWith((ref) => 'binance'),
            scalpingOpportunityProviderProvider(
              const ScalpingOpportunityParams(
                exchange: 'binance',
                pair: 'BTC/USDT',
              ),
            ).overrideWith(
              (ref) => AsyncValue.error(
                Exception('Network error'),
                StackTrace.current,
              ),
            ),
          ],
          child: const MaterialApp(
            home: ScalpingScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify error is displayed
      expect(find.byIcon(Icons.error), findsWidgets);
      expect(find.textContaining('Error'), findsWidgets);
    });

    testWidgets('scrolls through all sections', (tester) async {
      final mockOpportunity = ScalpingOpportunity(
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

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            selectedSymbolProvider.overrideWith((ref) => 'BTC/USDT'),
            selectedExchangeProvider.overrideWith((ref) => 'binance'),
            scalpingOpportunityProviderProvider(
              const ScalpingOpportunityParams(
                exchange: 'binance',
                pair: 'BTC/USDT',
              ),
            ).overrideWith((ref) => AsyncValue.data(mockOpportunity)),
          ],
          child: const MaterialApp(
            home: ScalpingScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Scroll to bottom
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -1000),
      );
      await tester.pumpAndSettle();

      // Verify we can see bottom sections
      expect(find.text('Trade History'), findsOneWidget);
      expect(find.text('Performance'), findsOneWidget);
    });
  });
}
