import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Tipe kondisi tampilan yang ditangani oleh [StateView].
enum ViewStateType {
  loading,
  empty,
  error,
}

/// Tampilan terstruktur untuk kondisi memuat, data kosong, dan error.
class StateView extends StatelessWidget {
  const StateView._({
    super.key,
    required this.type,
    required this.title,
    required this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  /// Tampilan saat aplikasi sedang mengambil atau memproses data.
  factory StateView.loading({
    Key? key,
    String title = 'Memuat data',
    String message = 'Menyiapkan catatan terbaru dari penyimpanan lokal.',
  }) {
    return StateView._(
      key: key,
      type: ViewStateType.loading,
      title: title,
      message: message,
    );
  }

  /// Tampilan saat daftar data kosong atau tidak ada hasil pencarian.
  factory StateView.empty({
    Key? key,
    required String title,
    required String message,
    IconData icon = Icons.description_outlined,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return StateView._(
      key: key,
      type: ViewStateType.empty,
      title: title,
      message: message,
      icon: icon,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  /// Tampilan saat terjadi kegagalan memuat atau menyimpan data.
  factory StateView.error({
    Key? key,
    String title = 'Gagal memuat data',
    required String message,
    String actionLabel = 'Coba Lagi',
    VoidCallback? onRetry,
  }) {
    return StateView._(
      key: key,
      type: ViewStateType.error,
      title: title,
      message: message,
      icon: Icons.error_outline,
      actionLabel: onRetry != null ? actionLabel : null,
      onAction: onRetry,
    );
  }

  final ViewStateType type;
  final String title;
  final String message;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final isError = type == ViewStateType.error;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: Border.all(
            color: isError ? AppColors.warning : AppColors.border,
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (type == ViewStateType.loading) ...<Widget>[
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: 12),
            ] else if (icon != null) ...<Widget>[
              Icon(
                icon,
                size: 22,
                color: isError ? AppColors.warning : AppColors.textSecondary,
              ),
              const SizedBox(height: 10),
            ],
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
            ),
            if (actionLabel != null && onAction != null) ...<Widget>[
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

