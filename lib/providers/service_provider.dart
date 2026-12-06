import 'package:flutter/foundation.dart';

import '../models/review_model.dart';
import '../models/service_model.dart';
import '../services/business_rules.dart';
import '../services/database_service.dart';

/// Status pemuatan daftar jasa.
enum LoadStatus { loading, loaded, error }

/// Gabungan data jasa dan ulasannya untuk layar detail.
class ServiceDetail {
  const ServiceDetail({required this.service, required this.reviews});

  final ServiceModel service;
  final List<ReviewModel> reviews;

  List<int> get ratings => reviews.map((r) => r.rating).toList();
}

/// Mengelola daftar jasa, filter kategori, pencarian, dan CRUD jasa.
class ServiceProvider extends ChangeNotifier {
  ServiceProvider({DatabaseService? database})
      : _db = database ?? DatabaseService.instance;

  static const String allCategories = 'Semua';

  final DatabaseService _db;

  LoadStatus _status = LoadStatus.loading;
  String? _errorMessage;
  List<ServiceModel> _services = const <ServiceModel>[];
  Map<int, List<int>> _ratings = const <int, List<int>>{};
  String _selectedCategory = allCategories;
  String _query = '';
  String? _owner;

  // Mencegah hasil query lama menimpa hasil query yang lebih baru.
  int _requestToken = 0;

  LoadStatus get status => _status;
  String? get errorMessage => _errorMessage;
  List<ServiceModel> get services => _services;
  String get selectedCategory => _selectedCategory;
  String get query => _query;

  /// Nama freelancer pemilik jasa yang ditampilkan; null berarti semua jasa.
  String? get owner => _owner;

  /// Mengatur sesi: [owner] membatasi daftar pada jasa milik freelancer itu
  /// (null untuk katalog pembeli). Filter direset lalu data dimuat ulang.
  Future<void> configure({String? owner}) {
    _owner = owner;
    _selectedCategory = allCategories;
    _query = '';
    _services = const <ServiceModel>[];
    return loadServices();
  }

  /// Nama freelancer unik yang sudah ada pada data jasa.
  Future<List<String>> fetchFreelancerNames() => _db.getFreelancerNames();

  bool get isLoading => _status == LoadStatus.loading;
  bool get hasError => _status == LoadStatus.error;
  bool get isEmpty => _status == LoadStatus.loaded && _services.isEmpty;
  bool get isFiltering =>
      _selectedCategory != allCategories || _query.trim().isNotEmpty;

  /// Daftar rating mentah untuk satu jasa (kosong bila belum diulas).
  List<int> ratingsOf(int serviceId) =>
      _ratings[serviceId] ?? const <int>[];

  /// Memuat ulang daftar jasa sesuai filter dan kata kunci yang aktif.
  Future<void> loadServices() async {
    final token = ++_requestToken;
    _status = LoadStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait<Object>(<Future<Object>>[
        _db.getServices(
          category: _selectedCategory,
          query: _query,
          freelancerName: _owner,
        ),
        _db.getRatingsGroupedByService(),
      ]);
      if (token != _requestToken) {
        return;
      }
      _services = results[0] as List<ServiceModel>;
      _ratings = results[1] as Map<int, List<int>>;
      _status = LoadStatus.loaded;
    } catch (e) {
      if (token != _requestToken) {
        return;
      }
      _errorMessage = 'Daftar jasa tidak dapat dimuat. Silakan coba lagi.';
      _status = LoadStatus.error;
      debugPrint('loadServices gagal: $e');
    }
    notifyListeners();
  }

  /// Mengganti filter kategori lalu memuat ulang daftar.
  Future<void> selectCategory(String category) {
    if (category == _selectedCategory) {
      return Future<void>.value();
    }
    _selectedCategory = category;
    return loadServices();
  }

  /// Mengubah kata kunci pencarian (judul atau nama freelancer).
  Future<void> search(String query) {
    if (query == _query) {
      return Future<void>.value();
    }
    _query = query;
    return loadServices();
  }

  /// Mengembalikan kategori dan pencarian ke kondisi awal.
  Future<void> resetFilters() {
    _selectedCategory = allCategories;
    _query = '';
    return loadServices();
  }

  /// Menambah jasa baru. Mengembalikan pesan error, atau `null` bila berhasil.
  Future<String?> addService(ServiceModel service) async {
    try {
      await _db.insertService(service);
    } catch (e) {
      debugPrint('addService gagal: $e');
      return 'Jasa gagal disimpan. Silakan coba lagi.';
    }
    await loadServices();
    return null;
  }

  /// Mengubah jasa. Mengembalikan pesan error, atau `null` bila berhasil.
  Future<String?> updateService(ServiceModel service) async {
    try {
      await _db.updateService(service);
    } catch (e) {
      debugPrint('updateService gagal: $e');
      return 'Perubahan jasa gagal disimpan. Silakan coba lagi.';
    }
    await loadServices();
    return null;
  }

  /// Menghapus jasa. Mengembalikan pesan error, atau `null` bila berhasil.
  ///
  /// Jasa yang sudah memiliki pesanan ditolak dengan pesan yang jelas.
  Future<String?> deleteService(int id) async {
    try {
      await _db.deleteService(id);
    } on ServiceDeletionException catch (e) {
      return e.message;
    } catch (e) {
      debugPrint('deleteService gagal: $e');
      return 'Jasa gagal dihapus. Silakan coba lagi.';
    }
    await loadServices();
    return null;
  }

  /// Mengambil satu jasa beserta ulasannya untuk layar detail.
  ///
  /// Mengembalikan `null` bila jasa tidak ditemukan.
  Future<ServiceDetail?> fetchDetail(int serviceId) async {
    final service = await _db.getServiceById(serviceId);
    if (service == null) {
      return null;
    }
    final reviews = await _db.getReviewsByService(serviceId);
    return ServiceDetail(service: service, reviews: reviews);
  }

  /// Teks ringkasan rating satu jasa, mis. `5,0 (1 ulasan)`.
  String ratingSummaryOf(int serviceId) =>
      BusinessRules.ringkasRating(ratingsOf(serviceId));
}
