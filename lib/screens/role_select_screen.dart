import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../providers/session.dart';
import '../services/auth_rules.dart';
import '../services/business_rules.dart';
import '../theme/app_theme.dart';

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
    // Muat ulang seluruh data untuk pengguna baru sebelum layar utama tampil.
    applySession(context, _role, name);
    await app.signIn(_role, name);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isBuyer = _role == UserRole.buyer;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: <Widget>[
                  Text('FREELANCER ID', style: AppTheme.sectionLabelStyle),
                  const SizedBox(height: 8),
                  Text('Masuk ke Freelancer ID', style: textTheme.displaySmall),
                  const SizedBox(height: 6),
                  Text(
                    'Platform pemesanan jasa freelance dengan dana aman, '
                    'ditahan hingga pekerjaan disetujui.',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  _RoleOption(
                    title: 'Pembeli',
                    subtitle:
                        'Temukan jasa, pesan, setujui hasil, dan beri ulasan.',
                    icon: Icons.shopping_bag_outlined,
                    selected: isBuyer,
                    onTap: () => _selectRole(UserRole.buyer),
                  ),
                  const SizedBox(height: 10),
                  _RoleOption(
                    title: 'Freelancer',
                    subtitle:
                        'Kelola layanan, terima pesanan, kirim hasil, dan '
                        'pantau saldo.',
                    icon: Icons.work_outline,
                    selected: !isBuyer,
                    onTap: () => _selectRole(UserRole.freelancer),
                  ),
                  const SizedBox(height: 24),
                  if (isBuyer)
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Nama lengkap',
                      ),
                      validator: BusinessRules.validasiNamaPembeli,
                    )
                  else
                    ..._buildFreelancerSection(),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _submitting ? null : _submit,
                    child: Text(_submitting ? 'Memproses...' : 'Masuk'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFreelancerSection() {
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
              color: AppColors.warning,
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
    ];
  }
}

class _RoleOption extends StatelessWidget {
  const _RoleOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            border: Border.all(
              color: selected ? AppColors.accent : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                icon,
                color: selected ? AppColors.accent : AppColors.textSecondary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(subtitle, style: textTheme.bodySmall),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                size: 20,
                color: selected ? AppColors.accent : AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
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
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.accent,
      side: BorderSide(color: selected ? AppColors.accent : AppColors.border),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
      ),
      labelStyle: TextStyle(
        fontFamily: AppTheme.bodyFont,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: selected ? AppColors.surface : AppColors.textPrimary,
      ),
    );
  }
}
