import 'package:flutter/foundation.dart';

import '../models/message_model.dart';
import '../models/order_model.dart';
import '../models/review_model.dart';
import '../models/service_model.dart';
import '../services/business_rules.dart';
import '../services/database_service.dart';
import 'app_provider.dart' show UserRole;
import 'service_provider.dart' show LoadStatus;

/// Hasil pembuatan pesanan: [order] terisi bila berhasil, [error] bila gagal.
typedef CreateOrderResult = ({OrderModel? order, String? error});

/// Mengelola pesanan, escrow, revisi, auto-selesai, saldo, dan rating.
///
/// Seluruh perhitungan diserahkan ke [BusinessRules]; provider hanya
/// mengatur alur status dan penyimpanan.
class OrderProvider extends ChangeNotifier {
  OrderProvider({DatabaseService? database})
      : _db = database ?? DatabaseService.instance;

  static const String _roleBuyer = 'buyer';
  static const String _roleFreelancer = 'freelancer';

  final DatabaseService _db;

  LoadStatus _status = LoadStatus.loading;
  String? _errorMessage;
  List<OrderModel> _orders = const <OrderModel>[];
  Map<int, ReviewModel> _reviews = const <int, ReviewModel>{};
  Map<int, List<MessageModel>> _messages = const <int, List<MessageModel>>{};

  UserRole? _viewerRole;
  String? _viewerName;

  /// Mengatur pengguna aktif. Pembeli hanya melihat pesanannya sendiri,
  /// freelancer hanya pesanan untuk jasanya. Data lama dibuang lalu dimuat ulang.
  Future<void> configure({required UserRole? role, required String? name}) {
    _viewerRole = role;
    _viewerName = name;
    _orders = const <OrderModel>[];
    _reviews = const <int, ReviewModel>{};
    _messages = const <int, List<MessageModel>>{};
    return loadOrders();
  }

  bool _visibleToViewer(OrderModel order) {
    switch (_viewerRole) {
      case UserRole.buyer:
        return BusinessRules.namaSama(order.buyerName, _viewerName);
      case UserRole.freelancer:
        return BusinessRules.namaSama(order.freelancerName, _viewerName);
      case null:
        return false;
    }
  }

  LoadStatus get status => _status;
  String? get errorMessage => _errorMessage;
  List<OrderModel> get orders => _orders;
  bool get isLoading => _status == LoadStatus.loading;
  bool get hasError => _status == LoadStatus.error;
  bool get isEmpty => _status == LoadStatus.loaded && _orders.isEmpty;

  // ---------- Saldo (dihitung oleh BusinessRules) ----------

  int get saldoTersedia => BusinessRules.hitungSaldoTersedia(_orders);
  int get danaDitahan => BusinessRules.hitungDanaDitahan(_orders);
  int get totalBiayaPlatform => BusinessRules.hitungTotalBiayaPlatform(_orders);

  /// Riwayat transaksi: pesanan yang dananya sudah dilepas, terbaru dahulu.
  List<OrderModel> get riwayatTransaksi {
    final released = _orders.where((o) => o.status.isReleased).toList()
      ..sort((a, b) {
        final ta = a.completedAt ?? a.createdAt;
        final tb = b.completedAt ?? b.createdAt;
        return tb.compareTo(ta);
      });
    return released;
  }

  OrderModel? orderById(int id) {
    for (final order in _orders) {
      if (order.id == id) {
        return order;
      }
    }
    return null;
  }

  ReviewModel? reviewOf(int orderId) => _reviews[orderId];

  List<MessageModel> messagesOf(int orderId) =>
      _messages[orderId] ?? const <MessageModel>[];

  // ---------- Pemuatan & auto-selesai ----------

  /// Memuat daftar pesanan setelah menjalankan pengecekan auto-selesai.
  ///
  /// Dengan [showLoading] false, daftar lama tetap tampil selama memuat ulang
  /// (kecuali belum pernah berhasil dimuat).
  Future<void> loadOrders({bool showLoading = true}) async {
    if (showLoading || _status != LoadStatus.loaded) {
      _status = LoadStatus.loading;
      _errorMessage = null;
      notifyListeners();
    }
    try {
      await _applyAutoComplete();
      await _refreshFromDatabase();
      _status = LoadStatus.loaded;
      _errorMessage = null;
    } catch (e) {
      debugPrint('loadOrders gagal: $e');
      _status = LoadStatus.error;
      _errorMessage = 'Daftar pesanan tidak dapat dimuat. Silakan coba lagi.';
    }
    notifyListeners();
  }

