import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/review_model.dart';
import '../providers/app_provider.dart';
import '../providers/service_provider.dart';
import '../services/business_rules.dart';
import '../theme/app_theme.dart';
import '../widgets/receipt_card.dart';
import '../widgets/receipt_row.dart';
import '../widgets/state_view.dart';

/// Detail satu jasa: info lengkap, ulasan, dan tombol Pesan Jasa.
class ServiceDetailScreen extends StatefulWidget {
  const ServiceDetailScreen({super.key, required this.serviceId});

  final int serviceId;

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  late Future<ServiceDetail?> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<ServiceDetail?> _load() {
    return context.read<ServiceProvider>().fetchDetail(widget.serviceId);
  }

  void _retry() {
    setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Jasa')),
      body: FutureBuilder<ServiceDetail?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return Align(
              alignment: Alignment.topCenter,
              child: StateView.loading(title: 'Memuat detail jasa'),
            );
          }
          if (snapshot.hasError) {
            return Align(
              alignment: Alignment.topCenter,
              child: StateView.error(
                message: 'Detail jasa tidak dapat dimuat.',
                onRetry: _retry,
              ),
            );
          }
          final detail = snapshot.data;
          if (detail == null) {
            return Align(
              alignment: Alignment.topCenter,
              child: StateView.empty(
                title: 'Jasa tidak ditemukan',
                message: 'Jasa ini mungkin sudah dihapus.',
                icon: Icons.search_off,
              ),
            );
          }
          return _buildDetail(context, detail);
        },
      ),
    );
  }

  Widget _buildDetail(BuildContext context, ServiceDetail detail) {
    final service = detail.service;
    final textTheme = Theme.of(context).textTheme;
    final ratings = detail.ratings;
    final isBuyer = context.watch<AppProvider>().isBuyer;

    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              Text(
                service.category.toUpperCase(),
                style: AppTheme.sectionLabelStyle,
              ),
              const SizedBox(height: 8),
              Text(service.title, style: textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text('oleh ${service.freelancerName}', style: textTheme.bodyMedium),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.star_rounded,
                    size: 18,
                    color: AppColors.accent,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    BusinessRules.ringkasRating(ratings),
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                service.description.isEmpty
                    ? 'Belum ada deskripsi.'
                    : service.description,
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),
              ReceiptCard(
                sectionTitle: 'Rincian jasa',
                rows: <ReceiptRow>[
                  ReceiptRow(
                    label: 'Harga',
                    value: BusinessRules.formatRupiah(service.price),
                  ),
                  ReceiptRow(
                    label: 'Estimasi pengerjaan',
                    value:
                        BusinessRules.formatEstimasiHari(service.estimatedDays),
                  ),
                ],
                footerNote:
                    'Dana ditahan di rekening penampungan hingga hasil disetujui pembeli.',
              ),
              const SizedBox(height: 24),
              Text(
                'ULASAN (${detail.reviews.length})',
                style: AppTheme.sectionLabelStyle,
              ),
              const SizedBox(height: 10),
              if (detail.reviews.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    'Belum ada ulasan untuk jasa ini.',
                    style: textTheme.bodySmall,
                  ),
                )
              else
                for (final review in detail.reviews) ...<Widget>[
                  _ReviewTile(review: review),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: isBuyer
                ? FilledButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Fitur pemesanan akan tersedia di tahap berikutnya.',
                            ),
                          ),
                        );
                    },
                    child: const Text('Pesan Jasa'),
                  )
                : Text(
                    'Beralih ke peran Pembeli untuk memesan jasa ini.',
                    style: textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
          ),
        ),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final ReviewModel review;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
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
            children: <Widget>[
              Expanded(
                child: Text(review.buyerName, style: textTheme.titleSmall),
              ),
              Text(
                BusinessRules.formatTanggal(review.createdAt),
                style: textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: <Widget>[
              for (var i = 1; i <= BusinessRulesConfig.ratingMaksimum; i++)
                Icon(
                  i <= review.rating
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  size: 16,
                  color: AppColors.accent,
                ),
              const SizedBox(width: 6),
              Text(
                BusinessRules.formatRating(review.rating.toDouble()),
                style: textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(review.comment, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}
