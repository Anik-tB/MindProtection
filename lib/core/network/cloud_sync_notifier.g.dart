// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cloud_sync_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$screenTimeRepositoryHash() =>
    r'45dbd2d910534c1f2bf2a3230ef0c812ac7ced14';

/// See also [screenTimeRepository].
@ProviderFor(screenTimeRepository)
final screenTimeRepositoryProvider = Provider<ScreenTimeRepository>.internal(
  screenTimeRepository,
  name: r'screenTimeRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$screenTimeRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef ScreenTimeRepositoryRef = ProviderRef<ScreenTimeRepository>;
String _$cloudSyncNotifierHash() => r'25a48a987bbef57023b44cf0e33e775d38819eec';

/// See also [CloudSyncNotifier].
@ProviderFor(CloudSyncNotifier)
final cloudSyncNotifierProvider =
    NotifierProvider<CloudSyncNotifier, CloudSyncState>.internal(
  CloudSyncNotifier.new,
  name: r'cloudSyncNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$cloudSyncNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$CloudSyncNotifier = Notifier<CloudSyncState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
