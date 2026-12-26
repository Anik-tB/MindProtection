// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routine_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$routineRepositoryHash() => r'b889dbc79d730397a4ea2aad55d41ab1cb95d7d7';

/// See also [routineRepository].
@ProviderFor(routineRepository)
final routineRepositoryProvider = Provider<RoutineRepository>.internal(
  routineRepository,
  name: r'routineRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$routineRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef RoutineRepositoryRef = ProviderRef<RoutineRepository>;
String _$routineListHash() => r'd03e57040f8525c78dbc46e366aeabc2f3696afd';

/// See also [RoutineList].
@ProviderFor(RoutineList)
final routineListProvider =
    AutoDisposeStreamNotifierProvider<RoutineList, List<RoutineModel>>.internal(
  RoutineList.new,
  name: r'routineListProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$routineListHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$RoutineList = AutoDisposeStreamNotifier<List<RoutineModel>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
