import 'package:sqflite/sqflite.dart';

import '../config/email_config.dart';
import 'email_service.dart';
import 'otp_rules.dart';

class KirimKodeHasil {
  final bool berhasil;
  final String pesan;

  /// Terisi hanya jika email gagal terkirim dan mode demo aktif.
  final String? kodeDemo;
  const KirimKodeHasil(this.berhasil, this.pesan, {this.kodeDemo});
}

class PasswordResetService {
  final Database db;
  PasswordResetService(this.db);

  static const String _pesanNetral =
      'Jika email terdaftar, kode verifikasi telah dikirim.';

  Future<KirimKodeHasil> kirimKode(
    String emailInput, {
    DateTime? sekarang,
  }) async {
    final now = sekarang ?? DateTime.now();
    final email = emailInput.trim().toLowerCase();

    final user = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    if (user.isEmpty) {
      // Pesan netral agar tidak membocorkan email yang terdaftar.
      return const KirimKodeHasil(true, _pesanNetral);
    }

    final lama = await db.query(
      'password_resets',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    if (lama.isNotEmpty) {
      final terakhir = DateTime.parse(lama.first['last_sent_at'] as String);
      if (!OtpRules.bolehKirimUlang(terakhir, now)) {
        final sisa = OtpRules.sisaDetikKirimUlang(terakhir, now);
        return KirimKodeHasil(
          false,
          'Tunggu $sisa detik sebelum meminta kode lagi.',
        );
      }
    }

    final kode = OtpRules.buatKode();
    await db.delete('password_resets', where: 'email = ?', whereArgs: [email]);
    await db.insert('password_resets', {
      'email': email,
      'code_hash': OtpRules.hashKode(kode, email),
      'expires_at': now
          .add(const Duration(minutes: OtpConfig.masaBerlakuMenit))
          .toIso8601String(),
      'attempts': 0,
      'last_sent_at': now.toIso8601String(),
    });

    final hasil = await EmailService.kirimKode(email: email, kode: kode);
    if (hasil.berhasil) return const KirimKodeHasil(true, _pesanNetral);

    if (EmailConfig.tampilkanKodeJikaGagal) {
      return KirimKodeHasil(
        true,
        'Mode demo: email tidak terkirim.',
        kodeDemo: kode,
      );
    }
    return KirimKodeHasil(false, hasil.pesan);
  }

  Future<OtpHasil> verifikasiKode(
    String emailInput,
    String kodeInput, {
    DateTime? sekarang,
  }) async {
    final now = sekarang ?? DateTime.now();
    final email = emailInput.trim().toLowerCase();

    final baris = await db.query(
      'password_resets',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    if (baris.isEmpty) return OtpHasil.salah;

    final data = baris.first;
    final dibuat = DateTime.parse(data['last_sent_at'] as String);
    final percobaan = data['attempts'] as int;

    final hasil = OtpRules.verifikasi(
      input: kodeInput,
      email: email,
      hashTersimpan: data['code_hash'] as String,
      dibuat: dibuat,
      sekarang: now,
      percobaan: percobaan,
    );

    if (hasil == OtpHasil.salah) {
      await db.update(
        'password_resets',
        {'attempts': percobaan + 1},
        where: 'email = ?',
        whereArgs: [email],
      );
    }
    return hasil;
  }

  /// Panggil setelah kata sandi baru berhasil disimpan.
  Future<void> hapus(String emailInput) async {
    await db.delete(
      'password_resets',
      where: 'email = ?',
      whereArgs: [emailInput.trim().toLowerCase()],
    );
  }
}
