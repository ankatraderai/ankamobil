// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'advanced_metrics_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$advancedMetricsHash() => r'6c54152610e2b1c6be0c28a6192696c1e7fc1f75';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// Provider for Advanced Portfolio Metrics
///
/// Fetches advanced metrics including Sharpe ratio, VaR, Calmar ratio, etc.
/// Supports period selection and automatic error handling with retry logic.
///
/// Parameters:
/// - exchange: Exchange name (default: 'kucoin')
/// - periodDays: Analysis period in days (default: 30)
///
/// Example:
/// ```dart
/// final metricsAsync = ref.watch(
///   advancedMetricsProvider(exchange: 'kucoin', periodDays: 30),
/// );
/// ```
///
/// Copied from [advancedMetrics].
@ProviderFor(advancedMetrics)
const advancedMetricsProvider = AdvancedMetricsFamily();

/// Provider for Advanced Portfolio Metrics
///
/// Fetches advanced metrics including Sharpe ratio, VaR, Calmar ratio, etc.
/// Supports period selection and automatic error handling with retry logic.
///
/// Parameters:
/// - exchange: Exchange name (default: 'kucoin')
/// - periodDays: Analysis period in days (default: 30)
///
/// Example:
/// ```dart
/// final metricsAsync = ref.watch(
///   advancedMetricsProvider(exchange: 'kucoin', periodDays: 30),
/// );
/// ```
///
/// Copied from [advancedMetrics].
class AdvancedMetricsFamily extends Family<AsyncValue<AdvancedMetrics>> {
  /// Provider for Advanced Portfolio Metrics
  ///
  /// Fetches advanced metrics including Sharpe ratio, VaR, Calmar ratio, etc.
  /// Supports period selection and automatic error handling with retry logic.
  ///
  /// Parameters:
  /// - exchange: Exchange name (default: 'kucoin')
  /// - periodDays: Analysis period in days (default: 30)
  ///
  /// Example:
  /// ```dart
  /// final metricsAsync = ref.watch(
  ///   advancedMetricsProvider(exchange: 'kucoin', periodDays: 30),
  /// );
  /// ```
  ///
  /// Copied from [advancedMetrics].
  const AdvancedMetricsFamily();

  /// Provider for Advanced Portfolio Metrics
  ///
  /// Fetches advanced metrics including Sharpe ratio, VaR, Calmar ratio, etc.
  /// Supports period selection and automatic error handling with retry logic.
  ///
  /// Parameters:
  /// - exchange: Exchange name (default: 'kucoin')
  /// - periodDays: Analysis period in days (default: 30)
  ///
  /// Example:
  /// ```dart
  /// final metricsAsync = ref.watch(
  ///   advancedMetricsProvider(exchange: 'kucoin', periodDays: 30),
  /// );
  /// ```
  ///
  /// Copied from [advancedMetrics].
  AdvancedMetricsProvider call({
    String exchange = 'kucoin',
    int periodDays = 30,
  }) {
    return AdvancedMetricsProvider(
      exchange: exchange,
      periodDays: periodDays,
    );
  }

