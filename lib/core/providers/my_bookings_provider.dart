import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/my_booking_model.dart';
import 'auth_provider.dart';

final spaBookingsProvider = StreamProvider<List<MyBookingModel>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);

  return FirebaseFirestore.instance
      .collection('spa_appointments')
      .where('userId', isEqualTo: user.uid)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => MyBookingModel.fromFirestore(doc, BookingType.spa))
          .toList());
});

final activityBookingsProvider = StreamProvider<List<MyBookingModel>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);

  return FirebaseFirestore.instance
      .collection('activity_bookings')
      .where('userId', isEqualTo: user.uid)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => MyBookingModel.fromFirestore(doc, BookingType.activity))
          .toList());
});

final allBookingsProvider = Provider<List<MyBookingModel>>((ref) {
  final spa = ref.watch(spaBookingsProvider).value ?? [];
  final activities = ref.watch(activityBookingsProvider).value ?? [];

  final all = [...spa, ...activities];

  // Sort by date descending (nearest date first)
  // For 'upcoming', we want nearest date. For 'past', we want most recent past date.
  // Let's just sort by date descending overall for now.
  all.sort((a, b) => b.date.compareTo(a.date));

  return all;
});
