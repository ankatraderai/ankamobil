/// Scalping Cache Service
///
/// Provides caching functionality for scalping data to reduce
/// backend calls and improve performance.
library;

import 'dart:convert';
import 'dart:developer' as developer;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/scalping_opportunity.dart';

/// Cache service for scalping data
///
/// Implements stale-while-revalidate pattern for optimal UX
class ScalpingCacheService {
  static final ScalpingCacheService _instance =
      ScalpingCacheService._internal();
  factory ScalpingCacheService() => _instance;
  ScalpingCacheService._internal();

  SharedPreferences? _prefs;
  bool _initialized = false;

  // Cache keys
  static const String _keyPrefix = 'scalping_';
  static const String _keyOpportunity = '${_keyPrefix}opportunity_';
  static const String _keySignals = '${_keyPrefix}signals_';
  static const String _keyBotStatus = '${_keyPrefix}bot_status_';
  static const String _keyBotMetrics = '${_keyPrefix}bot_metrics_';
  static const String _keyBotConfig = '${_keyPrefix}bot_config_';
  static const String _keyTimestamp = '_timestamp';

  // Cache durations
  static const Duration _opportunityCacheDuration = Duration(seconds: 30);
  static const Duration _signalsCacheDuration = Duration(seconds: 15);
  static const Duration _botStatusCacheDuration = Duration(seconds: 5);
  static const Duration _botMetricsCacheDuration = Duration(seconds: 2);

