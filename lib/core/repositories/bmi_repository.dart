import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/bmi_entry.dart';

class BmiRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'bmi_entries';

  // Get stream of BMI entries for a specific user
  Stream<List<BmiEntry>> getEntries(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        // We can use the doc data directly, assuming it matches our model
        // We might want to inject the doc ID if we weren't storing it, 
        // but our model assumes 'id' is in the map.
        // Let's ensure 'id' is correct in case we rely on document ID.
        // However, our controller sets 'id' to timestamp string currently.
        // We'll stick to the model's 'id' field for consistency with existing logic.
        return BmiEntry.fromJson(doc.data());
      }).toList();
    });
  }

  // Add a new entry
  Future<void> addEntry(BmiEntry entry) async {
    // We use the entry.id (timestamp string) as the document ID for simplicity 
    // and to allow easy deletion by ID.
    await _firestore.collection(_collection).doc(entry.id).set(entry.toJson());
  }

  // Delete an entry
  Future<void> deleteEntry(String id) async {
    await _firestore.collection(_collection).doc(id).delete();
  }
  
  // Clear all history for a user (Optional helper)
  Future<void> clearHistory(String userId) async {
    final batch = _firestore.batch();
    final snapshot = await _firestore.collection(_collection).where('userId', isEqualTo: userId).get();
    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
