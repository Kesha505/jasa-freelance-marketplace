import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'receipt_row.dart';

/// Kartu rincian harga bergaya dokumen/struk dengan garis tipis 1px tanpa bayangan.
class ReceiptCard extends StatelessWidget {
  const ReceiptCard({
    super.key,
    required this.sectionTitle,
    required this.rows,
    this.totalRows = const <ReceiptRow>[],
    this.footerNote,
  });

  /// Judul bagian huruf kapital kecil, misalnya `RINCIAN PEMBAYARAN`.
  final String sectionTitle;
  final List<ReceiptRow> rows;
  final List<ReceiptRow> totalRows;
  final String? footerNote;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            sectionTitle.toUpperCase(),
            style: AppTheme.sectionLabelStyle,
          ),
          const SizedBox(height: 10),
          ...rows,
          if (totalRows.isNotEmpty) ...<Widget>[
            const DashedDivider(),
            ...totalRows,
          ],
          if (footerNote != null && footerNote!.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              footerNote!,
              style: const TextStyle(
                fontFamily: AppTheme.bodyFont,
                fontSize: 12,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

