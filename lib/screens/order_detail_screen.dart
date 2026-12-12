import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/message_model.dart';
import '../models/order_model.dart';
import '../providers/app_provider.dart';
import '../providers/order_provider.dart';
import '../routes/app_routes.dart';
import '../services/business_rules.dart';
import '../theme/app_theme.dart';
import '../widgets/note_dialog.dart';
import '../widgets/receipt_card.dart';
import '../widgets/receipt_row.dart';
import '../widgets/state_view.dart';
import '../widgets/status_pill.dart';

/// Detail pesanan: rincian escrow, riwayat aktivitas, dan aksi sesuai peran.
class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final int orderId;

  void _message(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _run(
    BuildContext context,
    Future<String?> Function() action,
    String successMessage,
  ) async {
    final error = await action();
    if (!context.mounted) {
      return;
    }
    _message(context, error ?? successMessage);
  }

  Future<void> _deliver(BuildContext context, OrderModel order) async {
    final provider = context.read<OrderProvider>();
    final note = await showNoteDialog(
      context,
      title: order.status == OrderStatus.revisionRequested
          ? 'Kirim ulang hasil'
          : 'Kirim hasil',
      label: 'Catatan atau tautan hasil',
      hint: 'Contoh: https://drive.google.com/... atau penjelasan hasil',
      confirmLabel: 'Kirim',
      validator: BusinessRules.validasiCatatanPengiriman,
      infoMessage:
          'Pembeli punya ${BusinessRulesConfig.batasAutoSelesaiHari} hari '
          'untuk merespons. Tanpa respons, pesanan selesai otomatis.',
    );
    if (note == null || !context.mounted) {
      return;
    }
    await _run(context, () => provider.deliverWork(orderId, note),
        'Hasil terkirim. Menunggu persetujuan pembeli.');
  }

  Future<void> _requestRevision(BuildContext context, OrderModel order) async {
    final provider = context.read<OrderProvider>();
    final nomor = order.revisionCount + 1;
    final berbayar = BusinessRules.hitungBiayaRevisiBerikutnya(
          order.revisionCount,
        ) >
        0;
    final note = await showNoteDialog(
      context,
      title: 'Minta revisi ke-$nomor',
      label: 'Catatan revisi',
      hint: 'Jelaskan bagian yang perlu diperbaiki',
      confirmLabel: 'Minta Revisi',
      validator: BusinessRules.validasiCatatanRevisi,
      infoMessage: BusinessRules.pesanBiayaRevisi(nomor),
      infoIsWarning: berbayar,
    );
    if (note == null || !context.mounted) {
      return;
    }
    await _run(context, () => provider.requestRevision(orderId, note),
        'Permintaan revisi terkirim ke freelancer.');
  }

  Future<void> _approve(BuildContext context, OrderModel order) async {
    final provider = context.read<OrderProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Setujui hasil?'),
        content: Text(
          'Dana ${BusinessRules.formatRupiah(order.basePrice)} akan dilepas. '
          'Freelancer menerima '
          '${BusinessRules.formatRupiah(BusinessRules.hitungPenerimaFreelancer(order.basePrice))} '
          'setelah biaya platform.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Setujui'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    await _run(context, () => provider.approveOrder(orderId),
        'Pesanan selesai. Dana dilepas ke saldo freelancer.');
  }

  Future<void> _rate(BuildContext context) async {
    final message = await Navigator.of(context).pushNamed<String>(
      AppRoutes.ratingForm,
      arguments: orderId,
    );
    if (message != null && context.mounted) {
      _message(context, message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OrderProvider>();
    final order = provider.orderById(orderId);

    Widget body;
    if (provider.isLoading && order == null) {
      body = Align(
        alignment: Alignment.topCenter,
        child: StateView.loading(title: 'Memuat pesanan'),
      );
    } else if (provider.hasError && order == null) {
      body = Align(
        alignment: Alignment.topCenter,
        child: StateView.error(
          message: provider.errorMessage ?? 'Terjadi kesalahan.',
          onRetry: provider.loadOrders,
        ),
      );
    } else if (order == null) {
      body = Align(
        alignment: Alignment.topCenter,
        child: StateView.empty(
          title: 'Pesanan tidak ditemukan',
          message: 'Pesanan ini tidak tersedia.',
          icon: Icons.search_off,
        ),
      );
    } else {
      body = _buildDetail(context, provider, order);
    }

    return Scaffold(
      appBar: AppBar(title: Text(order == null ? 'Detail Pesanan' : 'Pesanan #${order.id}')),
      body: body,
    );
  }

  Widget _buildDetail(
    BuildContext context,
    OrderProvider provider,
    OrderModel order,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final app = context.watch<AppProvider>();
    final review = provider.reviewOf(orderId);
    final messages = provider.messagesOf(orderId);
    final persen = BusinessRulesConfig.biayaPlatformPersen;

    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: StatusPill.fromOrderStatus(order.status),
              ),
              const SizedBox(height: 12),
              Text(order.serviceTitle, style: textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                'Pembeli: ${order.buyerName}\nFreelancer: ${order.freelancerName}\n'
                'Dipesan ${BusinessRules.formatTanggalWaktu(order.createdAt)}',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              _TextBlock(title: 'Kebutuhan pembeli', body: order.requirements),
              const SizedBox(height: 16),
              ReceiptCard(
                sectionTitle: 'Rincian pembayaran',
                rows: <ReceiptRow>[
                  ReceiptRow(
                    label: 'Harga jasa',
                    value: BusinessRules.formatRupiah(order.basePrice),
                  ),
                  ReceiptRow(
                    label: 'Biaya platform ($persen%)',
                    value: BusinessRules.formatRupiah(order.platformFee),
                    valueColor: AppColors.textSecondary,
                  ),
                ],
                totalRows: <ReceiptRow>[
                  ReceiptRow(
                    label: 'Penerimaan freelancer (${100 - persen}%)',
                    value: BusinessRules.formatRupiah(order.freelancerEarning),
                    isTotal: true,
                    valueColor: AppColors.success,
                  ),
                ],
                footerNote: order.status.isReleased
                    ? 'Dana sudah dilepas ke saldo freelancer.'
                    : 'Dana ditahan di rekening penampungan hingga hasil disetujui pembeli.',
              ),
              const SizedBox(height: 12),
              ReceiptCard(
                sectionTitle: 'Revisi',
                rows: <ReceiptRow>[
                  ReceiptRow(
                    label: 'Revisi terpakai',
                    value: '${order.revisionCount} kali',
                    subtitle:
                        'Gratis sampai revisi ke-${BusinessRulesConfig.revisiGratis}',
                  ),
                  ReceiptRow(
                    label: 'Biaya revisi tambahan',
                    value: BusinessRules.formatRupiah(order.revisionFee),
                    subtitle: 'Ditagihkan terpisah dari harga jasa',
                    valueColor: order.revisionFee > 0
                        ? AppColors.warning
                        : AppColors.textPrimary,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _RevisionProgressBanner(revisionCount: order.revisionCount),
              if (order.deliveredAt != null) ...<Widget>[
                const SizedBox(height: 16),
                _buildDeliverySection(context, order),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pushNamed<void>(
                    AppRoutes.orderChat,
                    arguments: orderId,
                  ),
                  icon: const Icon(Icons.chat_bubble_outline, size: 18),
                  label: const Text('Buka Chat'),
                ),
              ),
              if (messages.isNotEmpty) ...<Widget>[
                const SizedBox(height: 20),
                Text('RIWAYAT AKTIVITAS', style: AppTheme.sectionLabelStyle),
                const SizedBox(height: 10),
                for (final m in messages) ...<Widget>[
                  _ActivityTile(message: m),
                  const SizedBox(height: 8),
                ],
              ],
              if (review != null) ...<Widget>[
                const SizedBox(height: 12),
                Text('RATING PEMBELI', style: AppTheme.sectionLabelStyle),
                const SizedBox(height: 10),
                Container(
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
                          const Icon(
                            Icons.star_rounded,
                            size: 18,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${BusinessRules.formatRating(review.rating.toDouble())} / 5',
                            style: textTheme.titleSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(review.comment, style: textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        _buildActionBar(
          context,
          order,
          // Aksi hanya untuk pihak yang benar-benar terlibat pada pesanan ini.
          asFreelancer: app.isFreelancer &&
              BusinessRules.namaSama(order.freelancerName, app.userName),
          asBuyer: app.isBuyer &&
              BusinessRules.namaSama(order.buyerName, app.userName),
          hasReview: review != null,
        ),
      ],
    );
  }

  Widget _buildDeliverySection(BuildContext context, OrderModel order) {
    final textTheme = Theme.of(context).textTheme;
    final deliveredAt = order.deliveredAt!;
    final waiting = order.status == OrderStatus.delivered;
    final batas = BusinessRules.hitungBatasAutoSelesai(deliveredAt);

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
          Text('HASIL TERAKHIR', style: AppTheme.sectionLabelStyle),
          const SizedBox(height: 6),
          Text(
            'Dikirim ${BusinessRules.formatTanggalWaktu(deliveredAt)}',
            style: textTheme.bodySmall,
          ),
          if (order.deliveryNote != null &&
              order.deliveryNote!.isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Text(order.deliveryNote!, style: textTheme.bodyMedium),
          ],
          if (waiting) ...<Widget>[
            const SizedBox(height: 10),
            const Divider(),
            const SizedBox(height: 8),
            Text(
              'Batas persetujuan: ${BusinessRules.formatTanggalWaktu(batas)} '
              '(${BusinessRules.formatSisaWaktu(batas, DateTime.now())})',
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Tanpa respons pembeli sampai batas ini, pesanan selesai '
              'otomatis dan dana dilepas ke freelancer.',
              style: textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionBar(
    BuildContext context,
    OrderModel order, {
    required bool asFreelancer,
    required bool asBuyer,
    required bool hasReview,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final actions = <Widget>[];
    String? hint;

    if (asFreelancer) {
      switch (order.status) {
        case OrderStatus.inProgress:
        case OrderStatus.revisionRequested:
          actions.add(
            FilledButton(
              onPressed: () => _deliver(context, order),
              child: Text(
                order.status == OrderStatus.revisionRequested
                    ? 'Kirim Ulang Hasil'
                    : 'Kirim Hasil',
              ),
            ),
          );
        case OrderStatus.delivered:
          hint = 'Menunggu persetujuan pembeli.';
        case OrderStatus.completed:
        case OrderStatus.autoCompleted:
          hint = 'Pesanan selesai. Dana sudah masuk ke saldo Anda.';
      }
    } else if (asBuyer) {
      switch (order.status) {
        case OrderStatus.inProgress:
          hint = 'Freelancer sedang mengerjakan pesanan Anda.';
        case OrderStatus.revisionRequested:
          hint = 'Menunggu freelancer mengirim ulang hasil revisi.';
        case OrderStatus.delivered:
          actions.add(
            FilledButton(
              onPressed: () => _approve(context, order),
              child: const Text('Setujui Hasil'),
            ),
          );
          actions.add(
            OutlinedButton(
              onPressed: () => _requestRevision(context, order),
              child: const Text('Minta Revisi'),
            ),
          );
        case OrderStatus.completed:
        case OrderStatus.autoCompleted:
          if (!hasReview) {
            actions.add(
              FilledButton(
                onPressed: () => _rate(context),
                child: const Text('Beri Rating'),
              ),
            );
          } else {
            hint = 'Terima kasih, Anda sudah memberi rating.';
          }
      }
    }

    if (kDebugMode &&
        order.status == OrderStatus.delivered &&
        order.deliveredAt != null) {
      actions.add(
        OutlinedButton.icon(
          onPressed: () => _run(
            context,
            () => context
                .read<OrderProvider>()
                .debugAdvanceDeliveredByThreeDays(orderId),
            'Waktu kirim dimajukan 3 hari. Cek auto-selesai dijalankan.',
          ),
          icon: const Icon(Icons.fast_forward_outlined, size: 18),
          label: const Text('Majukan 3 hari'),
        ),
      );
    }

    if (actions.isEmpty && hint == null) {
      return const SizedBox.shrink();
    }

    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (var i = 0; i < actions.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(height: 8),
              actions[i],
            ],
            if (hint != null) ...<Widget>[
              if (actions.isNotEmpty) const SizedBox(height: 8),
              Text(hint, style: textTheme.bodySmall, textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }
}

class _RevisionProgressBanner extends StatelessWidget {
  const _RevisionProgressBanner({required this.revisionCount});

  final int revisionCount;

  @override
  Widget build(BuildContext context) {
    const maxFree = BusinessRulesConfig.revisiGratis;
    final freeUsed = revisionCount.clamp(0, maxFree);
    final progress = freeUsed / maxFree;
    final paidCount = revisionCount > maxFree ? revisionCount - maxFree : 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Kuota revisi gratis ($freeUsed/$maxFree terpakai)',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                ),
              ),
              if (paidCount > 0)
                StatusPill(
                  label: '+$paidCount berbayar',
                  tone: StatusTone.warning,
                ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.background,
              color: paidCount > 0 ? AppColors.warning : AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _TextBlock extends StatelessWidget {
  const _TextBlock({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title.toUpperCase(), style: AppTheme.sectionLabelStyle),
        const SizedBox(height: 6),
        Text(body, style: textTheme.bodyLarge),
      ],
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.message});

  final MessageModel message;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '${message.senderName} \u2022 '
            '${BusinessRules.formatTanggalWaktu(message.sentAt)}',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 4),
          Text(message.content, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}
