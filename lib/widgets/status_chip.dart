import 'package:material_ui/material_ui.dart';

import '../models/order_model.dart';
import '../theme/app_theme.dart';

/// Jenis penekanan warna titik pada [StatusChip].
enum StatusTone {
  accent,
  warning,
  neutral,
}

/// Penanda status minimalis berupa titik berwarna kecil dan teks tegas.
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
      OrderStatus.completed || OrderStatus.autoCompleted => StatusTone.accent,
      OrderStatus.revisionRequested => StatusTone.warning,
      OrderStatus.inProgress || OrderStatus.delivered => StatusTone.neutral,
    };
    return StatusChip(label: status.label, tone: tone);
  }

  final String label;
  final StatusTone tone;
  final bool outlined;

  Color get _dotColor {
    return switch (tone) {
      StatusTone.accent => AppColors.accent,
      StatusTone.warning => AppColors.warning,
      StatusTone.neutral => AppColors.textSecondary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: _dotColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: const TextStyle(
            fontFamily: AppTheme.bodyFont,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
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
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: content,
    );
  }
}

