import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/message_model.dart';
import '../models/order_model.dart';
import '../models/review_model.dart';
import '../models/service_model.dart';

/// Exception khusus saat penghapusan jasa ditolak karena sudah memiliki pesanan.
class ServiceDeletionException implements Exception {
  const ServiceDeletionException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Layanan pengelola SQLite (`sqflite`) untuk persistensi data lokal Android.
class DatabaseService {
  DatabaseService._internal();

  static final DatabaseService instance = DatabaseService._internal();

  static const String _dbName = 'marketplace_jasa.db';
  static const int _dbVersion = 1;

  Database? _database;

  /// Mengembalikan instance [Database] aktif atau membukanya jika belum ada.
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = path.join(dbPath, _dbName);

    return openDatabase(
      fullPath,
      version: _dbVersion,
      onConfigure: (db) async {
        // Wajib diaktifkan setiap koneksi dibuka agar constraint FK SQLite berjalan.
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE services (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        freelancer_name TEXT NOT NULL,
        price INTEGER NOT NULL,
        estimated_days INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        service_id INTEGER NOT NULL,
        service_title TEXT NOT NULL,
        freelancer_name TEXT NOT NULL,
        buyer_name TEXT NOT NULL,
        requirements TEXT NOT NULL,
        base_price INTEGER NOT NULL,
        revision_count INTEGER NOT NULL DEFAULT 0,
        revision_fee INTEGER NOT NULL DEFAULT 0,
        platform_fee INTEGER NOT NULL DEFAULT 0,
        freelancer_earning INTEGER NOT NULL DEFAULT 0,
        status TEXT NOT NULL,
        delivery_note TEXT,
        delivered_at TEXT,
        completed_at TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (service_id) REFERENCES services (id) ON DELETE RESTRICT
      )
    ''');

    await db.execute('''
      CREATE TABLE reviews (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL UNIQUE,
        service_id INTEGER NOT NULL,
        buyer_name TEXT NOT NULL,
        rating INTEGER NOT NULL,
        comment TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE,
        FOREIGN KEY (service_id) REFERENCES services (id) ON DELETE RESTRICT
      )
    ''');

    await db.execute('''
      CREATE TABLE messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        sender_role TEXT NOT NULL,
        sender_name TEXT NOT NULL,
        content TEXT NOT NULL,
        sent_at TEXT NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
      )
    ''');

    await _seedInitialData(db);
  }

  /// Mengisi data awal contoh jasa, satu pesanan selesai, dan ulasan awal.
  Future<void> _seedInitialData(Database db) async {
    final now = DateTime.now();

    final service1Id = await db.insert('services', {
      'title': 'Desain logo dan panduan merek',
      'category': ServiceCategory.design,
      'description':
          'Pembuatan logo utama, variasi monokrom, palet warna, dan panduan tipografi dalam berkas vektor siap cetak.',
      'freelancer_name': 'Nadia Pratama',
      'price': 500000,
      'estimated_days': 3,
      'created_at': now.subtract(const Duration(days: 10)).toIso8601String(),
    });

    await db.insert('services', {
      'title': 'Edit video reels 30 detik',
      'category': ServiceCategory.video,
      'description':
          'Penyuntingan video vertikal 9:16 lengkap dengan pemotongan ritmis, takarir Bahasa Indonesia, dan penyesuaian warna.',
      'freelancer_name': 'Raka Wijaya',
      'price': 350000,
      'estimated_days': 2,
      'created_at': now.subtract(const Duration(days: 8)).toIso8601String(),
    });

    await db.insert('services', {
      'title': 'Artikel SEO 1.000 kata',
      'category': ServiceCategory.writing,
      'description':
          'Penulisan artikel informatif 1.000 kata dengan struktur tajuk H2-H3, riset kata kunci, dan penyuntingan EYD.',
      'freelancer_name': 'Sinta Dewi',
      'price': 200000,
      'estimated_days': 2,
      'created_at': now.subtract(const Duration(days: 6)).toIso8601String(),
    });

    await db.insert('services', {
      'title': 'Terjemahan dokumen Inggris-Indonesia',
      'category': ServiceCategory.writing,
      'description':
          'Penerjemahan dokumen bisnis atau artikel teknis Inggris ke Indonesia hingga 1.500 kata dengan tata bahasa alami.',
      'freelancer_name': 'Bagas Saputra',
      'price': 175000,
      'estimated_days': 2,
      'created_at': now.subtract(const Duration(days: 4)).toIso8601String(),
    });

    // Contoh 1 pesanan selesai agar saldo freelancer, riwayat, dan ulasan langsung terlihat.
    final completedOrderId = await db.insert('orders', {
      'service_id': service1Id,
      'service_title': 'Desain logo dan panduan merek',
      'freelancer_name': 'Nadia Pratama',
      'buyer_name': 'Andi Kurniawan',
      'requirements':
          'Logo usaha kopi rumahan bernuansa cokelat tua dan krem, disertakan versi PNG transparan.',
      'base_price': 500000,
      'revision_count': 1,
      'revision_fee': 0,
      'platform_fee': 50000,
      'freelancer_earning': 450000,
      'status': OrderStatus.completed.dbValue,
      'delivery_note':
          'Berkas final logo beserta panduan merek format PDF dan SVG telah dikirim.',
      'delivered_at': now.subtract(const Duration(days: 5)).toIso8601String(),
      'completed_at': now.subtract(const Duration(days: 4)).toIso8601String(),
      'created_at': now.subtract(const Duration(days: 7)).toIso8601String(),
    });

    await db.insert('reviews', {
      'order_id': completedOrderId,
      'service_id': service1Id,
      'buyer_name': 'Andi Kurniawan',
      'rating': 5,
      'comment': 'Hasil desain rapi, respons cepat, dan revisi langsung sesuai arahan.',
      'created_at': now.subtract(const Duration(days: 4)).toIso8601String(),
    });
  }

  // ==================== CRUD JASA ====================

  /// Mengambil daftar jasa dengan filter opsional [category] dan kata kunci [query].
  Future<List<ServiceModel>> getServices({
    String? category,
    String? query,
    String? freelancerName,
  }) async {
    final db = await database;
    final whereClauses = <String>[];
    final whereArgs = <Object?>[];

    if (freelancerName != null && freelancerName.trim().isNotEmpty) {
      whereClauses.add('freelancer_name = ? COLLATE NOCASE');
      whereArgs.add(freelancerName.trim());
    }

    if (category != null && category.isNotEmpty && category != 'Semua') {
      whereClauses.add('category = ?');
      whereArgs.add(category);
    }

    if (query != null && query.trim().isNotEmpty) {
      whereClauses.add('(title LIKE ? OR freelancer_name LIKE ?)');
      final pattern = '%${query.trim()}%';
      whereArgs.add(pattern);
      whereArgs.add(pattern);
    }

    final rows = await db.query(
      'services',
      where: whereClauses.isEmpty ? null : whereClauses.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'created_at DESC, id DESC',
    );

    return rows.map(ServiceModel.fromMap).toList();
  }

  /// Mengambil daftar nama freelancer unik yang ada pada data jasa.
  Future<List<String>> getFreelancerNames() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT DISTINCT freelancer_name FROM services '
      'ORDER BY freelancer_name COLLATE NOCASE',
    );
    return rows.map((r) => r['freelancer_name'] as String).toList();
  }

  /// Mengambil satu jasa berdasarkan [id].
  Future<ServiceModel?> getServiceById(int id) async {
    final db = await database;
    final rows = await db.query(
      'services',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return ServiceModel.fromMap(rows.first);
  }

  /// Menambahkan jasa baru dan mengembalikan ID yang dibuat.
  Future<int> insertService(ServiceModel service) async {
    final db = await database;
    return db.insert('services', service.toMap());
  }

  /// Memperbarui data jasa yang sudah ada.
  Future<int> updateService(ServiceModel service) async {
    if (service.id == null) {
      throw ArgumentError('ID jasa tidak boleh kosong saat pembaruan.');
    }
    final db = await database;
    return db.update(
      'services',
      service.toMap(),
      where: 'id = ?',
      whereArgs: <Object?>[service.id],
    );
  }

  /// Mengecek apakah jasa sudah memiliki pesanan terkait.
  Future<bool> hasOrdersForService(int serviceId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM orders WHERE service_id = ?',
      <Object?>[serviceId],
    );
    final count = Sqflite.firstIntValue(result) ?? 0;
    return count > 0;
  }

  /// Menghapus jasa berdasarkan [id].
  /// Melempar [ServiceDeletionException] jika jasa sudah memiliki pesanan.
  Future<int> deleteService(int id) async {
    final hasOrders = await hasOrdersForService(id);
    if (hasOrders) {
      throw const ServiceDeletionException(
        'Jasa tidak dapat dihapus karena sudah memiliki riwayat pesanan.',
      );
    }
    final db = await database;
    return db.delete(
      'services',
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  // ==================== PESANAN & ESCROW ====================

  /// Mengambil seluruh pesanan terbaru terlebih dahulu.
  Future<List<OrderModel>> getOrders() async {
    final db = await database;
    final rows = await db.query(
      'orders',
      orderBy: 'created_at DESC, id DESC',
    );
    return rows.map(OrderModel.fromMap).toList();
  }

  /// Mengambil satu pesanan berdasarkan [id].
  Future<OrderModel?> getOrderById(int id) async {
    final db = await database;
    final rows = await db.query(
      'orders',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return OrderModel.fromMap(rows.first);
  }

  /// Menyimpan pesanan baru (status awal `in_progress`, dana ditahan di escrow).
  Future<int> insertOrder(OrderModel order) async {
    final db = await database;
    return db.insert('orders', order.toMap());
  }

  /// Memperbarui status, revisi, pengiriman hasil, atau pelepasan dana pesanan.
  Future<int> updateOrder(OrderModel order) async {
    if (order.id == null) {
      throw ArgumentError('ID pesanan tidak boleh kosong saat pembaruan.');
    }
    final db = await database;
    return db.update(
      'orders',
      order.toMap(),
      where: 'id = ?',
      whereArgs: <Object?>[order.id],
    );
  }

  // ==================== RATING & ULASAN ====================

  /// Mengambil semua ulasan untuk suatu jasa tertentu.
  Future<List<ReviewModel>> getReviewsByService(int serviceId) async {
    final db = await database;
    final rows = await db.query(
      'reviews',
      where: 'service_id = ?',
      whereArgs: <Object?>[serviceId],
      orderBy: 'created_at DESC, id DESC',
    );
    return rows.map(ReviewModel.fromMap).toList();
  }

  /// Mengambil seluruh ulasan yang ada, dikelompokkan berdasarkan `service_id`.
  Future<Map<int, List<int>>> getRatingsGroupedByService() async {
    final db = await database;
    final rows = await db.query(
      'reviews',
      columns: <String>['service_id', 'rating'],
    );
    final grouped = <int, List<int>>{};
    for (final row in rows) {
      final serviceId = row['service_id'] as int;
      final rating = row['rating'] as int;
      grouped.putIfAbsent(serviceId, () => <int>[]).add(rating);
    }
    return grouped;
  }

  /// Mengambil ulasan berdasarkan [orderId] jika pembeli sudah mengulas.
  Future<ReviewModel?> getReviewByOrder(int orderId) async {
    final db = await database;
    final rows = await db.query(
      'reviews',
      where: 'order_id = ?',
      whereArgs: <Object?>[orderId],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return ReviewModel.fromMap(rows.first);
  }

  /// Menyimpan rating dan ulasan baru.
  Future<int> insertReview(ReviewModel review) async {
    final db = await database;
    return db.insert('reviews', review.toMap());
  }

  // ==================== CHAT PESANAN (BONUS) ====================

  /// Mengambil daftar pesan chat pada pesanan [orderId] secara kronologis.
  Future<List<MessageModel>> getMessagesByOrder(int orderId) async {
    final db = await database;
    final rows = await db.query(
      'messages',
      where: 'order_id = ?',
      whereArgs: <Object?>[orderId],
      orderBy: 'sent_at ASC, id ASC',
    );
    return rows.map(MessageModel.fromMap).toList();
  }

  /// Menyimpan pesan chat baru pada suatu pesanan.
  Future<int> insertMessage(MessageModel message) async {
    final db = await database;
    return db.insert('messages', message.toMap());
  }

  /// Menutup koneksi database aktif.
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}

