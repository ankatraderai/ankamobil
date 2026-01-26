// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trailing_stop_template_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$stopLossServiceHash() => r'1989c627f2b1fe3d38f8b60d535d1adf4cf9e3bf';

/// Provider for Stop Loss Service (for template operations)
///
/// Copied from [stopLossService].
@ProviderFor(stopLossService)
final stopLossServiceProvider = AutoDisposeProvider<StopLossService>.internal(
  stopLossService,
  name: r'stopLossServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$stopLossServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef StopLossServiceRef = AutoDisposeProviderRef<StopLossService>;
String _$trailingStopTemplatesHash() =>
    r'0e87003ef5a02f72bd80dcc6c1b0907c2e870531';

/// Provider for Trailing Stop Templates
///
/// Fetches all available trailing stop templates (built-in + custom)
///
/// Copied from [trailingStopTemplates].
@ProviderFor(trailingStopTemplates)
final trailingStopTemplatesProvider =
    AutoDisposeFutureProvider<List<TrailingStopTemplate>>.internal(
  trailingStopTemplates,
  name: r'trailingStopTemplatesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$trailingStopTemplatesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef TrailingStopTemplatesRef
    = AutoDisposeFutureProviderRef<List<TrailingStopTemplate>>;
String _$trailingStopStatusHash() =>
    r'2faf4da00d57c072936a14735284e6d50d01d20a';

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

/// Provider for Trailing Stop Status
///
/// Fetches status of active trailing stops for a position
///
/// Copied from [trailingStopStatus].
@ProviderFor(trailingStopStatus)
const trailingStopStatusProvider = TrailingStopStatusFamily();

/// Provider for Trailing Stop Status
///
/// Fetches status of active trailing stops for a position
///
/// Copied from [trailingStopStatus].
class TrailingStopStatusFamily extends Family<AsyncValue<TrailingStopStatus?>> {
  /// Provider for Trailing Stop Status
  ///
  /// Fetches status of active trailing stops for a position
  ///
  /// Copied from [trailingStopStatus].
  const TrailingStopStatusFamily();

  /// Provider for Trailing Stop Status
  ///
  /// Fetches status of active trailing stops for a position
  ///
  /// Copied from [trailingStopStatus].
  TrailingStopStatusProvider call({
    required String positionId,
  }) {
    return TrailingStopStatusProvider(
      positionId: positionId,
    );
  }

  @override
  TrailingStopStatusProvider getProviderOverride(
    covariant TrailingStopStatusProvider provider,
  ) {
    return call(
      positionId: provider.positionId,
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
  String? get name => r'trailingStopStatusProvider';
}

/// Provider for Trailing Stop Status
///
/// Fetches status of active trailing stops for a position
///
/// Copied from [trailingStopStatus].
class TrailingStopStatusProvider
    extends AutoDisposeFutureProvider<TrailingStopStatus?> {
  /// Provider for Trailing Stop Status
  ///
  /// Fetches status of active trailing stops for a position
  ///
  /// Copied from [trailingStopStatus].
  TrailingStopStatusProvider({
    required String positionId,
  }) : this._internal(
          (ref) => trailingStopStatus(
            ref as TrailingStopStatusRef,
            positionId: positionId,
          ),
          from: trailingStopStatusProvider,
          name: r'trailingStopStatusProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$trailingStopStatusHash,
          dependencies: TrailingStopStatusFamily._dependencies,
          allTransitiveDependencies:
              TrailingStopStatusFamily._allTransitiveDependencies,
          positionId: positionId,
        );

  TrailingStopStatusProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.positionId,
  }) : super.internal();

  final String positionId;

  @override
  Override overrideWith(
    FutureOr<TrailingStopStatus?> Function(TrailingStopStatusRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TrailingStopStatusProvider._internal(
        (ref) => create(ref as TrailingStopStatusRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        positionId: positionId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<TrailingStopStatus?> createElement() {
    return _TrailingStopStatusProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TrailingStopStatusProvider &&
        other.positionId == positionId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, positionId.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin TrailingStopStatusRef
    on AutoDisposeFutureProviderRef<TrailingStopStatus?> {
  /// The parameter `positionId` of this provider.
  String get positionId;
}

class _TrailingStopStatusProviderElement
    extends AutoDisposeFutureProviderElement<TrailingStopStatus?>
    with TrailingStopStatusRef {
  _TrailingStopStatusProviderElement(super.provider);

  @override
  String get positionId => (origin as TrailingStopStatusProvider).positionId;
}

String _$applyTemplateToPositionHash() =>
    r'eb72e9fd7b030c21543f9279dbf94b12bbed399b';

/// Provider for applying template to position
///
/// Helper provider for applying a template to a position
///
/// Copied from [applyTemplateToPosition].
@ProviderFor(applyTemplateToPosition)
const applyTemplateToPositionProvider = ApplyTemplateToPositionFamily();

/// Provider for applying template to position
///
/// Helper provider for applying a template to a position
///
/// Copied from [applyTemplateToPosition].
class ApplyTemplateToPositionFamily extends Family<AsyncValue<bool>> {
  /// Provider for applying template to position
  ///
  /// Helper provider for applying a template to a position
  ///
  /// Copied from [applyTemplateToPosition].
  const ApplyTemplateToPositionFamily();

  /// Provider for applying template to position
  ///
  /// Helper provider for applying a template to a position
  ///
  /// Copied from [applyTemplateToPosition].
  ApplyTemplateToPositionProvider call({
    required String templateId,
    required String positionId,
    required String symbol,
    required double entryPrice,
  }) {
    return ApplyTemplateToPositionProvider(
      templateId: templateId,
      positionId: positionId,
      symbol: symbol,
      entryPrice: entryPrice,
    );
  }

  @override
  ApplyTemplateToPositionProvider getProviderOverride(
    covariant ApplyTemplateToPositionProvider provider,
  ) {
    return call(
      templateId: provider.templateId,
      positionId: provider.positionId,
      symbol: provider.symbol,
      entryPrice: provider.entryPrice,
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
  String? get name => r'applyTemplateToPositionProvider';
}

/// Provider for applying template to position
///
/// Helper provider for applying a template to a position
///
/// Copied from [applyTemplateToPosition].
class ApplyTemplateToPositionProvider extends AutoDisposeFutureProvider<bool> {
  /// Provider for applying template to position
  ///
  /// Helper provider for applying a template to a position
  ///
  /// Copied from [applyTemplateToPosition].
  ApplyTemplateToPositionProvider({
    required String templateId,
    required String positionId,
    required String symbol,
    required double entryPrice,
  }) : this._internal(
          (ref) => applyTemplateToPosition(
            ref as ApplyTemplateToPositionRef,
            templateId: templateId,
            positionId: positionId,
            symbol: symbol,
            entryPrice: entryPrice,
          ),
          from: applyTemplateToPositionProvider,
          name: r'applyTemplateToPositionProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$applyTemplateToPositionHash,
          dependencies: ApplyTemplateToPositionFamily._dependencies,
          allTransitiveDependencies:
              ApplyTemplateToPositionFamily._allTransitiveDependencies,
          templateId: templateId,
          positionId: positionId,
          symbol: symbol,
          entryPrice: entryPrice,
        );

  ApplyTemplateToPositionProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.templateId,
    required this.positionId,
    required this.symbol,
    required this.entryPrice,
  }) : super.internal();

  final String templateId;
  final String positionId;
  final String symbol;
  final double entryPrice;

  @override
  Override overrideWith(
    FutureOr<bool> Function(ApplyTemplateToPositionRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ApplyTemplateToPositionProvider._internal(
        (ref) => create(ref as ApplyTemplateToPositionRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        templateId: templateId,
        positionId: positionId,
        symbol: symbol,
        entryPrice: entryPrice,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<bool> createElement() {
    return _ApplyTemplateToPositionProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ApplyTemplateToPositionProvider &&
        other.templateId == templateId &&
        other.positionId == positionId &&
        other.symbol == symbol &&
        other.entryPrice == entryPrice;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, templateId.hashCode);
    hash = _SystemHash.combine(hash, positionId.hashCode);
    hash = _SystemHash.combine(hash, symbol.hashCode);
    hash = _SystemHash.combine(hash, entryPrice.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin ApplyTemplateToPositionRef on AutoDisposeFutureProviderRef<bool> {
  /// The parameter `templateId` of this provider.
  String get templateId;

  /// The parameter `positionId` of this provider.
  String get positionId;

  /// The parameter `symbol` of this provider.
  String get symbol;

  /// The parameter `entryPrice` of this provider.
  double get entryPrice;
}

class _ApplyTemplateToPositionProviderElement
    extends AutoDisposeFutureProviderElement<bool>
    with ApplyTemplateToPositionRef {
  _ApplyTemplateToPositionProviderElement(super.provider);

  @override
  String get templateId =>
      (origin as ApplyTemplateToPositionProvider).templateId;
  @override
  String get positionId =>
      (origin as ApplyTemplateToPositionProvider).positionId;
  @override
  String get symbol => (origin as ApplyTemplateToPositionProvider).symbol;
  @override
  double get entryPrice =>
      (origin as ApplyTemplateToPositionProvider).entryPrice;
}

String _$trailingStopTemplateControllerHash() =>
    r'b47c0a5835ba9da73a715739c6cfe6092fb97939';

/// State notifier for managing trailing stop templates with CRUD operations
///
/// Copied from [TrailingStopTemplateController].
@ProviderFor(TrailingStopTemplateController)
final trailingStopTemplateControllerProvider = AutoDisposeAsyncNotifierProvider<
    TrailingStopTemplateController, List<TrailingStopTemplate>>.internal(
  TrailingStopTemplateController.new,
  name: r'trailingStopTemplateControllerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$trailingStopTemplateControllerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$TrailingStopTemplateController
    = AutoDisposeAsyncNotifier<List<TrailingStopTemplate>>;
String _$trailingStopStatusControllerHash() =>
    r'7007a5215c1c2a94c943fab39fae102faf6a1aa5';

abstract class _$TrailingStopStatusController
    extends BuildlessAutoDisposeAsyncNotifier<TrailingStopStatus?> {
  late final String positionId;

  FutureOr<TrailingStopStatus?> build({
    required String positionId,
  });
}

/// State notifier for managing trailing stop status
///
/// Copied from [TrailingStopStatusController].
@ProviderFor(TrailingStopStatusController)
const trailingStopStatusControllerProvider =
    TrailingStopStatusControllerFamily();

/// State notifier for managing trailing stop status
///
/// Copied from [TrailingStopStatusController].
class TrailingStopStatusControllerFamily
    extends Family<AsyncValue<TrailingStopStatus?>> {
  /// State notifier for managing trailing stop status
  ///
  /// Copied from [TrailingStopStatusController].
  const TrailingStopStatusControllerFamily();

  /// State notifier for managing trailing stop status
  ///
  /// Copied from [TrailingStopStatusController].
  TrailingStopStatusControllerProvider call({
    required String positionId,
  }) {
    return TrailingStopStatusControllerProvider(
      positionId: positionId,
    );
  }

  @override
  TrailingStopStatusControllerProvider getProviderOverride(
    covariant TrailingStopStatusControllerProvider provider,
  ) {
    return call(
      positionId: provider.positionId,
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
  String? get name => r'trailingStopStatusControllerProvider';
}

/// State notifier for managing trailing stop status
///
/// Copied from [TrailingStopStatusController].
class TrailingStopStatusControllerProvider
    extends AutoDisposeAsyncNotifierProviderImpl<TrailingStopStatusController,
        TrailingStopStatus?> {
  /// State notifier for managing trailing stop status
  ///
  /// Copied from [TrailingStopStatusController].
  TrailingStopStatusControllerProvider({
    required String positionId,
  }) : this._internal(
          () => TrailingStopStatusController()..positionId = positionId,
          from: trailingStopStatusControllerProvider,
          name: r'trailingStopStatusControllerProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$trailingStopStatusControllerHash,
          dependencies: TrailingStopStatusControllerFamily._dependencies,
          allTransitiveDependencies:
              TrailingStopStatusControllerFamily._allTransitiveDependencies,
          positionId: positionId,
        );

  TrailingStopStatusControllerProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.positionId,
  }) : super.internal();

  final String positionId;

  @override
  FutureOr<TrailingStopStatus?> runNotifierBuild(
    covariant TrailingStopStatusController notifier,
  ) {
    return notifier.build(
      positionId: positionId,
    );
  }

  @override
  Override overrideWith(TrailingStopStatusController Function() create) {
    return ProviderOverride(
      origin: this,
      override: TrailingStopStatusControllerProvider._internal(
        () => create()..positionId = positionId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        positionId: positionId,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<TrailingStopStatusController,
      TrailingStopStatus?> createElement() {
    return _TrailingStopStatusControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TrailingStopStatusControllerProvider &&
        other.positionId == positionId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, positionId.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin TrailingStopStatusControllerRef
    on AutoDisposeAsyncNotifierProviderRef<TrailingStopStatus?> {
  /// The parameter `positionId` of this provider.
  String get positionId;
}

class _TrailingStopStatusControllerProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<
        TrailingStopStatusController,
        TrailingStopStatus?> with TrailingStopStatusControllerRef {
  _TrailingStopStatusControllerProviderElement(super.provider);

  @override
  String get positionId =>
      (origin as TrailingStopStatusControllerProvider).positionId;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
