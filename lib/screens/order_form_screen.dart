import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/service_model.dart';
import '../providers/app_provider.dart';
import '../providers/order_provider.dart';
import '../routes/app_routes.dart';
import '../services/business_rules.dart';
import '../theme/app_theme.dart';
import '../widgets/receipt_card.dart';
import '../widgets/receipt_row.dart';

/// Form pesanan: ringkasan jasa dan catatan kebutuhan wajib.
class OrderFormScreen extends StatefulWidget {
  const OrderFormScreen({super.key, required this.service});

  final ServiceModel service;

  @override
  State<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends State<OrderFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _requirementsController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _requirementsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final provider = context.read<OrderProvider>();
    final buyerName = context.read<AppProvider>().userName ?? '';
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _saving = true);
    final result = await provider.createOrder(
      widget.service,
      buyerName,
      _requirementsController.text,
    );
    if (!mounted) {
      return;
    }
    setState(() => _saving = false);

    final order = result.order;
    if (order == null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(result.error ?? 'Pesanan gagal dibuat.')),
        );
      return;
    }
    navigator.pushReplacementNamed(AppRoutes.orderDetail, arguments: order.id);
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Pesan Jasa')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              Text(
                service.category.toUpperCase(),
                style: AppTheme.sectionLabelStyle,
              ),
              const SizedBox(height: 6),
              Text(service.title, style: textTheme.titleLarge),
              const SizedBox(height: 2),
              Text('oleh ${service.freelancerName}', style: textTheme.bodySmall),
              const SizedBox(height: 16),
              ReceiptCard(
                sectionTitle: 'Ringkasan pesanan',
                rows: <ReceiptRow>[
                  ReceiptRow(
                    label: 'Harga jasa',
                    value: BusinessRules.formatRupiah(service.price),
                  ),
                  ReceiptRow(
                    label: 'Estimasi pengerjaan',
                    value:
                        BusinessRules.formatEstimasiHari(service.estimatedDays),
                  ),
                ],
                footerNote:
                    'Dana langsung ditahan di rekening penampungan dan baru '
                    'dilepas ke freelancer setelah Anda menyetujui hasil.',
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    TextFormField(
                      controller: _requirementsController,
                      minLines: 4,
                      maxLines: 8,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Catatan kebutuhan',
                        hintText: 'Jelaskan hasil yang Anda harapkan',
                        alignLabelWithHint: true,
                      ),
                      validator: BusinessRules.validasiCatatanKebutuhan,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _saving ? null : _submit,
                        child: Text(
                          _saving
                              ? 'Memproses...'
                              : 'Pesan dan Tahan Dana ${BusinessRules.formatRupiah(service.price)}',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
