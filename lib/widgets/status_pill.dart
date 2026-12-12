import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Variasi warna semantik untuk [StatusPill] dan [StatusChip].
enum StatusTone {
  accent,
  success,
  warning,
  danger,
  neutral,
}

/// Label status ringkas berupa teks berwarna di atas latar lembut.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.tone = StatusTone.neutral,
  });

  final String label;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = switch (tone) {
      StatusTone.accent => (AppColors.accent, AppColors.accentSoft),
      StatusTone.success => (
          AppColors.success,
          AppColors.success.withValues(alpha: 0.12),
        ),
      StatusTone.warning => (
          AppColors.warning,
          AppColors.warning.withValues(alpha: 0.12),
        ),
      StatusTone.danger => (
          AppColors.danger,
          AppColors.danger.withValues(alpha: 0.12),
        ),
      StatusTone.neutral => (AppColors.textSecondary, AppColors.background),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: AppTheme.bodyFont,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
