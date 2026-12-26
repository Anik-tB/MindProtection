import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/block_policy.dart';

/// The bridge to MainActivity.kt. On other systems nothing answers, and every
/// call returns its [_ask] fallback.
class AndroidBlockingService {
  static const MethodChannel _channel = MethodChannel('com.mindprotection.blocking');

  static Future<T> _ask<T>(String method, T fallback, [Map<String, Object?>? arguments]) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments) ?? fallback;
    } on MissingPluginException {
      return fallback;
    } on PlatformException catch (e) {
      debugPrint('$method failed: ${e.message}');
      return fallback;
    }
  }

  static Future<BlockPolicy?> getPolicy() async {
    final text = await _ask<String>('getPolicy', '');
    if (text.isEmpty) return null;
    return BlockPolicy.fromJson(jsonDecode(text) as Map<String, dynamic>);
  }

  static Future<bool> setPolicy(BlockPolicy policy) =>
      _ask('setPolicy', false, {'policy': jsonEncode(policy.toJson())});

  static Future<bool> checkUsageStatsPermission() => _ask('checkUsageStatsPermission', false);
  static Future<bool> requestUsageStatsPermission() => _ask('requestUsageStatsPermission', false);

  static Future<bool> checkAccessibilityPermission() => _ask('checkAccessibilityPermission', false);
  static Future<bool> requestAccessibilityPermission() => _ask('requestAccessibilityPermission', false);

  static Future<bool> checkNotificationListenerPermission() => _ask('checkNotificationListenerPermission', false);
  static Future<bool> requestNotificationListenerPermission() => _ask('requestNotificationListenerPermission', false);

  static Future<bool> checkDeviceAdminActive() => _ask('checkDeviceAdminActive', false);
  static Future<bool> requestDeviceAdminPermission() => _ask('requestDeviceAdminPermission', false);

  /// Switches the screen off. False when the app is not a device administrator.
  static Future<bool> lockScreen() => _ask('lockScreen', false);

  static Future<List<Map<String, dynamic>>> _list(String method) async {
    final raw = await _ask<List<Object?>>(method, const []);
    return [for (final item in raw.whereType<Map<Object?, Object?>>()) Map<String, dynamic>.from(item)];
  }

  /// packageName, appName and usageMinutes for today.
  static Future<List<Map<String, dynamic>>> getUsageStats() => _list('getUsageStats');

  /// packageName and appName of every app with an icon.
  static Future<List<Map<String, dynamic>>> getInstalledApps() => _list('getInstalledApps');

  /// Opens the message app with a text that is ready to send.
  static Future<bool> sendText(String number, String message) =>
      _ask('sendText', false, {'number': number, 'message': message});

  static Future<bool> shareText(String title, String text) =>
      _ask('shareText', false, {'title': title, 'text': text});

  static Future<bool> setPrivateScreen(bool on) => _ask('setPrivateScreen', false, {'on': on});
}

/// Background sounds, made on the phone. See SoundMixer.kt.
class BackgroundSound {
  static const MethodChannel _channel = MethodChannel('com.mindprotection.sound');

  static Future<bool> play(Map<String, double> volumes) async {
    try {
      return await _channel.invokeMethod<bool>('play', {'volumes': volumes}) ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  static Future<void> stop() async {
    try {
      await _channel.invokeMethod<bool>('stop');
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }
}
