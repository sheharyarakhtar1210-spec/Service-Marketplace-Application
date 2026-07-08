import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessageModel {
  ChatMessageModel({
    required this.id,
    required this.bookingId,
    required this.senderId,
    required this.receiverId,
    required this.content,
    this.createdAt,
  });

  final String id;
  final String bookingId;
  final String senderId;
  final String receiverId;
  final String content;
  final DateTime? createdAt;

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: (json['_id'] ?? json['id']).toString(),
      bookingId: json['bookingId']?.toString() ?? '',
      senderId: json['senderId']?.toString() ?? '',
      receiverId: json['receiverId']?.toString() ?? '',
      content: json['content'] as String? ?? json['text'] as String? ?? '', // Maps text from repo
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] is Timestamp
              ? (json['createdAt'] as Timestamp).toDate()
              : DateTime.tryParse(json['createdAt'].toString()))
          : null,
    );
  }
}
