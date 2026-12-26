// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wellbeing_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$wellbeingRepositoryHash() =>
    r'4a7cc8f2a0985d03ad6f9a0573246caadeb9add6';

/// See also [wellbeingRepository].
@ProviderFor(wellbeingRepository)
final wellbeingRepositoryProvider = Provider<WellbeingRepository>.internal(
  wellbeingRepository,
  name: r'wellbeingRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$wellbeingRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef WellbeingRepositoryRef = ProviderRef<WellbeingRepository>;
String _$todayWellbeingLogHash() => r'56041b2535b9f1c312a79c145a4e504f2ccf5dfc';

/// See also [todayWellbeingLog].
@ProviderFor(todayWellbeingLog)
final todayWellbeingLogProvider =
    AutoDisposeStreamProvider<WellbeingLogModel?>.internal(
  todayWellbeingLog,
  name: r'todayWellbeingLogProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$todayWellbeingLogHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef TodayWellbeingLogRef = AutoDisposeStreamProviderRef<WellbeingLogModel?>;
String _$wellbeingHistoryHash() => r'7dc0e8bb9bb139ae23f41537fffa98cbccbe690a';

/// See also [wellbeingHistory].
@ProviderFor(wellbeingHistory)
final wellbeingHistoryProvider =
    AutoDisposeStreamProvider<List<WellbeingLogModel>>.internal(
  wellbeingHistory,
  name: r'wellbeingHistoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$wellbeingHistoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef WellbeingHistoryRef
    = AutoDisposeStreamProviderRef<List<WellbeingLogModel>>;
String _$wellbeingNotifierHash() => r'762aa4ee07af2ac674759f2f13a6fdec8806420e';

/// See also [WellbeingNotifier].
@ProviderFor(WellbeingNotifier)
final wellbeingNotifierProvider = AutoDisposeAsyncNotifierProvider<
    WellbeingNotifier, WellbeingLogModel>.internal(
  WellbeingNotifier.new,
  name: r'wellbeingNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$wellbeingNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$WellbeingNotifier = AutoDisposeAsyncNotifier<WellbeingLogModel>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
