// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'focus_timer_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$focusRepositoryHash() => r'9c5405a5a44c1b24b51f628a8e6cd9ed8d4cd5dd';

/// See also [focusRepository].
@ProviderFor(focusRepository)
final focusRepositoryProvider = Provider<FocusRepository>.internal(
  focusRepository,
  name: r'focusRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$focusRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef FocusRepositoryRef = ProviderRef<FocusRepository>;
String _$focusSessionListHash() => r'72f11e661a220133f7dfcf083ff502b19e50af96';

/// See also [focusSessionList].
@ProviderFor(focusSessionList)
final focusSessionListProvider =
    AutoDisposeStreamProvider<List<FocusSessionModel>>.internal(
  focusSessionList,
  name: r'focusSessionListProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$focusSessionListHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef FocusSessionListRef
    = AutoDisposeStreamProviderRef<List<FocusSessionModel>>;
String _$focusTimerHash() => r'82d28319a9ed6bbabef558f6a47a85d16e66d904';

/// See also [FocusTimer].
@ProviderFor(FocusTimer)
final focusTimerProvider =
    NotifierProvider<FocusTimer, FocusTimerState>.internal(
  FocusTimer.new,
  name: r'focusTimerProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$focusTimerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$FocusTimer = Notifier<FocusTimerState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
