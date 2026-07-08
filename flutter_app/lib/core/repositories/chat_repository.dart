import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:service_marketplace/core/services/firestore_service.dart';

class ChatRepository {
  final FirestoreService _db;
  static const _col = 'chat';

  ChatRepository(this._db);

  Future<void> sendMessage({
    required String bookingId,
    required String senderId,
    required String senderName,
    required String text,
  }) async {
    await _db.addSubDoc(_col, bookingId, 'messages', {
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      'createdAt': FirestoreService.serverTimestamp,
      'isRead': false,
    });
    // Update last message metadata on the chat room doc.
    await _db.setDoc(_col, bookingId, {
      'lastMessage': text,
      'lastSenderId': senderId,
      'lastMessageAt': FirestoreService.serverTimestamp,
    });
  }

  Stream<List<Map<String, dynamic>>> streamMessages(String bookingId) {
    return FirebaseFirestore.instance
        .collection(_col)
        .doc(bookingId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  Future<void> markAsRead(String bookingId, String messageId) async {
    await FirebaseFirestore.instance
        .collection(_col)
        .doc(bookingId)
        .collection('messages')
        .doc(messageId)
        .update({'isRead': true});
  }
}