  /// Initialize the cache service
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      _prefs = await SharedPreferences.getInstance();
      _initialized = true;
      developer.log(
        'Scalping cache service initialized',
        name: 'ScalpingCacheService',
      );
    } catch (e) {
      developer.log(
        'Error initializing cache service: $e',
        name: 'ScalpingCacheService',
        error: e,
      );
    }
  }

  /// Ensure service is initialized
  Future<void> _ensureInitialized() async {
    if (!_initialized) {
      await initialize();
    }
  }

  /// Generate cache key for opportunity
  String _opportunityKey(String exchange, String pair) =>
      '$_keyOpportunity${exchange}_$pair';

  /// Generate cache key for signals
  String _signalsKey(String exchange, String pair) =>
      '$_keySignals${exchange}_$pair';

  /// Generate cache key for bot status
  String _botStatusKey(String exchange, String pair) =>
      '$_keyBotStatus${exchange}_$pair';

  /// Generate cache key for bot metrics
  String _botMetricsKey(String exchange, String pair) =>
      '$_keyBotMetrics${exchange}_$pair';

  /// Generate cache key for bot config
  String _botConfigKey(String exchange, String pair) =>
      '$_keyBotConfig${exchange}_$pair';

  /// Check if cached data is still valid
  bool _isCacheValid(String key, Duration maxAge) {
    final timestampKey = '$key$_keyTimestamp';
    final timestamp = _prefs?.getInt(timestampKey);
    if (timestamp == null) return false;

    final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final age = DateTime.now().difference(cacheTime);
    return age < maxAge;
  }

  /// Save data to cache with timestamp
  Future<bool> _saveToCache(String key, String data) async {
    await _ensureInitialized();
    if (_prefs == null) return false;

    try {
      final timestampKey = '$key$_keyTimestamp';
      await _prefs!.setString(key, data);
      await _prefs!.setInt(timestampKey, DateTime.now().millisecondsSinceEpoch);
      return true;
    } catch (e) {
      developer.log(
        'Error saving to cache: $e',
        name: 'ScalpingCacheService',
        error: e,
      );
      return false;
    }
  }

  /// Get data from cache
  String? _getFromCache(String key) {
    return _prefs?.getString(key);
  }

  /// Cache scalping opportunity
  Future<bool> cacheOpportunity(
    String exchange,
    String pair,
    ScalpingOpportunity opportunity,
  ) async {
    final key = _opportunityKey(exchange, pair);
    final data = jsonEncode(opportunity.toJson());
    return _saveToCache(key, data);
  }

  /// Get cached opportunity
  ScalpingOpportunity? getCachedOpportunity(String exchange, String pair) {
    final key = _opportunityKey(exchange, pair);
    if (!_isCacheValid(key, _opportunityCacheDuration)) return null;

    final data = _getFromCache(key);
    if (data == null) return null;

    try {
      final json = jsonDecode(data) as Map<String, dynamic>;
      return ScalpingOpportunity.fromJsonSafe(json);
    } catch (e) {
      developer.log(
        'Error parsing cached opportunity: $e',
        name: 'ScalpingCacheService',
        error: e,
      );
      return null;
    }
  }

  /// Cache scalping signals
  Future<bool> cacheSignals(
    String exchange,
    String pair,
    List<ScalpingSignal> signals,
  ) async {
    final key = _signalsKey(exchange, pair);
    final data = jsonEncode(signals.map((s) => s.toJson()).toList());
    return _saveToCache(key, data);
  }

  /// Get cached signals
  List<ScalpingSignal>? getCachedSignals(String exchange, String pair) {
    final key = _signalsKey(exchange, pair);
    if (!_isCacheValid(key, _signalsCacheDuration)) return null;

    final data = _getFromCache(key);
    if (data == null) return null;

    try {
      final json = jsonDecode(data) as List;
      return json
          .map((item) => ScalpingSignal.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      developer.log(
        'Error parsing cached signals: $e',
        name: 'ScalpingCacheService',
        error: e,
      );
      return null;
    }
  }

  /// Cache bot status
  Future<bool> cacheBotStatus(
    String exchange,
    String pair,
    Map<String, dynamic> status,
  ) async {
    final key = _botStatusKey(exchange, pair);
    final data = jsonEncode(status);
    return _saveToCache(key, data);
  }

  /// Get cached bot status
  Map<String, dynamic>? getCachedBotStatus(String exchange, String pair) {
    final key = _botStatusKey(exchange, pair);
    if (!_isCacheValid(key, _botStatusCacheDuration)) return null;

    final data = _getFromCache(key);
    if (data == null) return null;

    try {
      return jsonDecode(data) as Map<String, dynamic>;
    } catch (e) {
      developer.log(
        'Error parsing cached bot status: $e',
        name: 'ScalpingCacheService',
        error: e,
      );
      return null;
    }
  }

  /// Cache bot metrics
  Future<bool> cacheBotMetrics(
    String exchange,
    String pair,
    Map<String, dynamic> metrics,
  ) async {
    final key = _botMetricsKey(exchange, pair);
    final data = jsonEncode(metrics);
    return _saveToCache(key, data);
  }

  /// Get cached bot metrics
  Map<String, dynamic>? getCachedBotMetrics(String exchange, String pair) {
    final key = _botMetricsKey(exchange, pair);
    if (!_isCacheValid(key, _botMetricsCacheDuration)) return null;

    final data = _getFromCache(key);
    if (data == null) return null;

    try {
      return jsonDecode(data) as Map<String, dynamic>;
    } catch (e) {
      developer.log(
        'Error parsing cached bot metrics: $e',
        name: 'ScalpingCacheService',
        error: e,
      );
      return null;
    }
  }

  /// Save bot configuration (persists indefinitely)
  Future<bool> saveBotConfig(
    String exchange,
    String pair,
    ScalpingBotConfig config,
  ) async {
    final key = _botConfigKey(exchange, pair);
    final data = jsonEncode(config.toJson());
    await _ensureInitialized();
    if (_prefs == null) return false;

    try {
      await _prefs!.setString(key, data);
      developer.log(
        'Bot config saved for $exchange:$pair',
        name: 'ScalpingCacheService',
      );
      return true;
    } catch (e) {
      developer.log(
        'Error saving bot config: $e',
        name: 'ScalpingCacheService',
        error: e,
      );
      return false;
    }
  }

  /// Get saved bot configuration
  ScalpingBotConfig? getSavedBotConfig(String exchange, String pair) {
    final key = _botConfigKey(exchange, pair);
    final data = _getFromCache(key);
    if (data == null) return null;

    try {
      final json = jsonDecode(data) as Map<String, dynamic>;
      return ScalpingBotConfig.fromJson(json);
    } catch (e) {
      developer.log(
        'Error parsing saved bot config: $e',
        name: 'ScalpingCacheService',
        error: e,
      );
      return null;
    }
  }

  /// Clear all cached data for a specific pair
  Future<void> clearCache(String exchange, String pair) async {
    await _ensureInitialized();
    if (_prefs == null) return;

    final keys = [
      _opportunityKey(exchange, pair),
      _signalsKey(exchange, pair),
      _botStatusKey(exchange, pair),
      _botMetricsKey(exchange, pair),
    ];

    for (final key in keys) {
      await _prefs!.remove(key);
      await _prefs!.remove('$key$_keyTimestamp');
    }

    developer.log(
      'Cache cleared for $exchange:$pair',
      name: 'ScalpingCacheService',
    );
  }

  /// Clear all scalping cache
  Future<void> clearAllCache() async {
    await _ensureInitialized();
    if (_prefs == null) return;

    final keys = _prefs!.getKeys().where((key) => key.startsWith(_keyPrefix));
    for (final key in keys) {
      await _prefs!.remove(key);
    }

    developer.log(
      'All scalping cache cleared',
      name: 'ScalpingCacheService',
    );
  }

  /// Get cache statistics
  Map<String, dynamic> getCacheStats() {
    if (_prefs == null) return {};

    final keys = _prefs!.getKeys().where((key) => key.startsWith(_keyPrefix));
    final opportunityKeys =
        keys.where((key) => key.startsWith(_keyOpportunity)).length;
    final signalsKeys = keys.where((key) => key.startsWith(_keySignals)).length;
    final botStatusKeys =
        keys.where((key) => key.startsWith(_keyBotStatus)).length;
    final botMetricsKeys =
        keys.where((key) => key.startsWith(_keyBotMetrics)).length;
    final botConfigKeys =
        keys.where((key) => key.startsWith(_keyBotConfig)).length;

    return {
      'total_keys': keys.length,
      'opportunity_keys': opportunityKeys,
      'signals_keys': signalsKeys,
      'bot_status_keys': botStatusKeys,
      'bot_metrics_keys': botMetricsKeys,
      'bot_config_keys': botConfigKeys,
    };
  }
}
