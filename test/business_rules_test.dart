import 'package:jasa_freelance_app/models/order_model.dart';
import 'package:jasa_freelance_app/services/business_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BusinessRules - Pembagian Dana & Escrow', () {
    test('1. Jasa Rp500.000 disetujui -> platform Rp50.000, freelancer Rp450.000', () {
      const basePrice = 500000;

      expect(BusinessRules.hitungBiayaPlatform(basePrice), 50000);
      expect(BusinessRules.hitungPenerimaFreelancer(basePrice), 450000);
    });

    test('Nilai negatif pada perhitungan dana melempar ArgumentError', () {
      expect(() => BusinessRules.hitungBiayaPlatform(-1), throwsArgumentError);
      expect(
        () => BusinessRules.hitungPenerimaFreelancer(-100),
        throwsArgumentError,
      );
    });
  });

  group('BusinessRules - Biaya Revisi', () {
    test('2. 4 kali revisi -> biaya tambahan Rp50.000', () {
      expect(BusinessRules.hitungBiayaRevisi(4), 50000);
    });

    test('3. 0, 1, dan 2 kali revisi -> biaya tambahan Rp0', () {
      expect(BusinessRules.hitungBiayaRevisi(0), 0);
      expect(BusinessRules.hitungBiayaRevisi(1), 0);
      expect(BusinessRules.hitungBiayaRevisi(2), 0);
    });

    test('3 kali revisi -> biaya tambahan Rp25.000', () {
      expect(BusinessRules.hitungBiayaRevisi(3), 25000);
    });
  });

  group('BusinessRules - Auto Selesai 3 Hari', () {
    test('4. Hasil dikirim 1 Desember, cek 4 Desember (tepat 3 hari) -> true', () {
      final deliveredAt = DateTime(2026, 12, 1, 9, 0);
      final sekarang = DateTime(2026, 12, 4, 9, 0);

      expect(
        BusinessRules.apakahSelesaiOtomatis(
          OrderStatus.delivered,
          deliveredAt,
          sekarang,
        ),
        isTrue,
      );
    });

    test('5. Hasil dikirim 1 Desember, cek 3 Desember (< 3 hari) -> false', () {
      final deliveredAt = DateTime(2026, 12, 1, 9, 0);
      final sekarang = DateTime(2026, 12, 3, 9, 0);

      expect(
        BusinessRules.apakahSelesaiOtomatis(
          OrderStatus.delivered,
          deliveredAt,
          sekarang,
        ),
        isFalse,
      );
    });

    test('Kurang 1 detik dari 3 hari -> false', () {
      final deliveredAt = DateTime(2026, 12, 1, 9, 0, 0);
      final sekarang = DateTime(2026, 12, 4, 8, 59, 59);

      expect(
        BusinessRules.apakahSelesaiOtomatis(
          OrderStatus.delivered,
          deliveredAt,
          sekarang,
        ),
        isFalse,
      );
    });

    test('6. Status revision_requested tidak pernah selesai otomatis', () {
      final deliveredAt = DateTime(2026, 12, 1, 9, 0);
      final sekarang = DateTime(2026, 12, 10, 9, 0);

      expect(
        BusinessRules.apakahSelesaiOtomatis(
          OrderStatus.revisionRequested,
          deliveredAt,
          sekarang,
        ),
        isFalse,
      );
      expect(
        BusinessRules.apakahSelesaiOtomatis(
          OrderStatus.inProgress,
          deliveredAt,
          sekarang,
        ),
        isFalse,
      );
    });
  });

  group('BusinessRules - Rating & Format', () {
    test('7. Rating [5, 4, 4] -> rata-rata 4.3 dan terformat "4,3"', () {
      final rataRata = BusinessRules.hitungRataRataRating(<int>[5, 4, 4]);

      expect(rataRata, 4.3);
      expect(BusinessRules.formatRating(rataRata), '4,3');
    });

    test('8. Daftar rating kosong -> 0 dan format "0,0", tidak crash', () {
      final rataRata = BusinessRules.hitungRataRataRating(<int>[]);

      expect(rataRata, 0.0);
      expect(BusinessRules.formatRating(rataRata), '0,0');
    });

    test('9. Validasi rating hanya menerima 1 sampai 5 dan menolak di luar rentang', () {
      expect(BusinessRules.validasiRating(0), isFalse);
      expect(BusinessRules.validasiRating(-2), isFalse);
      expect(BusinessRules.validasiRating(6), isFalse);
      expect(BusinessRules.validasiRating(1), isTrue);
      expect(BusinessRules.validasiRating(5), isTrue);
      expect(
        () => BusinessRules.hitungRataRataRating(<int>[5, 6]),
        throwsArgumentError,
      );
    });
  });
}

