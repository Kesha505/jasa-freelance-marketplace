import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/service_model.dart';
import '../providers/app_provider.dart';
import '../providers/service_provider.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/service_card.dart';
import '../widgets/state_view.dart';

/// Layar katalog jasa: pencarian, filter kategori, dan daftar jasa.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openForm({ServiceModel? service}) async {
    final message = await Navigator.of(context).pushNamed<String>(
      AppRoutes.serviceForm,
      arguments: service,
    );
    if (message != null && mounted) {
      _showMessage(message);
    }
  }

  Future<void> _confirmDelete(ServiceModel service) async {
    final provider = context.read<ServiceProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus jasa?'),
        content: Text(
          'Jasa "${service.title}" akan dihapus permanen dan tidak dapat '
          'dikembalikan.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.warning),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || service.id == null) {
      return;
    }

    final error = await provider.deleteService(service.id!);
    if (!mounted) {
      return;
    }
    if (error == null) {
      _showMessage('Jasa "${service.title}" berhasil dihapus.');
    } else {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Jasa tidak dapat dihapus'),
          content: Text(error),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Mengerti'),
            ),
          ],
        ),
      );
    }
  }

  void _resetFilters() {
    _searchController.clear();
    context.read<ServiceProvider>().resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    final isFreelancer = context.watch<AppProvider>().isFreelancer;

    return Scaffold(
      floatingActionButton: isFreelancer
          ? FloatingActionButton.extended(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Jasa'),
            )
          : null,
      body: Column(
        children: <Widget>[
          _buildSearchField(),
          _buildCategoryFilter(),
          Expanded(child: _buildContent(isFreelancer)),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        controller: _searchController,
        textInputAction: TextInputAction.search,
        onChanged: (value) {
          setState(() {});
          context.read<ServiceProvider>().search(value);
        },
        decoration: InputDecoration(
          hintText: 'Cari judul jasa atau nama freelancer',
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Hapus pencarian',
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                    context.read<ServiceProvider>().search('');
                  },
                ),
        ),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    final provider = context.watch<ServiceProvider>();
    final categories = <String>[
      ServiceProvider.allCategories,
      ...ServiceCategory.all,
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final selected = provider.selectedCategory == category;
          return Center(
            child: ChoiceChip(
              label: Text(category),
              selected: selected,
              showCheckmark: false,
              onSelected: (_) => provider.selectCategory(category),
              backgroundColor: AppColors.surface,
              selectedColor: AppColors.accent,
              side: BorderSide(
                color: selected ? AppColors.accent : AppColors.border,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
              ),
              labelStyle: TextStyle(
                fontFamily: AppTheme.bodyFont,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.surface : AppColors.textPrimary,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(bool isFreelancer) {
    final provider = context.watch<ServiceProvider>();

    if (provider.isLoading) {
      return Align(
        alignment: Alignment.topCenter,
        child: StateView.loading(
          title: 'Memuat katalog',
          message: 'Mengambil daftar jasa dari penyimpanan lokal.',
        ),
      );
    }

    if (provider.hasError) {
      return Align(
        alignment: Alignment.topCenter,
        child: StateView.error(
          message: provider.errorMessage ?? 'Terjadi kesalahan.',
          onRetry: provider.loadServices,
        ),
      );
    }

    if (provider.isEmpty) {
      if (provider.isFiltering) {
        return Align(
          alignment: Alignment.topCenter,
          child: StateView.empty(
            title: 'Jasa tidak ditemukan',
            message:
                'Tidak ada jasa yang cocok dengan pencarian atau kategori ini.',
            icon: Icons.search_off,
            actionLabel: 'Atur Ulang Filter',
            onAction: _resetFilters,
          ),
        );
      }
      return Align(
        alignment: Alignment.topCenter,
        child: StateView.empty(
          title: 'Katalog masih kosong',
          message: isFreelancer
              ? 'Belum ada jasa. Tambahkan jasa pertama Anda.'
              : 'Belum ada jasa yang ditawarkan freelancer.',
          icon: Icons.inventory_2_outlined,
          actionLabel: isFreelancer ? 'Tambah Jasa' : null,
          onAction: isFreelancer ? () => _openForm() : null,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadServices,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        // Ruang ekstra di bawah agar FAB tidak menutupi kartu terakhir.
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
        itemCount: provider.services.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final service = provider.services[index];
          return ServiceCard(
            service: service,
            ratingText: provider.ratingSummaryOf(service.id!),
            onTap: () => Navigator.of(context).pushNamed<void>(
              AppRoutes.serviceDetail,
              arguments: service.id,
            ),
            onEdit: isFreelancer ? () => _openForm(service: service) : null,
            onDelete: isFreelancer ? () => _confirmDelete(service) : null,
          );
        },
      ),
    );
  }
}
