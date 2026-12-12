import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/service_model.dart';
import '../providers/app_provider.dart';
import '../providers/service_provider.dart';
import '../services/business_rules.dart';
import '../theme/app_theme.dart';

/// Form tambah atau ubah jasa. Bila [service] null berarti mode tambah.
class ServiceFormScreen extends StatefulWidget {
  const ServiceFormScreen({super.key, this.service});

  final ServiceModel? service;

  @override
  State<ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends State<ServiceFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _freelancerController;
  late final TextEditingController _priceController;
  late final TextEditingController _daysController;
  late final TextEditingController _descriptionController;
  late String _category;
  bool _saving = false;

  bool get _isEdit => widget.service != null;

  @override
  void initState() {
    super.initState();
    final s = widget.service;
    final activeFreelancer = context.read<AppProvider>().userName ?? '';
    _titleController = TextEditingController(text: s?.title ?? '');
    _freelancerController = TextEditingController(
      text: s?.freelancerName ?? activeFreelancer,
    );
    _priceController = TextEditingController(text: s?.price.toString() ?? '');
    _daysController =
        TextEditingController(text: s?.estimatedDays.toString() ?? '');
    _descriptionController = TextEditingController(text: s?.description ?? '');
    _category = s?.category ?? ServiceCategory.all.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _freelancerController.dispose();
    _priceController.dispose();
    _daysController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final provider = context.read<ServiceProvider>();
    final navigator = Navigator.of(context);
    final existing = widget.service;

    final model = ServiceModel(
      id: existing?.id,
      title: _titleController.text.trim(),
      category: _category,
      description: _descriptionController.text.trim(),
      freelancerName: _freelancerController.text.trim(),
      price: int.parse(_priceController.text.trim()),
      estimatedDays: int.parse(_daysController.text.trim()),
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    setState(() => _saving = true);
    final error = _isEdit
        ? await provider.updateService(model)
        : await provider.addService(model);
    if (!mounted) {
      return;
    }
    setState(() => _saving = false);

    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    navigator.pop(
      _isEdit ? 'Jasa berhasil diperbarui.' : 'Jasa berhasil ditambahkan.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Jasa' : 'Tambah Jasa')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              Text('INFORMASI JASA', style: AppTheme.sectionLabelStyle),
              const SizedBox(height: 12),
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Judul jasa'),
                validator: BusinessRules.validasiJudul,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: ServiceCategory.all
                    .map(
                      (c) => DropdownMenuItem<String>(value: c, child: Text(c)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _category = value);
                  }
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _freelancerController,
                readOnly: context.read<AppProvider>().isFreelancer,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nama freelancer'),
                validator: BusinessRules.validasiNamaFreelancer,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: const InputDecoration(
                  labelText: 'Harga (Rp)',
                  prefixText: 'Rp ',
                ),
                validator: BusinessRules.validasiHarga,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _daysController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: const InputDecoration(
                  labelText: 'Estimasi pengerjaan',
                  suffixText: 'hari',
                ),
                validator: BusinessRules.validasiEstimasiHari,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descriptionController,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi (opsional)',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: Text(
                    _saving
                        ? 'Menyimpan...'
                        : (_isEdit ? 'Simpan Perubahan' : 'Simpan Jasa'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
