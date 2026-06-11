import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/room_model.dart';

/// Service class for Room CRUD operations with Firestore
class RoomService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'rooms';

  /// Get all rooms as a stream (real-time updates)
  Stream<List<RoomModel>> getRoomsStream() {
    return _firestore
        .collection(_collection)
        .orderBy('price', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => RoomModel.fromFirestore(doc)).toList();
    });
  }

  /// Get only available rooms
  Stream<List<RoomModel>> getAvailableRoomsStream() {
    return _firestore
        .collection(_collection)
        .where('available', isEqualTo: true)
        .orderBy('price', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => RoomModel.fromFirestore(doc)).toList();
    });
  }

  /// Get a single room by ID
  Future<RoomModel?> getRoomById(String roomId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(roomId).get();
      if (doc.exists) {
        return RoomModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get room: $e');
    }
  }

  /// Get a room by slug
  Future<RoomModel?> getRoomBySlug(String slug) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('slug', isEqualTo: slug)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return RoomModel.fromFirestore(querySnapshot.docs.first);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get room by slug: $e');
    }
  }

  /// Create a new room
  Future<String> createRoom(RoomModel room) async {
    try {
      final docRef = await _firestore.collection(_collection).add(
            room.toFirestore(),
          );
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create room: $e');
    }
  }

  /// Update an existing room
  Future<void> updateRoom(String roomId, RoomModel room) async {
    try {
      await _firestore.collection(_collection).doc(roomId).update(
            room.copyWith(updatedAt: DateTime.now()).toFirestore(),
          );
    } catch (e) {
      throw Exception('Failed to update room: $e');
    }
  }

  /// Delete a room
  Future<void> deleteRoom(String roomId) async {
    try {
      await _firestore.collection(_collection).doc(roomId).delete();
    } catch (e) {
      throw Exception('Failed to delete room: $e');
    }
  }

  /// Update room availability
  Future<void> updateAvailability(String roomId, bool available) async {
    try {
      await _firestore.collection(_collection).doc(roomId).update({
        'available': available,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update availability: $e');
    }
  }

  /// Update room price
  Future<void> updatePrice(String roomId, int newPrice) async {
    try {
      await _firestore.collection(_collection).doc(roomId).update({
        'price': newPrice,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update price: $e');
    }
  }

  /// Search rooms by name
  Stream<List<RoomModel>> searchRooms(String query) {
    return _firestore
        .collection(_collection)
        .where('name', isGreaterThanOrEqualTo: query)
        .where('name', isLessThanOrEqualTo: '$query\uf8ff')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => RoomModel.fromFirestore(doc)).toList();
    });
  }
}
