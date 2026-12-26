// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'habit_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$habitRepositoryHash() => r'561c34daf8a33a1e04e61e14696a9f50c5d86e2a';

/// See also [habitRepository].
@ProviderFor(habitRepository)
final habitRepositoryProvider = Provider<HabitRepository>.internal(
  habitRepository,
  name: r'habitRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$habitRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef HabitRepositoryRef = ProviderRef<HabitRepository>;
String _$habitListNotifierHash() => r'21339a01c138d04bebdbd36bd7c3335427497f4a';

/// See also [HabitListNotifier].
@ProviderFor(HabitListNotifier)
final habitListNotifierProvider = AutoDisposeStreamNotifierProvider<
    HabitListNotifier, List<HabitModel>>.internal(
  HabitListNotifier.new,
  name: r'habitListNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$habitListNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$HabitListNotifier = AutoDisposeStreamNotifier<List<HabitModel>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
