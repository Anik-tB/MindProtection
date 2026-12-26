// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goal_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$goalRepositoryHash() => r'0f5f14700efaca94a7ee748a87987bb1225834dc';

/// See also [goalRepository].
@ProviderFor(goalRepository)
final goalRepositoryProvider = Provider<GoalRepository>.internal(
  goalRepository,
  name: r'goalRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$goalRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef GoalRepositoryRef = ProviderRef<GoalRepository>;
String _$goalListHash() => r'0516f9ba37414d738f3cfdfda803b4d29adc6b49';

/// See also [GoalList].
@ProviderFor(GoalList)
final goalListProvider =
    AutoDisposeStreamNotifierProvider<GoalList, List<GoalModel>>.internal(
  GoalList.new,
  name: r'goalListProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$goalListHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$GoalList = AutoDisposeStreamNotifier<List<GoalModel>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
