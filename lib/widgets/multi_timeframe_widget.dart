import 'package:flutter/material.dart';
import 'package:kuri_crypto/models/technical_indicators.dart';

/// Widget that displays multi-timeframe analysis
///
/// Shows:
/// - Analysis for multiple timeframes (1m, 5m, 15m, 1h, 4h)
/// - RSI, MACD, and other indicators for each timeframe
/// - Trend signals for each timeframe
///
/// Color-coded signals based on indicator values
class MultiTimeframeWidget extends StatelessWidget {
  /// Map of timeframe to technical indicators
  final Map<String, TechnicalIndicators> technicalIndicators;

  const MultiTimeframeWidget({
    super.key,
    required this.technicalIndicators,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Sort timeframes in order
    final sortedTimeframes = _sortTimeframes(technicalIndicators.keys.toList());

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Row(
              children: [
                Icon(
                  Icons.timeline,
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Multi-Timeframe Analysis',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Timeframe rows
            if (sortedTimeframes.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(
                    'No timeframe data available',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              ...sortedTimeframes.asMap().entries.map((entry) {
                final index = entry.key;
                final timeframe = entry.value;
                final indicators = technicalIndicators[timeframe]!;

                return Column(
                  children: [
                    _TimeframeRow(
                      timeframe: timeframe,
                      indicators: indicators,
                    ),
                    if (index < sortedTimeframes.length - 1)
                      const Divider(height: 20),
                  ],
                );
              }),
          ],
        ),
      ),
    );
  }

  List<String> _sortTimeframes(List<String> timeframes) {
    final order = ['1m', '5m', '15m', '1h', '4h', '1d'];
    timeframes.sort((a, b) {
      final aIndex = order.indexOf(a);
      final bIndex = order.indexOf(b);
      if (aIndex == -1 && bIndex == -1) return 0;
      if (aIndex == -1) return 1;
      if (bIndex == -1) return -1;
      return aIndex.compareTo(bIndex);
    });
    return timeframes;
  }
}

/// Row widget for displaying a single timeframe's analysis
class _TimeframeRow extends StatelessWidget {
  final String timeframe;
  final TechnicalIndicators indicators;

  const _TimeframeRow({
    required this.timeframe,
    required this.indicators,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeframe header
        Text(
          timeframe.toUpperCase(),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 12),

        // Indicators
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            if (indicators.rsi != null)
              _IndicatorChip(
                label: 'RSI',
                value: indicators.rsi!.toStringAsFixed(1),
                signal: _getRSISignal(indicators.rsi!),
                color: _getRSIColor(indicators.rsi!),
              ),
            if (indicators.macd != null)
              _IndicatorChip(
                label: 'MACD',
                value: indicators.macd!.tradingSignal,
                signal: indicators.macd!.tradingSignal,
                color: indicators.macd!.isBullish ? Colors.green : Colors.red,
              ),
            if (indicators.bollingerBands != null)
              _IndicatorChip(
                label: 'BB',
                value: indicators.bollingerBands!.signal,
                signal: indicators.bollingerBands!.signal,
                color: _getBBColor(indicators.bollingerBands!.signal),
              ),
            // Additional indicators from MCP tools
            if (indicators.ema != null)
              _IndicatorChip(
                label: 'EMA',
                value: indicators.ema!.toStringAsFixed(2),
                signal: _getEMASignal(
                    indicators.ema!, indicators.currentPrice ?? 0),
                color:
                    _getEMAColor(indicators.ema!, indicators.currentPrice ?? 0),
              ),
            if (indicators.sma != null)
              _IndicatorChip(
                label: 'SMA',
                value: indicators.sma!.toStringAsFixed(2),
                signal: _getSMASignal(
                    indicators.sma!, indicators.currentPrice ?? 0),
                color:
                    _getSMAColor(indicators.sma!, indicators.currentPrice ?? 0),
              ),
            if (indicators.atr != null)
              _IndicatorChip(
                label: 'ATR',
                value: indicators.atr!.toStringAsFixed(4),
                signal: 'VOL',
                color: _getATRColor(indicators.atr!),
              ),
            if (indicators.stochastic != null)
              _IndicatorChip(
                label: 'STOCH',
                value:
                    indicators.stochastic!['k']?.toStringAsFixed(1) ?? 'N/A',
                signal: _getStochasticSignal(indicators.stochastic!),
                color: _getStochasticColor(indicators.stochastic!),
              ),
            if (indicators.adx != null)
              _IndicatorChip(
                label: 'ADX',
                value: indicators.adx!.toStringAsFixed(1),
                signal: _getADXSignal(indicators.adx!),
                color: _getADXColor(indicators.adx!),
              ),
            if (indicators.cci != null)
              _IndicatorChip(
                label: 'CCI',
                value: indicators.cci!.toStringAsFixed(1),
                signal: _getCCISignal(indicators.cci!),
                color: _getCCIColor(indicators.cci!),
              ),
            if (indicators.williamsR != null)
              _IndicatorChip(
                label: 'WR',
                value: indicators.williamsR!.toStringAsFixed(1),
                signal: _getWilliamsRSignal(indicators.williamsR!),
                color: _getWilliamsRColor(indicators.williamsR!),
              ),
          ],
        ),
      ],
    );
  }

  Color _getRSIColor(double rsi) {
    if (rsi > 70) return Colors.red;
    if (rsi < 30) return Colors.green;
    return Colors.blue;
  }

  String _getRSISignal(double rsi) {
    if (rsi > 70) return 'SELL';
    if (rsi < 30) return 'BUY';
    return 'HOLD';
  }

  Color _getBBColor(String signal) {
    switch (signal.toLowerCase()) {
      case 'sell':
        return Colors.red;
      case 'buy':
        return Colors.green;
      default:
        return Colors.blue;
    }
  }

  // EMA Signal Methods
  String _getEMASignal(double ema, double currentPrice) {
    if (currentPrice > ema) return 'BUY';
    if (currentPrice < ema) return 'SELL';
    return 'HOLD';
  }

  Color _getEMAColor(double ema, double currentPrice) {
    if (currentPrice > ema) return Colors.green;
    if (currentPrice < ema) return Colors.red;
    return Colors.blue;
  }

  // SMA Signal Methods
  String _getSMASignal(double sma, double currentPrice) {
    if (currentPrice > sma) return 'BUY';
    if (currentPrice < sma) return 'SELL';
    return 'HOLD';
  }

  Color _getSMAColor(double sma, double currentPrice) {
    if (currentPrice > sma) return Colors.green;
    if (currentPrice < sma) return Colors.red;
    return Colors.blue;
  }

  // ATR Signal Methods
  Color _getATRColor(double atr) {
    // ATR indicates volatility - higher values = higher volatility
    if (atr > 0.02) return Colors.red; // High volatility
    if (atr > 0.01) return Colors.orange; // Medium volatility
    return Colors.green; // Low volatility
  }

  // Stochastic Signal Methods
  String _getStochasticSignal(Map<String, double> stochastic) {
    final k = stochastic['k'] ?? 0;
    if (k > 80) return 'SELL';
    if (k < 20) return 'BUY';
    return 'HOLD';
  }

  Color _getStochasticColor(Map<String, double> stochastic) {
    final k = stochastic['k'] ?? 0;
    if (k > 80) return Colors.red;
    if (k < 20) return Colors.green;
    return Colors.blue;
  }

  // ADX Signal Methods
  String _getADXSignal(double adx) {
    if (adx > 25) return 'TREND';
    if (adx > 20) return 'WEAK';
    return 'RANGE';
  }

  Color _getADXColor(double adx) {
    if (adx > 25) return Colors.green; // Strong trend
    if (adx > 20) return Colors.orange; // Weak trend
    return Colors.red; // No trend/ranging
  }

  // CCI Signal Methods
  String _getCCISignal(double cci) {
    if (cci > 100) return 'SELL';
    if (cci < -100) return 'BUY';
    return 'HOLD';
  }

  Color _getCCIColor(double cci) {
    if (cci > 100) return Colors.red;
    if (cci < -100) return Colors.green;
    return Colors.blue;
  }

  // Williams %R Signal Methods
  String _getWilliamsRSignal(double williamsR) {
    if (williamsR > -20) return 'SELL';
    if (williamsR < -80) return 'BUY';
    return 'HOLD';
  }

  Color _getWilliamsRColor(double williamsR) {
    if (williamsR > -20) return Colors.red;
    if (williamsR < -80) return Colors.green;
    return Colors.blue;
  }
}

/// Chip widget for displaying an indicator
class _IndicatorChip extends StatelessWidget {
  final String label;
  final String value;
  final String signal;
  final Color color;

  const _IndicatorChip({
    required this.label,
    required this.value,
    required this.signal,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
