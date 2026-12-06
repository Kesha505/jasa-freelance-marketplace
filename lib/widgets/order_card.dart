import 'package:material_ui/material_ui.dart';

import '../models/order_model.dart';
import '../services/business_rules.dart';
import '../theme/app_theme.dart';
import 'status_chip.dart';

/// Kartu ringkas satu pesanan pada tab Pesanan.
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
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'PESANAN #${order.id}',
                      style: AppTheme.sectionLabelStyle,
                    ),
                  ),
                  StatusChip.fromOrderStatus(order.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(order.serviceTitle, style: textTheme.titleMedium),
              const SizedBox(height: 2),
              Text(
                '${order.buyerName} \u2192 ${order.freelancerName}',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Text(
                    BusinessRules.formatRupiah(order.basePrice),
                    style: AppTheme.moneyTextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    BusinessRules.formatTanggal(order.createdAt),
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
              if (showDeadline) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  'Selesai otomatis ${BusinessRules.formatTanggalWaktu(BusinessRules.hitungBatasAutoSelesai(deliveredAt))}',
                  style: textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
