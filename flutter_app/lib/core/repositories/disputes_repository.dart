import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:service_marketplace/core/services/firestore_service.dart';

class DisputesRepository {
  final FirestoreService _db;
  static const _col = 'disputes';

  DisputesRepository(this._db);

  Future<String> openDispute(Map<String, dynamic> data) async {
    return _db.addDoc(_col, {
      ...data,
      'status': 'open',
      'createdAt': FirestoreService.serverTimestamp,
      'updatedAt': FirestoreService.serverTimestamp,
    });
  }

  Future<Map<String, dynamic>?> getDispute(String id) async {
    return _db.getDoc(_col, id);
  }

  Future<List<Map<String, dynamic>>> getDisputesForUser(String uid) async {
    final asClient = await _db.queryCollection(
      _col,
      builder: (col) => col.where('clientId', isEqualTo: uid),
    );
    final asProvider = await _db.queryCollection(
      _col,
      builder: (col) => col.where('providerId', isEqualTo: uid),
    );
    final all = {...asClient, ...asProvider}.toList();
    all.sort((a, b) =>
        (b['createdAt'] as String? ?? '').compareTo(a['createdAt'] as String? ?? ''));
    return all;
  }

  Future<List<Map<String, dynamic>>> getAllDisputes() async {
    return _db.queryCollection(
      _col,
      builder: (col) =>
          col.orderBy('createdAt', descending: true),
    );
  }

  Future<void> resolveDispute(
      String id, String resolution, String resolvedBy) async {
    await _db.updateDoc(_col, id, {
      'status': 'resolved',
      'resolution': resolution,
      'resolvedBy': resolvedBy,
      'resolvedAt': FirestoreService.serverTimestamp,
      'updatedAt': FirestoreService.serverTimestamp,
    });
  }

  Stream<Map<String, dynamic>?> streamDispute(String id) {
    return _db.streamDoc(_col, id);
  }

  Stream<List<Map<String, dynamic>>> streamAllDisputes() {
    return FirebaseFirestore.instance
        .collection(_col)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }
}
