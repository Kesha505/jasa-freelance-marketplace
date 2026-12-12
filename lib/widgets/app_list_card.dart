import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Kartu daftar serbaguna: ikon/avatar di kiri, judul & subjudul di tengah,
/// serta nominal rata kanan dan label status di bawahnya.
class AppListCard extends StatelessWidget {
  const AppListCard({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailingAmount,
    this.trailingAmountColor,
    this.status,
    this.onTap,
  });

  final Widget? leading;
  final String title;
  final String? subtitle;
  final String? trailingAmount;
  final Color? trailingAmountColor;
  final Widget? status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              if (leading != null) ...<Widget>[
                leading!,
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall,
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 3),
                      Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              if (trailingAmount != null || status != null) ...<Widget>[
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    if (trailingAmount != null)
                      Text(
                        trailingAmount!,
                        textAlign: TextAlign.right,
                        style: AppTheme.moneyTextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: trailingAmountColor ?? AppColors.textPrimary,
                        ),
                      ),
                    if (trailingAmount != null && status != null)
                      const SizedBox(height: 4),
                    ?status,
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
