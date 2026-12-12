import 'package:material_ui/material_ui.dart';

import '../models/order_model.dart';
import '../services/business_rules.dart';
import '../theme/app_theme.dart';
import 'avatar_initial.dart';
import 'status_pill.dart';

/// Kartu ringkas satu pesanan pada daftar Pesanan.
class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, required this.onTap});

  final OrderModel order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final deliveredAt = order.deliveredAt;
    final showDeadline =
        order.status == OrderStatus.delivered && deliveredAt != null;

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
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  AvatarInitial(name: order.freelancerName, size: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(order.serviceTitle, style: textTheme.titleSmall),
                        const SizedBox(height: 2),
                        Text(
                          'Pesanan #${order.id} • ${order.buyerName} \u2192 ${order.freelancerName}',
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
                        BusinessRules.formatRupiah(order.basePrice),
                        textAlign: TextAlign.right,
                        style: AppTheme.moneyTextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      StatusPill.fromOrderStatus(order.status),
                    ],
                  ),
                ],
              ),
              if (showDeadline) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  'Batas selesai otomatis: '
                  '${BusinessRules.formatTanggalWaktu(BusinessRules.hitungBatasAutoSelesai(deliveredAt))}',
                  style: textTheme.bodySmall?.copyWith(color: AppColors.accent),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
