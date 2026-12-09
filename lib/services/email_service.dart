import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/email_config.dart';

class EmailResult {
  final bool berhasil;
  final String pesan;
  const EmailResult(this.berhasil, this.pesan);
}

class EmailService {
  static const String _url = 'https://api.emailjs.com/api/v1.0/email/send';

  static Future<EmailResult> kirimKode({
    required String email,
    required String kode,
  }) async {
    if (!EmailConfig.terkonfigurasi) {
      return const EmailResult(false, 'Konfigurasi email belum diisi.');
    }
    try {
      final res = await http
          .post(
            Uri.parse(_url),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'service_id': EmailConfig.serviceId,
              'template_id': EmailConfig.templateId,
              'user_id': EmailConfig.publicKey,
              'template_params': {'to_email': email, 'otp_code': kode},
            }),
          )
          .timeout(const Duration(seconds: 15));

      debugPrint('EmailJS status: ${res.statusCode}');
      if (res.statusCode == 200) {
        return const EmailResult(true, 'Kode verifikasi telah dikirim.');
      }
      debugPrint('EmailJS body: ${res.body}');
      return EmailResult(
        false,
        'Pengiriman email gagal (${res.statusCode}). ${res.body}',
      );
    } catch (e) {
      debugPrint('EmailJS error: $e');
      return const EmailResult(
        false,
        'Tidak dapat terhubung ke internet. Periksa koneksi Anda.',
      );
    }
  }
}
