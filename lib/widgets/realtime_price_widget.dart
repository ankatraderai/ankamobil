/// Real-time Price Display Widget
///
/// Displays cryptocurrency prices with real-time updates via WebSocket.
/// Shows price changes, trends, and connection status.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/market_price_provider.dart';
import '../providers/websocket_provider.dart';
import '../models/websocket_event.dart';
import '../models/market_price.dart';

/// Real-time price display widget
class RealtimePriceWidget extends ConsumerStatefulWidget {
  /// Trading pair symbol (e.g., "BTC-USDT")
  final String symbol;

  /// Display format for the price
  final PriceDisplayFormat format;

  /// Whether to show change indicators
  final bool showChangeIndicator;

  /// Whether to show timestamp
  final bool showTimestamp;

  /// Text style for the price
  final TextStyle? priceStyle;

  /// Text style for the change
  final TextStyle? changeStyle;

  const RealtimePriceWidget({
    super.key,
    required this.symbol,
    this.format = PriceDisplayFormat.full,
    this.showChangeIndicator = true,
    this.showTimestamp = false,
    this.priceStyle,
    this.changeStyle,
  });

  @override
  ConsumerState<RealtimePriceWidget> createState() =>
      _RealtimePriceWidgetState();
}

class _RealtimePriceWidgetState extends ConsumerState<RealtimePriceWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  double? _previousPrice;
  Color? _flashColor;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final marketPrices = ref.watch(marketPriceProvider);
    final connectionState = ref.watch(websocketConnectionStateProvider);

    final marketPrice = marketPrices[widget.symbol];

    // Trigger animation on price change
    if (marketPrice != null &&
        _previousPrice != null &&
        marketPrice.price != _previousPrice) {
      _triggerPriceChangeAnimation(marketPrice.price);
    }
    _previousPrice = marketPrice?.price;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _flashColor?.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
              border: _flashColor != null
                  ? Border.all(color: _flashColor!.withValues(alpha: 0.3))
                  : null,
            ),
            child: _buildPriceContent(
              context,
              theme,
              marketPrice,
              connectionState,
            ),
          ),
        );
      },
    );
  }

  Widget _buildPriceContent(
    BuildContext context,
    ThemeData theme,
    MarketPrice? marketPrice,
    WebSocketConnectionState connectionState,
  ) {
    // Special case for stablecoins (USDT, USDC, etc.)
    if (_isStablecoin(widget.symbol)) {
      return _buildStablecoinPrice(theme);
    }

    if (marketPrice == null) {
      return _buildLoadingState(theme, connectionState);
    }

    switch (widget.format) {
      case PriceDisplayFormat.compact:
        return _buildCompactPrice(theme, marketPrice);
      case PriceDisplayFormat.full:
        return _buildFullPrice(theme, marketPrice);
      case PriceDisplayFormat.minimal:
        return _buildMinimalPrice(theme, marketPrice);
    }
  }

  Widget _buildLoadingState(
      ThemeData theme, WebSocketConnectionState connectionState) {
    String message;
    Color color;

    switch (connectionState) {
      case WebSocketConnectionState.connecting:
        message = 'Connecting...';
        color = Colors.orange;
        break;
      case WebSocketConnectionState.connected:
        message = 'Loading...';
        color = theme.colorScheme.onSurfaceVariant;
        break;
      case WebSocketConnectionState.unavailable:
        message = 'HTTP Mode';
        color = Colors.grey;
        break;
      case WebSocketConnectionState.error:
      case WebSocketConnectionState.disconnected:
        message = 'Offline';
        color = Colors.red;
        break;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 12,
          height: 12,
          child: connectionState == WebSocketConnectionState.connecting
              ? CircularProgressIndicator(
                  strokeWidth: 2,
                  color: color,
                )
              : Icon(
                  Icons.wifi_off,
                  size: 12,
                  color: color,
                ),
        ),
        const SizedBox(width: 4),
        Text(
          message,
          style: (widget.priceStyle ?? theme.textTheme.bodyMedium)?.copyWith(
            color: color,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildCompactPrice(ThemeData theme, MarketPrice marketPrice) {
    return Text(
      _formatPrice(marketPrice.price),
      style: widget.priceStyle ??
          theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: _getPriceColor(theme, marketPrice),
          ),
    );
  }

  Widget _buildMinimalPrice(ThemeData theme, MarketPrice marketPrice) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _formatPrice(marketPrice.price),
          style: widget.priceStyle ??
              theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
        if (widget.showChangeIndicator && _flashColor != null) ...[
          const SizedBox(width: 4),
          Icon(
            _flashColor == Colors.green
                ? Icons.arrow_upward
                : Icons.arrow_downward,
            size: 12,
            color: _flashColor,
          ),
        ],
      ],
    );
  }

  Widget _buildFullPrice(ThemeData theme, MarketPrice marketPrice) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _formatPrice(marketPrice.price),
              style: widget.priceStyle ??
                  theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: _getPriceColor(theme, marketPrice),
                  ),
            ),
            if (widget.showChangeIndicator &&
                marketPrice.change24hPercent != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: (marketPrice.isPositive ? Colors.green : Colors.red)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      marketPrice.isPositive
                          ? Icons.trending_up
                          : Icons.trending_down,
                      size: 12,
                      color: marketPrice.isPositive ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      marketPrice.formattedChangePercent,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color:
                            marketPrice.isPositive ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        if (widget.showTimestamp) ...[
          const SizedBox(height: 2),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                marketPrice.isFresh ? Icons.circle : Icons.circle_outlined,
                size: 8,
                color: marketPrice.isFresh ? Colors.green : Colors.orange,
              ),
              const SizedBox(width: 4),
              Text(
                _formatTimestamp(marketPrice.lastUpdateTime),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  void _triggerPriceChangeAnimation(double newPrice) {
    if (_previousPrice == null) return;

    // Determine flash color based on price change
    _flashColor = newPrice > _previousPrice! ? Colors.green : Colors.red;

    // Trigger scale animation
    _animationController.forward().then((_) {
      _animationController.reverse().then((_) {
        if (mounted) {
          setState(() {
            _flashColor = null;
          });
        }
      });
    });
  }

  Color? _getPriceColor(ThemeData theme, MarketPrice marketPrice) {
    if (_flashColor != null) return _flashColor;
    if (marketPrice.change24hPercent != null) {
      return marketPrice.isPositive ? Colors.green : Colors.red;
    }
    return theme.colorScheme.onSurface;
  }

  String _formatPrice(double price) {
    if (price >= 1000) {
      return price.toStringAsFixed(2);
    } else if (price >= 1) {
      return price.toStringAsFixed(4);
    } else {
      return price.toStringAsFixed(6);
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.inSeconds < 60) {
      return '${diff.inSeconds}s ago';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else {
      return '${diff.inHours}h ago';
    }
  }

  /// Check if symbol is a stablecoin
  bool _isStablecoin(String symbol) {
    final stablecoins = ['USDT-USDT', 'USDC-USDC', 'DAI-DAI', 'BUSD-BUSD'];
    return stablecoins.contains(symbol);
  }

  /// Build stablecoin price display (always $1.00)
  Widget _buildStablecoinPrice(ThemeData theme) {
    switch (widget.format) {
      case PriceDisplayFormat.minimal:
        return Text(
          '\$1.00',
          style: widget.priceStyle ??
              theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        );
      case PriceDisplayFormat.compact:
        return Text(
          '\$1.00',
          style: widget.priceStyle ??
              theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        );
      case PriceDisplayFormat.full:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '\$1.00',
              style: widget.priceStyle ??
                  theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            if (widget.showTimestamp) ...[
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle,
                    size: 8,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Stablecoin',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
    }
  }
}

/// Price display format options
enum PriceDisplayFormat {
  /// Minimal display - just price with small change indicator
  minimal,

  /// Compact display - price with basic styling
  compact,

  /// Full display - price with change indicator and timestamp
  full,
}

/// Real-time price ticker widget for multiple symbols
class RealtimePriceTicker extends ConsumerWidget {
  /// List of symbols to display
  final List<String> symbols;

  /// Scroll direction
  final Axis scrollDirection;

  /// Whether to auto-scroll
  final bool autoScroll;

  const RealtimePriceTicker({
    super.key,
    required this.symbols,
    this.scrollDirection = Axis.horizontal,
    this.autoScroll = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (symbols.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: scrollDirection == Axis.horizontal ? 40 : null,
      child: ListView.separated(
        scrollDirection: scrollDirection,
        itemCount: symbols.length,
        separatorBuilder: (context, index) => const SizedBox(
          width: 16,
          height: 8,
        ),
        itemBuilder: (context, index) {
          final symbol = symbols[index];
          return RealtimePriceWidget(
            symbol: symbol,
            format: PriceDisplayFormat.compact,
            showChangeIndicator: true,
          );
        },
      ),
    );
  }
}

/// Real-time price card with detailed information
class RealtimePriceCard extends ConsumerWidget {
  /// Trading pair symbol
  final String symbol;

  /// Card title (optional)
  final String? title;

  /// Whether to show additional metrics
  final bool showMetrics;

  const RealtimePriceCard({
    super.key,
    required this.symbol,
    this.title,
    this.showMetrics = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final marketPrices = ref.watch(marketPriceProvider);
    final marketPrice = marketPrices[symbol];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Text(
                title ?? '',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
            ],
            RealtimePriceWidget(
              symbol: symbol,
              format: PriceDisplayFormat.full,
              showChangeIndicator: true,
              showTimestamp: true,
            ),
            if (showMetrics && marketPrice != null) ...[
              const SizedBox(height: 12),
              _buildMetrics(theme, marketPrice),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMetrics(ThemeData theme, MarketPrice marketPrice) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Source:',
              style: theme.textTheme.bodySmall,
            ),
            Text(
              marketPrice.source.replaceAll('_', ' ').toUpperCase(),
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Freshness:',
              style: theme.textTheme.bodySmall,
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  marketPrice.isFresh ? Icons.check_circle : Icons.warning,
                  size: 12,
                  color: marketPrice.isFresh ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 4),
                Text(
                  marketPrice.isFresh ? 'Fresh' : 'Stale',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: marketPrice.isFresh ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
