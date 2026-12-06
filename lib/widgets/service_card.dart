import 'package:material_ui/material_ui.dart';

import '../models/service_model.dart';
import '../services/business_rules.dart';
import '../theme/app_theme.dart';

/// Kartu ringkas satu jasa pada daftar katalog.
///
/// Tombol ubah dan hapus hanya tampil bila [onEdit] dan [onDelete] diberikan.
class ServiceCard extends StatelessWidget {
  const ServiceCard({
    super.key,
    required this.service,
    required this.ratingText,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final ServiceModel service;
  final String ratingText;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasActions = onEdit != null || onDelete != null;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                service.category.toUpperCase(),
                style: AppTheme.sectionLabelStyle,
              ),
              const SizedBox(height: 6),
              Text(service.title, style: textTheme.titleMedium),
              const SizedBox(height: 2),
              Text('oleh ${service.freelancerName}', style: textTheme.bodySmall),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Text(
                    BusinessRules.formatRupiah(service.price),
                    style: AppTheme.moneyTextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.schedule,
                    size: 15,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    BusinessRules.formatEstimasiHari(service.estimatedDays),
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.star_rounded,
                    size: 16,
                    color: AppColors.accent,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(ratingText, style: textTheme.bodySmall),
                  ),
                ],
              ),
              if (hasActions) ...<Widget>[
                const SizedBox(height: 8),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    if (onEdit != null)
                      TextButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Ubah'),
                      ),
                    if (onDelete != null)
                      TextButton.icon(
                        onPressed: onDelete,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.warning,
                        ),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Hapus'),
                      ),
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
