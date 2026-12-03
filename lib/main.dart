import 'package:material_ui/material_ui.dart';

import 'theme/app_theme.dart';
import 'widgets/receipt_card.dart';
import 'widgets/receipt_row.dart';
import 'widgets/status_chip.dart';

void main() {
  runApp(const MarketplaceApp());
}

/// Akar aplikasi Marketplace Jasa Freelance dengan tema Kertas dan Tinta.
class MarketplaceApp extends StatelessWidget {
  const MarketplaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Marketplace Jasa Freelance',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const _DesignSystemPreviewScreen(),
    );
  }
}

/// Layar sementara untuk memverifikasi penerapan tema sebelum Tahap 3A.
class _DesignSystemPreviewScreen extends StatelessWidget {
  const _DesignSystemPreviewScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Marketplace Jasa Freelance'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          Text(
            'SISTEM DESAIN AKTIF',
            style: AppTheme.sectionLabelStyle,
          ),
          const SizedBox(height: 8),
          Text(
            'Kertas, tinta, dan rincian escrow.',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              StatusChip(label: 'Dana Ditahan', tone: StatusTone.neutral),
              StatusChip(label: 'Revisi Diminta', tone: StatusTone.warning),
              StatusChip(label: 'Selesai', tone: StatusTone.accent),
            ],
          ),
          const SizedBox(height: 16),
          ReceiptCard(
            sectionTitle: 'RINCIAN PEMBAYARAN',
            rows: <ReceiptRow>[
              ReceiptRow(
                label: 'Desain logo dan panduan merek',
                value: AppTheme.formatRupiah(500000),
              ),
              ReceiptRow(
                label: 'Biaya platform (10%)',
                value: AppTheme.formatRupiah(50000),
                valueColor: AppColors.textSecondary,
              ),
            ],
            totalRows: <ReceiptRow>[
              ReceiptRow(
                label: 'Penerimaan freelancer (90%)',
                value: AppTheme.formatRupiah(450000),
                isTotal: true,
                valueColor: AppColors.accent,
              ),
            ],
            footerNote:
                'Dana ditahan di rekening penampungan hingga hasil disetujui pembeli.',
          ),
        ],
      ),
    );
  }
}

