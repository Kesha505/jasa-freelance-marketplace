import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../services/email_service.dart';
import '../services/otp_rules.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_header.dart';
import '../widgets/otp_code_input.dart';

/// Argumen untuk layar [VerifyCodeScreen].
class VerifyCodeArgs {
  const VerifyCodeArgs({
    required this.email,
    required this.codeHash,
    required this.createdAt,
    this.demoCode,
  });

  final String email;
  final String codeHash;
  final DateTime createdAt;
  final String? demoCode;
}

/// Layar Verifikasi Kode: input 6 kotak angka dengan pesan error di bawah kolom.
class VerifyCodeScreen extends StatefulWidget {
  const VerifyCodeScreen({super.key, required this.args});

  final VerifyCodeArgs args;

  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  String _code = '';
  String? _codeError;
  late String _codeHash;
  late DateTime _createdAt;
  String? _demoCode;
  int _attempts = 0;
  bool _resending = false;

  @override
  void initState() {
    super.initState();
    _codeHash = widget.args.codeHash;
    _createdAt = widget.args.createdAt;
    _demoCode = widget.args.demoCode;
  }

  void _verify() {
    if (_code.length < 6) {
      setState(() => _codeError = 'Masukkan 6 digit kode verifikasi');
      return;
    }

    final result = OtpRules.verifikasi(
      input: _code,
      email: widget.args.email,
      hashTersimpan: _codeHash,
      dibuat: _createdAt,
      sekarang: DateTime.now(),
      percobaan: _attempts,
    );

    switch (result) {
      case OtpHasil.valid:
        setState(() => _codeError = null);
        Navigator.of(context).pushReplacementNamed(
          AppRoutes.resetPassword,
          arguments: widget.args.email,
        );
      case OtpHasil.salah:
        setState(() {
          _attempts += 1;
          _codeError = 'Kode verifikasi tidak sesuai';
        });
      case OtpHasil.kedaluwarsa:
        setState(() {
          _codeError = 'Kode sudah kedaluwarsa. Kirim ulang kode baru.';
        });
      case OtpHasil.terlaluBanyakPercobaan:
        setState(() {
          _codeError = 'Terlalu banyak percobaan. Kirim ulang kode baru.';
        });
    }
  }

  Future<void> _resend() async {
    final now = DateTime.now();
    if (!OtpRules.bolehKirimUlang(_createdAt, now)) {
      final remaining = OtpRules.sisaDetikKirimUlang(_createdAt, now);
      setState(
        () => _codeError = 'Tunggu $remaining detik sebelum meminta kode lagi.',
      );
      return;
    }

    final newCode = OtpRules.buatKode();
    setState(() {
      _resending = true;
      _codeError = null;
    });
    final res = await EmailService.kirimKode(
      email: widget.args.email,
      kode: newCode,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _resending = false;
      _codeHash = OtpRules.hashKode(newCode, widget.args.email);
      _createdAt = DateTime.now();
      _attempts = 0;
      _demoCode = res.berhasil ? null : newCode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verifikasi Kode')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: <Widget>[
                AuthHeader(
                  title: 'Verifikasi Kode',
                  subtitle:
                      'Masukkan 6 digit kode verifikasi yang dikirim ke '
                      '${widget.args.email}.',
                ),
                if (_demoCode != null) ...<Widget>[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.accentSoft,
                      borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                    ),
                    child: Text(
                      'Kode demo (email tidak terkirim): $_demoCode',
                      style: const TextStyle(
                        fontFamily: AppTheme.bodyFont,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                    border: Border.all(color: AppColors.border, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      OtpCodeInput(
                        errorText: _codeError,
                        onChanged: (value) {
                          setState(() {
                            _code = value;
                            if (_codeError != null) {
                              _codeError = null;
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _verify,
                          child: const Text('Verifikasi'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: _resending ? null : _resend,
                    child: Text(
                      _resending ? 'Mengirim ulang...' : 'Kirim ulang kode',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
