import 'package:firebase_messaging/firebase_messaging.dart';
// ignore: unused_import
import 'package:flutter/material.dart';

class FirebaseApi {
  // Instance of Firebase Messaging
  final _firebaseMessaging = FirebaseMessaging.instance;

  // Initialize Firebase Messaging
  Future<void> initNotifications() async {
    // Request notification permissions (important for iOS)
    await _firebaseMessaging.requestPermission();

    // Get the device token
    final fcmToken = await _firebaseMessaging.getToken();
    print('FCM Token: $fcmToken');

    // Listen for foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Foreground message received: ${message.notification?.title}');
      if (message.notification != null) {
        // You can trigger a local notification here
      }
    });

    // Listen for messages when the app is in background but not terminated
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('App opened from background by notification: ${message.notification?.title}');
      // You can navigate the user to a specific page
    });

    // Check if the app was opened from a terminated state via a notification
    RemoteMessage? initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      print('App opened from terminated state by notification: ${initialMessage.notification?.title}');
      // You can handle deep linking here
    }
  }
}
