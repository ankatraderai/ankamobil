// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'funding_rate_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$fundingRateServiceHash() =>
    r'6a18203f89577cca213ce0e80b43a69e0d3ff410';

/// Provider for Funding Rate Service
///
/// Copied from [fundingRateService].
@ProviderFor(fundingRateService)
final fundingRateServiceProvider =
    AutoDisposeProvider<FundingRateService>.internal(
  fundingRateService,
  name: r'fundingRateServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$fundingRateServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef FundingRateServiceRef = AutoDisposeProviderRef<FundingRateService>;
String _$fundingRateHash() => r'240b703e8574c12166c0d4ab288feaf18d939d30';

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

/// Provider for Funding Rate
///
/// Fetches current funding rate for a trading pair
///
/// Parameters:
/// - exchange: Exchange name (default: 'kucoin')
/// - pair: Trading pair symbol (e.g., 'BTC-USDT')
///
/// Example:
/// ```dart
/// final fundingRateAsync = ref.watch(
///   fundingRateProvider(exchange: 'kucoin', pair: 'BTC-USDT'),
/// );
/// ```
///
/// Copied from [fundingRate].
@ProviderFor(fundingRate)
const fundingRateProvider = FundingRateFamily();

/// Provider for Funding Rate
///
/// Fetches current funding rate for a trading pair
///
/// Parameters:
/// - exchange: Exchange name (default: 'kucoin')
/// - pair: Trading pair symbol (e.g., 'BTC-USDT')
///
/// Example:
/// ```dart
/// final fundingRateAsync = ref.watch(
///   fundingRateProvider(exchange: 'kucoin', pair: 'BTC-USDT'),
/// );
/// ```
///
/// Copied from [fundingRate].
class FundingRateFamily extends Family<AsyncValue<FundingRate>> {
  /// Provider for Funding Rate
  ///
  /// Fetches current funding rate for a trading pair
  ///
  /// Parameters:
  /// - exchange: Exchange name (default: 'kucoin')
  /// - pair: Trading pair symbol (e.g., 'BTC-USDT')
  ///
  /// Example:
  /// ```dart
  /// final fundingRateAsync = ref.watch(
  ///   fundingRateProvider(exchange: 'kucoin', pair: 'BTC-USDT'),
  /// );
  /// ```
  ///
  /// Copied from [fundingRate].
  const FundingRateFamily();

  /// Provider for Funding Rate
  ///
  /// Fetches current funding rate for a trading pair
  ///
  /// Parameters:
  /// - exchange: Exchange name (default: 'kucoin')
  /// - pair: Trading pair symbol (e.g., 'BTC-USDT')
  ///
  /// Example:
  /// ```dart
  /// final fundingRateAsync = ref.watch(
  ///   fundingRateProvider(exchange: 'kucoin', pair: 'BTC-USDT'),
  /// );
  /// ```
  ///
  /// Copied from [fundingRate].
  FundingRateProvider call({
    required String exchange,
    required String pair,
  }) {
    return FundingRateProvider(
      exchange: exchange,
      pair: pair,
    );
  }

  @override
  FundingRateProvider getProviderOverride(
    covariant FundingRateProvider provider,
  ) {
    return call(
      exchange: provider.exchange,
      pair: provider.pair,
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
  String? get name => r'fundingRateProvider';
}

/// Provider for Funding Rate
///
/// Fetches current funding rate for a trading pair
///
/// Parameters:
/// - exchange: Exchange name (default: 'kucoin')
/// - pair: Trading pair symbol (e.g., 'BTC-USDT')
///
/// Example:
/// ```dart
/// final fundingRateAsync = ref.watch(
///   fundingRateProvider(exchange: 'kucoin', pair: 'BTC-USDT'),
/// );
/// ```
///
/// Copied from [fundingRate].
class FundingRateProvider extends AutoDisposeFutureProvider<FundingRate> {
  /// Provider for Funding Rate
  ///
  /// Fetches current funding rate for a trading pair
  ///
  /// Parameters:
  /// - exchange: Exchange name (default: 'kucoin')
  /// - pair: Trading pair symbol (e.g., 'BTC-USDT')
  ///
  /// Example:
  /// ```dart
  /// final fundingRateAsync = ref.watch(
  ///   fundingRateProvider(exchange: 'kucoin', pair: 'BTC-USDT'),
  /// );
  /// ```
  ///
  /// Copied from [fundingRate].
  FundingRateProvider({
    required String exchange,
    required String pair,
  }) : this._internal(
          (ref) => fundingRate(
            ref as FundingRateRef,
            exchange: exchange,
            pair: pair,
          ),
          from: fundingRateProvider,
          name: r'fundingRateProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$fundingRateHash,
          dependencies: FundingRateFamily._dependencies,
          allTransitiveDependencies:
              FundingRateFamily._allTransitiveDependencies,
          exchange: exchange,
          pair: pair,
        );

  FundingRateProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.exchange,
    required this.pair,
  }) : super.internal();

  final String exchange;
  final String pair;

  @override
  Override overrideWith(
    FutureOr<FundingRate> Function(FundingRateRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: FundingRateProvider._internal(
        (ref) => create(ref as FundingRateRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        exchange: exchange,
        pair: pair,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<FundingRate> createElement() {
    return _FundingRateProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is FundingRateProvider &&
        other.exchange == exchange &&
        other.pair == pair;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, exchange.hashCode);
    hash = _SystemHash.combine(hash, pair.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin FundingRateRef on AutoDisposeFutureProviderRef<FundingRate> {
  /// The parameter `exchange` of this provider.
  String get exchange;

  /// The parameter `pair` of this provider.
  String get pair;
}

class _FundingRateProviderElement
    extends AutoDisposeFutureProviderElement<FundingRate> with FundingRateRef {
  _FundingRateProviderElement(super.provider);

  @override
  String get exchange => (origin as FundingRateProvider).exchange;
  @override
  String get pair => (origin as FundingRateProvider).pair;
}

String _$fundingRateAlertsHash() => r'e1e4dab73184bc4ef062bbf67c439b5eb2af080d';

/// Provider for funding rate alerts
///
/// Fetches all funding rate alerts for a user
///
/// Copied from [fundingRateAlerts].
@ProviderFor(fundingRateAlerts)
const fundingRateAlertsProvider = FundingRateAlertsFamily();

/// Provider for funding rate alerts
///
/// Fetches all funding rate alerts for a user
///
/// Copied from [fundingRateAlerts].
class FundingRateAlertsFamily
    extends Family<AsyncValue<List<FundingRateAlert>>> {
  /// Provider for funding rate alerts
  ///
  /// Fetches all funding rate alerts for a user
  ///
  /// Copied from [fundingRateAlerts].
  const FundingRateAlertsFamily();

  /// Provider for funding rate alerts
  ///
  /// Fetches all funding rate alerts for a user
  ///
  /// Copied from [fundingRateAlerts].
  FundingRateAlertsProvider call({
    String? exchange,
    String? pair,
  }) {
    return FundingRateAlertsProvider(
      exchange: exchange,
      pair: pair,
    );
  }

  @override
  FundingRateAlertsProvider getProviderOverride(
    covariant FundingRateAlertsProvider provider,
  ) {
    return call(
      exchange: provider.exchange,
      pair: provider.pair,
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
  String? get name => r'fundingRateAlertsProvider';
}

/// Provider for funding rate alerts
///
/// Fetches all funding rate alerts for a user
///
/// Copied from [fundingRateAlerts].
class FundingRateAlertsProvider
    extends AutoDisposeFutureProvider<List<FundingRateAlert>> {
  /// Provider for funding rate alerts
  ///
  /// Fetches all funding rate alerts for a user
  ///
  /// Copied from [fundingRateAlerts].
  FundingRateAlertsProvider({
    String? exchange,
    String? pair,
  }) : this._internal(
          (ref) => fundingRateAlerts(
            ref as FundingRateAlertsRef,
            exchange: exchange,
            pair: pair,
          ),
          from: fundingRateAlertsProvider,
          name: r'fundingRateAlertsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$fundingRateAlertsHash,
          dependencies: FundingRateAlertsFamily._dependencies,
          allTransitiveDependencies:
              FundingRateAlertsFamily._allTransitiveDependencies,
          exchange: exchange,
          pair: pair,
        );

  FundingRateAlertsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.exchange,
    required this.pair,
  }) : super.internal();

  final String? exchange;
  final String? pair;

  @override
  Override overrideWith(
    FutureOr<List<FundingRateAlert>> Function(FundingRateAlertsRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: FundingRateAlertsProvider._internal(
        (ref) => create(ref as FundingRateAlertsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        exchange: exchange,
        pair: pair,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<FundingRateAlert>> createElement() {
    return _FundingRateAlertsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is FundingRateAlertsProvider &&
        other.exchange == exchange &&
        other.pair == pair;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, exchange.hashCode);
    hash = _SystemHash.combine(hash, pair.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin FundingRateAlertsRef
    on AutoDisposeFutureProviderRef<List<FundingRateAlert>> {
  /// The parameter `exchange` of this provider.
  String? get exchange;

  /// The parameter `pair` of this provider.
  String? get pair;
}

class _FundingRateAlertsProviderElement
    extends AutoDisposeFutureProviderElement<List<FundingRateAlert>>
    with FundingRateAlertsRef {
  _FundingRateAlertsProviderElement(super.provider);

  @override
  String? get exchange => (origin as FundingRateAlertsProvider).exchange;
  @override
  String? get pair => (origin as FundingRateAlertsProvider).pair;
}

String _$historicalFundingRatesHash() =>
    r'3fa909d328723a6dcbbd6aabe8b8225a2d943bd6';

/// Provider for historical funding rates
///
/// Fetches historical funding rate data for analysis
///
/// Copied from [historicalFundingRates].
@ProviderFor(historicalFundingRates)
const historicalFundingRatesProvider = HistoricalFundingRatesFamily();

/// Provider for historical funding rates
///
/// Fetches historical funding rate data for analysis
///
/// Copied from [historicalFundingRates].
class HistoricalFundingRatesFamily
    extends Family<AsyncValue<List<FundingRate>>> {
  /// Provider for historical funding rates
  ///
  /// Fetches historical funding rate data for analysis
  ///
  /// Copied from [historicalFundingRates].
  const HistoricalFundingRatesFamily();

  /// Provider for historical funding rates
  ///
  /// Fetches historical funding rate data for analysis
  ///
  /// Copied from [historicalFundingRates].
  HistoricalFundingRatesProvider call({
    required String exchange,
    required String pair,
    DateTime? startTime,
    DateTime? endTime,
    int limit = 100,
  }) {
    return HistoricalFundingRatesProvider(
      exchange: exchange,
      pair: pair,
      startTime: startTime,
      endTime: endTime,
      limit: limit,
    );
  }

  @override
  HistoricalFundingRatesProvider getProviderOverride(
    covariant HistoricalFundingRatesProvider provider,
  ) {
    return call(
      exchange: provider.exchange,
      pair: provider.pair,
      startTime: provider.startTime,
      endTime: provider.endTime,
      limit: provider.limit,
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
  String? get name => r'historicalFundingRatesProvider';
}

/// Provider for historical funding rates
///
/// Fetches historical funding rate data for analysis
///
/// Copied from [historicalFundingRates].
class HistoricalFundingRatesProvider
    extends AutoDisposeFutureProvider<List<FundingRate>> {
  /// Provider for historical funding rates
  ///
  /// Fetches historical funding rate data for analysis
  ///
  /// Copied from [historicalFundingRates].
  HistoricalFundingRatesProvider({
    required String exchange,
    required String pair,
    DateTime? startTime,
    DateTime? endTime,
    int limit = 100,
  }) : this._internal(
          (ref) => historicalFundingRates(
            ref as HistoricalFundingRatesRef,
            exchange: exchange,
            pair: pair,
            startTime: startTime,
            endTime: endTime,
            limit: limit,
          ),
          from: historicalFundingRatesProvider,
          name: r'historicalFundingRatesProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$historicalFundingRatesHash,
          dependencies: HistoricalFundingRatesFamily._dependencies,
          allTransitiveDependencies:
              HistoricalFundingRatesFamily._allTransitiveDependencies,
          exchange: exchange,
          pair: pair,
          startTime: startTime,
          endTime: endTime,
          limit: limit,
        );

  HistoricalFundingRatesProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.exchange,
    required this.pair,
    required this.startTime,
    required this.endTime,
    required this.limit,
  }) : super.internal();

  final String exchange;
  final String pair;
  final DateTime? startTime;
  final DateTime? endTime;
  final int limit;

  @override
  Override overrideWith(
    FutureOr<List<FundingRate>> Function(HistoricalFundingRatesRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: HistoricalFundingRatesProvider._internal(
        (ref) => create(ref as HistoricalFundingRatesRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        exchange: exchange,
        pair: pair,
        startTime: startTime,
        endTime: endTime,
        limit: limit,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<FundingRate>> createElement() {
    return _HistoricalFundingRatesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is HistoricalFundingRatesProvider &&
        other.exchange == exchange &&
        other.pair == pair &&
        other.startTime == startTime &&
        other.endTime == endTime &&
        other.limit == limit;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, exchange.hashCode);
    hash = _SystemHash.combine(hash, pair.hashCode);
    hash = _SystemHash.combine(hash, startTime.hashCode);
    hash = _SystemHash.combine(hash, endTime.hashCode);
    hash = _SystemHash.combine(hash, limit.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin HistoricalFundingRatesRef
    on AutoDisposeFutureProviderRef<List<FundingRate>> {
  /// The parameter `exchange` of this provider.
  String get exchange;

  /// The parameter `pair` of this provider.
  String get pair;

  /// The parameter `startTime` of this provider.
  DateTime? get startTime;

  /// The parameter `endTime` of this provider.
  DateTime? get endTime;

  /// The parameter `limit` of this provider.
  int get limit;
}

class _HistoricalFundingRatesProviderElement
    extends AutoDisposeFutureProviderElement<List<FundingRate>>
    with HistoricalFundingRatesRef {
  _HistoricalFundingRatesProviderElement(super.provider);

  @override
  String get exchange => (origin as HistoricalFundingRatesProvider).exchange;
  @override
  String get pair => (origin as HistoricalFundingRatesProvider).pair;
  @override
  DateTime? get startTime =>
      (origin as HistoricalFundingRatesProvider).startTime;
  @override
  DateTime? get endTime => (origin as HistoricalFundingRatesProvider).endTime;
  @override
  int get limit => (origin as HistoricalFundingRatesProvider).limit;
}

String _$averageFundingRateHash() =>
    r'0e4d9c1a0b378add62b65be175b1d4a136162baa';

/// Provider for average funding rate
///
/// Calculates average funding rate over a period
///
/// Copied from [averageFundingRate].
@ProviderFor(averageFundingRate)
const averageFundingRateProvider = AverageFundingRateFamily();

/// Provider for average funding rate
///
/// Calculates average funding rate over a period
///
/// Copied from [averageFundingRate].
class AverageFundingRateFamily extends Family<AsyncValue<double>> {
  /// Provider for average funding rate
  ///
  /// Calculates average funding rate over a period
  ///
  /// Copied from [averageFundingRate].
  const AverageFundingRateFamily();

  /// Provider for average funding rate
  ///
  /// Calculates average funding rate over a period
  ///
  /// Copied from [averageFundingRate].
  AverageFundingRateProvider call({
    required String exchange,
    required String pair,
    int days = 7,
  }) {
    return AverageFundingRateProvider(
      exchange: exchange,
      pair: pair,
      days: days,
    );
  }

  @override
  AverageFundingRateProvider getProviderOverride(
    covariant AverageFundingRateProvider provider,
  ) {
    return call(
      exchange: provider.exchange,
      pair: provider.pair,
      days: provider.days,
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
  String? get name => r'averageFundingRateProvider';
}

/// Provider for average funding rate
///
/// Calculates average funding rate over a period
///
/// Copied from [averageFundingRate].
class AverageFundingRateProvider extends AutoDisposeFutureProvider<double> {
  /// Provider for average funding rate
  ///
  /// Calculates average funding rate over a period
  ///
  /// Copied from [averageFundingRate].
  AverageFundingRateProvider({
    required String exchange,
    required String pair,
    int days = 7,
  }) : this._internal(
          (ref) => averageFundingRate(
            ref as AverageFundingRateRef,
            exchange: exchange,
            pair: pair,
            days: days,
          ),
          from: averageFundingRateProvider,
          name: r'averageFundingRateProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$averageFundingRateHash,
          dependencies: AverageFundingRateFamily._dependencies,
          allTransitiveDependencies:
              AverageFundingRateFamily._allTransitiveDependencies,
          exchange: exchange,
          pair: pair,
          days: days,
        );

  AverageFundingRateProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.exchange,
    required this.pair,
    required this.days,
  }) : super.internal();

  final String exchange;
  final String pair;
  final int days;

  @override
  Override overrideWith(
    FutureOr<double> Function(AverageFundingRateRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: AverageFundingRateProvider._internal(
        (ref) => create(ref as AverageFundingRateRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        exchange: exchange,
        pair: pair,
        days: days,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<double> createElement() {
    return _AverageFundingRateProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is AverageFundingRateProvider &&
        other.exchange == exchange &&
        other.pair == pair &&
        other.days == days;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, exchange.hashCode);
    hash = _SystemHash.combine(hash, pair.hashCode);
    hash = _SystemHash.combine(hash, days.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin AverageFundingRateRef on AutoDisposeFutureProviderRef<double> {
  /// The parameter `exchange` of this provider.
  String get exchange;

  /// The parameter `pair` of this provider.
  String get pair;

  /// The parameter `days` of this provider.
  int get days;
}

class _AverageFundingRateProviderElement
    extends AutoDisposeFutureProviderElement<double>
    with AverageFundingRateRef {
  _AverageFundingRateProviderElement(super.provider);

  @override
  String get exchange => (origin as AverageFundingRateProvider).exchange;
  @override
  String get pair => (origin as AverageFundingRateProvider).pair;
  @override
  int get days => (origin as AverageFundingRateProvider).days;
}

String _$fundingRateSummaryHash() =>
    r'2874381febda755793e4eb236ed0d47576672f7d';

/// Provider for funding rate summary
///
/// Provides a summary of funding rate information for quick display
///
/// Copied from [fundingRateSummary].
@ProviderFor(fundingRateSummary)
const fundingRateSummaryProvider = FundingRateSummaryFamily();

/// Provider for funding rate summary
///
/// Provides a summary of funding rate information for quick display
///
/// Copied from [fundingRateSummary].
class FundingRateSummaryFamily extends Family<AsyncValue<FundingRateSummary>> {
  /// Provider for funding rate summary
  ///
  /// Provides a summary of funding rate information for quick display
  ///
  /// Copied from [fundingRateSummary].
  const FundingRateSummaryFamily();

  /// Provider for funding rate summary
  ///
  /// Provides a summary of funding rate information for quick display
  ///
  /// Copied from [fundingRateSummary].
  FundingRateSummaryProvider call({
    required String exchange,
    required String pair,
  }) {
    return FundingRateSummaryProvider(
      exchange: exchange,
      pair: pair,
    );
  }

  @override
  FundingRateSummaryProvider getProviderOverride(
    covariant FundingRateSummaryProvider provider,
  ) {
    return call(
      exchange: provider.exchange,
      pair: provider.pair,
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
  String? get name => r'fundingRateSummaryProvider';
}

/// Provider for funding rate summary
///
/// Provides a summary of funding rate information for quick display
///
/// Copied from [fundingRateSummary].
class FundingRateSummaryProvider
    extends AutoDisposeFutureProvider<FundingRateSummary> {
  /// Provider for funding rate summary
  ///
  /// Provides a summary of funding rate information for quick display
  ///
  /// Copied from [fundingRateSummary].
  FundingRateSummaryProvider({
    required String exchange,
    required String pair,
  }) : this._internal(
          (ref) => fundingRateSummary(
            ref as FundingRateSummaryRef,
            exchange: exchange,
            pair: pair,
          ),
          from: fundingRateSummaryProvider,
          name: r'fundingRateSummaryProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$fundingRateSummaryHash,
          dependencies: FundingRateSummaryFamily._dependencies,
          allTransitiveDependencies:
              FundingRateSummaryFamily._allTransitiveDependencies,
          exchange: exchange,
          pair: pair,
        );

  FundingRateSummaryProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.exchange,
    required this.pair,
  }) : super.internal();

  final String exchange;
  final String pair;

  @override
  Override overrideWith(
    FutureOr<FundingRateSummary> Function(FundingRateSummaryRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: FundingRateSummaryProvider._internal(
        (ref) => create(ref as FundingRateSummaryRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        exchange: exchange,
        pair: pair,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<FundingRateSummary> createElement() {
    return _FundingRateSummaryProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is FundingRateSummaryProvider &&
        other.exchange == exchange &&
        other.pair == pair;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, exchange.hashCode);
    hash = _SystemHash.combine(hash, pair.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin FundingRateSummaryRef
    on AutoDisposeFutureProviderRef<FundingRateSummary> {
  /// The parameter `exchange` of this provider.
  String get exchange;

  /// The parameter `pair` of this provider.
  String get pair;
}

class _FundingRateSummaryProviderElement
    extends AutoDisposeFutureProviderElement<FundingRateSummary>
    with FundingRateSummaryRef {
  _FundingRateSummaryProviderElement(super.provider);

  @override
  String get exchange => (origin as FundingRateSummaryProvider).exchange;
  @override
  String get pair => (origin as FundingRateSummaryProvider).pair;
}

String _$multipleFundingRatesHash() =>
    r'8e7c00bcc88b90fea5638f657751a0e9e57f5251';

/// Provider for multiple funding rates
///
/// Fetches funding rates for multiple pairs in parallel
///
/// Copied from [multipleFundingRates].
@ProviderFor(multipleFundingRates)
const multipleFundingRatesProvider = MultipleFundingRatesFamily();

/// Provider for multiple funding rates
///
/// Fetches funding rates for multiple pairs in parallel
///
/// Copied from [multipleFundingRates].
class MultipleFundingRatesFamily
    extends Family<AsyncValue<Map<String, FundingRate>>> {
  /// Provider for multiple funding rates
  ///
  /// Fetches funding rates for multiple pairs in parallel
  ///
  /// Copied from [multipleFundingRates].
  const MultipleFundingRatesFamily();

  /// Provider for multiple funding rates
  ///
  /// Fetches funding rates for multiple pairs in parallel
  ///
  /// Copied from [multipleFundingRates].
  MultipleFundingRatesProvider call({
    required String exchange,
    required List<String> pairs,
  }) {
    return MultipleFundingRatesProvider(
      exchange: exchange,
      pairs: pairs,
    );
  }

  @override
  MultipleFundingRatesProvider getProviderOverride(
    covariant MultipleFundingRatesProvider provider,
  ) {
    return call(
      exchange: provider.exchange,
      pairs: provider.pairs,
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
  String? get name => r'multipleFundingRatesProvider';
}

/// Provider for multiple funding rates
///
/// Fetches funding rates for multiple pairs in parallel
///
/// Copied from [multipleFundingRates].
class MultipleFundingRatesProvider
    extends AutoDisposeFutureProvider<Map<String, FundingRate>> {
  /// Provider for multiple funding rates
  ///
  /// Fetches funding rates for multiple pairs in parallel
  ///
  /// Copied from [multipleFundingRates].
  MultipleFundingRatesProvider({
    required String exchange,
    required List<String> pairs,
  }) : this._internal(
          (ref) => multipleFundingRates(
            ref as MultipleFundingRatesRef,
            exchange: exchange,
            pairs: pairs,
          ),
          from: multipleFundingRatesProvider,
          name: r'multipleFundingRatesProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$multipleFundingRatesHash,
          dependencies: MultipleFundingRatesFamily._dependencies,
          allTransitiveDependencies:
              MultipleFundingRatesFamily._allTransitiveDependencies,
          exchange: exchange,
          pairs: pairs,
        );

  MultipleFundingRatesProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.exchange,
    required this.pairs,
  }) : super.internal();

  final String exchange;
  final List<String> pairs;

  @override
  Override overrideWith(
    FutureOr<Map<String, FundingRate>> Function(
            MultipleFundingRatesRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: MultipleFundingRatesProvider._internal(
        (ref) => create(ref as MultipleFundingRatesRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        exchange: exchange,
        pairs: pairs,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<Map<String, FundingRate>> createElement() {
    return _MultipleFundingRatesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is MultipleFundingRatesProvider &&
        other.exchange == exchange &&
        other.pairs == pairs;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, exchange.hashCode);
    hash = _SystemHash.combine(hash, pairs.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin MultipleFundingRatesRef
    on AutoDisposeFutureProviderRef<Map<String, FundingRate>> {
  /// The parameter `exchange` of this provider.
  String get exchange;

  /// The parameter `pairs` of this provider.
  List<String> get pairs;
}

class _MultipleFundingRatesProviderElement
    extends AutoDisposeFutureProviderElement<Map<String, FundingRate>>
    with MultipleFundingRatesRef {
  _MultipleFundingRatesProviderElement(super.provider);

  @override
  String get exchange => (origin as MultipleFundingRatesProvider).exchange;
  @override
  List<String> get pairs => (origin as MultipleFundingRatesProvider).pairs;
}

String _$fundingRateControllerHash() =>
    r'c77e56cd662c59dd2fa7c8bf8ffd1b3b557711cb';

abstract class _$FundingRateController
    extends BuildlessAutoDisposeAsyncNotifier<FundingRate> {
  late final String exchange;
  late final String pair;

  FutureOr<FundingRate> build({
    required String exchange,
    required String pair,
  });
}

/// State notifier for managing funding rate with WebSocket updates
///
/// Provides:
/// - Real-time funding rate updates via WebSocket
/// - Manual refresh capability
/// - Alert management
/// - Historical data access
///
/// Copied from [FundingRateController].
@ProviderFor(FundingRateController)
const fundingRateControllerProvider = FundingRateControllerFamily();

/// State notifier for managing funding rate with WebSocket updates
///
/// Provides:
/// - Real-time funding rate updates via WebSocket
/// - Manual refresh capability
/// - Alert management
/// - Historical data access
///
/// Copied from [FundingRateController].
class FundingRateControllerFamily extends Family<AsyncValue<FundingRate>> {
  /// State notifier for managing funding rate with WebSocket updates
  ///
  /// Provides:
  /// - Real-time funding rate updates via WebSocket
  /// - Manual refresh capability
  /// - Alert management
  /// - Historical data access
  ///
  /// Copied from [FundingRateController].
  const FundingRateControllerFamily();

  /// State notifier for managing funding rate with WebSocket updates
  ///
  /// Provides:
  /// - Real-time funding rate updates via WebSocket
  /// - Manual refresh capability
  /// - Alert management
  /// - Historical data access
  ///
  /// Copied from [FundingRateController].
  FundingRateControllerProvider call({
    required String exchange,
    required String pair,
  }) {
    return FundingRateControllerProvider(
      exchange: exchange,
      pair: pair,
    );
  }

  @override
  FundingRateControllerProvider getProviderOverride(
    covariant FundingRateControllerProvider provider,
  ) {
    return call(
      exchange: provider.exchange,
      pair: provider.pair,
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
  String? get name => r'fundingRateControllerProvider';
}

/// State notifier for managing funding rate with WebSocket updates
///
/// Provides:
/// - Real-time funding rate updates via WebSocket
/// - Manual refresh capability
/// - Alert management
/// - Historical data access
///
/// Copied from [FundingRateController].
class FundingRateControllerProvider
    extends AutoDisposeAsyncNotifierProviderImpl<FundingRateController,
        FundingRate> {
  /// State notifier for managing funding rate with WebSocket updates
  ///
  /// Provides:
  /// - Real-time funding rate updates via WebSocket
  /// - Manual refresh capability
  /// - Alert management
  /// - Historical data access
  ///
  /// Copied from [FundingRateController].
  FundingRateControllerProvider({
    required String exchange,
    required String pair,
  }) : this._internal(
          () => FundingRateController()
            ..exchange = exchange
            ..pair = pair,
          from: fundingRateControllerProvider,
          name: r'fundingRateControllerProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$fundingRateControllerHash,
          dependencies: FundingRateControllerFamily._dependencies,
          allTransitiveDependencies:
              FundingRateControllerFamily._allTransitiveDependencies,
          exchange: exchange,
          pair: pair,
        );

  FundingRateControllerProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.exchange,
    required this.pair,
  }) : super.internal();

  final String exchange;
  final String pair;

  @override
  FutureOr<FundingRate> runNotifierBuild(
    covariant FundingRateController notifier,
  ) {
    return notifier.build(
      exchange: exchange,
      pair: pair,
    );
  }

  @override
  Override overrideWith(FundingRateController Function() create) {
    return ProviderOverride(
      origin: this,
      override: FundingRateControllerProvider._internal(
        () => create()
          ..exchange = exchange
          ..pair = pair,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        exchange: exchange,
        pair: pair,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<FundingRateController, FundingRate>
      createElement() {
    return _FundingRateControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is FundingRateControllerProvider &&
        other.exchange == exchange &&
        other.pair == pair;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, exchange.hashCode);
    hash = _SystemHash.combine(hash, pair.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin FundingRateControllerRef
    on AutoDisposeAsyncNotifierProviderRef<FundingRate> {
  /// The parameter `exchange` of this provider.
  String get exchange;

  /// The parameter `pair` of this provider.
  String get pair;
}

class _FundingRateControllerProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<FundingRateController,
        FundingRate> with FundingRateControllerRef {
  _FundingRateControllerProviderElement(super.provider);

  @override
  String get exchange => (origin as FundingRateControllerProvider).exchange;
  @override
  String get pair => (origin as FundingRateControllerProvider).pair;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
