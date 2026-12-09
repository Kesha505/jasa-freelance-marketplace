import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

class OtpConfig {
  static const int masaBerlakuMenit = 10;
  static const int maksPercobaan = 5;
  static const int jedaKirimUlangDetik = 60;
}

enum OtpHasil { valid, salah, kedaluwarsa, terlaluBanyakPercobaan }

class OtpRules {
  /// Kode 6 digit (boleh diawali nol).
  static String buatKode([Random? random]) {
    final r = random ?? Random.secure();
    return r.nextInt(1000000).toString().padLeft(6, '0');
  }

  /// Yang disimpan di database adalah hash, bukan kode aslinya.
  static String hashKode(String kode, String email) {
    final data = utf8.encode('${email.trim().toLowerCase()}:$kode');
    return sha256.convert(data).toString();
  }

  static bool kedaluwarsa(DateTime dibuat, DateTime sekarang) {
    return sekarang.difference(dibuat).inMinutes >= OtpConfig.masaBerlakuMenit;
  }

  static bool bolehKirimUlang(DateTime terakhirKirim, DateTime sekarang) {
    return sekarang.difference(terakhirKirim).inSeconds >=
        OtpConfig.jedaKirimUlangDetik;
  }

  static int sisaDetikKirimUlang(DateTime terakhirKirim, DateTime sekarang) {
    final sisa =
        OtpConfig.jedaKirimUlangDetik -
        sekarang.difference(terakhirKirim).inSeconds;
    return sisa < 0 ? 0 : sisa;
  }

  static OtpHasil verifikasi({
    required String input,
    required String email,
    required String hashTersimpan,
    required DateTime dibuat,
    required DateTime sekarang,
    required int percobaan,
  }) {
    if (percobaan >= OtpConfig.maksPercobaan) {
      return OtpHasil.terlaluBanyakPercobaan;
    }
    if (kedaluwarsa(dibuat, sekarang)) return OtpHasil.kedaluwarsa;
    if (hashKode(input.trim(), email) != hashTersimpan) return OtpHasil.salah;
    return OtpHasil.valid;
  }
}
