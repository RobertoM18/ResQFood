import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../domain/business_product.dart';
import 'business_offer_view_model.dart';

class BusinessOfferFormScreen extends StatefulWidget {
  const BusinessOfferFormScreen({
    super.key,
    required this.establishmentId,
    required this.products,
  });

  final String establishmentId;
  final List<BusinessProduct> products;

  @override
  State<BusinessOfferFormScreen> createState() =>
      _BusinessOfferFormScreenState();
}

class _BusinessOfferFormScreenState extends State<BusinessOfferFormScreen> {
  final _form = GlobalKey<FormState>();
  final _quantity = TextEditingController();
  final _price = TextEditingController();
  final _minimum = TextEditingController();

  String? _productId;
  DateTime? _start;
  DateTime? _end;
  DateTime? _deadline;

  Future<DateTime?> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );

    if (date == null || !mounted) return null;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time == null) return null;

    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  String _dateLabel(DateTime? date) {
    if (date == null) return 'Seleccionar';
    return '${date.day}/${date.month}/${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  double? _number(String text) => double.tryParse(text.replaceAll(',', '.'));

  String? _positive(String? value) {
    final number = _number(value ?? '');
    return number == null || !number.isFinite || number <= 0
        ? 'Ingresa un valor válido'
        : null;
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;

    if (_productId == null ||
        _start == null ||
        _end == null ||
        _deadline == null) {
      _message('Completa el producto y los horarios.');
      return;
    }

    if (!_start!.isAfter(DateTime.now()) ||
        !_end!.isAfter(_start!) ||
        _deadline!.isBefore(_end!)) {
      _message('Revisa el orden de las fechas.');
      return;
    }

    final product = widget.products.firstWhere((p) => p.id == _productId);

    final price = _number(_price.text)!;
    final minimum = _number(_minimum.text)!;

    if (price > product.price || minimum > price) {
      _message('Revisa el precio de oferta y el mínimo.');
      return;
    }

    final vm = context.read<BusinessOfferViewModel>();

    final saved = await vm.publish(
      widget.establishmentId,
      _productId!,
      int.parse(_quantity.text),
      price,
      minimum,
      _start!,
      _end!,
      _deadline!,
    );

    if (!mounted) return;

    if (saved) {
      Navigator.of(context).pop();
    } else {
      _message(vm.errorMessage ?? 'No se pudo publicar.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BusinessOfferViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Publicar oferta')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _productId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Producto'),
              items: widget.products
                  .where((p) => p.isActive)
                  .map(
                    (p) => DropdownMenuItem(value: p.id, child: Text(p.name)),
                  )
                  .toList(),
              onChanged: vm.isSaving
                  ? null
                  : (value) => setState(() => _productId = value),
              validator: (v) => v == null ? 'Selecciona un producto' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _quantity,
              decoration: const InputDecoration(
                labelText: 'Cantidad disponible',
              ),
              keyboardType: TextInputType.number,
              validator: (v) => (int.tryParse(v ?? '') ?? 0) <= 0
                  ? 'Cantidad inválida'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _price,
              decoration: const InputDecoration(labelText: 'Precio de oferta'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: _positive,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _minimum,
              decoration: const InputDecoration(labelText: 'Precio mínimo'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: _positive,
            ),
            ListTile(
              title: const Text('Inicio de recogida'),
              subtitle: Text(_dateLabel(_start)),
              onTap: vm.isSaving
                  ? null
                  : () async {
                      final value = await _pickDateTime();
                      if (mounted && value != null) {
                        setState(() => _start = value);
                      }
                    },
            ),
            ListTile(
              title: const Text('Fin de recogida'),
              subtitle: Text(_dateLabel(_end)),
              onTap: vm.isSaving
                  ? null
                  : () async {
                      final value = await _pickDateTime();
                      if (mounted && value != null) {
                        setState(() => _end = value);
                      }
                    },
            ),
            ListTile(
              title: const Text('Fecha límite de consumo'),
              subtitle: Text(_dateLabel(_deadline)),
              onTap: vm.isSaving
                  ? null
                  : () async {
                      final value = await _pickDateTime();
                      if (mounted && value != null) {
                        setState(() => _deadline = value);
                      }
                    },
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: vm.isSaving || !vm.canEdit ? null : _save,
              icon: const Icon(Icons.publish),
              label: Text(vm.isSaving ? 'Publicando...' : 'Publicar oferta'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _quantity.dispose();
    _price.dispose();
    _minimum.dispose();
    super.dispose();
  }
}
