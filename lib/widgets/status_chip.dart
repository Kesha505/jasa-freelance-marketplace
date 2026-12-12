import 'package:material_ui/material_ui.dart';

import '../models/order_model.dart';
import '../theme/app_theme.dart';
import 'status_pill.dart';

export 'status_pill.dart' show StatusTone;

/// Penanda status pesanan minimalis dengan titik berwarna dan teks tegas.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    this.tone = StatusTone.neutral,
    this.outlined = true,
  });

  /// Membuat [StatusChip] otomatis dari [OrderStatus].
  factory StatusChip.fromOrderStatus(OrderStatus status) {
    final tone = switch (status) {
      OrderStatus.completed || OrderStatus.autoCompleted => StatusTone.success,
      OrderStatus.revisionRequested => StatusTone.warning,
      OrderStatus.delivered => StatusTone.accent,
      OrderStatus.inProgress => StatusTone.neutral,
    };
    return StatusChip(label: status.label, tone: tone);
  }

  final String label;
  final StatusTone tone;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = switch (tone) {
      StatusTone.accent => (AppColors.accent, AppColors.accentSoft),
      StatusTone.success => (
          AppColors.success,
          AppColors.success.withValues(alpha: 0.10),
        ),
      StatusTone.warning => (
          AppColors.warning,
          AppColors.warning.withValues(alpha: 0.10),
        ),
      StatusTone.danger => (
          AppColors.danger,
          AppColors.danger.withValues(alpha: 0.10),
        ),
      StatusTone.neutral => (AppColors.textSecondary, AppColors.background),
    };

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: TextStyle(
            fontFamily: AppTheme.bodyFont,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: fg,
          ),
        ),
      ],
    );

    if (!outlined) {
      return content;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: content,
    );
  }
}
