import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/order_model.dart';
import '../providers/app_provider.dart';
import '../providers/order_provider.dart';
import '../providers/service_provider.dart';
import '../routes/app_routes.dart';
import '../services/business_rules.dart';
import '../widgets/app_list_card.dart';
import '../widgets/avatar_initial.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_tile.dart';
import '../widgets/state_view.dart';
import '../widgets/status_pill.dart';
import '../widgets/summary_card.dart';

/// Tab Beranda: ringkasan saldo/escrow, statistik, dan pesanan terbaru per peran.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onSeeAllOrders,
    this.onAvatarTap,
  });

  final VoidCallback onSeeAllOrders;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final orders = context.watch<OrderProvider>();
    final services = context.watch<ServiceProvider>();
    final isFreelancer = app.isFreelancer;
    final userName = app.userName ?? 'Pengguna';

    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait<void>(<Future<void>>[
          orders.loadOrders(showLoading: false),
          services.loadServices(),
        ]);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          _GreetingRow(
            userName: userName,
            roleLabel: app.role?.label ?? '',
            onAvatarTap: onAvatarTap,
          ),
          const SizedBox(height: 20),
          _buildSummaryCard(isFreelancer, orders),
          const SizedBox(height: 12),
          _buildStatsRow(isFreelancer, orders, services),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Pesanan terbaru',
            actionLabel: orders.orders.isEmpty ? null : 'Lihat semua',
            onAction: orders.orders.isEmpty ? null : onSeeAllOrders,
          ),
          const SizedBox(height: 12),
          _buildRecentOrders(context, orders, isFreelancer),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(bool isFreelancer, OrderProvider orders) {
    if (isFreelancer) {
      return SummaryCard(
        label: 'Saldo tersedia',
        value: BusinessRules.formatRupiah(orders.saldoTersedia),
        subtitle:
            'Dana ditahan: ${BusinessRules.formatRupiah(orders.danaDitahan)}',
      );
    }
    return SummaryCard(
      label: 'Total dana ditahan',
      value: BusinessRules.formatRupiah(orders.danaDitahan),
      subtitle: 'Aman di rekening penampungan hingga hasil disetujui.',
    );
  }

  Widget _buildStatsRow(
    bool isFreelancer,
    OrderProvider orders,
    ServiceProvider services,
  ) {
    final activeCount =
        orders.orders.where((o) => !o.status.isReleased).length;
    final doneCount = orders.orders.where((o) => o.status.isReleased).length;

    if (isFreelancer) {
      return Row(
        children: <Widget>[
          Expanded(
            child: StatTile(
              title: 'Pesanan aktif',
              value: '$activeCount',
              trend: activeCount > 0 ? StatTrend.up : StatTrend.neutral,
              trendLabel: activeCount > 0 ? 'Perlu diproses' : 'Tidak ada',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: StatTile(
              title: 'Jasa aktif',
              value: '${services.services.length}',
              trend: StatTrend.neutral,
              trendLabel: 'Layanan tayang',
            ),
          ),
        ],
      );
    }

    return Row(
      children: <Widget>[
        Expanded(
          child: StatTile(
            title: 'Pesanan berjalan',
            value: '$activeCount',
            trend: activeCount > 0 ? StatTrend.up : StatTrend.neutral,
            trendLabel: activeCount > 0 ? 'Dalam proses' : 'Belum ada',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatTile(
            title: 'Pesanan selesai',
            value: '$doneCount',
            trend: doneCount > 0 ? StatTrend.up : StatTrend.neutral,
            trendLabel: doneCount > 0 ? 'Disetujui' : 'Belum ada',
          ),
        ),
      ],
    );
  }

  Widget _buildRecentOrders(
    BuildContext context,
    OrderProvider orders,
    bool isFreelancer,
  ) {
    if (orders.isLoading) {
      return StateView.loading(
        title: 'Memuat pesanan terbaru',
        message: 'Mengambil riwayat pesanan dari penyimpanan lokal.',
      );
    }
    if (orders.hasError) {
      return StateView.error(
        message: orders.errorMessage ?? 'Pesanan tidak dapat dimuat.',
        onRetry: orders.loadOrders,
      );
    }
    if (orders.isEmpty) {
      return StateView.empty(
        title: isFreelancer ? 'Belum ada pesanan masuk' : 'Belum ada pesanan',
        message: isFreelancer
            ? 'Pesanan dari pembeli untuk jasa Anda akan tampil di sini.'
            : 'Jelajahi tab Katalog untuk memesan jasa pertama Anda.',
        icon: Icons.receipt_long_outlined,
      );
    }

    final recent = orders.orders.take(3).toList();
    return Column(
      children: <Widget>[
        for (var i = 0; i < recent.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: 10),
          _RecentOrderItem(
            order: recent[i],
            isFreelancer: isFreelancer,
          ),
        ],
      ],
    );
  }
}

class _GreetingRow extends StatelessWidget {
  const _GreetingRow({
    required this.userName,
    required this.roleLabel,
    this.onAvatarTap,
  });

  final String userName;
  final String roleLabel;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Selamat datang, $userName',
                style: textTheme.headlineSmall,
              ),
              const SizedBox(height: 2),
              Text(
                'Masuk sebagai $roleLabel',
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: onAvatarTap,
          child: AvatarInitial(name: userName, size: 44),
        ),
      ],
    );
  }
}

class _RecentOrderItem extends StatelessWidget {
  const _RecentOrderItem({
    required this.order,
    required this.isFreelancer,
  });

  final OrderModel order;
  final bool isFreelancer;

  @override
  Widget build(BuildContext context) {
    final counterpart =
        isFreelancer ? order.buyerName : order.freelancerName;

    return AppListCard(
      leading: AvatarInitial(name: counterpart, size: 42),
      title: order.serviceTitle,
      subtitle: 'Pesanan #${order.id} • $counterpart',
      trailingAmount: BusinessRules.formatRupiah(order.basePrice),
      status: StatusPill.fromOrderStatus(order.status),
      onTap: () => Navigator.of(context).pushNamed<void>(
        AppRoutes.orderDetail,
        arguments: order.id,
      ),
    );
  }
}
