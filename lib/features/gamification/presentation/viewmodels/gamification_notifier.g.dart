// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gamification_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$gamificationHash() => r'9926dcec549d75791debbb6b543c6ab608c73061';

/// Points, coins and streaks. The database holds the truth: each change reads
/// the saved row and writes it in one step, so nothing is lost when two rewards
/// come at once or when no page is open.
///
/// Copied from [Gamification].
@ProviderFor(Gamification)
final gamificationProvider =
    NotifierProvider<Gamification, GamificationState>.internal(
  Gamification.new,
  name: r'gamificationProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$gamificationHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$Gamification = Notifier<GamificationState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
