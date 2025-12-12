import 'package:cloud_firestore/cloud_firestore.dart';

class CropService {
  final FirebaseFirestore _fire = FirebaseFirestore.instance;

  /// Add crop
  Future<void> addCrop(String ownerId, Map<String, dynamic> data) async {
    final col = _fire.collection('crops');
    await col.add({
      'ownerId': ownerId,
      'name': data['name'] ?? '',
      'type': data['type'] ?? '',
      'season': data['season'] ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Stream crops for a user
  Stream<List<Map<String, dynamic>>> streamCropsFor(String ownerId) {
    return _fire
        .collection('crops')
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => {
                  'id': d.id,
                  ...d.data(),   
                })
            .toList());
  }

  Future<void> deleteCrop(String docId) async {
    await _fire.collection('crops').doc(docId).delete();
  }

  Future<void> updateCrop(String docId, Map<String, dynamic> data) async {
    await _fire.collection('crops').doc(docId).update(data);
  }
}
