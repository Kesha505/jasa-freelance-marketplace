import 'package:flutter/foundation.dart';

import '../models/message_model.dart';
import '../services/business_rules.dart';
import '../services/database_service.dart';
import 'app_provider.dart' show UserRole;
import 'service_provider.dart' show LoadStatus;

/// Mengelola daftar pesan chat per pesanan dan penyimpanannya di SQLite.
class ChatProvider extends ChangeNotifier {
  ChatProvider({DatabaseService? database})
      : _db = database ?? DatabaseService.instance;

  final DatabaseService _db;

  int? _orderId;
  LoadStatus _status = LoadStatus.loading;
  String? _errorMessage;
  List<MessageModel> _messages = const <MessageModel>[];
  bool _sending = false;

  int? get orderId => _orderId;
  LoadStatus get status => _status;
  String? get errorMessage => _errorMessage;
  List<MessageModel> get messages => _messages;
  bool get isLoading => _status == LoadStatus.loading;
  bool get hasError => _status == LoadStatus.error;
  bool get isEmpty => _status == LoadStatus.loaded && _messages.isEmpty;
  bool get isSending => _sending;

  /// Memuat pesan untuk [orderId] secara kronologis (terlama ke terbaru).
  Future<void> loadMessages(int orderId, {bool showLoading = true}) async {
    _orderId = orderId;
    if (showLoading || _status != LoadStatus.loaded) {
      _status = LoadStatus.loading;
      _errorMessage = null;
      notifyListeners();
    }
    try {
      _messages = await _db.getMessagesByOrder(orderId);
      _status = LoadStatus.loaded;
      _errorMessage = null;
    } catch (e) {
      debugPrint('loadMessages gagal: $e');
      _status = LoadStatus.error;
      _errorMessage = 'Pesan chat tidak dapat dimuat. Silakan coba lagi.';
    }
    notifyListeners();
  }

  /// Menyimpan pesan baru ke SQLite lalu memuat ulang daftar pesan.
  Future<String?> sendMessage({
    required int orderId,
    required UserRole role,
    required String senderName,
    required String content,
  }) async {
    final validation = BusinessRules.validasiPesanChat(content);
    if (validation != null) {
      return validation;
    }
    _sending = true;
    notifyListeners();

    try {
      final message = MessageModel(
        orderId: orderId,
        senderRole: role == UserRole.buyer ? 'buyer' : 'freelancer',
        senderName: senderName.trim(),
        content: content.trim(),
        sentAt: DateTime.now(),
      );
      await _db.insertMessage(message);
      _messages = await _db.getMessagesByOrder(orderId);
      _status = LoadStatus.loaded;
      _sending = false;
      notifyListeners();
      return null;
    } catch (e) {
      debugPrint('sendMessage gagal: $e');
      _sending = false;
      notifyListeners();
      return 'Pesan gagal dikirim. Silakan coba lagi.';
    }
  }
}
