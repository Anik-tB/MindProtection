// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recovery_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$recoveryCloudStoreHash() =>
    r'1e0bae7de984136c78119779c14f8c8363de9483';

/// The journal is only sent to the cloud after a clear yes.
///
/// Copied from [recoveryCloudStore].
@ProviderFor(recoveryCloudStore)
final recoveryCloudStoreProvider = Provider<CloudStore>.internal(
  recoveryCloudStore,
  name: r'recoveryCloudStoreProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$recoveryCloudStoreHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef RecoveryCloudStoreRef = ProviderRef<CloudStore>;
String _$recoveryRepositoryHash() =>
    r'e2dd49e46215038e97c03f6cca02fd30e45c35c2';

/// See also [recoveryRepository].
@ProviderFor(recoveryRepository)
final recoveryRepositoryProvider = Provider<RecoveryRepository>.internal(
  recoveryRepository,
  name: r'recoveryRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$recoveryRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef RecoveryRepositoryRef = ProviderRef<RecoveryRepository>;
String _$recoveryEventsHash() => r'b0af300e74c8b83668d007ff9fec0f82677b3fa6';

/// See also [recoveryEvents].
@ProviderFor(recoveryEvents)
final recoveryEventsProvider =
    AutoDisposeStreamProvider<List<RecoveryEventModel>>.internal(
  recoveryEvents,
  name: r'recoveryEventsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$recoveryEventsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef RecoveryEventsRef
    = AutoDisposeStreamProviderRef<List<RecoveryEventModel>>;
String _$recoveryNotifierHash() => r'91c4bcdadc68816c74d64f6cb137140e3dd76c6b';

/// See also [RecoveryNotifier].
@ProviderFor(RecoveryNotifier)
final recoveryNotifierProvider =
    StreamNotifierProvider<RecoveryNotifier, SobrietyModel?>.internal(
  RecoveryNotifier.new,
  name: r'recoveryNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$recoveryNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$RecoveryNotifier = StreamNotifier<SobrietyModel?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
