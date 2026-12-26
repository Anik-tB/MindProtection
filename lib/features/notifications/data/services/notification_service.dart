import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class VaultNotificationItem {
  const VaultNotificationItem({
    required this.packageName,
    required this.appName,
    required this.title,
    required this.text,
    required this.timestamp,
  });

  final String packageName;
  final String appName;
  final String title;
  final String text;
  final DateTime timestamp;

  factory VaultNotificationItem.fromMap(Map<Object?, Object?> map) => VaultNotificationItem(
        packageName: '${map['packageName'] ?? ''}',
        appName: '${map['appName'] ?? map['packageName'] ?? ''}',
        title: '${map['title'] ?? ''}',
        text: '${map['text'] ?? ''}',
        timestamp: DateTime.fromMillisecondsSinceEpoch((map['time'] as num?)?.toInt() ?? 0),
      );
}

class NotificationService {
  static const MethodChannel _channel = MethodChannel('com.mindprotection.notifications');

  static Future<T?> _call<T>(String method, [Map<String, Object?>? arguments]) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e) {
      debugPrint('$method failed: ${e.message}');
      return null;
    }
  }

  static Future<bool> checkPermission() async => await _call<bool>('checkPermission') ?? false;

  /// Waits for the answer of the person.
  static Future<bool> requestPermission() async => await _call<bool>('requestPermission') ?? false;

  /// Returns false when notifications are not allowed.
  static Future<bool> showInstantNotification({
    required int id,
    required String title,
    required String body,
  }) async =>
      await _call<bool>('showInstantNotification', {'id': id, 'title': title, 'body': body}) ?? false;

  static Future<void> scheduleDailyReminder({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) =>
      _call<bool>('scheduleDailyReminder', {'id': id, 'title': title, 'body': body, 'hour': hour, 'minute': minute});

  static Future<void> scheduleOnce({
    required int id,
    required String title,
    required String body,
    required DateTime at,
  }) =>
      _call<bool>('scheduleOnce', {'id': id, 'title': title, 'body': body, 'at': at.millisecondsSinceEpoch});

  static Future<void> cancelReminder(int id) => _call<bool>('cancelReminder', {'id': id});

  /// Newest first.
  static Future<List<VaultNotificationItem>> getVaultNotifications() async {
    final raw = await _call<List<Object?>>('getVaultNotifications') ?? const [];
    return [for (final item in raw.whereType<Map<Object?, Object?>>()) VaultNotificationItem.fromMap(item)]
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  static Future<void> clearVaultNotifications() => _call<bool>('clearVaultNotifications');
}
