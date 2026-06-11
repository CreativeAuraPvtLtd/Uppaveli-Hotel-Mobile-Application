import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/search_result_model.dart';
import '../models/room_model.dart';
import '../models/spa_model.dart';
import '../models/activity_model.dart';

class GlobalSearchService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Search across all collections (rooms, spa services, activities)
  Future<List<SearchResult>> search(String query) async {
    if (query.trim().isEmpty) {
      return [];
    }

    final lowercaseQuery = query.toLowerCase();
    final results = <SearchResult>[];

    // Search in parallel
    final futures = await Future.wait([
      _searchRooms(lowercaseQuery),
      _searchSpaServices(lowercaseQuery),
      _searchActivities(lowercaseQuery),
    ]);

    // Flatten results
    for (final resultList in futures) {
      results.addAll(resultList);
    }

    return results;
  }

  Future<List<SearchResult>> _searchRooms(String query) async {
    try {
      final snapshot = await _firestore.collection('rooms').get();
      final results = <SearchResult>[];

      for (final doc in snapshot.docs) {
        final room = RoomModel.fromFirestore(doc);

        // Check if query matches name, description, or location
        if (room.name.toLowerCase().contains(query) ||
            room.description.toLowerCase().contains(query) ||
            room.location.toLowerCase().contains(query)) {
          results.add(SearchResult(
            id: room.id,
            title: room.name,
            subtitle: room.location,
            imageUrl: room.primaryImage,
            type: SearchResultType.room,
          ));
        }
      }

      return results;
    } catch (e) {
      return [];
    }
  }

  Future<List<SearchResult>> _searchSpaServices(String query) async {
    try {
      final snapshot = await _firestore.collection('spa_services').get();
      final results = <SearchResult>[];

      for (final doc in snapshot.docs) {
        final spa = SpaModel.fromFirestore(doc);

        // Check if query matches name or category
        if (spa.name.toLowerCase().contains(query) ||
            spa.category.toLowerCase().contains(query)) {
          results.add(SearchResult(
            id: spa.id,
            title: spa.name,
            subtitle: spa.category,
            imageUrl: spa.imageUrl,
            type: SearchResultType.spa,
          ));
        }
      }

      return results;
    } catch (e) {
      return [];
    }
  }

  Future<List<SearchResult>> _searchActivities(String query) async {
    try {
      final snapshot = await _firestore.collection('activities').get();
      final results = <SearchResult>[];

      for (final doc in snapshot.docs) {
        final activity = ActivityModel.fromFirestore(doc);

        // Check if query matches name or category
        if (activity.name.toLowerCase().contains(query) ||
            activity.category.toLowerCase().contains(query)) {
          results.add(SearchResult(
            id: activity.id,
            title: activity.name,
            subtitle: activity.category,
            imageUrl: activity.imageUrl,
            type: SearchResultType.activity,
          ));
        }
      }

      return results;
    } catch (e) {
      return [];
    }
  }
}
