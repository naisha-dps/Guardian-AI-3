// Guardian AI — Notification Service
// =====================================
// Handles FCM push notifications (foreground + background)
// and local notifications for immediate in-app alerts.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final notificationServiceProvider =
    Provider<NotificationService>((ref) => NotificationService());

// Background FCM handler — must be a top-level function
@pragma('vm:entry-point')
Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
  // Background messages are handled by the OS (no code needed here
  // unless you need to store data before the app opens).
}

class NotificationService {
  final _fcm   = FirebaseMessaging.instance;
  final _local = FlutterLocalNotificationsPlugin();

  Future<void> initialize(BuildContext context) async {
    // ── Request permission ─────────────────────────────────────────────────────
    await _fcm.requestPermission(
      alert  : true,
      badge  : true,
      sound  : true,
    );

    // ── Subscribe to topic ─────────────────────────────────────────────────────
    await _fcm.subscribeToTopic('guardian_alerts');

    // ── Local notifications setup ──────────────────────────────────────────────
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings     = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestSoundPermission: true,
    );
    await _local.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
    );

    // Create a high-priority Android notification channel
    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(const AndroidNotificationChannel(
          'guardian_alerts',
          'Guardian Alerts',
          description : 'Animal detection alerts',
          importance  : Importance.max,
          playSound   : true,
        ));

    // ── Register FCM handlers ──────────────────────────────────────────────────
    FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);

    // Foreground message → show local notification
    FirebaseMessaging.onMessage.listen((msg) {
      _showLocalNotification(msg.notification?.title, msg.notification?.body);
    });
  }

  Future<void> _showLocalNotification(String? title, String? body) async {
    await _local.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title ?? 'Guardian AI',
      body  ?? 'Animal detected',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'guardian_alerts',
          'Guardian Alerts',
          channelDescription : 'Animal detection alerts',
          importance         : Importance.max,
          priority           : Priority.high,
          icon               : '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(presentSound: true),
      ),
    );
  }
}