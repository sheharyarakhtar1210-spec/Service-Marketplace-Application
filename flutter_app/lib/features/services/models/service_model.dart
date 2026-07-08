class ServiceModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String pricingType;
  final double price;
  final String currency;
  final double rating;
  final String providerId;
  final bool isActive;
  final bool isFeatured;

  ServiceModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    this.pricingType = 'FIXED',
    required this.price,
    this.currency = 'USD',
    this.rating = 0,
    required this.providerId,
    this.isActive = true,
    this.isFeatured = false,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'].toString(),
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      pricingType: json['pricingType'] as String? ?? 'FIXED',
      price: (json['price'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'USD',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      providerId: json['providerId'].toString(),
      isActive: json['isActive'] as bool? ?? true,
      isFeatured: json['isFeatured'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'pricingType': pricingType,
        'price': price,
        'currency': currency,
        'providerId': providerId,
        'isActive': isActive,
      };
}
