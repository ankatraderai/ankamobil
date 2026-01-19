import 'package:flutter_test/flutter_test.dart';
import 'package:kuri_crypto/services/mcp_backtesting_service.dart';
import 'package:kuri_crypto/services/mcp_tools_service.dart';
import 'package:kuri_crypto/services/mcp_service.dart';
import 'package:kuri_crypto/models/backtest.dart';

void main() {
  group('MCPBacktestingService', () {
    test('convertMCPBacktestResult should convert MCP result to BacktestResult',
        () {
      // Arrange
      final mcpService = MCPService();
      final mcpTools = MCPToolsService(mcpService);
      final service = MCPBacktestingService(mcpTools);

      final mcpResult = {
        'id': 'test-backtest-001',
        'metrics': {
          'total_trades': 100,
          'winning_trades': 60,
          'losing_trades': 40,
          'win_rate': 60.0,
          'total_pnl': 1500.0,
          'total_pnl_percent': 15.0,
          'avg_win': 50.0,
          'avg_loss': -30.0,
          'largest_win': 200.0,
          'largest_loss': -150.0,
          'profit_factor': 2.5,
          'sharpe_ratio': 1.8,
          'max_drawdown': 500.0,
          'max_drawdown_percent': 5.0,
          'recovery_factor': 3.0,
          'max_consecutive_wins': 5,
          'max_consecutive_losses': 3,
        },
        'trades': [
          {
            'entry_time': '2024-01-01T10:00:00Z',
            'exit_time': '2024-01-01T11:00:00Z',
            'entry_price': 50000.0,
            'exit_price': 50500.0,
            'side': 'long',
            'quantity': 0.1,
            'pnl': 50.0,
            'pnl_percent': 1.0,
            'exit_reason': 'take_profit',
          }
        ],
        'equity_curve': [
          {
            'timestamp': '2024-01-01T10:00:00Z',
            'equity': 10000.0,
          }
        ],
      };

      final config = BacktestConfig(
        symbol: 'BTCUSDT',
        strategy: 'rsi_scalping',
        startDate: DateTime(2024, 1, 1),
        endDate: DateTime(2024, 1, 31),
        initialCapital: 10000.0,
      );

      // Act
      final result = service.convertMCPBacktestResult(mcpResult, config);

      // Assert
      expect(result, isA<BacktestResult>());
      expect(result.id, equals('test-backtest-001'));
      expect(result.metrics.totalTrades, equals(100));
      expect(result.metrics.winRate, equals(60.0));
      expect(result.trades, hasLength(1));
      expect(result.equityCurve, hasLength(1));
      expect(result.config.symbol, equals('BTCUSDT'));
    });

    test('getAvailableStrategies should return list of strategies', () async {
      // Arrange
      final mcpService = MCPService();
      final mcpTools = MCPToolsService(mcpService);
      final service = MCPBacktestingService(mcpTools);

      // Act
      final strategies = await service.getAvailableStrategies();

      // Assert
      expect(strategies, isA<List<String>>());
      expect(strategies, contains('rsi_scalping'));
      expect(strategies, contains('macd_crossover'));
      expect(strategies, contains('bollinger_bands'));
    });
  });
}
