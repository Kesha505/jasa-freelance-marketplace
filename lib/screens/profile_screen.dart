import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/avatar_initial.dart';
import '../widgets/status_pill.dart';

/// Layar Profil: menampilkan avatar inisial, nama, email, peran, dan Keluar.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.showAppBar = false});

  final bool showAppBar;

  String _formatEmail(String name) {
    final slug = name
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '.')
        .replaceAll(RegExp(r'^\.+|\.+$'), '');
    return slug.isEmpty ? 'pengguna@freelancer.id' : '$slug@freelancer.id';
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final app = context.read<AppProvider>();
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar?'),
        content: Text(
          'Anda akan keluar dari akun ${app.role?.label} (${app.userName}) '
          'dan kembali ke layar masuk.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await app.signOut();
      if (showAppBar && navigator.canPop()) {
        navigator.popUntil((route) => route.isFirst);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final name = app.userName ?? 'Pengguna';
    final roleLabel = app.role?.label ?? '-';
    final textTheme = Theme.of(context).textTheme;

    final content = ListView(
      padding: const EdgeInsets.all(20),
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Column(
            children: <Widget>[
              AvatarInitial(name: name, size: 72),
              const SizedBox(height: 14),
              Text(
                name,
                style: textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                _formatEmail(name),
                style: textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              StatusPill(
                label: roleLabel,
                tone: StatusTone.accent,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Column(
            children: <Widget>[
              _InfoRow(
                icon: Icons.person_outline,
                label: 'Nama lengkap',
                value: name,
              ),
              const Divider(height: 24),
              _InfoRow(
                icon: Icons.email_outlined,
                label: 'Email',
                value: _formatEmail(name),
              ),
              const Divider(height: 24),
              _InfoRow(
                icon: Icons.badge_outlined,
                label: 'Peran aktif',
                value: roleLabel,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _confirmSignOut(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.danger, width: 1),
            ),
            icon: const Icon(Icons.logout_outlined, size: 18),
            label: const Text('Keluar'),
          ),
        ),
      ],
    );

    if (!showAppBar) {
      return content;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: content,
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: <Widget>[
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(label, style: textTheme.bodySmall),
              const SizedBox(height: 2),
              Text(value, style: textTheme.titleSmall),
            ],
          ),
        ),
      ],
    );
  }
}
