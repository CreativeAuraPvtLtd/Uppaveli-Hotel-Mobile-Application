import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Service to handle FCM push notifications
class PushNotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Initialize push notifications
  Future<void> initialize() async {
    await _requestPermission();
    await _getAndSaveToken();

    _messaging.onTokenRefresh.listen(_saveTokenToFirestore);
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage);
    }
  }

  /// Request notification permissions
  Future<void> _requestPermission() async {
    await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );
  }

  /// Get FCM token and save to Firestore
  Future<void> _getAndSaveToken() async {
    try {
      String? token;

      if (Platform.isIOS) {
        final apnsToken = await _messaging.getAPNSToken();
        if (apnsToken != null) {
          token = await _messaging.getToken();
        }
      } else {
        token = await _messaging.getToken();
      }

      if (token != null) {
        await _saveTokenToFirestore(token);
      }
    } catch (e) {
      // Token retrieval failed silently
    }
  }

  /// Save token to Firestore
  Future<void> _saveTokenToFirestore(String token) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      final deviceId = token.hashCode.toString();

      await _firestore.collection('user_tokens').doc(deviceId).set({
        'token': token,
        'userId': user?.uid ?? 'anonymous',
        'platform': Platform.operatingSystem,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      // Token save failed silently
    }
  }

  /// Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {}

  /// Handle notification tap
  void _handleNotificationTap(RemoteMessage message) {}
}

/// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {}
