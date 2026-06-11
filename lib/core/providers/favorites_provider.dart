import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/favorites_model.dart';
import 'auth_provider.dart';

// Service to handle Firestore operations
class FavoritesService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  CollectionReference<Map<String, dynamic>>? get _favoritesRef {
    if (_userId == null) return null;
    return _firestore.collection('users').doc(_userId).collection('favorites');
  }

  Stream<List<FavoriteItem>> getFavorites() {
    final ref = _favoritesRef;
    if (ref == null) return Stream.value([]);

    // Temporarily removing orderBy to debug permission/index issues
    return ref.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => FavoriteItem.fromMap(doc.data()))
          .toList();
    });
  }

  Future<void> addFavorite(FavoriteItem item) async {
    final ref = _favoritesRef;
    if (ref == null) throw Exception('User not logged in');
    await ref.doc(item.id).set(item.toMap());
  }

  Future<void> removeFavorite(String itemId) async {
    final ref = _favoritesRef;
    if (ref == null) throw Exception('User not logged in');
    await ref.doc(itemId).delete();
  }

  Future<void> clearAllFavorites() async {
    final ref = _favoritesRef;
    if (ref == null) throw Exception('User not logged in');

    final batch = _firestore.batch();
    final snapshot = await ref.get();
    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Future<bool> isFavorite(String itemId) async {
    final ref = _favoritesRef;
    if (ref == null) return false;
    final doc = await ref.doc(itemId).get();
    return doc.exists;
  }
}

// Providers
final favoritesServiceProvider = Provider<FavoritesService>((ref) {
  return FavoritesService();
});

final favoritesListProvider = StreamProvider<List<FavoriteItem>>((ref) {
  final authState = ref.watch(authStateProvider);

  // If user is not logged in, return empty list
  if (authState.value == null) {
    return Stream.value([]);
  }

  final service = ref.watch(favoritesServiceProvider);
  return service.getFavorites();
});

final isFavoriteProvider = StreamProvider.family<bool, String>((ref, itemId) {
  final authState = ref.watch(authStateProvider);
  if (authState.value == null) return Stream.value(false);

  final service = ref.watch(favoritesServiceProvider);
  // We can optimize this by checking the list provider instead of making a new query
  return ref.watch(favoritesListProvider).when(
        data: (favorites) =>
            Stream.value(favorites.any((item) => item.id == itemId)),
        loading: () => Stream.value(false),
        error: (_, __) => Stream.value(false),
      );
});
