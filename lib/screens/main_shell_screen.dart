import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../providers/order_provider.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import 'balance_screen.dart';
import 'catalog_screen.dart';
import 'home_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';

/// Satu tab pada navigasi bawah.
class _TabSpec {
  const _TabSpec({
    required this.title,
    required this.label,
    required this.icon,
    required this.page,
    this.reloadsOrders = false,
  });

  final String title;
  final String label;
  final IconData icon;
  final Widget page;

  /// Muat ulang pesanan (termasuk cek auto-selesai) saat tab dibuka.
  final bool reloadsOrders;
}

/// Kerangka utama per peran dengan navigasi bawah bersih dan tombol Keluar.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _index = 0;

  void _selectTab(int value, List<_TabSpec> tabs) {
    setState(() => _index = value);
    if (tabs[value].reloadsOrders) {
      // Cek auto-selesai setiap kali daftar pesanan, beranda, atau saldo dibuka.
      context.read<OrderProvider>().loadOrders(showLoading: false);
    }
  }

  Future<void> _openAddService() async {
    final message = await Navigator.of(context).pushNamed<String>(
      AppRoutes.serviceForm,
    );
    if (message != null && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  List<_TabSpec> _tabsFor(UserRole role) {
    switch (role) {
      case UserRole.buyer:
        return <_TabSpec>[
          _TabSpec(
            title: 'Beranda',
            label: 'Beranda',
            icon: Icons.home_outlined,
            reloadsOrders: true,
            page: HomeScreen(
              onSeeAllOrders: () => _selectTab(2, _tabsFor(UserRole.buyer)),
              onAvatarTap: () => _selectTab(3, _tabsFor(UserRole.buyer)),
            ),
          ),
          const _TabSpec(
            title: 'Katalog Jasa',
            label: 'Katalog',
            icon: Icons.storefront_outlined,
            page: CatalogScreen(),
          ),
          const _TabSpec(
            title: 'Pesanan Saya',
            label: 'Pesanan',
            icon: Icons.receipt_long_outlined,
            reloadsOrders: true,
            page: OrdersScreen(),
          ),
          const _TabSpec(
            title: 'Profil',
            label: 'Profil',
            icon: Icons.person_outline,
            page: ProfileScreen(),
          ),
        ];
      case UserRole.freelancer:
        return <_TabSpec>[
          _TabSpec(
            title: 'Beranda',
            label: 'Beranda',
            icon: Icons.home_outlined,
            reloadsOrders: true,
            page: HomeScreen(
              onSeeAllOrders: () =>
                  _selectTab(2, _tabsFor(UserRole.freelancer)),
              onAvatarTap: () =>
                  Navigator.of(context).pushNamed<void>(AppRoutes.profile),
            ),
          ),
          const _TabSpec(
            title: 'Jasa Saya',
            label: 'Jasa Saya',
            icon: Icons.work_outline,
            page: CatalogScreen(),
          ),
          const _TabSpec(
            title: 'Pesanan Masuk',
            label: 'Pesanan',
            icon: Icons.inbox_outlined,
            reloadsOrders: true,
            page: OrdersScreen(),
          ),
          const _TabSpec(
            title: 'Saldo',
            label: 'Saldo',
            icon: Icons.account_balance_wallet_outlined,
            reloadsOrders: true,
            page: BalanceScreen(),
          ),
        ];
    }
  }

  Future<void> _confirmSignOut() async {
    final app = context.read<AppProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar?'),
        content: Text(
          'Anda akan keluar dari akun ${app.role?.label} (${app.userName}) '
          'dan kembali ke layar masuk.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Keluar'),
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
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout_outlined),
            onPressed: _confirmSignOut,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: <Widget>[for (final t in tabs) t.page],
      ),
      bottomNavigationBar: _BottomBar(
        tabs: tabs,
        currentIndex: _index,
        onTap: (value) => _selectTab(value, tabs),
        onAddPressed: role == UserRole.freelancer ? _openAddService : null,
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.tabs,
    required this.currentIndex,
    required this.onTap,
    this.onAddPressed,
  });

  final List<_TabSpec> tabs;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback? onAddPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: <Widget>[
              for (var i = 0; i < tabs.length; i++) ...<Widget>[
                if (onAddPressed != null && i == 2)
                  _CenterAddButton(onTap: onAddPressed!),
                Expanded(
                  child: _BottomBarItem(
                    label: tabs[i].label,
                    icon: tabs[i].icon,
                    selected: i == currentIndex,
                    onTap: () => onTap(i),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomBarItem extends StatelessWidget {
  const _BottomBarItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.accent : AppColors.textSecondary;

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(icon, size: 22, color: color),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTheme.bodyFont,
              fontSize: 11.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _CenterAddButton extends StatelessWidget {
  const _CenterAddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Material(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(AppTheme.radiusButton),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusButton),
          onTap: onTap,
          child: const SizedBox(
            width: 44,
            height: 44,
            child: Icon(Icons.add_outlined, color: AppColors.surface, size: 22),
          ),
        ),
      ),
    );
  }
}
