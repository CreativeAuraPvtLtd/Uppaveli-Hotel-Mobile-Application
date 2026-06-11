import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import 'auth_provider.dart';

/// Stream provider for user profile data from Firestore
/// Automatically updates when user profile changes in Firestore
final userProfileProvider = StreamProvider<UserProfile?>((ref) {
  final user = ref.watch(currentUserProvider);

  if (user == null) {
    return Stream.value(null);
  }

  return FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .snapshots()
      .map((doc) {
    if (!doc.exists) {
      return null;
    }
    return UserProfile.fromFirestore(doc);
  });
});

/// Provider for user display name (synchronous access)
final userDisplayNameProvider = Provider<String>((ref) {
  final profileAsync = ref.watch(userProfileProvider);

  return profileAsync.maybeWhen(
    data: (profile) => profile?.displayName ?? 'User',
    orElse: () {
      final authUser = ref.watch(currentUserProvider);
      return authUser?.displayName ?? authUser?.email ?? 'User';
    },
  );
});

/// Provider for user email (synchronous access)
final userEmailProvider = Provider<String?>((ref) {
  final profileAsync = ref.watch(userProfileProvider);

  return profileAsync.maybeWhen(
    data: (profile) => profile?.email,
    orElse: () {
      final authUser = ref.watch(currentUserProvider);
      return authUser?.email;
    },
  );
});

/// Provider for user phone number
final userPhoneProvider = Provider<String?>((ref) {
  final profileAsync = ref.watch(userProfileProvider);

  return profileAsync.maybeWhen(
    data: (profile) => profile?.phoneNumber,
    orElse: () => null,
  );
});

/// Provider for user profile photo URL (Firestore first, then Auth)
/// Use this for avatar display so uploaded photos show immediately
final userPhotoURLProvider = Provider<String?>((ref) {
  final profileAsync = ref.watch(userProfileProvider);
  final authUser = ref.watch(currentUserProvider);

  return profileAsync.maybeWhen(
    data: (profile) => profile?.photoURL ?? authUser?.photoURL,
    orElse: () => authUser?.photoURL,
  );
});

/// Is user authenticated provider
final isAuthenticatedProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  return user != null;
});
