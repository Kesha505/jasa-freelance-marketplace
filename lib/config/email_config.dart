class EmailConfig {
  static const String serviceId = 'service_otjjxab';
  static const String templateId = 'template_4sq0uew';
  static const String publicKey = '90k4GLpezlKNa11Fn';

  /// Jika true, kode ditampilkan di dialog saat email gagal terkirim
  /// (berguna untuk demo tanpa internet).
  static const bool tampilkanKodeJikaGagal = true;

  static bool get terkonfigurasi =>
      publicKey.isNotEmpty && !publicKey.startsWith('ISI_');
}
