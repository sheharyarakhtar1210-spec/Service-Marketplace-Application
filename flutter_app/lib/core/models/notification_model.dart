import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.read,
    this.relatedId,
    this.relatedType,
    this.createdAt,
  });

  final String id;
  final String title;
  final String message;
  final bool read;
  final String? relatedId;
  final String? relatedType;
  final DateTime? createdAt;

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'].toString(),
      title: json['title'] as String? ?? json['body'] as String? ?? '', // Also mapping 'body' just in case
      message: json['message'] as String? ?? json['body'] as String? ?? '',
      read: json['read'] as bool? ?? json['isRead'] as bool? ?? false,
      relatedId: json['relatedId']?.toString(),
      relatedType: json['relatedType'] as String? ?? json['type'] as String?,
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] is Timestamp
              ? (json['createdAt'] as Timestamp).toDate()
              : DateTime.tryParse(json['createdAt'].toString()))
          : null,
    );
  }
}
