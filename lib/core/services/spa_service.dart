import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/spa_model.dart';

class SpaService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'spa_services';

  Stream<List<SpaModel>> getSpaServicesStream() {
    return _firestore.collection(_collection).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => SpaModel.fromFirestore(doc)).toList();
    });
  }

  Future<SpaModel?> getSpaServiceById(String id) async {
    try {
      final doc = await _firestore.collection(_collection).doc(id).get();
      if (doc.exists) {
        return SpaModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
