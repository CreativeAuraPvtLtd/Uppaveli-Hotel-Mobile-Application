import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/onsite_location_model.dart';

class OnSiteLocationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'onsite_locations';

  // Get all locations
  Stream<List<OnSiteLocationModel>> getAllLocationsStream() {
    return _firestore.collection(_collection).snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => OnSiteLocationModel.fromFirestore(doc))
          .toList();
    });
  }

  // Get locations by type (dining, facility, spa)
  Stream<List<OnSiteLocationModel>> getLocationsByTypeStream(String type) {
    return _firestore
        .collection(_collection)
        .where('type', isEqualTo: type)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => OnSiteLocationModel.fromFirestore(doc))
          .toList();
    });
  }

  // Get featured locations
  Stream<List<OnSiteLocationModel>> getFeaturedLocationsStream() {
    return _firestore
        .collection(_collection)
        .where('isFeatured', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => OnSiteLocationModel.fromFirestore(doc))
          .toList();
    });
  }
}
