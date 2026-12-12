import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../providers/session.dart';
import '../routes/app_routes.dart';
import '../services/auth_rules.dart';
import '../services/business_rules.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_header.dart';

/// Layar masuk: memilih peran Pembeli atau Freelancer.
class RoleSelectScreen extends StatefulWidget {
  const RoleSelectScreen({super.key});

  @override
  State<RoleSelectScreen> createState() => _RoleSelectScreenState();
}

class _RoleSelectScreenState extends State<RoleSelectScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  UserRole _role = UserRole.buyer;
  String? _selectedFreelancer;
  bool _freelancerMissing = false;
  bool _obscurePassword = true;
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _selectRole(UserRole role) {
    if (_role == role) {
      return;
    }
    setState(() {
      _role = role;
      _freelancerMissing = false;
    });
    _formKey.currentState?.reset();
  }

  Future<void> _submit() async {
    final isFreelancer = _role == UserRole.freelancer;
    final missingName = isFreelancer && _selectedFreelancer == null;
    setState(() => _freelancerMissing = missingName);

    final formValid = _formKey.currentState!.validate();
    if (missingName || !formValid) {
      return;
    }

    final name =
        isFreelancer ? _selectedFreelancer! : _nameController.text.trim();
    final app = context.read<AppProvider>();

    setState(() => _submitting = true);
    applySession(context, _role, name);
    await app.signIn(_role, name);
  }

  @override
  Widget build(BuildContext context) {
    final isBuyer = _role == UserRole.buyer;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: <Widget>[
                  const SizedBox(height: 12),
                  const AuthHeader(
                    title: 'Masuk ke Freelancer ID',
                    subtitle:
                        'Platform pemesanan jasa freelance dengan dana aman, '
                        'ditahan hingga pekerjaan disetujui.',
                  ),
                  const SizedBox(height: 24),
                  RoleSegmentedControl(
                    selected: _role,
                    onChanged: _selectRole,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    isBuyer
                        ? 'Temukan jasa, pesan, setujui hasil, dan beri ulasan.'
                        : 'Kelola layanan, terima pesanan, kirim hasil, dan '
                            'pantau saldo.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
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
                        if (isBuyer)
                          TextFormField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) =>
                                _submitting ? null : _submit(),
                            decoration: const InputDecoration(
                              labelText: 'Nama lengkap',
                            ),
                            validator: BusinessRules.validasiNamaPembeli,
                          )
                        else
                          ..._buildFreelancerFields(),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _submitting ? null : _submit,
                            child: Text(_submitting ? 'Memproses...' : 'Masuk'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        'Belum punya akun?',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context)
                            .pushNamed<void>(AppRoutes.register),
                        child: const Text('Daftar'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFreelancerFields() {
    return <Widget>[
      Text('PILIH FREELANCER', style: AppTheme.sectionLabelStyle),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: <Widget>[
          for (final name in AuthRules.daftarFreelancer)
            _NameChip(
              label: name,
              selected: _selectedFreelancer == name,
              onSelected: () => setState(() {
                _selectedFreelancer = name;
                _freelancerMissing = false;
              }),
            ),
        ],
      ),
      if (_freelancerMissing)
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text(
            'Pilih nama freelancer',
            style: TextStyle(
              fontFamily: AppTheme.bodyFont,
              fontSize: 12,
              color: AppColors.danger,
            ),
          ),
        ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _passwordController,
        obscureText: _obscurePassword,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => _submitting ? null : _submit(),
        decoration: InputDecoration(
          labelText: 'Kata sandi',
          suffixIcon: IconButton(
            tooltip: _obscurePassword
                ? 'Tampilkan kata sandi'
                : 'Sembunyikan kata sandi',
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              size: 20,
            ),
            onPressed: () =>
                setState(() => _obscurePassword = !_obscurePassword),
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Kata sandi wajib diisi';
          }
          if (_selectedFreelancer != null &&
              !AuthRules.verifikasiPassword(_selectedFreelancer!, value)) {
            return 'Kata sandi tidak sesuai';
          }
          return null;
        },
      ),
      const SizedBox(height: 6),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: () =>
              Navigator.of(context).pushNamed<void>(AppRoutes.forgotPassword),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text('Lupa kata sandi?'),
        ),
      ),
    ];
  }
}

class _NameChip extends StatelessWidget {
  const _NameChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onSelected(),
      backgroundColor: AppColors.background,
      selectedColor: AppColors.accentSoft,
      side: BorderSide(
        color: selected ? AppColors.accent : AppColors.border,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
      ),
      labelStyle: TextStyle(
        fontFamily: AppTheme.bodyFont,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: selected ? AppColors.accent : AppColors.textPrimary,
      ),
    );
  }
}
