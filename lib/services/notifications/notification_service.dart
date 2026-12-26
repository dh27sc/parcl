import 'dart:ui' show Color;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../data/models/parcel.dart';
import 'status_change.dart';

/// Posts delivery updates as system notifications. Android only for now.
class NotificationService {
  NotificationService._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'deliveries',
      'Delivery updates',
      channelDescription:
          'Out for delivery, delivered, ready for pickup and delivery problems',
      importance: Importance.high,
      priority: Priority.high,
      // A one-colour glyph for the status bar, as Android expects, and the
      // app's own icon on the notification itself.
      icon: 'ic_stat_parcl',
      color: Color(0xFF0B8F4A), // the app icon's green
      largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
    ),
  );

  static Future<void> _init() async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_parcl'),
      ),
    );
    _ready = true;
  }

  static AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  /// Asks for permission to notify (Android 13 and later show a prompt).
  /// True when notifications may be shown.
  static Future<bool> requestPermission() async {
    await _init();
    return await _android?.requestNotificationsPermission() ?? false;
  }

  static Future<bool> allowed() async {
    await _init();
    return await _android?.areNotificationsEnabled() ?? false;
  }

  /// One notification per parcel: a later update replaces the earlier one.
  static Future<void> showChange(Parcel parcel, StatusChange change) async {
    await _init();
    await _plugin.show(
      id: parcel.id.hashCode & 0x7fffffff,
      title: change.title,
      body: change.body,
      notificationDetails: _details,
    );
  }

  static Future<void> showTest() async {
    await _init();
    await _plugin.show(
      id: 1,
      title: 'Notifications are working',
      body: 'Parcl will tell you when a parcel is out for delivery, '
          'delivered, ready for pickup or delayed.',
      notificationDetails: _details,
    );
  }
}