  /// Menyelesaikan otomatis pesanan `delivered` yang melewati batas 3 hari.
  Future<void> _applyAutoComplete() async {
    final now = DateTime.now();
    final orders = await _db.getOrders();
    for (final order in orders) {
      if (BusinessRules.apakahSelesaiOtomatis(
        order.status,
        order.deliveredAt,
        now,
      )) {
        await _db.updateOrder(
          _released(
            order,
            OrderStatus.autoCompleted,
            // Dana dianggap dilepas tepat pada batas waktu, bukan saat aplikasi dibuka.
            BusinessRules.hitungBatasAutoSelesai(order.deliveredAt!),
          ),
        );
      }
    }
  }

  Future<void> _refreshFromDatabase() async {
    final orders = (await _db.getOrders()).where(_visibleToViewer).toList();
    final reviews = <int, ReviewModel>{};
    final messages = <int, List<MessageModel>>{};
    for (final order in orders) {
      final id = order.id!;
      messages[id] = await _db.getMessagesByOrder(id);
      if (order.status.isReleased) {
        final review = await _db.getReviewByOrder(id);
        if (review != null) {
          reviews[id] = review;
        }
      }
    }
    _orders = orders;
    _reviews = reviews;
    _messages = messages;
  }

  /// Menyalin [order] menjadi selesai: menghitung ulang biaya platform dan
  /// penerimaan freelancer HANYA dari harga dasar jasa.
  OrderModel _released(OrderModel order, OrderStatus status, DateTime at) {
    return order.copyWith(
      status: status,
      completedAt: at,
      platformFee: BusinessRules.hitungBiayaPlatform(order.basePrice),
      freelancerEarning:
          BusinessRules.hitungPenerimaFreelancer(order.basePrice),
    );
  }

  // ---------- Aksi pesanan ----------

  /// Membuat pesanan dari [service] atas nama [buyerName]. Dana langsung
  /// ditahan (`in_progress`).
  Future<CreateOrderResult> createOrder(
    ServiceModel service,
    String buyerName,
    String requirements,
  ) async {
    final id = service.id;
    if (id == null) {
      return (order: null, error: 'Jasa tidak valid.');
    }
    try {
      final order = OrderModel(
        serviceId: id,
        serviceTitle: service.title,
        freelancerName: service.freelancerName,
        buyerName: buyerName.trim(),
        requirements: requirements.trim(),
        basePrice: service.price,
        platformFee: BusinessRules.hitungBiayaPlatform(service.price),
        freelancerEarning:
            BusinessRules.hitungPenerimaFreelancer(service.price),
        status: OrderStatus.inProgress,
        createdAt: DateTime.now(),
      );
      final newId = await _db.insertOrder(order);
      await loadOrders(showLoading: false);
      return (order: orderById(newId), error: null);
    } catch (e) {
      debugPrint('createOrder gagal: $e');
      return (order: null, error: 'Pesanan gagal dibuat. Silakan coba lagi.');
    }
  }

  /// Freelancer mengirim (atau mengirim ulang) hasil. `deliveredAt` selalu
  /// diperbarui sehingga hitungan 3 hari dimulai ulang.
  Future<String?> deliverWork(int orderId, String note) {
    return _transition(
      orderId,
      allowed: const <OrderStatus>{
        OrderStatus.inProgress,
        OrderStatus.revisionRequested,
      },
      notAllowedMessage: 'Hasil hanya dapat dikirim saat pesanan sedang '
          'dikerjakan atau setelah revisi diminta.',
      apply: (order, now) => order.copyWith(
        status: OrderStatus.delivered,
        deliveryNote: note.trim(),
        deliveredAt: now,
      ),
      log: (order, now) => MessageModel(
        orderId: orderId,
        senderRole: _roleFreelancer,
        senderName: order.freelancerName,
        content: 'Hasil dikirim: ${note.trim()}',
        sentAt: now,
      ),
    );
  }

