import 'package:service_marketplace/core/models/bid_model.dart';

class ServiceRequestModel {
  ServiceRequestModel({
    required this.id,
    required this.clientId,
    required this.title,
    required this.description,
    required this.category,
    required this.budget,
    required this.currency,
    required this.status,
    this.clientName,
    this.bids = const [],
  });

  final String id;
  final String clientId;
  final String title;
  final String description;
  final String category;
  final double budget;
  final String currency;
  final String status;
  final String? clientName;
  final List<BidModel> bids;

  factory ServiceRequestModel.fromJson(Map<String, dynamic> json) {
    final client = json['client'] as Map<String, dynamic>?;
    final rawBids = json['bids'] as List<dynamic>? ?? [];
    return ServiceRequestModel(
      id: json['id'].toString(),
      clientId: json['clientId'].toString(),
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      budget: (json['budget'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'USD',
      status: json['status'] as String? ?? '',
      clientName: client?['name'] as String?,
      bids: rawBids
          .map((e) => BidModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
