import 'package:material_ui/material_ui.dart';

import '../models/service_model.dart';
import '../services/business_rules.dart';
import '../theme/app_theme.dart';
import 'avatar_initial.dart';
import 'status_pill.dart';

/// Kartu ringkas satu jasa pada daftar katalog atau Jasa Saya.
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AvatarInitial(name: service.freelancerName, size: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        StatusPill(
                          label: service.category,
                          tone: StatusTone.accent,
                        ),
                        const SizedBox(height: 6),
                        Text(service.title, style: textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          service.freelancerName,
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        BusinessRules.formatRupiah(service.price),
                        textAlign: TextAlign.right,
                        style: AppTheme.moneyTextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        BusinessRules.formatEstimasiHari(service.estimatedDays),
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.star_outline_rounded,
                    size: 16,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(ratingText, style: textTheme.bodySmall),
                  ),
                ],
              ),
              if (hasActions) ...<Widget>[
                const SizedBox(height: 10),
                const Divider(),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    if (onEdit != null)
                      TextButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit_outlined, size: 17),
                        label: const Text('Ubah'),
                      ),
                    if (onDelete != null)
                      TextButton.icon(
                        onPressed: onDelete,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.danger,
                        ),
                        icon: const Icon(Icons.delete_outline, size: 17),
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
