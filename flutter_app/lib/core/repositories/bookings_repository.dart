import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:service_marketplace/core/models/booking_model.dart';
import 'package:service_marketplace/core/services/firestore_service.dart';

class BookingsRepository {
  final FirestoreService _db;
  static const _col = 'bookings';

  BookingsRepository(this._db);

  // ── Create ─────────────────────────────────────────────────────────────────

  Future<String> createBooking(Map<String, dynamic> data) async {
    return _db.addDoc(_col, {
      ...data,
      'status': 'pending',
      'createdAt': FirestoreService.serverTimestamp,
      'updatedAt': FirestoreService.serverTimestamp,
    });
  }

  // ── Read ───────────────────────────────────────────────────────────────────

  Future<BookingModel?> getBooking(String id) async {
    final doc = await _db.getDoc(_col, id);
    return doc != null ? BookingModel.fromJson(doc) : null;
  }

  Future<List<BookingModel>> getBookingsForClient(String clientId) async {
    final docs = await _db.queryCollection(
      _col,
      builder: (col) => col
          .where('clientId', isEqualTo: clientId)
          .orderBy('createdAt', descending: true),
    );
    return docs.map(BookingModel.fromJson).toList();
  }

  Future<List<BookingModel>> getBookingsForProvider(String providerId) async {
    final docs = await _db.queryCollection(
      _col,
      builder: (col) => col
          .where('providerId', isEqualTo: providerId)
          .orderBy('createdAt', descending: true),
    );
    return docs.map(BookingModel.fromJson).toList();
  }

  // ── Update ─────────────────────────────────────────────────────────────────

  Future<void> updateBookingStatus(String id, String status) async {
    await _db.updateDoc(_col, id, {
      'status': status,
      'updatedAt': FirestoreService.serverTimestamp,
    });
  }

  Future<void> updateBooking(String id, Map<String, dynamic> fields) async {
    await _db.updateDoc(_col, id, {
      ...fields,
      'updatedAt': FirestoreService.serverTimestamp,
    });
  }

  // ── Streams ────────────────────────────────────────────────────────────────

  Stream<BookingModel?> streamBooking(String id) {
    return _db
        .streamDoc(_col, id)
        .map((doc) => doc != null ? BookingModel.fromJson(doc) : null);
  }

  Stream<List<BookingModel>> streamBookingsForClient(String clientId) {
    return FirebaseFirestore.instance
        .collection(_col)
        .where('clientId', isEqualTo: clientId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => BookingModel.fromJson({'id': d.id, ...d.data()})).toList());
  }

  Stream<List<BookingModel>> streamBookingsForProvider(String providerId) {
    return FirebaseFirestore.instance
        .collection(_col)
        .where('providerId', isEqualTo: providerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => BookingModel.fromJson({'id': d.id, ...d.data()})).toList());
  }
}
