import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/order_provider.dart';
import '../providers/service_provider.dart';
import '../services/business_rules.dart';
import '../theme/app_theme.dart';

/// Form rating: bintang 1-5 dan ulasan wajib untuk pesanan yang selesai.
class RatingFormScreen extends StatefulWidget {
  const RatingFormScreen({super.key, required this.orderId});

  final int orderId;

  @override
  State<RatingFormScreen> createState() => _RatingFormScreenState();
}

class _RatingFormScreenState extends State<RatingFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _commentController = TextEditingController();
  int _rating = 0;
  bool _ratingMissing = false;
  bool _saving = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final formValid = _formKey.currentState!.validate();
    final ratingValid = BusinessRules.validasiRating(_rating);
    setState(() => _ratingMissing = !ratingValid);
    if (!formValid || !ratingValid) {
      return;
    }

    final orders = context.read<OrderProvider>();
    final services = context.read<ServiceProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _saving = true);
    final error = await orders.submitReview(
      widget.orderId,
      _rating,
      _commentController.text,
    );
    if (!mounted) {
      return;
    }
    setState(() => _saving = false);

    if (error != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    // Rata-rata rating di kartu jasa harus ikut diperbarui.
    await services.loadServices();
    navigator.pop('Terima kasih, rating Anda tersimpan.');
  }

  @override
  Widget build(BuildContext context) {
    final order = context.watch<OrderProvider>().orderById(widget.orderId);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Beri Rating')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              if (order != null) ...<Widget>[
                Text('JASA', style: AppTheme.sectionLabelStyle),
                const SizedBox(height: 6),
                Text(order.serviceTitle, style: textTheme.titleLarge),
                const SizedBox(height: 2),
                Text('oleh ${order.freelancerName}', style: textTheme.bodySmall),
                const SizedBox(height: 24),
              ],
              Text('RATING ANDA', style: AppTheme.sectionLabelStyle),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  for (var i = 1; i <= BusinessRulesConfig.ratingMaksimum; i++)
                    IconButton(
                      tooltip: 'Bintang $i',
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 44, minHeight: 44),
                      onPressed: () => setState(() {
                        _rating = i;
                        _ratingMissing = false;
                      }),
                      icon: Icon(
                        i <= _rating
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 36,
                        color: AppColors.warning,
                      ),
                    ),
                ],
              ),
              if (_ratingMissing)
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    'Pilih rating 1 sampai 5 bintang.',
                    style: TextStyle(
                      fontFamily: AppTheme.bodyFont,
                      fontSize: 12,
                      color: AppColors.danger,
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _commentController,
                minLines: 4,
                maxLines: 8,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Ulasan',
                  hintText: 'Ceritakan pengalaman Anda dengan jasa ini',
                  alignLabelWithHint: true,
                ),
                validator: BusinessRules.validasiUlasan,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: Text(_saving ? 'Menyimpan...' : 'Kirim Rating'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
