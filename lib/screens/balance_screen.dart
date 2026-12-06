import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/order_model.dart';
import '../providers/order_provider.dart';
import '../services/business_rules.dart';
import '../theme/app_theme.dart';
import '../widgets/state_view.dart';

/// Tab Saldo: saldo tersedia, dana ditahan, biaya platform, dan riwayat.
class BalanceScreen extends StatelessWidget {
  const BalanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OrderProvider>();

    if (provider.isLoading) {
      return Align(
        alignment: Alignment.topCenter,
        child: StateView.loading(
          title: 'Memuat saldo',
          message: 'Menghitung saldo dari data pesanan.',
        ),
      );
    }
    if (provider.hasError) {
      return Align(
        alignment: Alignment.topCenter,
        child: StateView.error(
          title: 'Gagal memuat saldo',
          message: provider.errorMessage ?? 'Terjadi kesalahan.',
          onRetry: provider.loadOrders,
        ),
      );
    }

    final history = provider.riwayatTransaksi;

    return RefreshIndicator(
      onRefresh: () => provider.loadOrders(showLoading: false),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          _SummaryCard(
            available: provider.saldoTersedia,
            held: provider.danaDitahan,
            platformFee: provider.totalBiayaPlatform,
          ),
          const SizedBox(height: 24),
          Text('RIWAYAT TRANSAKSI', style: AppTheme.sectionLabelStyle),
          const SizedBox(height: 10),
          if (history.isEmpty)
            StateView.empty(
              title: 'Belum ada transaksi',
              message:
                  'Dana masuk ke saldo setelah pembeli menyetujui hasil atau pesanan selesai otomatis.',
              icon: Icons.account_balance_wallet_outlined,
            )
          else
            for (final order in history) ...<Widget>[
              _TransactionTile(order: order),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.available,
    required this.held,
    required this.platformFee,
  });

  final int available;
  final int held;
  final int platformFee;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('SALDO TERSEDIA', style: AppTheme.sectionLabelStyle),
          const SizedBox(height: 6),
          Text(
            BusinessRules.formatRupiah(available),
            style: const TextStyle(
              fontFamily: AppTheme.headingFont,
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 10),
          _line(context, 'Dana ditahan (escrow)', held),
          const SizedBox(height: 6),
          _line(context, 'Total biaya platform', platformFee),
        ],
      ),
    );
  }

  Widget _line(BuildContext context, String label, int value) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        Text(
          BusinessRules.formatRupiah(value),
          style: AppTheme.moneyTextStyle(),
        ),
      ],
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final when = order.completedAt ?? order.createdAt;
    final auto = order.status == OrderStatus.autoCompleted;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(order.serviceTitle, style: textTheme.titleSmall),
              ),
              const SizedBox(width: 8),
              Text(
                '+${BusinessRules.formatRupiah(order.freelancerEarning)}',
                style: AppTheme.moneyTextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${order.freelancerName} \u2022 Pesanan #${order.id} \u2022 '
            '${auto ? 'Selesai otomatis' : 'Disetujui'} '
            '${BusinessRules.formatTanggal(when)}',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 2),
          Text(
            'Harga ${BusinessRules.formatRupiah(order.basePrice)} \u2212 biaya '
            'platform ${BusinessRules.formatRupiah(order.platformFee)}',
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
