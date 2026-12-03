/// Status siklus hidup pesanan jasa dengan mekanisme escrow.
enum OrderStatus {
  inProgress('in_progress', 'Sedang Dikerjakan'),
  delivered('delivered', 'Hasil Dikirim'),
  revisionRequested('revision_requested', 'Revisi Diminta'),
  completed('completed', 'Selesai (Disetujui)'),
  autoCompleted('auto_completed', 'Selesai Otomatis');

  const OrderStatus(this.dbValue, this.label);

  final String dbValue;
  final String label;

  /// Apakah dana escrow sudah dilepas ke saldo freelancer.
  bool get isReleased =>
      this == OrderStatus.completed || this == OrderStatus.autoCompleted;

  /// Mengonversi string dari kolom SQLite menjadi [OrderStatus].
  static OrderStatus fromString(String value) {
    return OrderStatus.values.firstWhere(
      (status) => status.dbValue == value,
      orElse: () => OrderStatus.inProgress,
    );
  }
}

/// Model pesanan jasa yang melacak dana escrow, revisi, dan pengiriman hasil.
class OrderModel {
  const OrderModel({
    this.id,
    required this.serviceId,
    required this.serviceTitle,
    required this.freelancerName,
    required this.buyerName,
    required this.requirements,
    required this.basePrice,
    this.revisionCount = 0,
    this.revisionFee = 0,
    this.platformFee = 0,
    this.freelancerEarning = 0,
    this.status = OrderStatus.inProgress,
    this.deliveryNote,
    this.deliveredAt,
    this.completedAt,
    required this.createdAt,
  });

  final int? id;
  final int serviceId;
  final String serviceTitle;
  final String freelancerName;
  final String buyerName;
  final String requirements;

  /// Harga dasar jasa saat dipesan.
  /// Biaya platform (10%) dan penerimaan freelancer (90%) dihitung HANYA dari [basePrice].
  final int basePrice;

  /// Jumlah permintaan revisi dari pembeli.
  final int revisionCount;

  /// Tagihan tambahan revisi terpisah untuk pembeli (revisi ke-3 dan seterusnya).
  /// Tidak dipotong biaya platform dan tidak menambah basis perhitungan 90% freelancer.
  final int revisionFee;

  /// Biaya platform 10% dari [basePrice] yang dipotong saat dana dilepas.
  final int platformFee;

  /// Pendapatan bersih freelancer sebesar 90% dari [basePrice] saat dana dilepas.
  final int freelancerEarning;

  final OrderStatus status;
  final String? deliveryNote;

  /// Waktu pengiriman hasil terbaru oleh freelancer; diperbarui setiap kirim ulang hasil.
  final DateTime? deliveredAt;
  final DateTime? completedAt;
  final DateTime createdAt;

  /// Total tagihan pembeli termasuk biaya tambahan revisi.
  int get totalBuyerCharge => basePrice + revisionFee;

  /// Membuat [OrderModel] dari baris Map hasil query `sqflite`.
  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'] as int?,
      serviceId: map['service_id'] as int,
      serviceTitle: map['service_title'] as String,
      freelancerName: map['freelancer_name'] as String,
      buyerName: map['buyer_name'] as String,
      requirements: map['requirements'] as String,
      basePrice: map['base_price'] as int,
      revisionCount: map['revision_count'] as int,
      revisionFee: map['revision_fee'] as int,
      platformFee: map['platform_fee'] as int,
      freelancerEarning: map['freelancer_earning'] as int,
      status: OrderStatus.fromString(map['status'] as String),
      deliveryNote: map['delivery_note'] as String?,
      deliveredAt: map['delivered_at'] != null
          ? DateTime.parse(map['delivered_at'] as String)
          : null,
      completedAt: map['completed_at'] != null
          ? DateTime.parse(map['completed_at'] as String)
          : null,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Mengonversi [OrderModel] ke Map untuk disimpan di `sqflite`.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      if (id != null) 'id': id,
      'service_id': serviceId,
      'service_title': serviceTitle,
      'freelancer_name': freelancerName,
      'buyer_name': buyerName,
      'requirements': requirements,
      'base_price': basePrice,
      'revision_count': revisionCount,
      'revision_fee': revisionFee,
      'platform_fee': platformFee,
      'freelancer_earning': freelancerEarning,
      'status': status.dbValue,
      'delivery_note': deliveryNote,
      'delivered_at': deliveredAt?.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Mengembalikan salinan [OrderModel] dengan nilai yang diperbarui.
  OrderModel copyWith({
    int? id,
    int? serviceId,
    String? serviceTitle,
    String? freelancerName,
    String? buyerName,
    String? requirements,
    int? basePrice,
    int? revisionCount,
    int? revisionFee,
    int? platformFee,
    int? freelancerEarning,
    OrderStatus? status,
    String? deliveryNote,
    DateTime? deliveredAt,
    DateTime? completedAt,
    DateTime? createdAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      serviceId: serviceId ?? this.serviceId,
      serviceTitle: serviceTitle ?? this.serviceTitle,
      freelancerName: freelancerName ?? this.freelancerName,
      buyerName: buyerName ?? this.buyerName,
      requirements: requirements ?? this.requirements,
      basePrice: basePrice ?? this.basePrice,
      revisionCount: revisionCount ?? this.revisionCount,
      revisionFee: revisionFee ?? this.revisionFee,
      platformFee: platformFee ?? this.platformFee,
      freelancerEarning: freelancerEarning ?? this.freelancerEarning,
      status: status ?? this.status,
      deliveryNote: deliveryNote ?? this.deliveryNote,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

