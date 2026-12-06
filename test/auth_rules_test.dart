import 'package:flutter_test/flutter_test.dart';
import 'package:jasa_freelance_app/services/auth_rules.dart';

void main() {
  group('AuthRules - generatePassword & verifikasiPassword', () {
    test('menghasilkan dan memverifikasi bagas123 untuk Bagas Saputra', () {
      expect(AuthRules.generatePassword('Bagas Saputra'), 'bagas123');
      expect(AuthRules.verifikasiPassword('Bagas Saputra', 'bagas123'), isTrue);
    });

    test('menghasilkan dan memverifikasi nadia123 untuk Nadia Pratama', () {
      expect(AuthRules.generatePassword('Nadia Pratama'), 'nadia123');
      expect(AuthRules.verifikasiPassword('Nadia Pratama', 'nadia123'), isTrue);
    });

    test('menghasilkan dan memverifikasi raka123 untuk Raka Wijaya', () {
      expect(AuthRules.generatePassword('Raka Wijaya'), 'raka123');
      expect(AuthRules.verifikasiPassword('Raka Wijaya', 'raka123'), isTrue);
    });

    test('menghasilkan dan memverifikasi sinta123 untuk Sinta Dewi', () {
      expect(AuthRules.generatePassword('Sinta Dewi'), 'sinta123');
      expect(AuthRules.verifikasiPassword('Sinta Dewi', 'sinta123'), isTrue);
    });

    test('password salah dan perbedaan huruf besar/kecil ditolak', () {
      expect(AuthRules.verifikasiPassword('Bagas Saputra', 'salah123'), isFalse);
      expect(AuthRules.verifikasiPassword('Bagas Saputra', 'Bagas123'), isFalse);
      expect(AuthRules.verifikasiPassword('Sinta Dewi', 'SINTA123'), isFalse);
    });

    test('input kosong atau nama kosong ditolak', () {
      expect(AuthRules.verifikasiPassword('Bagas Saputra', ''), isFalse);
      expect(AuthRules.verifikasiPassword('', 'bagas123'), isFalse);
      expect(AuthRules.generatePassword('   '), '');
    });

    test('mengabaikan spasi ekstra pada nama lengkap', () {
      expect(AuthRules.generatePassword('  Bagas   Saputra  '), 'bagas123');
      expect(
        AuthRules.verifikasiPassword('  Sinta Dewi  ', 'sinta123'),
        isTrue,
      );
    });
  });
}
