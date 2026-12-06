import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../providers/order_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/order_card.dart';
import '../widgets/state_view.dart';

/// Tab Pesanan: daftar seluruh pesanan dengan status.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OrderProvider>();

    if (provider.isLoading) {
      return Align(
        alignment: Alignment.topCenter,
        child: StateView.loading(
          title: 'Memuat pesanan',
          message: 'Mengambil daftar pesanan dari penyimpanan lokal.',
        ),
      );
    }
    if (provider.hasError) {
      return Align(
        alignment: Alignment.topCenter,
        child: StateView.error(
          message: provider.errorMessage ?? 'Terjadi kesalahan.',
          onRetry: provider.loadOrders,
        ),
      );
    }
    if (provider.isEmpty) {
      final isFreelancer = context.watch<AppProvider>().isFreelancer;
      return Align(
        alignment: Alignment.topCenter,
        child: StateView.empty(
          title: isFreelancer ? 'Belum ada pesanan masuk' : 'Belum ada pesanan',
          message: isFreelancer
              ? 'Pesanan dari pembeli untuk jasa Anda akan muncul di sini.'
              : 'Pesan jasa dari tab Katalog, lalu pesanan muncul di sini.',
          icon: Icons.receipt_long_outlined,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadOrders(showLoading: false),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: provider.orders.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final order = provider.orders[index];
          return OrderCard(
            order: order,
            onTap: () => Navigator.of(context).pushNamed<void>(
              AppRoutes.orderDetail,
              arguments: order.id,
            ),
          );
        },
      ),
    );
  }
}
