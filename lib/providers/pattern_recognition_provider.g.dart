// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pattern_recognition_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$patternStatisticsHash() => r'95bf9b6fd506e2158e5955f543617a0c0db092fb';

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

/// Provider for pattern statistics
///
/// Copied from [patternStatistics].
@ProviderFor(patternStatistics)
const patternStatisticsProvider = PatternStatisticsFamily();

/// Provider for pattern statistics
///
/// Copied from [patternStatistics].
class PatternStatisticsFamily extends Family<AsyncValue<Map<String, dynamic>>> {
  /// Provider for pattern statistics
  ///
  /// Copied from [patternStatistics].
  const PatternStatisticsFamily();

  /// Provider for pattern statistics
  ///
  /// Copied from [patternStatistics].
  PatternStatisticsProvider call({
    String? exchange,
    String? pair,
    String? timeframe,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return PatternStatisticsProvider(
      exchange: exchange,
      pair: pair,
      timeframe: timeframe,
      startDate: startDate,
      endDate: endDate,
    );
  }

  @override
  PatternStatisticsProvider getProviderOverride(
    covariant PatternStatisticsProvider provider,
  ) {
    return call(
      exchange: provider.exchange,
      pair: provider.pair,
      timeframe: provider.timeframe,
      startDate: provider.startDate,
      endDate: provider.endDate,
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
  String? get name => r'patternStatisticsProvider';
}

/// Provider for pattern statistics
///
/// Copied from [patternStatistics].
class PatternStatisticsProvider
    extends AutoDisposeFutureProvider<Map<String, dynamic>> {
  /// Provider for pattern statistics
  ///
  /// Copied from [patternStatistics].
  PatternStatisticsProvider({
    String? exchange,
    String? pair,
    String? timeframe,
    DateTime? startDate,
    DateTime? endDate,
  }) : this._internal(
          (ref) => patternStatistics(
            ref as PatternStatisticsRef,
            exchange: exchange,
            pair: pair,
            timeframe: timeframe,
            startDate: startDate,
            endDate: endDate,
          ),
          from: patternStatisticsProvider,
          name: r'patternStatisticsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$patternStatisticsHash,
          dependencies: PatternStatisticsFamily._dependencies,
          allTransitiveDependencies:
              PatternStatisticsFamily._allTransitiveDependencies,
          exchange: exchange,
          pair: pair,
          timeframe: timeframe,
          startDate: startDate,
          endDate: endDate,
        );

  PatternStatisticsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.exchange,
    required this.pair,
    required this.timeframe,
    required this.startDate,
    required this.endDate,
  }) : super.internal();

  final String? exchange;
  final String? pair;
  final String? timeframe;
  final DateTime? startDate;
  final DateTime? endDate;

  @override
  Override overrideWith(
    FutureOr<Map<String, dynamic>> Function(PatternStatisticsRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: PatternStatisticsProvider._internal(
        (ref) => create(ref as PatternStatisticsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        exchange: exchange,
        pair: pair,
        timeframe: timeframe,
        startDate: startDate,
        endDate: endDate,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<Map<String, dynamic>> createElement() {
    return _PatternStatisticsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is PatternStatisticsProvider &&
        other.exchange == exchange &&
        other.pair == pair &&
        other.timeframe == timeframe &&
        other.startDate == startDate &&
        other.endDate == endDate;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, exchange.hashCode);
    hash = _SystemHash.combine(hash, pair.hashCode);
    hash = _SystemHash.combine(hash, timeframe.hashCode);
    hash = _SystemHash.combine(hash, startDate.hashCode);
    hash = _SystemHash.combine(hash, endDate.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin PatternStatisticsRef
    on AutoDisposeFutureProviderRef<Map<String, dynamic>> {
  /// The parameter `exchange` of this provider.
  String? get exchange;

  /// The parameter `pair` of this provider.
  String? get pair;

  /// The parameter `timeframe` of this provider.
  String? get timeframe;

  /// The parameter `startDate` of this provider.
  DateTime? get startDate;

  /// The parameter `endDate` of this provider.
  DateTime? get endDate;
}

class _PatternStatisticsProviderElement
    extends AutoDisposeFutureProviderElement<Map<String, dynamic>>
    with PatternStatisticsRef {
  _PatternStatisticsProviderElement(super.provider);

  @override
  String? get exchange => (origin as PatternStatisticsProvider).exchange;
  @override
  String? get pair => (origin as PatternStatisticsProvider).pair;
  @override
  String? get timeframe => (origin as PatternStatisticsProvider).timeframe;
  @override
  DateTime? get startDate => (origin as PatternStatisticsProvider).startDate;
  @override
  DateTime? get endDate => (origin as PatternStatisticsProvider).endDate;
}

String _$recommendedPatternsHash() =>
    r'0cbb44390c46d1b6de0afd85d8a458357b582050';

/// Provider for recommended patterns
///
/// Copied from [recommendedPatterns].
@ProviderFor(recommendedPatterns)
const recommendedPatternsProvider = RecommendedPatternsFamily();

/// Provider for recommended patterns
///
/// Copied from [recommendedPatterns].
class RecommendedPatternsFamily
    extends Family<AsyncValue<List<PatternDetection>>> {
  /// Provider for recommended patterns
  ///
  /// Copied from [recommendedPatterns].
  const RecommendedPatternsFamily();

  /// Provider for recommended patterns
  ///
  /// Copied from [recommendedPatterns].
  RecommendedPatternsProvider call({
    required String exchange,
    required String pair,
    required String timeframe,
    int limit = 5,
  }) {
    return RecommendedPatternsProvider(
      exchange: exchange,
      pair: pair,
      timeframe: timeframe,
      limit: limit,
    );
  }

  @override
  RecommendedPatternsProvider getProviderOverride(
    covariant RecommendedPatternsProvider provider,
  ) {
    return call(
      exchange: provider.exchange,
      pair: provider.pair,
      timeframe: provider.timeframe,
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
  String? get name => r'recommendedPatternsProvider';
}

/// Provider for recommended patterns
///
/// Copied from [recommendedPatterns].
class RecommendedPatternsProvider
    extends AutoDisposeFutureProvider<List<PatternDetection>> {
  /// Provider for recommended patterns
  ///
  /// Copied from [recommendedPatterns].
  RecommendedPatternsProvider({
    required String exchange,
    required String pair,
    required String timeframe,
    int limit = 5,
  }) : this._internal(
          (ref) => recommendedPatterns(
            ref as RecommendedPatternsRef,
            exchange: exchange,
            pair: pair,
            timeframe: timeframe,
            limit: limit,
          ),
          from: recommendedPatternsProvider,
          name: r'recommendedPatternsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$recommendedPatternsHash,
          dependencies: RecommendedPatternsFamily._dependencies,
          allTransitiveDependencies:
              RecommendedPatternsFamily._allTransitiveDependencies,
          exchange: exchange,
          pair: pair,
          timeframe: timeframe,
          limit: limit,
        );

  RecommendedPatternsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.exchange,
    required this.pair,
    required this.timeframe,
    required this.limit,
  }) : super.internal();

  final String exchange;
  final String pair;
  final String timeframe;
  final int limit;

  @override
  Override overrideWith(
    FutureOr<List<PatternDetection>> Function(RecommendedPatternsRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: RecommendedPatternsProvider._internal(
        (ref) => create(ref as RecommendedPatternsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        exchange: exchange,
        pair: pair,
        timeframe: timeframe,
        limit: limit,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<PatternDetection>> createElement() {
    return _RecommendedPatternsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is RecommendedPatternsProvider &&
        other.exchange == exchange &&
        other.pair == pair &&
        other.timeframe == timeframe &&
        other.limit == limit;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, exchange.hashCode);
    hash = _SystemHash.combine(hash, pair.hashCode);
    hash = _SystemHash.combine(hash, timeframe.hashCode);
    hash = _SystemHash.combine(hash, limit.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin RecommendedPatternsRef
    on AutoDisposeFutureProviderRef<List<PatternDetection>> {
  /// The parameter `exchange` of this provider.
  String get exchange;

  /// The parameter `pair` of this provider.
  String get pair;

  /// The parameter `timeframe` of this provider.
  String get timeframe;

  /// The parameter `limit` of this provider.
  int get limit;
}

class _RecommendedPatternsProviderElement
    extends AutoDisposeFutureProviderElement<List<PatternDetection>>
    with RecommendedPatternsRef {
  _RecommendedPatternsProviderElement(super.provider);

  @override
  String get exchange => (origin as RecommendedPatternsProvider).exchange;
  @override
  String get pair => (origin as RecommendedPatternsProvider).pair;
  @override
  String get timeframe => (origin as RecommendedPatternsProvider).timeframe;
  @override
  int get limit => (origin as RecommendedPatternsProvider).limit;
}

String _$patternDetectionProviderHash() =>
    r'2de9966399177bb671b1b74d52d855e8188e57db';

abstract class _$PatternDetectionProvider
    extends BuildlessAutoDisposeAsyncNotifier<List<PatternDetection>> {
  late final PatternDetectionParams params;

  FutureOr<List<PatternDetection>> build(
    PatternDetectionParams params,
  );
}

/// Provider for pattern detection
///
/// Detects technical patterns on charts with automatic refresh
/// and error handling with retry logic.
///
/// Requirements: 7.1
///
/// Copied from [PatternDetectionProvider].
@ProviderFor(PatternDetectionProvider)
const patternDetectionProviderProvider = PatternDetectionProviderFamily();

/// Provider for pattern detection
///
/// Detects technical patterns on charts with automatic refresh
/// and error handling with retry logic.
///
/// Requirements: 7.1
///
/// Copied from [PatternDetectionProvider].
class PatternDetectionProviderFamily
    extends Family<AsyncValue<List<PatternDetection>>> {
  /// Provider for pattern detection
  ///
  /// Detects technical patterns on charts with automatic refresh
  /// and error handling with retry logic.
  ///
  /// Requirements: 7.1
  ///
  /// Copied from [PatternDetectionProvider].
  const PatternDetectionProviderFamily();

  /// Provider for pattern detection
  ///
  /// Detects technical patterns on charts with automatic refresh
  /// and error handling with retry logic.
  ///
  /// Requirements: 7.1
  ///
  /// Copied from [PatternDetectionProvider].
  PatternDetectionProviderProvider call(
    PatternDetectionParams params,
  ) {
    return PatternDetectionProviderProvider(
      params,
    );
  }

  @override
  PatternDetectionProviderProvider getProviderOverride(
    covariant PatternDetectionProviderProvider provider,
  ) {
    return call(
      provider.params,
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
  String? get name => r'patternDetectionProviderProvider';
}

/// Provider for pattern detection
///
/// Detects technical patterns on charts with automatic refresh
/// and error handling with retry logic.
///
/// Requirements: 7.1
///
/// Copied from [PatternDetectionProvider].
class PatternDetectionProviderProvider
    extends AutoDisposeAsyncNotifierProviderImpl<PatternDetectionProvider,
        List<PatternDetection>> {
  /// Provider for pattern detection
  ///
  /// Detects technical patterns on charts with automatic refresh
  /// and error handling with retry logic.
  ///
  /// Requirements: 7.1
  ///
  /// Copied from [PatternDetectionProvider].
  PatternDetectionProviderProvider(
    PatternDetectionParams params,
  ) : this._internal(
          () => PatternDetectionProvider()..params = params,
          from: patternDetectionProviderProvider,
          name: r'patternDetectionProviderProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$patternDetectionProviderHash,
          dependencies: PatternDetectionProviderFamily._dependencies,
          allTransitiveDependencies:
              PatternDetectionProviderFamily._allTransitiveDependencies,
          params: params,
        );

  PatternDetectionProviderProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.params,
  }) : super.internal();

  final PatternDetectionParams params;

  @override
  FutureOr<List<PatternDetection>> runNotifierBuild(
    covariant PatternDetectionProvider notifier,
  ) {
    return notifier.build(
      params,
    );
  }

  @override
  Override overrideWith(PatternDetectionProvider Function() create) {
    return ProviderOverride(
      origin: this,
      override: PatternDetectionProviderProvider._internal(
        () => create()..params = params,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        params: params,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<PatternDetectionProvider,
      List<PatternDetection>> createElement() {
    return _PatternDetectionProviderProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is PatternDetectionProviderProvider && other.params == params;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, params.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin PatternDetectionProviderRef
    on AutoDisposeAsyncNotifierProviderRef<List<PatternDetection>> {
  /// The parameter `params` of this provider.
  PatternDetectionParams get params;
}

class _PatternDetectionProviderProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<PatternDetectionProvider,
        List<PatternDetection>> with PatternDetectionProviderRef {
  _PatternDetectionProviderProviderElement(super.provider);

  @override
  PatternDetectionParams get params =>
      (origin as PatternDetectionProviderProvider).params;
}

String _$supportResistanceProviderHash() =>
    r'c00942a8ada88981b436255b659d306fcbe31719';

abstract class _$SupportResistanceProvider
    extends BuildlessAutoDisposeAsyncNotifier<List<SupportResistanceLevel>> {
  late final SupportResistanceParams params;

  FutureOr<List<SupportResistanceLevel>> build(
    SupportResistanceParams params,
  );
}

/// Provider for support and resistance levels
///
/// Detects key price levels with automatic refresh and filtering.
///
/// Requirements: 7.3
///
/// Copied from [SupportResistanceProvider].
@ProviderFor(SupportResistanceProvider)
const supportResistanceProviderProvider = SupportResistanceProviderFamily();

/// Provider for support and resistance levels
///
/// Detects key price levels with automatic refresh and filtering.
///
/// Requirements: 7.3
///
/// Copied from [SupportResistanceProvider].
class SupportResistanceProviderFamily
    extends Family<AsyncValue<List<SupportResistanceLevel>>> {
  /// Provider for support and resistance levels
  ///
  /// Detects key price levels with automatic refresh and filtering.
  ///
  /// Requirements: 7.3
  ///
  /// Copied from [SupportResistanceProvider].
  const SupportResistanceProviderFamily();

  /// Provider for support and resistance levels
  ///
  /// Detects key price levels with automatic refresh and filtering.
  ///
  /// Requirements: 7.3
  ///
  /// Copied from [SupportResistanceProvider].
  SupportResistanceProviderProvider call(
    SupportResistanceParams params,
  ) {
    return SupportResistanceProviderProvider(
      params,
    );
  }

  @override
  SupportResistanceProviderProvider getProviderOverride(
    covariant SupportResistanceProviderProvider provider,
  ) {
    return call(
      provider.params,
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
  String? get name => r'supportResistanceProviderProvider';
}

/// Provider for support and resistance levels
///
/// Detects key price levels with automatic refresh and filtering.
///
/// Requirements: 7.3
///
/// Copied from [SupportResistanceProvider].
class SupportResistanceProviderProvider
    extends AutoDisposeAsyncNotifierProviderImpl<SupportResistanceProvider,
        List<SupportResistanceLevel>> {
  /// Provider for support and resistance levels
  ///
  /// Detects key price levels with automatic refresh and filtering.
  ///
  /// Requirements: 7.3
  ///
  /// Copied from [SupportResistanceProvider].
  SupportResistanceProviderProvider(
    SupportResistanceParams params,
  ) : this._internal(
          () => SupportResistanceProvider()..params = params,
          from: supportResistanceProviderProvider,
          name: r'supportResistanceProviderProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$supportResistanceProviderHash,
          dependencies: SupportResistanceProviderFamily._dependencies,
          allTransitiveDependencies:
              SupportResistanceProviderFamily._allTransitiveDependencies,
          params: params,
        );

  SupportResistanceProviderProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.params,
  }) : super.internal();

  final SupportResistanceParams params;

  @override
  FutureOr<List<SupportResistanceLevel>> runNotifierBuild(
    covariant SupportResistanceProvider notifier,
  ) {
    return notifier.build(
      params,
    );
  }

  @override
  Override overrideWith(SupportResistanceProvider Function() create) {
    return ProviderOverride(
      origin: this,
      override: SupportResistanceProviderProvider._internal(
        () => create()..params = params,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        params: params,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<SupportResistanceProvider,
      List<SupportResistanceLevel>> createElement() {
    return _SupportResistanceProviderProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is SupportResistanceProviderProvider && other.params == params;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, params.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin SupportResistanceProviderRef
    on AutoDisposeAsyncNotifierProviderRef<List<SupportResistanceLevel>> {
  /// The parameter `params` of this provider.
  SupportResistanceParams get params;
}

class _SupportResistanceProviderProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<SupportResistanceProvider,
        List<SupportResistanceLevel>> with SupportResistanceProviderRef {
  _SupportResistanceProviderProviderElement(super.provider);

  @override
  SupportResistanceParams get params =>
      (origin as SupportResistanceProviderProvider).params;
}

String _$tradingSignalsProviderHash() =>
    r'f8d6e8878b19ab17f3868f4b7a6833493eb60ed2';

abstract class _$TradingSignalsProvider
    extends BuildlessAutoDisposeAsyncNotifier<List<TradingSignal>> {
  late final TradingSignalsParams params;

  FutureOr<List<TradingSignal>> build(
    TradingSignalsParams params,
  );
}

/// Provider for trading signals
///
/// Generates actionable trading signals from patterns and levels.
///
/// Requirements: 7.5
///
/// Copied from [TradingSignalsProvider].
@ProviderFor(TradingSignalsProvider)
const tradingSignalsProviderProvider = TradingSignalsProviderFamily();

/// Provider for trading signals
///
/// Generates actionable trading signals from patterns and levels.
///
/// Requirements: 7.5
///
/// Copied from [TradingSignalsProvider].
class TradingSignalsProviderFamily
    extends Family<AsyncValue<List<TradingSignal>>> {
  /// Provider for trading signals
  ///
  /// Generates actionable trading signals from patterns and levels.
  ///
  /// Requirements: 7.5
  ///
  /// Copied from [TradingSignalsProvider].
  const TradingSignalsProviderFamily();

  /// Provider for trading signals
  ///
  /// Generates actionable trading signals from patterns and levels.
  ///
  /// Requirements: 7.5
  ///
  /// Copied from [TradingSignalsProvider].
  TradingSignalsProviderProvider call(
    TradingSignalsParams params,
  ) {
    return TradingSignalsProviderProvider(
      params,
    );
  }

  @override
  TradingSignalsProviderProvider getProviderOverride(
    covariant TradingSignalsProviderProvider provider,
  ) {
    return call(
      provider.params,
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
  String? get name => r'tradingSignalsProviderProvider';
}

/// Provider for trading signals
///
/// Generates actionable trading signals from patterns and levels.
///
/// Requirements: 7.5
///
/// Copied from [TradingSignalsProvider].
class TradingSignalsProviderProvider
    extends AutoDisposeAsyncNotifierProviderImpl<TradingSignalsProvider,
        List<TradingSignal>> {
  /// Provider for trading signals
  ///
  /// Generates actionable trading signals from patterns and levels.
  ///
  /// Requirements: 7.5
  ///
  /// Copied from [TradingSignalsProvider].
  TradingSignalsProviderProvider(
    TradingSignalsParams params,
  ) : this._internal(
          () => TradingSignalsProvider()..params = params,
          from: tradingSignalsProviderProvider,
          name: r'tradingSignalsProviderProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$tradingSignalsProviderHash,
          dependencies: TradingSignalsProviderFamily._dependencies,
          allTransitiveDependencies:
              TradingSignalsProviderFamily._allTransitiveDependencies,
          params: params,
        );

  TradingSignalsProviderProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.params,
  }) : super.internal();

  final TradingSignalsParams params;

  @override
  FutureOr<List<TradingSignal>> runNotifierBuild(
    covariant TradingSignalsProvider notifier,
  ) {
    return notifier.build(
      params,
    );
  }

  @override
  Override overrideWith(TradingSignalsProvider Function() create) {
    return ProviderOverride(
      origin: this,
      override: TradingSignalsProviderProvider._internal(
        () => create()..params = params,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        params: params,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<TradingSignalsProvider,
      List<TradingSignal>> createElement() {
    return _TradingSignalsProviderProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TradingSignalsProviderProvider && other.params == params;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, params.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin TradingSignalsProviderRef
    on AutoDisposeAsyncNotifierProviderRef<List<TradingSignal>> {
  /// The parameter `params` of this provider.
  TradingSignalsParams get params;
}

class _TradingSignalsProviderProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<TradingSignalsProvider,
        List<TradingSignal>> with TradingSignalsProviderRef {
  _TradingSignalsProviderProviderElement(super.provider);

  @override
  TradingSignalsParams get params =>
      (origin as TradingSignalsProviderProvider).params;
}

String _$patternNotificationSubscriptionHash() =>
    r'617211262e1600585181166510fdc077548ee7a2';

/// Provider for pattern notification subscriptions
///
/// Manages subscriptions to pattern completion notifications.
///
/// Copied from [PatternNotificationSubscription].
@ProviderFor(PatternNotificationSubscription)
final patternNotificationSubscriptionProvider =
    AutoDisposeAsyncNotifierProvider<PatternNotificationSubscription,
        String?>.internal(
  PatternNotificationSubscription.new,
  name: r'patternNotificationSubscriptionProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$patternNotificationSubscriptionHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$PatternNotificationSubscription = AutoDisposeAsyncNotifier<String?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
