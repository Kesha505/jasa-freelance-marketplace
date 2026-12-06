/// Aturan autentikasi sederhana untuk peran Freelancer (Dart murni).
class AuthRules {
  AuthRules._();

  /// Daftar tetap freelancer yang sesuai dengan data awal di database.
  static const List<String> daftarFreelancer = <String>[
    'Bagas Saputra',
    'Nadia Pratama',
    'Raka Wijaya',
    'Sinta Dewi',
  ];

  /// Menghasilkan kata sandi baku: kata pertama huruf kecil + `"123"`.
  ///
  /// Spasi di awal dan akhir [namaLengkap] diabaikan.
  static String generatePassword(String namaLengkap) {
    final trimmed = namaLengkap.trim();
    if (trimmed.isEmpty) {
      return '';
    }
    final namaDepan = trimmed.split(RegExp(r'\s+')).first.toLowerCase();
    return '${namaDepan}123';
  }

  /// Memverifikasi [input] terhadap kata sandi [namaLengkap] secara case-sensitive.
  static bool verifikasiPassword(String namaLengkap, String input) {
    if (namaLengkap.trim().isEmpty || input.isEmpty) {
      return false;
    }
    return input == generatePassword(namaLengkap);
  }
}
