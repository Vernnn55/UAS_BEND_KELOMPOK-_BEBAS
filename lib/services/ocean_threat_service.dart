import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ocean_threat.dart';

class OceanThreatService {
  final _collection = FirebaseFirestore.instance.collection('ocean_threats');

  Future<void> submitThreat(OceanThreat threat) async {
    await _collection.add(threat.toMap());
  }

  Stream<List<OceanThreat>> getThreats() {
    return _collection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => OceanThreat.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<void> updateStatus({
    required String docId,
    required String newStatus,
  }) async {
    await _collection.doc(docId).update({
      'status': newStatus,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
