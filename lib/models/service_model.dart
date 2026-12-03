/// Kategori jasa yang tersedia di marketplace.
class ServiceCategory {
  ServiceCategory._();

  static const String design = 'Desain';
  static const String video = 'Video';
  static const String writing = 'Penulisan';

  static const List<String> all = <String>[
    design,
    video,
    writing,
  ];
}

/// Model entitas utama Jasa freelancer yang disimpan di SQLite.
class ServiceModel {
  const ServiceModel({
    this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.freelancerName,
    required this.price,
    required this.estimatedDays,
    required this.createdAt,
  });

  final int? id;
  final String title;
  final String category;
  final String description;
  final String freelancerName;
  final int price;
  final int estimatedDays;
  final DateTime createdAt;

  /// Membuat [ServiceModel] dari baris Map hasil query `sqflite`.
  factory ServiceModel.fromMap(Map<String, dynamic> map) {
    return ServiceModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      category: map['category'] as String,
      description: map['description'] as String,
      freelancerName: map['freelancer_name'] as String,
      price: map['price'] as int,
      estimatedDays: map['estimated_days'] as int,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Mengonversi [ServiceModel] ke Map untuk disimpan di `sqflite`.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      if (id != null) 'id': id,
      'title': title,
      'category': category,
      'description': description,
      'freelancer_name': freelancerName,
      'price': price,
      'estimated_days': estimatedDays,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Mengembalikan salinan [ServiceModel] dengan nilai yang diperbarui.
  ServiceModel copyWith({
    int? id,
    String? title,
    String? category,
    String? description,
    String? freelancerName,
    int? price,
    int? estimatedDays,
    DateTime? createdAt,
  }) {
    return ServiceModel(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      freelancerName: freelancerName ?? this.freelancerName,
      price: price ?? this.price,
      estimatedDays: estimatedDays ?? this.estimatedDays,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

