/// Performance Optimization Utilities
///
/// Provides caching, debouncing, and performance helpers
/// Task 27: Performance Optimization
library;

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'logging_service.dart';

/// Simple in-memory cache with TTL (Time To Live)
/// Task 27.1: Implement caching for frequently accessed data
class CacheManager<K, V> {
  final Map<K, _CacheEntry<V>> _cache = {};
  final Duration defaultTTL;

  CacheManager({this.defaultTTL = const Duration(minutes: 5)});

  /// Get value from cache
  V? get(K key) {
    final entry = _cache[key];
    if (entry == null) return null;

    // Check if expired
    if (entry.isExpired) {
      _cache.remove(key);
      return null;
    }

    return entry.value;
  }

  /// Set value in cache with optional custom TTL
  void set(K key, V value, {Duration? ttl}) {
    _cache[key] = _CacheEntry(
      value: value,
      expiresAt: DateTime.now().add(ttl ?? defaultTTL),
    );
  }

  /// Check if key exists and is not expired
  bool has(K key) {
    final entry = _cache[key];
    if (entry == null) return false;

    if (entry.isExpired) {
      _cache.remove(key);
      return false;
    }

    return true;
  }

  /// Remove specific key
  void remove(K key) {
    _cache.remove(key);
  }

  /// Clear all cache
  void clear() {
    _cache.clear();
  }

  /// Remove expired entries
  void cleanExpired() {
    _cache.removeWhere((key, entry) => entry.isExpired);
  }

  /// Get cache size
  int get size => _cache.length;
}

class _CacheEntry<V> {
  final V value;
  final DateTime expiresAt;

  _CacheEntry({required this.value, required this.expiresAt});

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

/// Debouncer for user input
/// Task 27.2: Add debouncing for user inputs
class Debouncer {
  final Duration delay;
  Timer? _timer;

  Debouncer({this.delay = const Duration(milliseconds: 500)});

  /// Run callback after delay, canceling previous calls
  void run(VoidCallback callback) {
    _timer?.cancel();
    _timer = Timer(delay, callback);
  }

  /// Cancel pending callback
  void cancel() {
    _timer?.cancel();
  }

  /// Dispose debouncer
  void dispose() {
    _timer?.cancel();
  }
}

/// Throttler for rate limiting
class Throttler {
  final Duration interval;
  DateTime? _lastExecution;

  Throttler({this.interval = const Duration(milliseconds: 1000)});

  /// Run callback only if interval has passed since last execution
  void run(VoidCallback callback) {
    final now = DateTime.now();

    if (_lastExecution == null || now.difference(_lastExecution!) >= interval) {
      _lastExecution = now;
      callback();
    }
  }
}

/// Async debouncer for async operations
class AsyncDebouncer {
  final Duration delay;
  Timer? _timer;

  AsyncDebouncer({this.delay = const Duration(milliseconds: 500)});

  /// Run async callback after delay
  Future<T?> run<T>(Future<T> Function() callback) async {
    final completer = Completer<T?>();

    _timer?.cancel();
    _timer = Timer(delay, () async {
      try {
        final result = await callback();
        if (!completer.isCompleted) {
          completer.complete(result);
        }
      } catch (e) {
        if (!completer.isCompleted) {
          completer.completeError(e);
        }
      }
    });

    return completer.future;
  }

  void dispose() {
    _timer?.cancel();
  }
}

/// Lazy loader for paginated data
/// Task 27.4: Add lazy loading for lists
class LazyLoader<T> {
  final Future<List<T>> Function(int page, int pageSize) loadPage;
  final int pageSize;

  final List<T> _items = [];
  int _currentPage = 0;
  bool _isLoading = false;
  bool _hasMore = true;

  LazyLoader({
    required this.loadPage,
    this.pageSize = 20,
  });

  /// Get current items
  List<T> get items => List.unmodifiable(_items);

  /// Check if loading
  bool get isLoading => _isLoading;

  /// Check if more items available
  bool get hasMore => _hasMore;

  /// Load next page
  Future<void> loadMore() async {
    if (_isLoading || !_hasMore) return;

    _isLoading = true;

    try {
      final newItems = await loadPage(_currentPage, pageSize);

      if (newItems.isEmpty || newItems.length < pageSize) {
        _hasMore = false;
      }

      _items.addAll(newItems);
      _currentPage++;
    } finally {
      _isLoading = false;
    }
  }

  /// Reset loader
  void reset() {
    _items.clear();
    _currentPage = 0;
    _hasMore = true;
    _isLoading = false;
  }

  /// Get total loaded items count
  int get itemCount => _items.length;
}

/// Performance monitoring helper
class PerformanceMonitor {
  static final Map<String, Stopwatch> _timers = {};

  /// Start timing an operation
  static void start(String label) {
    _timers[label] = Stopwatch()..start();
  }

  /// Stop timing and log result
  static void stop(String label) {
    final timer = _timers[label];
    if (timer != null) {
      timer.stop();
      LoggingService.debug(
          'Performance: $label: ${timer.elapsedMilliseconds}ms');
      _timers.remove(label);
    }
  }

  /// Measure execution time of a function
  static Future<T> measure<T>(
    String label,
    Future<T> Function() operation,
  ) async {
    start(label);
    try {
      return await operation();
    } finally {
      stop(label);
    }
  }
}
