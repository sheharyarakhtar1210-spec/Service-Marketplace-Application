class DisputeModel {
  DisputeModel({
    required this.id,
    required this.bookingId,
    required this.title,
    required this.description,
    required this.status,
    this.resolution,
  });

  final String id;
  final String bookingId;
  final String title;
  final String description;
  final String status;
  final String? resolution;

  factory DisputeModel.fromJson(Map<String, dynamic> json) {
    return DisputeModel(
      id: json['id'].toString(),
      bookingId: json['bookingId'].toString(),
      title: json['title'] as String,
      description: json['description'] as String,
      status: json['status'] as String? ?? '',
      resolution: json['resolution'] as String?,
    );
  }
}
