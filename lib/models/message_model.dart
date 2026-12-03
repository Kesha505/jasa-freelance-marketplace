/// Model pesan chat sederhana antara pembeli dan freelancer pada satu pesanan.
class MessageModel {
  const MessageModel({
    this.id,
    required this.orderId,
    required this.senderRole,
    required this.senderName,
    required this.content,
    required this.sentAt,
  });

  final int? id;
  final int orderId;

  /// Peran pengirim: `'buyer'` atau `'freelancer'`.
  final String senderRole;
  final String senderName;
  final String content;
  final DateTime sentAt;

  /// Membuat [MessageModel] dari baris Map hasil query `sqflite`.
  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      id: map['id'] as int?,
      orderId: map['order_id'] as int,
      senderRole: map['sender_role'] as String,
      senderName: map['sender_name'] as String,
      content: map['content'] as String,
      sentAt: DateTime.parse(map['sent_at'] as String),
    );
  }

  /// Mengonversi [MessageModel] ke Map untuk disimpan di `sqflite`.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      if (id != null) 'id': id,
      'order_id': orderId,
      'sender_role': senderRole,
      'sender_name': senderName,
      'content': content,
      'sent_at': sentAt.toIso8601String(),
    };
  }

  /// Mengembalikan salinan [MessageModel] dengan nilai yang diperbarui.
  MessageModel copyWith({
    int? id,
    int? orderId,
    String? senderRole,
    String? senderName,
    String? content,
    DateTime? sentAt,
  }) {
    return MessageModel(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      senderRole: senderRole ?? this.senderRole,
      senderName: senderName ?? this.senderName,
      content: content ?? this.content,
      sentAt: sentAt ?? this.sentAt,
    );
  }
}

