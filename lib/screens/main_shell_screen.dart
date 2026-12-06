import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../providers/order_provider.dart';
import '../theme/app_theme.dart';
import 'balance_screen.dart';
import 'catalog_screen.dart';
import 'orders_screen.dart';

/// Satu tab pada navigasi bawah.
class _TabSpec {
  const _TabSpec({
    required this.title,
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.page,
    this.reloadsOrders = false,
  });

  final String title;
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final Widget page;

  /// Muat ulang pesanan (termasuk cek auto-selesai) saat tab dibuka.
  final bool reloadsOrders;
}

/// Kerangka utama per peran: AppBar identitas + tombol Ganti peran, dan
/// navigasi bawah (Pembeli: 2 tab, Freelancer: 3 tab).
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _index = 0;

  List<_TabSpec> _tabsFor(UserRole role) {
    switch (role) {
      case UserRole.buyer:
        return const <_TabSpec>[
          _TabSpec(
            title: 'Katalog Jasa',
            label: 'Katalog',
            icon: Icons.storefront_outlined,
            activeIcon: Icons.storefront,
            page: CatalogScreen(),
          ),
          _TabSpec(
            title: 'Pesanan Saya',
            label: 'Pesanan Saya',
            icon: Icons.receipt_long_outlined,
            activeIcon: Icons.receipt_long,
            page: OrdersScreen(),
            reloadsOrders: true,
          ),
        ];
      case UserRole.freelancer:
        return const <_TabSpec>[
          _TabSpec(
            title: 'Jasa Saya',
            label: 'Jasa Saya',
            icon: Icons.work_outline,
            activeIcon: Icons.work,
            page: CatalogScreen(),
          ),
          _TabSpec(
            title: 'Pesanan Masuk',
            label: 'Pesanan Masuk',
            icon: Icons.inbox_outlined,
            activeIcon: Icons.inbox,
            page: OrdersScreen(),
            reloadsOrders: true,
          ),
          _TabSpec(
            title: 'Saldo',
            label: 'Saldo',
            icon: Icons.account_balance_wallet_outlined,
            activeIcon: Icons.account_balance_wallet,
            page: BalanceScreen(),
            reloadsOrders: true,
          ),
        ];
    }
  }

  Future<void> _confirmSwitchRole() async {
    final app = context.read<AppProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ganti peran?'),
        content: Text(
          'Anda akan keluar dari peran ${app.role?.label} '
          '(${app.userName}) dan kembali ke layar "Masuk sebagai".',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Ganti Peran'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await app.signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final role = app.role;
    if (role == null) {
      return const SizedBox.shrink();
    }
    final tabs = _tabsFor(role);
    final tab = tabs[_index];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(tab.title),
            Text(
              '${role.label}: ${app.userName}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 11.5,
                  ),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Ganti peran',
            icon: const Icon(Icons.swap_horiz),
            onPressed: _confirmSwitchRole,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: <Widget>[for (final t in tabs) t.page],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (value) {
            setState(() => _index = value);
            if (tabs[value].reloadsOrders) {
              // Cek auto-selesai setiap kali daftar pesanan atau saldo dibuka.
              context.read<OrderProvider>().loadOrders(showLoading: false);
            }
          },
          items: <BottomNavigationBarItem>[
            for (final t in tabs)
              BottomNavigationBarItem(
                icon: Icon(t.icon),
                activeIcon: Icon(t.activeIcon),
                label: t.label,
              ),
          ],
        ),
      ),
    );
  }
}
