import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../services/email_service.dart';
import '../services/otp_rules.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_header.dart';
import 'verify_code_screen.dart';

/// Layar Lupa Kata Sandi: input email untuk mengirim kode verifikasi 6 digit.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();

  bool _sending = false;
  String? _submitError;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Email wajib diisi';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  Future<void> _submit() async {
    setState(() => _submitError = null);
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final email = _emailController.text.trim().toLowerCase();
    final kode = OtpRules.buatKode();
    final navigator = Navigator.of(context);

    setState(() => _sending = true);
    final emailResult = await EmailService.kirimKode(email: email, kode: kode);
    if (!mounted) {
      return;
    }
    setState(() => _sending = false);

    navigator.pushNamed<void>(
      AppRoutes.verifyCode,
      arguments: VerifyCodeArgs(
        email: email,
        codeHash: OtpRules.hashKode(kode, email),
        createdAt: DateTime.now(),
        demoCode: emailResult.berhasil ? null : kode,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lupa Kata Sandi')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: <Widget>[
                  const AuthHeader(
                    title: 'Lupa Kata Sandi',
                    subtitle:
                        'Masukkan email Anda untuk menerima kode verifikasi '
                        '6 digit.',
                  ),
                  const SizedBox(height: 24),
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
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) =>
                              _sending ? null : _submit(),
                          decoration: const InputDecoration(labelText: 'Email'),
                          validator: _validateEmail,
                        ),
                        if (_submitError != null) ...<Widget>[
                          const SizedBox(height: 8),
                          Text(
                            _submitError!,
                            style: const TextStyle(
                              fontFamily: AppTheme.bodyFont,
                              fontSize: 12,
                              color: AppColors.danger,
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _sending ? null : _submit,
                            child: Text(
                              _sending ? 'Mengirim...' : 'Kirim Kode',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Kembali ke Masuk'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
