import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Baris rincian angka ala struk: label di kiri dan nominal tabular rata kanan.
class ReceiptRow extends StatelessWidget {
  const ReceiptRow({
    super.key,
    required this.label,
    required this.value,
    this.subtitle,
    this.isTotal = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final String? subtitle;
  final bool isTotal;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final resolvedValueColor =
        valueColor ?? (isTotal ? AppColors.textPrimary : AppColors.textPrimary);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: isTotal ? 6 : 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: AppTheme.bodyFont,
                    fontSize: isTotal ? 15 : 14,
                    fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontFamily: AppTheme.bodyFont,
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            textAlign: TextAlign.right,
            style: AppTheme.moneyTextStyle(
              fontSize: isTotal ? 15 : 14,
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
              color: resolvedValueColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Garis pemisah horizontal putus-putus menyerupai struk cetak.
class DashedDivider extends StatelessWidget {
  const DashedDivider({
    super.key,
    this.color = AppColors.border,
    this.dashWidth = 5,
    this.dashGap = 4,
    this.verticalPadding = 10,
  });

  final Color color;
  final double dashWidth;
  final double dashGap;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth;
          final step = dashWidth + dashGap;
          final count = (maxWidth / step).floor().clamp(1, 200);
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List<Widget>.generate(
              count,
              (_) => SizedBox(
                width: dashWidth,
                height: 1,
                child: ColoredBox(color: color),
              ),
            ),
          );
        },
      ),
    );
  }
}

