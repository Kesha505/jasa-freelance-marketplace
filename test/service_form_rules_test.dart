import 'package:flutter_test/flutter_test.dart';
import 'package:jasa_freelance_app/services/business_rules.dart';

void main() {
  group('BusinessRules - Validasi form jasa', () {
    test('judul dan nama freelancer wajib diisi', () {
      expect(BusinessRules.validasiJudul(null), isNotNull);
      expect(BusinessRules.validasiJudul('   '), isNotNull);
      expect(BusinessRules.validasiJudul('Desain logo'), isNull);
      expect(BusinessRules.validasiNamaFreelancer(''), isNotNull);
      expect(BusinessRules.validasiNamaFreelancer('Nadia'), isNull);
    });

    test('harga harus lebih dari 0', () {
      expect(BusinessRules.validasiHarga(''), isNotNull);
      expect(BusinessRules.validasiHarga('0'), isNotNull);
      expect(BusinessRules.validasiHarga('abc'), isNotNull);
      expect(BusinessRules.validasiHarga('1'), isNull);
      expect(BusinessRules.validasiHarga('500000'), isNull);
    });

    test('estimasi hari minimal 1', () {
      expect(BusinessRules.validasiEstimasiHari(''), isNotNull);
      expect(BusinessRules.validasiEstimasiHari('0'), isNotNull);
      expect(BusinessRules.validasiEstimasiHari('1'), isNull);
    });
  });

  group('BusinessRules - Format tampilan', () {
    test('formatRupiah tanpa spasi dengan titik ribuan', () {
      expect(BusinessRules.formatRupiah(500000), 'Rp500.000');
      expect(BusinessRules.formatRupiah(0), 'Rp0');
    });

    test('ringkasRating memakai koma dan menangani daftar kosong', () {
      expect(BusinessRules.ringkasRating(<int>[5, 4, 4]), '4,3 (3 ulasan)');
      expect(BusinessRules.ringkasRating(<int>[]), 'Belum ada ulasan');
    });
  });
}
