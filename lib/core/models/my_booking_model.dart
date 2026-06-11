import 'package:cloud_firestore/cloud_firestore.dart';

enum BookingType {
  room,
  spa,
  activity,
  dining,
}

class MyBookingModel {
  final String id;
  final BookingType type;
  final String serviceName;
  final DateTime date;
  final String time;
  final String status; // 'confirmed', 'pending', 'cancelled', 'completed'
  final double totalAmount;
  final String? imageUrl;
  final Map<String, dynamic>
      originalData; // Keep original data for details page

  MyBookingModel({
    required this.id,
    required this.type,
    required this.serviceName,
    required this.date,
    required this.time,
    required this.status,
    required this.totalAmount,
    this.imageUrl,
    required this.originalData,
  });

  factory MyBookingModel.fromFirestore(DocumentSnapshot doc, BookingType type) {
    final data = doc.data() as Map<String, dynamic>;

    String serviceName = '';
    DateTime date = DateTime.now();
    String time = '';
    double totalAmount = 0.0;
    String status = data['status'] ?? 'pending';

    // Handle different field names based on type
    if (type == BookingType.spa) {
      serviceName = data['serviceName'] ?? 'Spa Service';
      if (data['date'] is Timestamp) {
        date = (data['date'] as Timestamp).toDate();
      }
      time = data['time'] ?? '';
      totalAmount = (data['totalAmount'] ?? 0).toDouble();
    } else if (type == BookingType.activity) {
      serviceName = data['activityName'] ?? 'Activity';
      if (data['date'] is Timestamp) {
        date = (data['date'] as Timestamp).toDate();
      }
      time = data['time'] ?? '';
      totalAmount = (data['totalAmount'] ?? 0).toDouble();
    }

    // Get imageUrl from Firestore data, fall back to defaults if not present
    String? imageUrl = data['imageUrl'];
    if (imageUrl == null || imageUrl.isEmpty) {
      // Default images based on type if URL not present
      if (type == BookingType.spa) {
        imageUrl = 'assets/images/Facilities/threndalBlissSpa.jpg';
      } else if (type == BookingType.activity) {
        imageUrl = 'assets/images/beach.png';
      }
    }

    return MyBookingModel(
      id: doc.id,
      type: type,
      serviceName: serviceName,
      date: date,
      time: time,
      status: status,
      totalAmount: totalAmount,
      imageUrl: imageUrl,
      originalData: data,
    );
  }
}
