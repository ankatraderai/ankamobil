import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuri_crypto/widgets/scalping_widgets.dart';
import 'package:kuri_crypto/providers/scalping_provider.dart';
import 'package:kuri_crypto/models/scalping_opportunity.dart';

void main() {
  group('ScalpingOpportunityCard', () {
    testWidgets('displays loading state', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: ScalpingOpportunityCard(
                exchange: 'binance',
                pair: 'BTC/USDT',
              ),
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('displays opportunity data when loaded', (tester) async {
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
        factors: const ['Strong momentum', 'Volume spike'],
        analyzedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            scalpingOpportunityProviderProvider(
              const ScalpingOpportunityParams(
                exchange: 'binance',
                pair: 'BTC/USDT',
              ),
            ).overrideWith((ref) => AsyncValue.data(mockOpportunity)),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: ScalpingOpportunityCard(
                exchange: 'binance',
                pair: 'BTC/USDT',
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('8.5'), findsOneWidget);
      expect(find.textContaining('LONG'), findsOneWidget);
    });

    testWidgets('displays error state', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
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
          child: MaterialApp(
            home: Scaffold(
              body: ScalpingOpportunityCard(
                exchange: 'binance',
                pair: 'BTC/USDT',
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.error), findsOneWidget);
    });
  });

  group('ScalpingBotControl', () {
    testWidgets('displays bot status', (tester) async {
      final mockStatus = {
        'running': true,
        'uptime': '2h 30m',
        'active_trades': 3,
      };

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            scalpingBotStatusProviderProvider(
              const ScalpingBotParams(
                exchange: 'binance',
                pair: 'BTC/USDT',
              ),
            ).overrideWith((ref) => AsyncValue.data(mockStatus)),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: ScalpingBotControl(
                exchange: 'binance',
                pair: 'BTC/USDT',
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('RUNNING'), findsOneWidget);
      expect(find.text('2h 30m'), findsOneWidget);
    });

    testWidgets('shows configure button when bot is stopped', (tester) async {
      final mockStatus = {
        'running': false,
        'uptime': null,
        'active_trades': 0,
      };

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            scalpingBotStatusProviderProvider(
              const ScalpingBotParams(
                exchange: 'binance',
                pair: 'BTC/USDT',
              ),
            ).overrideWith((ref) => AsyncValue.data(mockStatus)),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: ScalpingBotControl(
                exchange: 'binance',
                pair: 'BTC/USDT',
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('STOPPED'), findsOneWidget);
      expect(find.text('Configure & Start'), findsOneWidget);
    });
  });

  group('ScalpingMetricsDisplay', () {
    testWidgets('displays metrics data', (tester) async {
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
            scalpingBotMetricsProviderProvider(
              const ScalpingBotParams(
                exchange: 'binance',
                pair: 'BTC/USDT',
              ),
            ).overrideWith((ref) => AsyncValue.data(mockMetrics)),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: ScalpingMetricsDisplay(
                exchange: 'binance',
                pair: 'BTC/USDT',
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('47'), findsOneWidget);
      expect(find.text('68%'), findsOneWidget);
      expect(find.textContaining('\$1,245.50'), findsOneWidget);
    });

    testWidgets('displays zero state when no trades', (tester) async {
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

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            scalpingBotMetricsProviderProvider(
              const ScalpingBotParams(
                exchange: 'binance',
                pair: 'BTC/USDT',
              ),
            ).overrideWith((ref) => AsyncValue.data(mockMetrics)),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: ScalpingMetricsDisplay(
                exchange: 'binance',
                pair: 'BTC/USDT',
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('0'), findsWidgets);
      expect(find.text('0%'), findsOneWidget);
    });
  });
}
