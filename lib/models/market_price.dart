/// Market Price Model
///
/// Represents real-time cryptocurrency market price data from WebSocket
library;

/// Market price data from WebSocket
class MarketPrice {
  /// Trading pair symbol (e.g., "BTC-USDT")
  final String symbol;

  /// Current market price
  final double price;

  /// Best bid price (optional)
  final double? bid;

  /// Best ask price (optional)
  final double? ask;

  /// 24-hour trading volume (optional)
  final double? volume24h;

  /// 24-hour price change in absolute value (optional)
  final double? change24h;

  /// 24-hour price change in percentage (optional)
  final double? change24hPercent;

  /// 24-hour high price (optional)
  final double? high24h;

  /// 24-hour low price (optional)
  final double? low24h;

  /// Last update timestamp
  final String lastUpdate;

  /// Price source (e.g., "kucoin", "binance")
  final String source;

  MarketPrice({
    required this.symbol,
    required this.price,
    this.bid,
    this.ask,
    this.volume24h,
    this.change24h,
    this.change24hPercent,
    this.high24h,
    this.low24h,
    required this.lastUpdate,
    required this.source,
  });

  factory MarketPrice.fromJson(Map<String, dynamic> json) {
    return MarketPrice(
      symbol: json['symbol'] as String,
      price: (json['price'] as num).toDouble(),
      bid: json['bid'] != null ? (json['bid'] as num).toDouble() : null,
      ask: json['ask'] != null ? (json['ask'] as num).toDouble() : null,
      volume24h: json['volume_24h'] != null
          ? (json['volume_24h'] as num).toDouble()
          : null,
      change24h: json['change_24h'] != null
          ? (json['change_24h'] as num).toDouble()
          : null,
      change24hPercent: json['change_24h_percent'] != null
          ? (json['change_24h_percent'] as num).toDouble()
          : null,
      high24h: json['high_24h'] != null
          ? (json['high_24h'] as num).toDouble()
          : null,
      low24h:
          json['low_24h'] != null ? (json['low_24h'] as num).toDouble() : null,
      lastUpdate: json['last_update'] as String,
      source: json['source'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'price': price,
      if (bid != null) 'bid': bid,
      if (ask != null) 'ask': ask,
      if (volume24h != null) 'volume_24h': volume24h,
      if (change24h != null) 'change_24h': change24h,
      if (change24hPercent != null) 'change_24h_percent': change24hPercent,
      if (high24h != null) 'high_24h': high24h,
      if (low24h != null) 'low_24h': low24h,
      'last_update': lastUpdate,
      'source': source,
    };
  }

  /// Get last update as DateTime
  DateTime get lastUpdateTime => DateTime.parse(lastUpdate);

  /// Check if price data is fresh (< 30 seconds old)
  bool get isFresh {
    final age = DateTime.now().difference(lastUpdateTime);
    return age.inSeconds < 30;
  }

  /// Get age of price data
  Duration get age => DateTime.now().difference(lastUpdateTime);

  /// Check if price is going up (positive change)
  bool get isPositive => (change24hPercent ?? 0) >= 0;

  /// Get formatted price string
  String get formattedPrice {
    if (price >= 1000) {
      return '\${price.toStringAsFixed(2)}';
    } else if (price >= 1) {
      return '\${price.toStringAsFixed(4)}';
    } else {
      return '\${price.toStringAsFixed(6)}';
    }
  }

  /// Get formatted change percentage string
  String get formattedChangePercent {
    if (change24hPercent == null) return '';
    final sign = change24hPercent! >= 0 ? '+' : '';
    return '$sign${change24hPercent!.toStringAsFixed(2)}%';
  }

  @override
  String toString() {
    return 'MarketPrice(symbol: $symbol, price: $price, change: $change24hPercent%, source: $source)';
  }
}
