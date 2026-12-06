import 'package:flutter_test/flutter_test.dart';
import 'package:jasa_freelance_app/models/order_model.dart';
import 'package:jasa_freelance_app/services/business_rules.dart';

OrderModel _order(
  OrderStatus status, {
  int price = 500000,
  DateTime? deliveredAt,
}) {
  return OrderModel(
    serviceId: 1,
    serviceTitle: 'Jasa',
    freelancerName: 'F',
    buyerName: 'B',
    requirements: 'Kebutuhan lengkap',
    basePrice: price,
    platformFee: BusinessRules.hitungBiayaPlatform(price),
    freelancerEarning: BusinessRules.hitungPenerimaFreelancer(price),
    status: status,
    deliveredAt: deliveredAt,
    createdAt: DateTime(2026, 12, 1),
  );
}

void main() {
  group('Saldo & escrow', () {
    final orders = <OrderModel>[
      _order(OrderStatus.completed),
      _order(OrderStatus.autoCompleted, price: 200000),
      _order(OrderStatus.inProgress, price: 350000),
      _order(OrderStatus.delivered, price: 100000),
    ];

    test('saldo tersedia = 90% pesanan yang dilepas', () {
      expect(BusinessRules.hitungSaldoTersedia(orders), 450000 + 180000);
    });

    test('dana ditahan = harga pesanan yang belum dilepas', () {
      expect(BusinessRules.hitungDanaDitahan(orders), 450000);
    });

    test('total biaya platform hanya dari pesanan yang dilepas', () {
      expect(BusinessRules.hitungTotalBiayaPlatform(orders), 50000 + 20000);
    });

    test('daftar kosong menghasilkan 0', () {
      expect(BusinessRules.hitungSaldoTersedia(const <OrderModel>[]), 0);
    });
  });

  group('Revisi dan batas auto-selesai', () {
    test('biaya revisi berikutnya gratis sampai revisi ke-2', () {
      expect(BusinessRules.hitungBiayaRevisiBerikutnya(0), 0);
      expect(BusinessRules.hitungBiayaRevisiBerikutnya(1), 0);
      expect(BusinessRules.hitungBiayaRevisiBerikutnya(2), 25000);
      expect(BusinessRules.hitungBiayaRevisiBerikutnya(3), 25000);
    });

    test('pesan biaya revisi menyebut Rp25.000 mulai revisi ke-3', () {
      expect(BusinessRules.pesanBiayaRevisi(2), contains('gratis'));
      expect(BusinessRules.pesanBiayaRevisi(3), contains('Rp25.000'));
    });

    test('batas auto-selesai 3 hari setelah hasil dikirim', () {
      final kirim = DateTime(2026, 12, 1, 10);
      expect(
        BusinessRules.hitungBatasAutoSelesai(kirim),
        DateTime(2026, 12, 4, 10),
      );
    });

    test('memajukan 3 hari memicu kondisi auto-selesai', () {
      final sekarang = DateTime(2026, 12, 6, 19);
      final dimundurkan = sekarang.subtract(
        const Duration(days: BusinessRulesConfig.batasAutoSelesaiHari),
      );
      expect(
        BusinessRules.apakahSelesaiOtomatis(
          OrderStatus.delivered,
          dimundurkan,
          sekarang,
        ),
        isTrue,
      );
    });

    test('format sisa waktu', () {
      final batas = DateTime(2026, 12, 4, 10);
      expect(
        BusinessRules.formatSisaWaktu(batas, DateTime(2026, 12, 2, 7)),
        'sisa 2 hari 3 jam',
      );
      expect(
        BusinessRules.formatSisaWaktu(batas, DateTime(2026, 12, 4, 11)),
        'waktu habis',
      );
    });
  });

  group('Validasi form pesanan', () {
    test('catatan kebutuhan wajib dan minimal 10 karakter', () {
      expect(BusinessRules.validasiCatatanKebutuhan(''), isNotNull);
      expect(BusinessRules.validasiCatatanKebutuhan('pendek'), isNotNull);
      expect(
        BusinessRules.validasiCatatanKebutuhan('Logo kopi bernuansa cokelat'),
        isNull,
      );
    });

    test('catatan pengiriman, revisi, dan ulasan wajib', () {
      expect(BusinessRules.validasiCatatanPengiriman(' '), isNotNull);
      expect(BusinessRules.validasiCatatanRevisi(null), isNotNull);
      expect(BusinessRules.validasiUlasan(''), isNotNull);
      expect(BusinessRules.validasiUlasan('Bagus'), isNull);
    });

    test('pesan chat tidak boleh kosong', () {
      expect(BusinessRules.validasiPesanChat(null), isNotNull);
      expect(BusinessRules.validasiPesanChat('   '), isNotNull);
      expect(BusinessRules.validasiPesanChat('Halo, apakah sudah mulai?'), isNull);
    });
  });

  group('Identitas peran', () {
    test('namaSama mengabaikan huruf besar/kecil dan spasi tepi', () {
      expect(BusinessRules.namaSama(' Nadia Pratama ', 'nadia pratama'), isTrue);
      expect(BusinessRules.namaSama('Andi', 'Budi'), isFalse);
      expect(BusinessRules.namaSama(null, 'Andi'), isFalse);
    });

    test('validasiNamaPembeli wajib diisi', () {
      expect(BusinessRules.validasiNamaPembeli(null), isNotNull);
      expect(BusinessRules.validasiNamaPembeli('   '), isNotNull);
      expect(BusinessRules.validasiNamaPembeli('Andi Kurniawan'), isNull);
    });
  });
}