  @override
  AdvancedMetricsProvider getProviderOverride(
    covariant AdvancedMetricsProvider provider,
  ) {
    return call(
      exchange: provider.exchange,
      periodDays: provider.periodDays,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'advancedMetricsProvider';
}

/// Provider for Advanced Portfolio Metrics
///
/// Fetches advanced metrics including Sharpe ratio, VaR, Calmar ratio, etc.
/// Supports period selection and automatic error handling with retry logic.
///
/// Parameters:
/// - exchange: Exchange name (default: 'kucoin')
/// - periodDays: Analysis period in days (default: 30)
///
/// Example:
/// ```dart
/// final metricsAsync = ref.watch(
///   advancedMetricsProvider(exchange: 'kucoin', periodDays: 30),
/// );
/// ```
///
/// Copied from [advancedMetrics].
class AdvancedMetricsProvider
    extends AutoDisposeFutureProvider<AdvancedMetrics> {
  /// Provider for Advanced Portfolio Metrics
  ///
  /// Fetches advanced metrics including Sharpe ratio, VaR, Calmar ratio, etc.
  /// Supports period selection and automatic error handling with retry logic.
  ///
  /// Parameters:
  /// - exchange: Exchange name (default: 'kucoin')
  /// - periodDays: Analysis period in days (default: 30)
  ///
  /// Example:
  /// ```dart
  /// final metricsAsync = ref.watch(
  ///   advancedMetricsProvider(exchange: 'kucoin', periodDays: 30),
  /// );
  /// ```
  ///
  /// Copied from [advancedMetrics].
  AdvancedMetricsProvider({
    String exchange = 'kucoin',
    int periodDays = 30,
  }) : this._internal(
          (ref) => advancedMetrics(
            ref as AdvancedMetricsRef,
            exchange: exchange,
            periodDays: periodDays,
          ),
          from: advancedMetricsProvider,
          name: r'advancedMetricsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$advancedMetricsHash,
          dependencies: AdvancedMetricsFamily._dependencies,
          allTransitiveDependencies:
              AdvancedMetricsFamily._allTransitiveDependencies,
          exchange: exchange,
          periodDays: periodDays,
        );

  AdvancedMetricsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.exchange,
    required this.periodDays,
  }) : super.internal();

  final String exchange;
  final int periodDays;

