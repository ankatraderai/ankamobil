// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scalping_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$scalpingOpportunityProviderHash() =>
    r'c392447d6aff4187bb0522f0c1cbc21b27e7ab6a';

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

abstract class _$ScalpingOpportunityProvider
    extends BuildlessAutoDisposeAsyncNotifier<ScalpingOpportunity?> {
  late final ScalpingOpportunityParams params;

  FutureOr<ScalpingOpportunity?> build(
    ScalpingOpportunityParams params,
  );
}

/// Provider for scalping opportunity analysis
///
/// Analyzes market conditions for scalping opportunities with
/// periodic refresh and quality filtering.
///
/// Requirements: 8.2, 8.3
///
/// Copied from [ScalpingOpportunityProvider].
@ProviderFor(ScalpingOpportunityProvider)
const scalpingOpportunityProviderProvider = ScalpingOpportunityProviderFamily();

/// Provider for scalping opportunity analysis
///
/// Analyzes market conditions for scalping opportunities with
/// periodic refresh and quality filtering.
///
/// Requirements: 8.2, 8.3
///
/// Copied from [ScalpingOpportunityProvider].
class ScalpingOpportunityProviderFamily
    extends Family<AsyncValue<ScalpingOpportunity?>> {
  /// Provider for scalping opportunity analysis
  ///
  /// Analyzes market conditions for scalping opportunities with
  /// periodic refresh and quality filtering.
  ///
  /// Requirements: 8.2, 8.3
  ///
  /// Copied from [ScalpingOpportunityProvider].
  const ScalpingOpportunityProviderFamily();

  /// Provider for scalping opportunity analysis
  ///
  /// Analyzes market conditions for scalping opportunities with
  /// periodic refresh and quality filtering.
  ///
  /// Requirements: 8.2, 8.3
  ///
  /// Copied from [ScalpingOpportunityProvider].
  ScalpingOpportunityProviderProvider call(
    ScalpingOpportunityParams params,
  ) {
    return ScalpingOpportunityProviderProvider(
      params,
    );
  }

  @override
  ScalpingOpportunityProviderProvider getProviderOverride(
    covariant ScalpingOpportunityProviderProvider provider,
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
  String? get name => r'scalpingOpportunityProviderProvider';
}

/// Provider for scalping opportunity analysis
///
/// Analyzes market conditions for scalping opportunities with
/// periodic refresh and quality filtering.
///
/// Requirements: 8.2, 8.3
///
/// Copied from [ScalpingOpportunityProvider].
class ScalpingOpportunityProviderProvider
    extends AutoDisposeAsyncNotifierProviderImpl<ScalpingOpportunityProvider,
        ScalpingOpportunity?> {
  /// Provider for scalping opportunity analysis
  ///
  /// Analyzes market conditions for scalping opportunities with
  /// periodic refresh and quality filtering.
  ///
  /// Requirements: 8.2, 8.3
  ///
  /// Copied from [ScalpingOpportunityProvider].
  ScalpingOpportunityProviderProvider(
    ScalpingOpportunityParams params,
  ) : this._internal(
          () => ScalpingOpportunityProvider()..params = params,
          from: scalpingOpportunityProviderProvider,
          name: r'scalpingOpportunityProviderProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$scalpingOpportunityProviderHash,
          dependencies: ScalpingOpportunityProviderFamily._dependencies,
          allTransitiveDependencies:
              ScalpingOpportunityProviderFamily._allTransitiveDependencies,
          params: params,
        );

  ScalpingOpportunityProviderProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.params,
  }) : super.internal();

  final ScalpingOpportunityParams params;

  @override
  FutureOr<ScalpingOpportunity?> runNotifierBuild(
    covariant ScalpingOpportunityProvider notifier,
  ) {
    return notifier.build(
      params,
    );
  }

  @override
  Override overrideWith(ScalpingOpportunityProvider Function() create) {
    return ProviderOverride(
      origin: this,
      override: ScalpingOpportunityProviderProvider._internal(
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
  AutoDisposeAsyncNotifierProviderElement<ScalpingOpportunityProvider,
      ScalpingOpportunity?> createElement() {
    return _ScalpingOpportunityProviderProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ScalpingOpportunityProviderProvider &&
        other.params == params;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, params.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin ScalpingOpportunityProviderRef
    on AutoDisposeAsyncNotifierProviderRef<ScalpingOpportunity?> {
  /// The parameter `params` of this provider.
  ScalpingOpportunityParams get params;
}

class _ScalpingOpportunityProviderProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<ScalpingOpportunityProvider,
        ScalpingOpportunity?> with ScalpingOpportunityProviderRef {
  _ScalpingOpportunityProviderProviderElement(super.provider);

  @override
  ScalpingOpportunityParams get params =>
      (origin as ScalpingOpportunityProviderProvider).params;
}

String _$scalpingSignalsProviderHash() =>
    r'bb44451e174627fcbaa30c680566a0748b22ca21';

abstract class _$ScalpingSignalsProvider
    extends BuildlessAutoDisposeAsyncNotifier<List<ScalpingSignal>> {
  late final ScalpingSignalsParams params;

  FutureOr<List<ScalpingSignal>> build(
    ScalpingSignalsParams params,
  );
}

/// Provider for scalping signals
///
/// Retrieves real-time scalping signals with automatic refresh.
///
/// Requirements: 8.5
///
/// Copied from [ScalpingSignalsProvider].
@ProviderFor(ScalpingSignalsProvider)
const scalpingSignalsProviderProvider = ScalpingSignalsProviderFamily();

/// Provider for scalping signals
///
/// Retrieves real-time scalping signals with automatic refresh.
///
/// Requirements: 8.5
///
/// Copied from [ScalpingSignalsProvider].
class ScalpingSignalsProviderFamily
    extends Family<AsyncValue<List<ScalpingSignal>>> {
  /// Provider for scalping signals
  ///
  /// Retrieves real-time scalping signals with automatic refresh.
  ///
  /// Requirements: 8.5
  ///
  /// Copied from [ScalpingSignalsProvider].
  const ScalpingSignalsProviderFamily();

  /// Provider for scalping signals
  ///
  /// Retrieves real-time scalping signals with automatic refresh.
  ///
  /// Requirements: 8.5
  ///
  /// Copied from [ScalpingSignalsProvider].
  ScalpingSignalsProviderProvider call(
    ScalpingSignalsParams params,
  ) {
    return ScalpingSignalsProviderProvider(
      params,
    );
  }

  @override
  ScalpingSignalsProviderProvider getProviderOverride(
    covariant ScalpingSignalsProviderProvider provider,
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
  String? get name => r'scalpingSignalsProviderProvider';
}

/// Provider for scalping signals
///
/// Retrieves real-time scalping signals with automatic refresh.
///
/// Requirements: 8.5
///
/// Copied from [ScalpingSignalsProvider].
class ScalpingSignalsProviderProvider
    extends AutoDisposeAsyncNotifierProviderImpl<ScalpingSignalsProvider,
        List<ScalpingSignal>> {
  /// Provider for scalping signals
  ///
  /// Retrieves real-time scalping signals with automatic refresh.
  ///
  /// Requirements: 8.5
  ///
  /// Copied from [ScalpingSignalsProvider].
  ScalpingSignalsProviderProvider(
    ScalpingSignalsParams params,
  ) : this._internal(
          () => ScalpingSignalsProvider()..params = params,
          from: scalpingSignalsProviderProvider,
          name: r'scalpingSignalsProviderProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$scalpingSignalsProviderHash,
          dependencies: ScalpingSignalsProviderFamily._dependencies,
          allTransitiveDependencies:
              ScalpingSignalsProviderFamily._allTransitiveDependencies,
          params: params,
        );

  ScalpingSignalsProviderProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.params,
  }) : super.internal();

  final ScalpingSignalsParams params;

  @override
  FutureOr<List<ScalpingSignal>> runNotifierBuild(
    covariant ScalpingSignalsProvider notifier,
  ) {
    return notifier.build(
      params,
    );
  }

  @override
  Override overrideWith(ScalpingSignalsProvider Function() create) {
    return ProviderOverride(
      origin: this,
      override: ScalpingSignalsProviderProvider._internal(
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
  AutoDisposeAsyncNotifierProviderElement<ScalpingSignalsProvider,
      List<ScalpingSignal>> createElement() {
    return _ScalpingSignalsProviderProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ScalpingSignalsProviderProvider && other.params == params;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, params.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin ScalpingSignalsProviderRef
    on AutoDisposeAsyncNotifierProviderRef<List<ScalpingSignal>> {
  /// The parameter `params` of this provider.
  ScalpingSignalsParams get params;
}

class _ScalpingSignalsProviderProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<ScalpingSignalsProvider,
        List<ScalpingSignal>> with ScalpingSignalsProviderRef {
  _ScalpingSignalsProviderProviderElement(super.provider);

  @override
  ScalpingSignalsParams get params =>
      (origin as ScalpingSignalsProviderProvider).params;
}

String _$scalpingBotStatusProviderHash() =>
    r'39713229d3a1ab8e2d7012a361c1a0ade2762703';

abstract class _$ScalpingBotStatusProvider
    extends BuildlessAutoDisposeAsyncNotifier<Map<String, dynamic>> {
  late final ScalpingBotParams params;

  FutureOr<Map<String, dynamic>> build(
    ScalpingBotParams params,
  );
}

/// Provider for scalping bot status
///
/// Manages scalping bot state and provides control methods.
///
/// Requirements: 8.6, 8.8
///
/// Copied from [ScalpingBotStatusProvider].
@ProviderFor(ScalpingBotStatusProvider)
const scalpingBotStatusProviderProvider = ScalpingBotStatusProviderFamily();

/// Provider for scalping bot status
///
/// Manages scalping bot state and provides control methods.
///
/// Requirements: 8.6, 8.8
///
/// Copied from [ScalpingBotStatusProvider].
class ScalpingBotStatusProviderFamily
    extends Family<AsyncValue<Map<String, dynamic>>> {
  /// Provider for scalping bot status
  ///
  /// Manages scalping bot state and provides control methods.
  ///
  /// Requirements: 8.6, 8.8
  ///
  /// Copied from [ScalpingBotStatusProvider].
  const ScalpingBotStatusProviderFamily();

  /// Provider for scalping bot status
  ///
  /// Manages scalping bot state and provides control methods.
  ///
  /// Requirements: 8.6, 8.8
  ///
  /// Copied from [ScalpingBotStatusProvider].
  ScalpingBotStatusProviderProvider call(
    ScalpingBotParams params,
  ) {
    return ScalpingBotStatusProviderProvider(
      params,
    );
  }

  @override
  ScalpingBotStatusProviderProvider getProviderOverride(
    covariant ScalpingBotStatusProviderProvider provider,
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
  String? get name => r'scalpingBotStatusProviderProvider';
}

/// Provider for scalping bot status
///
/// Manages scalping bot state and provides control methods.
///
/// Requirements: 8.6, 8.8
///
/// Copied from [ScalpingBotStatusProvider].
class ScalpingBotStatusProviderProvider
    extends AutoDisposeAsyncNotifierProviderImpl<ScalpingBotStatusProvider,
        Map<String, dynamic>> {
  /// Provider for scalping bot status
  ///
  /// Manages scalping bot state and provides control methods.
  ///
  /// Requirements: 8.6, 8.8
  ///
  /// Copied from [ScalpingBotStatusProvider].
  ScalpingBotStatusProviderProvider(
    ScalpingBotParams params,
  ) : this._internal(
          () => ScalpingBotStatusProvider()..params = params,
          from: scalpingBotStatusProviderProvider,
          name: r'scalpingBotStatusProviderProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$scalpingBotStatusProviderHash,
          dependencies: ScalpingBotStatusProviderFamily._dependencies,
          allTransitiveDependencies:
              ScalpingBotStatusProviderFamily._allTransitiveDependencies,
          params: params,
        );

  ScalpingBotStatusProviderProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.params,
  }) : super.internal();

  final ScalpingBotParams params;

  @override
  FutureOr<Map<String, dynamic>> runNotifierBuild(
    covariant ScalpingBotStatusProvider notifier,
  ) {
    return notifier.build(
      params,
    );
  }

  @override
  Override overrideWith(ScalpingBotStatusProvider Function() create) {
    return ProviderOverride(
      origin: this,
      override: ScalpingBotStatusProviderProvider._internal(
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
  AutoDisposeAsyncNotifierProviderElement<ScalpingBotStatusProvider,
      Map<String, dynamic>> createElement() {
    return _ScalpingBotStatusProviderProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ScalpingBotStatusProviderProvider && other.params == params;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, params.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin ScalpingBotStatusProviderRef
    on AutoDisposeAsyncNotifierProviderRef<Map<String, dynamic>> {
  /// The parameter `params` of this provider.
  ScalpingBotParams get params;
}

class _ScalpingBotStatusProviderProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<ScalpingBotStatusProvider,
        Map<String, dynamic>> with ScalpingBotStatusProviderRef {
  _ScalpingBotStatusProviderProviderElement(super.provider);

  @override
  ScalpingBotParams get params =>
      (origin as ScalpingBotStatusProviderProvider).params;
}

String _$scalpingBotMetricsProviderHash() =>
    r'28b0a777b5b8b0a0a24e1fa509376c5d27920041';

abstract class _$ScalpingBotMetricsProvider
    extends BuildlessAutoDisposeAsyncNotifier<Map<String, dynamic>> {
  late final ScalpingBotParams params;

  FutureOr<Map<String, dynamic>> build(
    ScalpingBotParams params,
  );
}

/// Provider for scalping bot metrics
///
/// Provides real-time metrics for active scalping bot.
///
/// Requirements: 8.7
///
/// Copied from [ScalpingBotMetricsProvider].
@ProviderFor(ScalpingBotMetricsProvider)
const scalpingBotMetricsProviderProvider = ScalpingBotMetricsProviderFamily();

/// Provider for scalping bot metrics
///
/// Provides real-time metrics for active scalping bot.
///
/// Requirements: 8.7
///
/// Copied from [ScalpingBotMetricsProvider].
class ScalpingBotMetricsProviderFamily
    extends Family<AsyncValue<Map<String, dynamic>>> {
  /// Provider for scalping bot metrics
  ///
  /// Provides real-time metrics for active scalping bot.
  ///
  /// Requirements: 8.7
  ///
  /// Copied from [ScalpingBotMetricsProvider].
  const ScalpingBotMetricsProviderFamily();

  /// Provider for scalping bot metrics
  ///
  /// Provides real-time metrics for active scalping bot.
  ///
  /// Requirements: 8.7
  ///
  /// Copied from [ScalpingBotMetricsProvider].
  ScalpingBotMetricsProviderProvider call(
    ScalpingBotParams params,
  ) {
    return ScalpingBotMetricsProviderProvider(
      params,
    );
  }

  @override
  ScalpingBotMetricsProviderProvider getProviderOverride(
    covariant ScalpingBotMetricsProviderProvider provider,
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
  String? get name => r'scalpingBotMetricsProviderProvider';
}

/// Provider for scalping bot metrics
///
/// Provides real-time metrics for active scalping bot.
///
/// Requirements: 8.7
///
/// Copied from [ScalpingBotMetricsProvider].
class ScalpingBotMetricsProviderProvider
    extends AutoDisposeAsyncNotifierProviderImpl<ScalpingBotMetricsProvider,
        Map<String, dynamic>> {
  /// Provider for scalping bot metrics
  ///
  /// Provides real-time metrics for active scalping bot.
  ///
  /// Requirements: 8.7
  ///
  /// Copied from [ScalpingBotMetricsProvider].
  ScalpingBotMetricsProviderProvider(
    ScalpingBotParams params,
  ) : this._internal(
          () => ScalpingBotMetricsProvider()..params = params,
          from: scalpingBotMetricsProviderProvider,
          name: r'scalpingBotMetricsProviderProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$scalpingBotMetricsProviderHash,
          dependencies: ScalpingBotMetricsProviderFamily._dependencies,
          allTransitiveDependencies:
              ScalpingBotMetricsProviderFamily._allTransitiveDependencies,
          params: params,
        );

  ScalpingBotMetricsProviderProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.params,
  }) : super.internal();

  final ScalpingBotParams params;

  @override
  FutureOr<Map<String, dynamic>> runNotifierBuild(
    covariant ScalpingBotMetricsProvider notifier,
  ) {
    return notifier.build(
      params,
    );
  }

  @override
  Override overrideWith(ScalpingBotMetricsProvider Function() create) {
    return ProviderOverride(
      origin: this,
      override: ScalpingBotMetricsProviderProvider._internal(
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
  AutoDisposeAsyncNotifierProviderElement<ScalpingBotMetricsProvider,
      Map<String, dynamic>> createElement() {
    return _ScalpingBotMetricsProviderProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ScalpingBotMetricsProviderProvider &&
        other.params == params;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, params.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin ScalpingBotMetricsProviderRef
    on AutoDisposeAsyncNotifierProviderRef<Map<String, dynamic>> {
  /// The parameter `params` of this provider.
  ScalpingBotParams get params;
}

class _ScalpingBotMetricsProviderProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<ScalpingBotMetricsProvider,
        Map<String, dynamic>> with ScalpingBotMetricsProviderRef {
  _ScalpingBotMetricsProviderProviderElement(super.provider);

  @override
  ScalpingBotParams get params =>
      (origin as ScalpingBotMetricsProviderProvider).params;
}

String _$scalpingTradeExecutionProviderHash() =>
    r'a092489fabfb96f6be7782f866d5c74b654662a8';

/// Provider for executing scalping trades
///
/// Handles quick trade execution for scalping opportunities.
///
/// Requirements: 8.4
///
/// Copied from [ScalpingTradeExecutionProvider].
@ProviderFor(ScalpingTradeExecutionProvider)
final scalpingTradeExecutionProviderProvider = AutoDisposeAsyncNotifierProvider<
    ScalpingTradeExecutionProvider, Map<String, dynamic>?>.internal(
  ScalpingTradeExecutionProvider.new,
  name: r'scalpingTradeExecutionProviderProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$scalpingTradeExecutionProviderHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$ScalpingTradeExecutionProvider
    = AutoDisposeAsyncNotifier<Map<String, dynamic>?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
