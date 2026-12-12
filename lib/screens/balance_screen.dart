import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/order_model.dart';
import '../providers/order_provider.dart';
import '../routes/app_routes.dart';
import '../services/business_rules.dart';
import '../theme/app_theme.dart';
import '../widgets/app_list_card.dart';
import '../widgets/avatar_initial.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_tile.dart';
import '../widgets/state_view.dart';
import '../widgets/status_pill.dart';
import '../widgets/summary_card.dart';

/// Tab Saldo: SummaryCard saldo tersedia, StatTile escrow/biaya, dan riwayat.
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
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          SummaryCard(
            label: 'Saldo tersedia',
            value: BusinessRules.formatRupiah(provider.saldoTersedia),
            subtitle:
                '90% dari ${history.length} pesanan yang telah disetujui atau selesai otomatis.',
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: StatTile(
                  title: 'Dana ditahan (escrow)',
                  value: BusinessRules.formatRupiah(provider.danaDitahan),
                  trend: provider.danaDitahan > 0
                      ? StatTrend.up
                      : StatTrend.neutral,
                  trendLabel: 'Menunggu selesai',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  title: 'Total biaya platform',
                  value: BusinessRules.formatRupiah(
                    provider.totalBiayaPlatform,
                  ),
                  trend: StatTrend.neutral,
                  trendLabel:
                      '${BusinessRulesConfig.biayaPlatformPersen}% per pesanan',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Riwayat transaksi'),
          const SizedBox(height: 12),
          if (history.isEmpty)
            StateView.empty(
              title: 'Belum ada transaksi',
              message:
                  'Dana masuk ke saldo setelah pembeli menyetujui hasil atau pesanan selesai otomatis.',
              icon: Icons.account_balance_wallet_outlined,
            )
          else
            for (var i = 0; i < history.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(height: 10),
              _TransactionItem(order: history[i]),
            ],
        ],
      ),
    );
  }
}

class _TransactionItem extends StatelessWidget {
  const _TransactionItem({required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final when = order.completedAt ?? order.createdAt;
    final auto = order.status == OrderStatus.autoCompleted;

    return AppListCard(
      leading: AvatarInitial(name: order.buyerName, size: 42),
      title: order.serviceTitle,
      subtitle:
          'Pesanan #${order.id} • ${order.buyerName} • ${BusinessRules.formatTanggal(when)}',
      trailingAmount: '+${BusinessRules.formatRupiah(order.freelancerEarning)}',
      trailingAmountColor: AppColors.success,
      status: StatusPill(
        label: auto ? 'Selesai otomatis' : 'Masuk',
        tone: StatusTone.success,
      ),
      onTap: () => Navigator.of(context).pushNamed<void>(
        AppRoutes.orderDetail,
        arguments: order.id,
      ),
    );
  }
}
