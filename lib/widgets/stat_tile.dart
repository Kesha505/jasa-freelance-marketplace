import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Arah perubahan indikator pada [StatTile].
enum StatTrend { up, down, neutral }

/// Kartu statistik ringkas berisi judul, angka utama, dan indikator naik/turun.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.title,
    required this.value,
    this.trend = StatTrend.neutral,
    this.trendLabel,
  });

  final String title;
  final String value;
  final StatTrend trend;
  final String? trendLabel;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (trend) {
      StatTrend.up => (Icons.trending_up_outlined, AppColors.success),
      StatTrend.down => (Icons.trending_down_outlined, AppColors.danger),
      StatTrend.neutral => (Icons.remove_outlined, AppColors.textSecondary),
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: AppTheme.bodyFont,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTheme.moneyTextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (trendLabel != null && trendLabel!.isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, size: 15, color: color),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    trendLabel!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTheme.bodyFont,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
