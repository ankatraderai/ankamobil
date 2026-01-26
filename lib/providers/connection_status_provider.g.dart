// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connection_status_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$connectionStatusManagerHash() =>
    r'2afaaadc80d4776667369c5bef5549df1eb4a201';

/// Connection Status Manager Provider (Singleton)
///
/// Provides a singleton instance of ConnectionStatusManager.
/// Automatically initializes on first access.
///
/// Copied from [connectionStatusManager].
@ProviderFor(connectionStatusManager)
final connectionStatusManagerProvider =
    Provider<ConnectionStatusManager>.internal(
  connectionStatusManager,
  name: r'connectionStatusManagerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$connectionStatusManagerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef ConnectionStatusManagerRef = ProviderRef<ConnectionStatusManager>;
String _$connectionStatusHash() => r'ac026e84f45f3194dbdd7af013e15bbd55caceae';

/// Connection Status Info Provider
///
/// Watches the current connection status information.
/// Updates automatically when connection status changes.
///
/// Copied from [connectionStatus].
@ProviderFor(connectionStatus)
final connectionStatusProvider =
    AutoDisposeProvider<ConnectionStatusInfo>.internal(
  connectionStatus,
  name: r'connectionStatusProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$connectionStatusHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef ConnectionStatusRef = AutoDisposeProviderRef<ConnectionStatusInfo>;
String _$connectionModeHash() => r'b0dda2105b4ea7b8f1826bf3147873508fb03584';

/// Connection Mode Provider
///
/// Watches the current connection mode (WebSocket or HTTP Polling).
/// Updates automatically when mode changes.
///
/// Copied from [connectionMode].
@ProviderFor(connectionMode)
final connectionModeProvider = AutoDisposeProvider<ConnectionMode>.internal(
  connectionMode,
  name: r'connectionModeProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$connectionModeHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef ConnectionModeRef = AutoDisposeProviderRef<ConnectionMode>;
String _$connectionModeStreamHash() =>
    r'3ddc46281fe663d4b2faabaa1872e6116c77bcea';

/// Connection Mode Stream Provider
///
/// Provides a stream of connection mode changes.
///
/// Copied from [connectionModeStream].
@ProviderFor(connectionModeStream)
final connectionModeStreamProvider =
    AutoDisposeStreamProvider<ConnectionMode>.internal(
  connectionModeStream,
  name: r'connectionModeStreamProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$connectionModeStreamHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef ConnectionModeStreamRef = AutoDisposeStreamProviderRef<ConnectionMode>;
String _$connectionStatusStreamHash() =>
    r'1ce736d5f3becf85a2560c233be7464568239ab6';

/// Connection Status Info Stream Provider
///
/// Provides a stream of connection status info changes.
///
/// Copied from [connectionStatusStream].
@ProviderFor(connectionStatusStream)
final connectionStatusStreamProvider =
    AutoDisposeStreamProvider<ConnectionStatusInfo>.internal(
  connectionStatusStream,
  name: r'connectionStatusStreamProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$connectionStatusStreamHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef ConnectionStatusStreamRef
    = AutoDisposeStreamProviderRef<ConnectionStatusInfo>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
