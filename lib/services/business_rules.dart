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

  // ==================== FORMAT TAMPILAN ====================

  static final NumberFormat _rupiahFormatter = NumberFormat('#,##0', 'id_ID');

  /// Memformat bilangan bulat menjadi Rupiah tanpa spasi, mis. `Rp500.000`.
  static String formatRupiah(int jumlah) {
    final awalan = jumlah < 0 ? '-Rp' : 'Rp';
    return '$awalan${_rupiahFormatter.format(jumlah.abs())}';
  }

  /// Memformat estimasi pengerjaan, mis. `3 hari`.
  static String formatEstimasiHari(int hari) => '$hari hari';

  /// Memformat tanggal Indonesia singkat, mis. `6 Des 2026`.
  ///
  /// Membutuhkan `initializeDateFormatting('id_ID')` dipanggil saat startup.
  static String formatTanggal(DateTime tanggal) {
    return DateFormat('d MMM yyyy', 'id_ID').format(tanggal);
  }

  /// Ringkasan rating untuk kartu jasa, mis. `4,3 (3 ulasan)`.
  static String ringkasRating(List<int> daftarRating) {
    if (daftarRating.isEmpty) {
      return 'Belum ada ulasan';
    }
    final rataRata = hitungRataRataRating(daftarRating);
    return '${formatRating(rataRata)} (${daftarRating.length} ulasan)';
  }

  // ==================== VALIDASI FORM JASA ====================

  /// Mengembalikan pesan error bila [nilai] kosong, atau `null` bila valid.
  static String? validasiJudul(String? nilai) {
    if (nilai == null || nilai.trim().isEmpty) {
      return 'Judul jasa wajib diisi.';
    }
    return null;
  }

  /// Harga wajib berupa bilangan bulat lebih dari 0.
  static String? validasiHarga(String? nilai) {
    final teks = nilai?.trim() ?? '';
    if (teks.isEmpty) {
      return 'Harga wajib diisi.';
    }
    final angka = int.tryParse(teks);
    if (angka == null) {
      return 'Harga harus berupa angka bulat.';
    }
    if (angka <= 0) {
      return 'Harga harus lebih dari Rp0.';
    }
    return null;
  }

  /// Estimasi pengerjaan wajib berupa bilangan bulat minimal 1 hari.
  static String? validasiEstimasiHari(String? nilai) {
    final teks = nilai?.trim() ?? '';
    if (teks.isEmpty) {
      return 'Estimasi hari wajib diisi.';
    }
    final angka = int.tryParse(teks);
    if (angka == null) {
      return 'Estimasi hari harus berupa angka bulat.';
    }
    if (angka < 1) {
      return 'Estimasi minimal 1 hari.';
    }
    return null;
  }

  /// Nama freelancer wajib diisi.
  static String? validasiNamaFreelancer(String? nilai) {
    if (nilai == null || nilai.trim().isEmpty) {
      return 'Nama freelancer wajib diisi.';
    }
    return null;
  }

  // ==================== IDENTITAS PERAN ====================

  /// Membandingkan dua nama tanpa memedulikan huruf besar/kecil dan spasi tepi.
  static bool namaSama(String? a, String? b) {
    if (a == null || b == null) {
      return false;
    }
    return a.trim().toLowerCase() == b.trim().toLowerCase();
  }

  /// Nama pembeli wajib diisi pada layar "Masuk sebagai".
  static String? validasiNamaPembeli(String? nilai) {
    if (nilai == null || nilai.trim().isEmpty) {
      return 'Nama pembeli wajib diisi.';
    }
    return null;
  }

  // ==================== VALIDASI FORM PESANAN ====================

  /// Panjang minimal catatan kebutuhan pembeli.
  static const int panjangMinimumKebutuhan = 10;

  /// Catatan kebutuhan pesanan wajib diisi dan cukup jelas.
  static String? validasiCatatanKebutuhan(String? nilai) {
    final teks = nilai?.trim() ?? '';
    if (teks.isEmpty) {
      return 'Catatan kebutuhan wajib diisi.';
    }
    if (teks.length < panjangMinimumKebutuhan) {
      return 'Jelaskan kebutuhan minimal $panjangMinimumKebutuhan karakter.';
    }
    return null;
  }

  /// Catatan atau tautan hasil wajib diisi saat freelancer mengirim hasil.
  static String? validasiCatatanPengiriman(String? nilai) {
    if (nilai == null || nilai.trim().isEmpty) {
      return 'Catatan atau tautan hasil wajib diisi.';
    }
    return null;
  }

  /// Catatan revisi wajib diisi saat pembeli meminta revisi.
  static String? validasiCatatanRevisi(String? nilai) {
    if (nilai == null || nilai.trim().isEmpty) {
      return 'Catatan revisi wajib diisi.';
    }
    return null;
  }

  /// Ulasan wajib diisi pada form rating.
  static String? validasiUlasan(String? nilai) {
    if (nilai == null || nilai.trim().isEmpty) {
      return 'Ulasan wajib diisi.';
    }
    return null;
  }

  /// Pesan chat tidak boleh kosong.
  static String? validasiPesanChat(String? nilai) {
    if (nilai == null || nilai.trim().isEmpty) {
      return 'Pesan tidak boleh kosong.';
    }
    return null;
  }

  // ==================== SALDO & ESCROW ====================

  /// Saldo tersedia freelancer: jumlah penerimaan 90% dari pesanan yang
  /// dananya sudah dilepas (selesai atau selesai otomatis).
  static int hitungSaldoTersedia(Iterable<OrderModel> pesanan) {
    var total = 0;
    for (final p in pesanan) {
      if (p.status.isReleased) {
        total += p.freelancerEarning;
      }
    }
    return total;
  }

  /// Dana ditahan (escrow): harga dasar pesanan yang belum dilepas.
  static int hitungDanaDitahan(Iterable<OrderModel> pesanan) {
    var total = 0;
    for (final p in pesanan) {
      if (!p.status.isReleased) {
        total += p.basePrice;
      }
    }
    return total;
  }

  /// Total biaya platform dari pesanan yang dananya sudah dilepas.
  static int hitungTotalBiayaPlatform(Iterable<OrderModel> pesanan) {
    var total = 0;
    for (final p in pesanan) {
      if (p.status.isReleased) {
        total += p.platformFee;
      }
    }
    return total;
  }

  // ==================== REVISI & AUTO-SELESAI ====================

  /// Biaya tambahan yang timbul bila pembeli meminta revisi berikutnya.
  static int hitungBiayaRevisiBerikutnya(int jumlahRevisiSaatIni) {
    return hitungBiayaRevisi(jumlahRevisiSaatIni + 1) -
        hitungBiayaRevisi(jumlahRevisiSaatIni);
  }

  /// Pesan peringatan/info biaya untuk revisi ke-[nomorRevisi].
  static String pesanBiayaRevisi(int nomorRevisi) {
    final biaya = hitungBiayaRevisi(nomorRevisi) -
        hitungBiayaRevisi(nomorRevisi - 1);
    if (biaya > 0) {
      return 'Revisi ke-$nomorRevisi dikenakan biaya tambahan '
          '${formatRupiah(biaya)}, ditagihkan terpisah dari harga jasa.';
    }
    return 'Revisi ke-$nomorRevisi gratis '
        '(gratis sampai revisi ke-${BusinessRulesConfig.revisiGratis}; '
        'mulai revisi ke-${BusinessRulesConfig.revisiGratis + 1} dikenakan '
        '${formatRupiah(BusinessRulesConfig.biayaPerRevisi)}).';
  }

  /// Batas waktu pembeli merespons sebelum pesanan selesai otomatis.
  static DateTime hitungBatasAutoSelesai(DateTime deliveredAt) {
    return deliveredAt.add(
      const Duration(days: BusinessRulesConfig.batasAutoSelesaiHari),
    );
  }

  /// Teks sisa waktu menuju [batas], mis. `sisa 2 hari 3 jam`.
  static String formatSisaWaktu(DateTime batas, DateTime sekarang) {
    final sisa = batas.difference(sekarang);
    if (sisa.inMinutes <= 0) {
      return 'waktu habis';
    }
    final hari = sisa.inDays;
    final jam = sisa.inHours % 24;
    final menit = sisa.inMinutes % 60;
    if (hari > 0) {
      return 'sisa $hari hari $jam jam';
    }
    if (jam > 0) {
      return 'sisa $jam jam $menit menit';
    }
    return 'sisa $menit menit';
  }

  /// Memformat tanggal dan jam, mis. `6 Des 2026, 19.25`.
  static String formatTanggalWaktu(DateTime waktu) {
    return DateFormat('d MMM yyyy, HH.mm', 'id_ID').format(waktu);
  }
}