  @override
  Override overrideWith(
    FutureOr<AdvancedMetrics> Function(AdvancedMetricsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: AdvancedMetricsProvider._internal(
        (ref) => create(ref as AdvancedMetricsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        exchange: exchange,
        periodDays: periodDays,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<AdvancedMetrics> createElement() {
    return _AdvancedMetricsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is AdvancedMetricsProvider &&
        other.exchange == exchange &&
        other.periodDays == periodDays;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, exchange.hashCode);
    hash = _SystemHash.combine(hash, periodDays.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin AdvancedMetricsRef on AutoDisposeFutureProviderRef<AdvancedMetrics> {
  /// The parameter `exchange` of this provider.
  String get exchange;

  /// The parameter `periodDays` of this provider.
  int get periodDays;
}

class _AdvancedMetricsProviderElement
    extends AutoDisposeFutureProviderElement<AdvancedMetrics>
    with AdvancedMetricsRef {
  _AdvancedMetricsProviderElement(super.provider);

  @override
  String get exchange => (origin as AdvancedMetricsProvider).exchange;
  @override
  int get periodDays => (origin as AdvancedMetricsProvider).periodDays;
}

String _$availablePeriodsHash() => r'24e98a9966d00cfbfbcadf961a06b7708830dce1';

/// Provider for available period options
///
/// Copied from [availablePeriods].
@ProviderFor(availablePeriods)
final availablePeriodsProvider =
    AutoDisposeProvider<List<PeriodOption>>.internal(
  availablePeriods,
  name: r'availablePeriodsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$availablePeriodsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef AvailablePeriodsRef = AutoDisposeProviderRef<List<PeriodOption>>;
String _$metricsSummaryHash() => r'24b3eca43e7023d7cdf02a77ac81cc78962e9371';

/// Provider for metrics summary
///
/// Provides a quick summary of key metrics for display in cards
///
/// Copied from [metricsSummary].
@ProviderFor(metricsSummary)
const metricsSummaryProvider = MetricsSummaryFamily();

/// Provider for metrics summary
///
/// Provides a quick summary of key metrics for display in cards
///
/// Copied from [metricsSummary].
class MetricsSummaryFamily extends Family<AsyncValue<MetricsSummary>> {
  /// Provider for metrics summary
  ///
  /// Provides a quick summary of key metrics for display in cards
  ///
  /// Copied from [metricsSummary].
  const MetricsSummaryFamily();

  /// Provider for metrics summary
  ///
  /// Provides a quick summary of key metrics for display in cards
  ///
  /// Copied from [metricsSummary].
  MetricsSummaryProvider call({
    String exchange = 'kucoin',
    int periodDays = 30,
  }) {
    return MetricsSummaryProvider(
      exchange: exchange,
      periodDays: periodDays,
    );
  }

  @override
  MetricsSummaryProvider getProviderOverride(
    covariant MetricsSummaryProvider provider,
  ) {
    return call(
      exchange: provider.exchange,
      periodDays: provider.periodDays,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'metricsSummaryProvider';
}

/// Provider for metrics summary
///
/// Provides a quick summary of key metrics for display in cards
///
/// Copied from [metricsSummary].
class MetricsSummaryProvider extends AutoDisposeFutureProvider<MetricsSummary> {
  /// Provider for metrics summary
  ///
  /// Provides a quick summary of key metrics for display in cards
  ///
  /// Copied from [metricsSummary].
  MetricsSummaryProvider({
    String exchange = 'kucoin',
    int periodDays = 30,
  }) : this._internal(
          (ref) => metricsSummary(
            ref as MetricsSummaryRef,
            exchange: exchange,
            periodDays: periodDays,
          ),
          from: metricsSummaryProvider,
          name: r'metricsSummaryProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$metricsSummaryHash,
          dependencies: MetricsSummaryFamily._dependencies,
          allTransitiveDependencies:
              MetricsSummaryFamily._allTransitiveDependencies,
          exchange: exchange,
          periodDays: periodDays,
        );

  MetricsSummaryProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.exchange,
    required this.periodDays,
  }) : super.internal();

  final String exchange;
  final int periodDays;

  @override
  Override overrideWith(
    FutureOr<MetricsSummary> Function(MetricsSummaryRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: MetricsSummaryProvider._internal(
        (ref) => create(ref as MetricsSummaryRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        exchange: exchange,
        periodDays: periodDays,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<MetricsSummary> createElement() {
    return _MetricsSummaryProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is MetricsSummaryProvider &&
        other.exchange == exchange &&
        other.periodDays == periodDays;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, exchange.hashCode);
    hash = _SystemHash.combine(hash, periodDays.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin MetricsSummaryRef on AutoDisposeFutureProviderRef<MetricsSummary> {
  /// The parameter `exchange` of this provider.
  String get exchange;

  /// The parameter `periodDays` of this provider.
  int get periodDays;
}

class _MetricsSummaryProviderElement
    extends AutoDisposeFutureProviderElement<MetricsSummary>
    with MetricsSummaryRef {
  _MetricsSummaryProviderElement(super.provider);

  @override
  String get exchange => (origin as MetricsSummaryProvider).exchange;
  @override
  int get periodDays => (origin as MetricsSummaryProvider).periodDays;
}

String _$advancedMetricsControllerHash() =>
    r'e1d4512635e9cacbb364a6691aedde5bb147125e';

abstract class _$AdvancedMetricsController
    extends BuildlessAutoDisposeAsyncNotifier<AdvancedMetrics> {
  late final String exchange;
  late final int periodDays;

  FutureOr<AdvancedMetrics> build({
    String exchange = 'kucoin',
    int periodDays = 30,
  });
}

/// State notifier for managing advanced metrics with period selection
///
/// Provides methods for:
/// - Changing analysis period
/// - Refreshing metrics
/// - Error handling with retry
///
/// Copied from [AdvancedMetricsController].
@ProviderFor(AdvancedMetricsController)
const advancedMetricsControllerProvider = AdvancedMetricsControllerFamily();

/// State notifier for managing advanced metrics with period selection
///
/// Provides methods for:
/// - Changing analysis period
/// - Refreshing metrics
/// - Error handling with retry
///
/// Copied from [AdvancedMetricsController].
class AdvancedMetricsControllerFamily
    extends Family<AsyncValue<AdvancedMetrics>> {
  /// State notifier for managing advanced metrics with period selection
  ///
  /// Provides methods for:
  /// - Changing analysis period
  /// - Refreshing metrics
  /// - Error handling with retry
  ///
  /// Copied from [AdvancedMetricsController].
  const AdvancedMetricsControllerFamily();

  /// State notifier for managing advanced metrics with period selection
  ///
  /// Provides methods for:
  /// - Changing analysis period
  /// - Refreshing metrics
  /// - Error handling with retry
  ///
  /// Copied from [AdvancedMetricsController].
  AdvancedMetricsControllerProvider call({
    String exchange = 'kucoin',
    int periodDays = 30,
  }) {
    return AdvancedMetricsControllerProvider(
      exchange: exchange,
      periodDays: periodDays,
    );
  }

  @override
  AdvancedMetricsControllerProvider getProviderOverride(
    covariant AdvancedMetricsControllerProvider provider,
  ) {
    return call(
      exchange: provider.exchange,
      periodDays: provider.periodDays,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'advancedMetricsControllerProvider';
}

/// State notifier for managing advanced metrics with period selection
///
/// Provides methods for:
/// - Changing analysis period
/// - Refreshing metrics
/// - Error handling with retry
///
/// Copied from [AdvancedMetricsController].
class AdvancedMetricsControllerProvider
    extends AutoDisposeAsyncNotifierProviderImpl<AdvancedMetricsController,
        AdvancedMetrics> {
  /// State notifier for managing advanced metrics with period selection
  ///
  /// Provides methods for:
  /// - Changing analysis period
  /// - Refreshing metrics
  /// - Error handling with retry
  ///
  /// Copied from [AdvancedMetricsController].
  AdvancedMetricsControllerProvider({
    String exchange = 'kucoin',
    int periodDays = 30,
  }) : this._internal(
          () => AdvancedMetricsController()
            ..exchange = exchange
            ..periodDays = periodDays,
          from: advancedMetricsControllerProvider,
          name: r'advancedMetricsControllerProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$advancedMetricsControllerHash,
          dependencies: AdvancedMetricsControllerFamily._dependencies,
          allTransitiveDependencies:
              AdvancedMetricsControllerFamily._allTransitiveDependencies,
          exchange: exchange,
          periodDays: periodDays,
        );

  AdvancedMetricsControllerProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.exchange,
    required this.periodDays,
  }) : super.internal();

  final String exchange;
  final int periodDays;

  @override
  FutureOr<AdvancedMetrics> runNotifierBuild(
    covariant AdvancedMetricsController notifier,
  ) {
    return notifier.build(
      exchange: exchange,
      periodDays: periodDays,
    );
  }

  @override
  Override overrideWith(AdvancedMetricsController Function() create) {
    return ProviderOverride(
      origin: this,
      override: AdvancedMetricsControllerProvider._internal(
        () => create()
          ..exchange = exchange
          ..periodDays = periodDays,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        exchange: exchange,
        periodDays: periodDays,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<AdvancedMetricsController,
      AdvancedMetrics> createElement() {
    return _AdvancedMetricsControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is AdvancedMetricsControllerProvider &&
        other.exchange == exchange &&
        other.periodDays == periodDays;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, exchange.hashCode);
    hash = _SystemHash.combine(hash, periodDays.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin AdvancedMetricsControllerRef
    on AutoDisposeAsyncNotifierProviderRef<AdvancedMetrics> {
  /// The parameter `exchange` of this provider.
  String get exchange;

  /// The parameter `periodDays` of this provider.
  int get periodDays;
}

class _AdvancedMetricsControllerProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<AdvancedMetricsController,
        AdvancedMetrics> with AdvancedMetricsControllerRef {
  _AdvancedMetricsControllerProviderElement(super.provider);

  @override
  String get exchange => (origin as AdvancedMetricsControllerProvider).exchange;
  @override
  int get periodDays =>
      (origin as AdvancedMetricsControllerProvider).periodDays;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
