import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentEmbed {
  PaymentEmbed({
    required this.id,
    required this.status,
    required this.escrowStatus,
    required this.amount,
    required this.currency,
  });

  final int id;
  final String status;
  final String escrowStatus;
  final double amount;
  final String currency;

  factory PaymentEmbed.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return PaymentEmbed(
        id: 0,
        status: 'UNKNOWN',
        escrowStatus: 'UNKNOWN',
        amount: 0,
        currency: 'USD',
      );
    }
    return PaymentEmbed(
      id: (json['id'] as num).toInt(),
      status: json['status'] as String? ?? '',
      escrowStatus: json['escrowStatus'] as String? ?? '',
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'USD',
    );
  }
}

class BookingModel {
  BookingModel({
    required this.id,
    required this.clientId,
    required this.providerId,
    required this.serviceId,
    required this.amount,
    required this.currency,
    required this.status,
    this.scheduledStart,
    this.scheduledEnd,
    this.details,
    this.serviceTitle,
    this.clientName,
    this.providerName,
    this.payment,
  });

  final String id;
  final String clientId;
  final String providerId;
  final String serviceId;
  final double amount;
  final String currency;
  final String status;
  final DateTime? scheduledStart;
  final DateTime? scheduledEnd;
  final String? details;
  final String? serviceTitle;
  final String? clientName;
  final String? providerName;
  final PaymentEmbed? payment;

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    final service = json['service'] as Map<String, dynamic>?;
    final client = json['client'] as Map<String, dynamic>?;
    final provider = json['provider'] as Map<String, dynamic>?;
    return BookingModel(
      id: json['id'].toString(),
      clientId: json['clientId'].toString(),
      providerId: json['providerId'].toString(),
      serviceId: json['serviceId'].toString(),
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'USD',
      status: json['status'] as String? ?? '',
      scheduledStart: json['scheduledStart'] != null
          ? (json['scheduledStart'] is Timestamp
              ? (json['scheduledStart'] as Timestamp).toDate()
              : DateTime.tryParse(json['scheduledStart'].toString()))
          : null,
      scheduledEnd: json['scheduledEnd'] != null
          ? (json['scheduledEnd'] is Timestamp
              ? (json['scheduledEnd'] as Timestamp).toDate()
              : DateTime.tryParse(json['scheduledEnd'].toString()))
          : null,
      details: json['details'] as String?,
      serviceTitle: service?['title'] as String?,
      clientName: client?['name'] as String?,
      providerName: provider?['name'] as String?,
      payment: json['payment'] != null
          ? PaymentEmbed.fromJson(json['payment'] as Map<String, dynamic>)
          : null,
    );
  }
}
