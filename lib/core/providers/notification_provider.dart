// lib/core/providers/notification_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';

/// Provider that fetches notifications from Firestore
final notificationsProvider = StreamProvider<List<NotificationModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('notifications')
      .orderBy('createdAt', descending: true)
      .limit(20) // Limit to last 20 notifications
      .snapshots()
      .map((snapshot) => snapshot.docs
          .where((doc) {
            // Filter active notifications client-side to avoid composite index
            final data = doc.data();
            return data['isActive'] != false;
          })
          .map((doc) => NotificationModel.fromFirestore(doc))
          .toList());
});

/// Provider for unread notification count (badge display)
final unreadNotificationsCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationsProvider);
  return notifications.when(
    data: (list) => list.length,
    loading: () => 0,
    error: (_, __) => 0,
  );
});
