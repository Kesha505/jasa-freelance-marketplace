/// Model rating (1â€“5) dan ulasan pembeli terhadap jasa yang telah selesai.
class ReviewModel {
  const ReviewModel({
    this.id,
    required this.orderId,
    required this.serviceId,
    required this.buyerName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  final int? id;
  final int orderId;
  final int serviceId;
  final String buyerName;
  final int rating;
  final String comment;
  final DateTime createdAt;

  /// Membuat [ReviewModel] dari baris Map hasil query `sqflite`.
  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    return ReviewModel(
      id: map['id'] as int?,
      orderId: map['order_id'] as int,
      serviceId: map['service_id'] as int,
      buyerName: map['buyer_name'] as String,
      rating: map['rating'] as int,
      comment: map['comment'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Mengonversi [ReviewModel] ke Map untuk disimpan di `sqflite`.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      if (id != null) 'id': id,
      'order_id': orderId,
      'service_id': serviceId,
      'buyer_name': buyerName,
      'rating': rating,
      'comment': comment,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Mengembalikan salinan [ReviewModel] dengan nilai yang diperbarui.
  ReviewModel copyWith({
    int? id,
    int? orderId,
    int? serviceId,
    String? buyerName,
    int? rating,
    String? comment,
    DateTime? createdAt,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      serviceId: serviceId ?? this.serviceId,
      buyerName: buyerName ?? this.buyerName,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

