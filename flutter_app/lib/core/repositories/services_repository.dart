import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:service_marketplace/core/services/firestore_service.dart';

class ServicesRepository {
  final FirestoreService _db;
  static const _col = 'services';

  ServicesRepository(this._db);

  // ── Create / Update ────────────────────────────────────────────────────────

  Future<String> createService(Map<String, dynamic> data) async {
    return _db.addDoc(_col, {
      ...data,
      'rating': 0.0,
      'reviewCount': 0,
      'isActive': true,
      'createdAt': FirestoreService.serverTimestamp,
      'updatedAt': FirestoreService.serverTimestamp,
    });
  }

  Future<void> updateService(String id, Map<String, dynamic> fields) async {
    await _db.updateDoc(_col, id, {
      ...fields,
      'updatedAt': FirestoreService.serverTimestamp,
    });
  }

  Future<void> deleteService(String id) async {
    await _db.updateDoc(_col, id, {'isActive': false});
  }

  // ── Read ───────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>?> getService(String id) async {
    return _db.getDoc(_col, id);
  }

  Future<List<Map<String, dynamic>>> getAllServices({
    String? category,
    String? providerId,
    int limit = 20,
  }) async {
    return _db.queryCollection(
      _col,
      builder: (col) {
        Query<Map<String, dynamic>> q =
            col.where('isActive', isEqualTo: true);
        if (category != null) q = q.where('category', isEqualTo: category);
        if (providerId != null) {
          q = q.where('providerId', isEqualTo: providerId);
        }
        return q.orderBy('rating', descending: true).limit(limit);
      },
    );
  }

  Future<List<Map<String, dynamic>>> searchServices(String query) async {
    // Firestore doesn't support full-text search natively.
    // This fetches all active services and filters client-side.
    // For production, integrate Algolia or Typesense.
    final all = await getAllServices(limit: 200);
    final q = query.toLowerCase();
    return all
        .where((s) =>
            (s['title'] as String? ?? '').toLowerCase().contains(q) ||
            (s['description'] as String? ?? '').toLowerCase().contains(q) ||
            (s['category'] as String? ?? '').toLowerCase().contains(q))
        .toList();
  }

  // ── Streams ────────────────────────────────────────────────────────────────

  Stream<List<Map<String, dynamic>>> streamServices({String? category}) {
    Query<Map<String, dynamic>> q = FirebaseFirestore.instance
        .collection(_col)
        .where('isActive', isEqualTo: true);
    if (category != null) q = q.where('category', isEqualTo: category);
    q = q.orderBy('rating', descending: true);

    return q.snapshots().map((snap) =>
        snap.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  Stream<Map<String, dynamic>?> streamService(String id) {
    return _db.streamDoc(_col, id);
  }

  Stream<List<Map<String, dynamic>>> streamProviderServices(
      String providerId) {
    return FirebaseFirestore.instance
        .collection(_col)
        .where('providerId', isEqualTo: providerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }
}
