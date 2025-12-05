// import 'dart:convert';
//
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../main.dart';
//
// class LocalNotificationService {
//   static final FlutterLocalNotificationsPlugin _notificationsPlugin =
//   FlutterLocalNotificationsPlugin();
//
//   static NotificationResponse? pendingNotificationResponse;
//
//
//   /// 🔹 Initialize local notifications
//   static Future<void> initialize() async {
//     const AndroidInitializationSettings androidSettings =
//     AndroidInitializationSettings('@mipmap/ic_launcher');
//
//     const InitializationSettings settings =
//     InitializationSettings(android: androidSettings);
//
//     await _notificationsPlugin.initialize(
//       settings,
//       onDidReceiveNotificationResponse: (NotificationResponse response) {
//       try {
//         final data = jsonDecode(response.payload!);
//         debugPrint("📦 Notification tapped with data: $data");
//
//         final rideId = data['ride_id'];
//         final driverId = data['driver_id'];
//         final vehicleType = data['vehicle_type'];
//         final otp = data['otp'];
//
//         // 🟢 Navigate if it's a ride-related notification
//         if (rideId != null) {
//           debugPrint("➡️ Navigating to cab booking for ride $rideId");
//           // Use your global GoRouter navigator key
//           rootNavigatorKey.currentContext?.push(
//             "/home/travels/cabBooking",
//             extra: {
//               "rideId": rideId,
//               "driverId": driverId,
//               "vehicleType": vehicleType,
//               "otp": otp,
//             },
//           );
//         } else {
//           debugPrint("ℹ️ Notification has no ride_id, ignoring.");
//         }
//       } catch (e) {
//         debugPrint("❌ Error decoding notification payload: $e");
//       }
//       },
//     );
//
//     final launchDetails = await _notificationsPlugin.getNotificationAppLaunchDetails();
//     if (launchDetails?.didNotificationLaunchApp ?? false) {
//       final response = launchDetails!.notificationResponse;
//       if (response != null) {
//         pendingNotificationResponse = response;
//         debugPrint("📱 App launched from notification, response stored");
//       }
//     }
//   }
//
//
//
//   /// 🔹 Display a local notification
//   static Future<void> showNotification(RemoteMessage message) async {
//     try {
//       final notification = message.notification;
//       final android = message.notification?.android;
//
//       if (notification != null && android != null) {
//         const AndroidNotificationDetails androidDetails =
//         AndroidNotificationDetails(
//           'high_importance_channel', // channel id
//           'High Importance Notifications',
//           channelDescription: 'This channel is used for important notifications.',
//           importance: Importance.max,
//           priority: Priority.high,
//           playSound: true,
//         );
//
//         const NotificationDetails details =
//         NotificationDetails(android: androidDetails);
//
//         await _notificationsPlugin.show(
//           notification.hashCode,
//           notification.title,
//           notification.body,
//           details,
//           payload: jsonEncode(message.data),
//         );
//       }
//     } catch (e) {
//       debugPrint('Error showing notification: $e');
//     }
//   }
// }

import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../main.dart';

class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  // 🔹 Store the notification response when app is killed
  static NotificationResponse? pendingNotificationResponse;

  /// 🔹 Initialize local notifications
  static Future<void> initialize() async {
    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
    DarwinInitializationSettings(
        requestSoundPermission: true,
        requestBadgePermission: true,
        requestAlertPermission: true);

    const InitializationSettings settings =
    InitializationSettings(android: androidSettings,iOS: iosSettings);

    await _notificationsPlugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        _handleNotificationTap(response);
      },
    );

    // 🔹 Check if app was launched from a notification
    final launchDetails = await _notificationsPlugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp ?? false) {
      final response = launchDetails!.notificationResponse;
      if (response != null) {
        pendingNotificationResponse = response;
        debugPrint("📱 App launched from notification, response stored");
      }
    }
  }

  /// 🔹 Handle notification tap
  static void _handleNotificationTap(NotificationResponse response) {
    try {
      if (response.payload == null || response.payload!.isEmpty) {
        debugPrint("ℹ️ Notification has no payload");
        return;
      }

      final data = jsonDecode(response.payload!);
      debugPrint("📦 Notification tapped with data: $data");

      final rideId = data['ride_id'];
      final driverId = data['driver_id'];
      final vehicleType = data['vehicle_type'];
      final otp = data['otp'];

      // 🟢 Navigate if it's a ride-related notification
      if (rideId != null) {
        debugPrint("➡️ Navigating to cab booking for ride $rideId");

        // Check if context is available
        if (rootNavigatorKey.currentContext != null) {
          rootNavigatorKey.currentContext!.go(
            "/home/travels/cabBooking",
            extra: {
              "rideId": rideId,
              "driverId": driverId,
              "vehicleType": vehicleType,
              "otp": otp,
            },
          );
        } else {
          // Store for later if context not ready
          pendingNotificationResponse = response;
          debugPrint("⏳ Context not ready, storing notification for later");
        }
      } else {
        debugPrint("ℹ️ Notification has no ride_id, ignoring.");
      }
    } catch (e) {
      debugPrint("❌ Error decoding notification payload: $e");
    }
  }

  /// 🔹 Display a local notification
  static Future<void> showNotification(RemoteMessage message) async {
    try {
      final notification = message.notification;
      final android = message.notification?.android;

      if (notification != null && android != null) {
        const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          channelDescription: 'This channel is used for important notifications.',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        );

        const NotificationDetails details =
        NotificationDetails(android: androidDetails);

        await _notificationsPlugin.show(
          notification.hashCode,
          notification.title,
          notification.body,
          details,
          payload: jsonEncode(message.data),
        );
      }
    } catch (e) {
      debugPrint('Error showing notification: $e');
    }
  }

  /// 🔹 Process pending notification after app is ready
  static void processPendingNotification() {
    if (pendingNotificationResponse != null) {
      debugPrint("🔄 Processing pending notification");
      _handleNotificationTap(pendingNotificationResponse!);
      pendingNotificationResponse = null;
    }
  }
}
