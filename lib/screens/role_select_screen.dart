import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../providers/service_provider.dart';
import '../providers/session.dart';
import '../services/business_rules.dart';
import '../theme/app_theme.dart';
import '../widgets/state_view.dart';

/// Layar "Masuk sebagai": memilih peran Pembeli atau Freelancer beserta nama.
class RoleSelectScreen extends StatefulWidget {
  const RoleSelectScreen({super.key});

  @override
  State<RoleSelectScreen> createState() => _RoleSelectScreenState();
}

class _RoleSelectScreenState extends State<RoleSelectScreen> {
  static const String _newNameKey = '__nama_baru__';

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();

  UserRole _role = UserRole.buyer;
  List<String> _freelancerNames = const <String>[];
  String? _selectedFreelancer;
  bool _loadingNames = true;
  bool _namesError = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadNames();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadNames() async {
    setState(() {
      _loadingNames = true;
      _namesError = false;
    });
    try {
      final names = await context.read<ServiceProvider>().fetchFreelancerNames();
      if (!mounted) {
        return;
      }
      setState(() {
        _freelancerNames = names;
        _loadingNames = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _namesError = true;
        _loadingNames = false;
      });
    }
  }

  bool get _usingExistingFreelancer =>
      _role == UserRole.freelancer &&
      _selectedFreelancer != null &&
      _selectedFreelancer != _newNameKey;

  bool get _showNameField =>
      _role == UserRole.buyer ||
      _freelancerNames.isEmpty ||
      _selectedFreelancer == _newNameKey;

  Future<void> _submit() async {
    if (_role == UserRole.freelancer &&
        _freelancerNames.isNotEmpty &&
        _selectedFreelancer == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Pilih nama freelancer atau pilih "Nama baru".'),
          ),
        );
      return;
    }
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final name = _usingExistingFreelancer
        ? _selectedFreelancer!
        : _nameController.text.trim();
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
                  Text('MARKETPLACE JASA FREELANCER',
                      style: AppTheme.sectionLabelStyle),
                  const SizedBox(height: 8),
                  Text('Masuk sebagai', style: textTheme.displaySmall),
                  const SizedBox(height: 6),
                  Text(
                    'Pilih peran Anda. Tidak perlu password; nama hanya '
                    'dipakai untuk memisahkan pesanan dan jasa.',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  _RoleOption(
                    title: 'Pembeli',
                    subtitle: 'Cari jasa, pesan, setujui hasil, beri rating.',
                    icon: Icons.shopping_bag_outlined,
                    selected: isBuyer,
                    onTap: () => setState(() => _role = UserRole.buyer),
                  ),
                  const SizedBox(height: 10),
                  _RoleOption(
                    title: 'Freelancer',
                    subtitle: 'Kelola jasa, terima pesanan, kirim hasil, lihat saldo.',
                    icon: Icons.work_outline,
                    selected: !isBuyer,
                    onTap: () => setState(() => _role = UserRole.freelancer),
                  ),
                  const SizedBox(height: 24),
                  if (isBuyer)
                    _buildNameField(
                      label: 'Nama Anda',
                      hint: 'Contoh: Andi Kurniawan',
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

  Widget _buildNameField({
    required String label,
    required String hint,
    required FormFieldValidator<String> validator,
  }) {
    return TextFormField(
      controller: _nameController,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(labelText: label, hintText: hint),
      validator: validator,
    );
  }

  List<Widget> _buildFreelancerSection() {
    if (_loadingNames) {
      return <Widget>[StateView.loading(title: 'Memuat nama freelancer')];
    }
    if (_namesError) {
      return <Widget>[
        StateView.error(
          message: 'Daftar freelancer tidak dapat dimuat.',
          onRetry: _loadNames,
        ),
      ];
    }

    return <Widget>[
      if (_freelancerNames.isNotEmpty) ...<Widget>[
        Text('PILIH FREELANCER', style: AppTheme.sectionLabelStyle),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final name in _freelancerNames)
              _NameChip(
                label: name,
                selected: _selectedFreelancer == name,
                onSelected: () => setState(() => _selectedFreelancer = name),
              ),
            _NameChip(
              label: '+ Nama baru',
              selected: _selectedFreelancer == _newNameKey,
              onSelected: () =>
                  setState(() => _selectedFreelancer = _newNameKey),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
      if (_showNameField)
        _buildNameField(
          label: 'Nama freelancer baru',
          hint: 'Contoh: Dewi Lestari',
          validator: BusinessRules.validasiNamaFreelancer,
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