  /// Pembeli meminta revisi. Biaya revisi dihitung ulang dari jumlah revisi.
  Future<String?> requestRevision(int orderId, String note) {
    return _transition(
      orderId,
      allowed: const <OrderStatus>{OrderStatus.delivered},
      notAllowedMessage:
          'Revisi hanya dapat diminta setelah freelancer mengirim hasil.',
      apply: (order, now) {
        final jumlah = order.revisionCount + 1;
        return order.copyWith(
          status: OrderStatus.revisionRequested,
          revisionCount: jumlah,
          revisionFee: BusinessRules.hitungBiayaRevisi(jumlah),
        );
      },
      log: (order, now) => MessageModel(
        orderId: orderId,
        senderRole: _roleBuyer,
        senderName: order.buyerName,
        content: 'Revisi ke-${order.revisionCount + 1} diminta: ${note.trim()}',
        sentAt: now,
      ),
    );
  }

  /// Pembeli menyetujui hasil: dana dilepas, saldo freelancer bertambah 90%.
  Future<String?> approveOrder(int orderId) {
    return _transition(
      orderId,
      allowed: const <OrderStatus>{OrderStatus.delivered},
      notAllowedMessage: 'Pesanan hanya dapat disetujui setelah hasil dikirim.',
      apply: (order, now) => _released(order, OrderStatus.completed, now),
      log: (order, now) => MessageModel(
        orderId: orderId,
        senderRole: _roleBuyer,
        senderName: order.buyerName,
        content: 'Hasil disetujui. Dana dilepas ke saldo freelancer.',
        sentAt: now,
      ),
    );
  }

  Future<String?> _transition(
    int orderId, {
    required Set<OrderStatus> allowed,
    required String notAllowedMessage,
    required OrderModel Function(OrderModel order, DateTime now) apply,
    required MessageModel Function(OrderModel order, DateTime now) log,
  }) async {
    try {
      // Baca ulang dari database agar keputusan memakai status terbaru.
      final current = await _db.getOrderById(orderId);
      if (current == null || !_visibleToViewer(current)) {
        return 'Pesanan tidak ditemukan.';
      }
      if (!allowed.contains(current.status)) {
        return notAllowedMessage;
      }
      final now = DateTime.now();
      await _db.updateOrder(apply(current, now));
      await _db.insertMessage(log(current, now));
      await loadOrders(showLoading: false);
      return null;
    } catch (e) {
      debugPrint('Aksi pesanan gagal: $e');
      return 'Aksi gagal diproses. Silakan coba lagi.';
    }
  }

  /// Khusus mode debug: memundurkan `deliveredAt` sebanyak 3 hari lalu memuat
  /// ulang pesanan agar pengecekan auto-selesai langsung terpicu saat demo.
  Future<String?> debugAdvanceDeliveredByThreeDays(int orderId) async {
    if (!kDebugMode) {
      return 'Fitur ini hanya tersedia pada mode debug.';
    }
    try {
      final current = await _db.getOrderById(orderId);
      if (current == null || !_visibleToViewer(current)) {
        return 'Pesanan tidak ditemukan.';
      }
      if (current.status != OrderStatus.delivered ||
          current.deliveredAt == null) {
        return 'Pesanan harus berstatus hasil dikirim.';
      }
      await _db.updateOrder(
        current.copyWith(
          deliveredAt: current.deliveredAt!.subtract(
            const Duration(days: BusinessRulesConfig.batasAutoSelesaiHari),
          ),
        ),
      );
      await loadOrders(showLoading: false);
      return null;
    } catch (e) {
      debugPrint('debugAdvanceDeliveredByThreeDays gagal: $e');
      return 'Gagal memajukan waktu pengiriman.';
    }
  }

  /// Menyimpan rating dan ulasan setelah pesanan selesai (sekali per pesanan).
  Future<String?> submitReview(int orderId, int rating, String comment) async {
    if (!BusinessRules.validasiRating(rating)) {
      return 'Rating harus bernilai 1 sampai 5.';
    }
    try {
      final order = await _db.getOrderById(orderId);
      if (order == null || !_visibleToViewer(order)) {
        return 'Pesanan tidak ditemukan.';
      }
      if (!order.status.isReleased) {
        return 'Rating hanya dapat diberikan setelah pesanan selesai.';
      }
      if (await _db.getReviewByOrder(orderId) != null) {
        return 'Pesanan ini sudah diberi rating.';
      }
      await _db.insertReview(
        ReviewModel(
          orderId: orderId,
          serviceId: order.serviceId,
          buyerName: order.buyerName,
          rating: rating,
          comment: comment.trim(),
          createdAt: DateTime.now(),
        ),
      );
      await loadOrders(showLoading: false);
      return null;
    } catch (e) {
      debugPrint('submitReview gagal: $e');
      return 'Rating gagal disimpan. Silakan coba lagi.';
    }
  }
}
