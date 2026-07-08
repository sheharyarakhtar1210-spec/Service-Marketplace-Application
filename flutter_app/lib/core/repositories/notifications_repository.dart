import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:service_marketplace/core/services/firestore_service.dart';

class NotificationsRepository {
  final FirestoreService _db;
  static const _col = 'notifications';

  NotificationsRepository(this._db);

  Future<List<Map<String, dynamic>>> getNotifications(String uid,
      {int limit = 30}) async {
    return _db.getSubCollection(
      _col,
      uid,
      'items',
      orderBy: 'createdAt',
      descending: true,
      limit: limit,
    );
  }

  Stream<List<Map<String, dynamic>>> streamNotifications(String uid) {
    return FirebaseFirestore.instance
        .collection(_col)
        .doc(uid)
        .collection('items')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  Stream<int> streamUnreadCount(String uid) {
    return FirebaseFirestore.instance
        .collection(_col)
        .doc(uid)
        .collection('items')
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snap) => snap.size);
  }

  Future<void> markAsRead(String uid, String notifId) async {
    await FirebaseFirestore.instance
        .collection(_col)
        .doc(uid)
        .collection('items')
        .doc(notifId)
        .update({'isRead': true});
  }

  Future<void> markAllAsRead(String uid) async {
    final snap = await FirebaseFirestore.instance
        .collection(_col)
        .doc(uid)
        .collection('items')
        .where('isRead', isEqualTo: false)
        .get();

    final batch = FirebaseFirestore.instance.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  /// Called server-side or via Cloud Functions to push a notification.
  /// Can also be called client-side for local delivery.
  Future<void> addNotification(
    String uid, {
    required String title,
    required String body,
    required String type,
    Map<String, dynamic> extra = const {},
  }) async {
    await _db.addSubDoc(_col, uid, 'items', {
      'title': title,
      'body': body,
      'type': type,
      'isRead': false,
      'createdAt': FirestoreService.serverTimestamp,
      ...extra,
    });
  }
}
