class PaymentModel {
  PaymentModel({
    required this.id,
    required this.bookingId,
    required this.amount,
    required this.currency,
    required this.status,
    required this.escrowStatus,
    this.transactionId,
  });

  final String id;
  final String bookingId;
  final double amount;
  final String currency;
  final String status;
  final String escrowStatus;
  final String? transactionId;

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'].toString(),
      bookingId: json['bookingId'].toString(),
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'USD',
      status: json['status'] as String? ?? '',
      escrowStatus: json['escrowStatus'] as String? ?? '',
      transactionId: json['transactionId'] as String?,
    );
  }
}
