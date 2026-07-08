import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:service_marketplace/core/services/firestore_service.dart';

class ServiceRequestsRepository {
  final FirestoreService _db;
  static const _col = 'service_requests';

  ServiceRequestsRepository(this._db);

  // ── Requests ───────────────────────────────────────────────────────────────

  Future<String> createRequest(Map<String, dynamic> data) async {
    return _db.addDoc(_col, {
      ...data,
      'status': 'open',
      'bidCount': 0,
      'createdAt': FirestoreService.serverTimestamp,
      'updatedAt': FirestoreService.serverTimestamp,
    });
  }

  Future<List<Map<String, dynamic>>> getPublicRequests({
    String? category,
    int limit = 30,
  }) async {
    return _db.queryCollection(
      _col,
      builder: (col) {
        Query<Map<String, dynamic>> q =
            col.where('status', isEqualTo: 'open');
        if (category != null) q = q.where('category', isEqualTo: category);
        return q.orderBy('createdAt', descending: true).limit(limit);
      },
    );
  }

  Future<List<Map<String, dynamic>>> getMyRequests(String clientId) async {
    return _db.queryCollection(
      _col,
      builder: (col) => col
          .where('clientId', isEqualTo: clientId)
          .orderBy('createdAt', descending: true),
    );
  }

  Future<Map<String, dynamic>?> getRequest(String id) async {
    return _db.getDoc(_col, id);
  }

  Future<void> updateRequestStatus(String id, String status) async {
    await _db.updateDoc(_col, id, {
      'status': status,
      'updatedAt': FirestoreService.serverTimestamp,
    });
  }

  // ── Bids (sub-collection) ──────────────────────────────────────────────────

  Future<String> placeBid(String requestId, Map<String, dynamic> bidData) async {
    final bidId = await _db.addSubDoc(_col, requestId, 'bids', {
      ...bidData,
      'status': 'pending',
      'createdAt': FirestoreService.serverTimestamp,
    });
    // Atomically increment bid counter on the parent request.
    await _db.updateDoc(_col, requestId, {
      'bidCount': FirestoreService.increment(1),
      'updatedAt': FirestoreService.serverTimestamp,
    });
    return bidId;
  }

  Future<List<Map<String, dynamic>>> getBidsForRequest(
      String requestId) async {
    return _db.getSubCollection(
      _col,
      requestId,
      'bids',
      orderBy: 'createdAt',
      descending: false,
    );
  }

  Future<List<Map<String, dynamic>>> getMyBids(String providerId) async {
    // Collection group query — searches 'bids' sub-collection across all requests.
    final snap = await FirebaseFirestore.instance
        .collectionGroup('bids')
        .where('providerId', isEqualTo: providerId)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
  }

  Future<void> acceptBid(String requestId, String bidId) async {
    // Mark bid as accepted.
    await FirebaseFirestore.instance
        .collection(_col)
        .doc(requestId)
        .collection('bids')
        .doc(bidId)
        .update({'status': 'accepted'});
    // Close the request.
    await _db.updateDoc(_col, requestId, {
      'status': 'assigned',
      'acceptedBidId': bidId,
      'updatedAt': FirestoreService.serverTimestamp,
    });
  }

  Future<void> rejectBid(String requestId, String bidId) async {
    await FirebaseFirestore.instance
        .collection(_col)
        .doc(requestId)
        .collection('bids')
        .doc(bidId)
        .update({'status': 'rejected'});
  }

  Future<void> deleteRequest(String id) async {
    await _db.deleteDoc(_col, id);
  }

  // ── Streams ────────────────────────────────────────────────────────────────

  Stream<List<Map<String, dynamic>>> streamPublicRequests() {
    return FirebaseFirestore.instance
        .collection(_col)
        .where('status', isEqualTo: 'open')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  Stream<List<Map<String, dynamic>>> streamBidsForRequest(String requestId) {
    return _db.streamSubCollection(
      _col,
      requestId,
      'bids',
      orderBy: 'createdAt',
    );
  }
}
