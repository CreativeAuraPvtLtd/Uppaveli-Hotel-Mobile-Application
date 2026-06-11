import 'package:cloud_firestore/cloud_firestore.dart';

/// User profile model stored in Firestore
/// Contains authentication info and hotel-specific data
class UserProfile {
  final String uid;
  final String email;
  final String displayName;
  final String phoneNumber;
  final String? photoURL;
  final DateTime createdAt;
  final DateTime lastLoginAt;
  final String loginMethod; // 'email', 'google', 'apple', 'facebook'

  // Hotel-specific data
  final int totalBookings;
  final DateTime? lastBookingDate;

  // Additional Profile Fields
  final DateTime? dateOfBirth;
  final String? nationality;
  final String? language;

  const UserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.phoneNumber,
    this.photoURL,
    required this.createdAt,
    required this.lastLoginAt,
    required this.loginMethod,
    this.totalBookings = 0,
    this.lastBookingDate,
    this.dateOfBirth,
    this.nationality,
    this.language,
  });

  /// Create UserProfile from Firestore document
  factory UserProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return UserProfile(
      uid: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      photoURL: data['photoURL'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastLoginAt:
          (data['lastLoginAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      loginMethod: data['loginMethod'] ?? 'email',
      totalBookings: data['totalBookings'] ?? 0,
      lastBookingDate: (data['lastBookingDate'] as Timestamp?)?.toDate(),
      dateOfBirth: (data['dateOfBirth'] as Timestamp?)?.toDate(),
      nationality: data['nationality'],
      language: data['language'],
    );
  }

  /// Create UserProfile from map
  factory UserProfile.fromMap(Map<String, dynamic> data, String documentId) {
    return UserProfile(
      uid: documentId,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      photoURL: data['photoURL'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastLoginAt:
          (data['lastLoginAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      loginMethod: data['loginMethod'] ?? 'email',
      totalBookings: data['totalBookings'] ?? 0,
      lastBookingDate: (data['lastBookingDate'] as Timestamp?)?.toDate(),
      dateOfBirth: (data['dateOfBirth'] as Timestamp?)?.toDate(),
      nationality: data['nationality'],
      language: data['language'],
    );
  }

  /// Convert to map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'phoneNumber': phoneNumber,
      'photoURL': photoURL,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLoginAt': Timestamp.fromDate(lastLoginAt),
      'loginMethod': loginMethod,
      'totalBookings': totalBookings,
      'lastBookingDate':
          lastBookingDate != null ? Timestamp.fromDate(lastBookingDate!) : null,
      'dateOfBirth':
          dateOfBirth != null ? Timestamp.fromDate(dateOfBirth!) : null,
      'nationality': nationality,
      'language': language,
    };
  }

  /// Create a copy with updated fields
  UserProfile copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? phoneNumber,
    String? photoURL,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    String? loginMethod,
    int? totalBookings,
    DateTime? lastBookingDate,
    DateTime? dateOfBirth,
    String? nationality,
    String? language,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoURL: photoURL ?? this.photoURL,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      loginMethod: loginMethod ?? this.loginMethod,
      totalBookings: totalBookings ?? this.totalBookings,
      lastBookingDate: lastBookingDate ?? this.lastBookingDate,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      nationality: nationality ?? this.nationality,
      language: language ?? this.language,
    );
  }

  /// Get first name from display name
  String get firstName {
    final parts = displayName.split(' ');
    // Handle special cases if needed, but splitting by space is standard
    return parts.isNotEmpty ? parts.first : displayName;
  }

  /// Get last name (everything after first name)
  String get lastName {
    final parts = displayName.split(' ');
    if (parts.length > 1) {
      return parts.sublist(1).join(' ');
    }
    return '';
  }

  /// Get initials for avatar
  String get initials {
    final parts = displayName.trim().split(' ');
    if (parts.isEmpty || parts[0].isEmpty) return '?';
    if (parts.length == 1) {
      return parts[0][0].toUpperCase();
    }
    return (parts[0][0] + parts[parts.length - 1][0]).toUpperCase();
  }
}
