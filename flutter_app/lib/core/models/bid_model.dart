class BidModel {
  BidModel({
    required this.id,
    required this.serviceRequestId,
    required this.providerId,
    required this.proposedPrice,
    required this.currency,
    required this.status,
    this.description,
    this.providerName,
  });

  final String id;
  final String serviceRequestId;
  final String providerId;
  final double proposedPrice;
  final String currency;
  final String status;
  final String? description;
  final String? providerName;

  factory BidModel.fromJson(Map<String, dynamic> json) {
    final provider = json['provider'] as Map<String, dynamic>?;
    return BidModel(
      id: json['id'].toString(),
      serviceRequestId: json['serviceRequestId'].toString(),
      providerId: json['providerId'].toString(),
      proposedPrice: (json['proposedPrice'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'USD',
      status: json['status'] as String? ?? '',
      description: json['description'] as String?,
      providerName: provider?['name'] as String?,
    );
  }
}
