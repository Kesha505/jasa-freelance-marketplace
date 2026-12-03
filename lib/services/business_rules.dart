import 'package:intl/intl.dart';

import '../models/order_model.dart';

/// Kelas konfigurasi terpusat untuk seluruh konstanta aturan bisnis.
///
/// Nilai-nilai di sini dapat diubah dengan mudah saat demo tanpa menyentuh
/// logika perhitungan maupun UI.
class BusinessRulesConfig {
  BusinessRulesConfig._();

  /// Persentase biaya layanan platform yang dipotong dari harga jasa.
  static const int biayaPlatformPersen = 10;

  /// Batas maksimal permintaan revisi gratis per pesanan.
  static const int revisiGratis = 2;

  /// Tarif tambahan untuk setiap revisi mulai dari revisi ke-3 dan seterusnya.
  static const int biayaPerRevisi = 25000;

  /// Batas hari tanpa respons pembeli setelah hasil dikirim sebelum selesai otomatis.
  static const int batasAutoSelesaiHari = 3;

  /// Batas bawah dan atas nilai rating yang sah.
  static const int ratingMinimum = 1;
  static const int ratingMaksimum = 5;
}

/// Kelas Dart murni yang menyimpan aturan bisnis Marketplace Jasa Freelance.
///
/// Tidak bergantung pada Flutter widget sehingga dapat diuji langsung dengan unit test.
class BusinessRules {
  BusinessRules._();

  static final NumberFormat _ratingFormatter = NumberFormat('0.0', 'id_ID');

  /// Menghitung biaya platform (10%) HANYA dari [basePrice] (harga dasar jasa).
  ///
  /// Biaya tambahan revisi merupakan tagihan terpisah untuk pembeli dan
  /// sengaja tidak dimasukkan ke basis perhitungan biaya platform.
  static int hitungBiayaPlatform(int basePrice) {
    if (basePrice < 0) {
      throw ArgumentError.value(
        basePrice,
        'basePrice',
        'Harga dasar jasa tidak boleh negatif.',
      );
    }
    return (basePrice * BusinessRulesConfig.biayaPlatformPersen / 100).round();
  }

  /// Menghitung penerimaan bersih freelancer (90%) HANYA dari [basePrice].
  ///
  /// Biaya tambahan revisi ditagihkan terpisah ke pembeli dan tidak menambah
  /// basis perhitungan 90% di sini. Berlaku sama untuk persetujuan manual
  /// (`completed`) maupun selesai otomatis (`auto_completed`).
  static int hitungPenerimaFreelancer(int basePrice) {
    if (basePrice < 0) {
      throw ArgumentError.value(
        basePrice,
        'basePrice',
        'Harga dasar jasa tidak boleh negatif.',
      );
    }
    return basePrice - hitungBiayaPlatform(basePrice);
  }

  /// Menghitung total biaya tambahan revisi berdasarkan [jumlahRevisi].
  ///
  /// Revisi ke-1 sampai ke-[BusinessRulesConfig.revisiGratis] (2) gratis (Rp0).
  /// Revisi ke-3 dan seterusnya dikenakan [BusinessRulesConfig.biayaPerRevisi]
  /// (Rp25.000) per revisi.
  static int hitungBiayaRevisi(int jumlahRevisi) {
    if (jumlahRevisi < 0) {
      throw ArgumentError.value(
        jumlahRevisi,
        'jumlahRevisi',
        'Jumlah revisi tidak boleh negatif.',
      );
    }
    if (jumlahRevisi <= BusinessRulesConfig.revisiGratis) {
      return 0;
    }
    final revisiBerbayar = jumlahRevisi - BusinessRulesConfig.revisiGratis;
    return revisiBerbayar * BusinessRulesConfig.biayaPerRevisi;
  }

  /// Menentukan apakah pesanan berhak selesai otomatis (`auto_completed`).
  ///
  /// Mengembalikan `true` HANYA jika [status] bernilai [OrderStatus.delivered],
  /// [deliveredAt] tidak null, dan selisih waktu dari [deliveredAt] ke
  /// [sekarang] mencapai minimal [BusinessRulesConfig.batasAutoSelesaiHari] (3 hari).
  /// Status `revision_requested` dan status lainnya selalu mengembalikan `false`.
  static bool apakahSelesaiOtomatis(
    OrderStatus status,
    DateTime? deliveredAt,
    DateTime sekarang,
  ) {
    if (status != OrderStatus.delivered || deliveredAt == null) {
      return false;
    }
    final selisih = sekarang.difference(deliveredAt);
    return selisih >=
        const Duration(days: BusinessRulesConfig.batasAutoSelesaiHari);
  }

  /// Mengecek apakah nilai rating berada dalam rentang 1 sampai 5.
  static bool validasiRating(int nilai) {
    return nilai >= BusinessRulesConfig.ratingMinimum &&
        nilai <= BusinessRulesConfig.ratingMaksimum;
  }

  /// Menghitung rata-rata rating dibulatkan 1 angka di belakang koma.
  ///
  /// Mengembalikan `0.0` jika [daftarRating] kosong.
  /// Melempar [ArgumentError] jika ada elemen rating di luar rentang 1â€“5.
  static double hitungRataRataRating(List<int> daftarRating) {
    if (daftarRating.isEmpty) {
      return 0.0;
    }
    var total = 0;
    for (final rating in daftarRating) {
      if (!validasiRating(rating)) {
        throw ArgumentError.value(
          rating,
          'daftarRating',
          'Setiap rating harus bernilai antara '
              '${BusinessRulesConfig.ratingMinimum} dan '
              '${BusinessRulesConfig.ratingMaksimum}.',
        );
      }
      total += rating;
    }
    final rataRata = total / daftarRating.length;
    return (rataRata * 10).round() / 10.0;
  }

  /// Memformat nilai rating menjadi string 1 angka desimal dengan koma (mis. `4,3`).
  static String formatRating(double nilai) {
    final dibulatkan = (nilai * 10).round() / 10.0;
    return _ratingFormatter.format(dibulatkan);
  }
}

