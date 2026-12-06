import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import 'dart:typed_data';

import '../domain/business_product.dart';
import 'business_product_view_model.dart';
import 'business_product_image.dart';

class BusinessProductFormScreen extends StatefulWidget {
  const BusinessProductFormScreen({
    super.key,
    required this.establishmentId,
    this.product,
  });

  final String establishmentId;
  final BusinessProduct? product;

  @override
  State<BusinessProductFormScreen> createState() =>
      _BusinessProductFormScreenState();
}

class _BusinessProductFormScreenState extends State<BusinessProductFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _price;
  late final TextEditingController _allergens;
  late final TextEditingController _storage;

  String? _categoryId;
  Uint8List? _imageBytes;
  String? _imageExtension;
  bool _imageSaved = false;
  bool _pickingImage = false;

  Future<void> _pickImage() async {
    if (_pickingImage) return;
    setState(() => _pickingImage = true);

    try {
      final image = await ImagePicker().pickImage(source: ImageSource.gallery);

      if (image == null || !mounted) return;

      final extension = image.name.split('.').last.toLowerCase();

      if (!['jpg', 'jpeg', 'png', 'webp'].contains(extension) ||
          await image.length() > 5242880) {
        throw ArgumentError('Imagen no permitida.');
      }

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        _imageBytes = bytes;
        _imageExtension = extension;
        _imageSaved = false;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Usa JPG, PNG o WebP de hasta 5 MB.')),
      );
    } finally {
      if (mounted) setState(() => _pickingImage = false);
    }
  }

  Future<void> _uploadImage() async {
    final product = widget.product;
    final bytes = _imageBytes;
    final extension = _imageExtension;

    if (product == null || bytes == null || extension == null) return;

    final vm = context.read<BusinessProductViewModel>();

    final url = await vm.uploadProductImage(
      widget.establishmentId,
      product.id,
      bytes,
      extension,
    );

    if (!mounted) return;

    setState(() => _imageSaved = url != null);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          url != null
              ? 'Imagen guardada correctamente.'
              : vm.errorMessage ?? 'No se pudo subir la imagen.',
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    final p = widget.product;

    _name = TextEditingController(text: p?.name ?? '');
    _description = TextEditingController(text: p?.description ?? '');
    _price = TextEditingController(text: p?.price.toStringAsFixed(2) ?? '');
    _allergens = TextEditingController(text: p?.allergens ?? '');
    _storage = TextEditingController(text: p?.storageConditions ?? '');

    _categoryId = p?.categoryId;
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Campo obligatorio';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final vm = context.read<BusinessProductViewModel>();

    final product = BusinessProduct(
      id: widget.product?.id ?? '',
      establishmentId: widget.establishmentId,
      categoryId: _categoryId!,
      name: _name.text.trim(),
      description: _description.text.trim(),
      price: double.parse(_price.text.replaceAll(',', '.')),
      allergens: _allergens.text.trim(),
      storageConditions: _storage.text.trim(),
      status: widget.product?.status ?? 'active',
      imageUrl: widget.product?.imageUrl,
    );

    final saved = await vm.saveProduct(
      widget.establishmentId,
      product,
      isNew: widget.product == null,
    );

    if (!mounted) return;

    if (saved) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.errorMessage ?? 'No se pudo guardar.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BusinessProductViewModel>();

    final categories = vm.categories;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.product == null ? 'Nuevo producto' : 'Editar producto',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            DropdownButtonFormField<String>(
              initialValue: categories.any((c) => c.id == _categoryId)
                  ? _categoryId
                  : null,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Categoría'),
              items: categories.map((c) {
                return DropdownMenuItem(value: c.id, child: Text(c.name));
              }).toList(),
              onChanged: vm.isSaving
                  ? null
                  : (value) => setState(() => _categoryId = value),
              validator: _required,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Nombre'),
              maxLength: 160,
              validator: _required,
            ),
            TextFormField(
              controller: _description,
              decoration: const InputDecoration(labelText: 'Descripción'),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _price,
              decoration: const InputDecoration(
                labelText: 'Precio original',
                prefixText: '\$ ',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (value) {
                final price = double.tryParse(
                  (value ?? '').replaceAll(',', '.'),
                );

                if (price == null || !price.isFinite || price <= 0) {
                  return 'Ingresa un precio válido';
                }

                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _allergens,
              decoration: const InputDecoration(labelText: 'Alérgenos'),
              validator: _required,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _storage,
              decoration: const InputDecoration(
                labelText: 'Condiciones de conservación',
              ),
              validator: _required,
            ),
            const SizedBox(height: 24),
            if (widget.product != null) ...[
              if (_imageBytes != null)
                Image.memory(_imageBytes!, height: 180, fit: BoxFit.contain)
              else if (widget.product!.imageUrl != null)
                BusinessProductImage(url: widget.product!.imageUrl),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: vm.isSaving || _pickingImage || !vm.canEdit
                    ? null
                    : _pickImage,
                icon: const Icon(Icons.image),
                label: const Text('Seleccionar imagen'),
              ),
              FilledButton.tonalIcon(
                onPressed:
                    vm.isSaving ||
                        _pickingImage ||
                        !vm.canEdit ||
                        _imageBytes == null ||
                        _imageSaved
                    ? null
                    : _uploadImage,
                icon: const Icon(Icons.cloud_upload),
                label: Text(_imageSaved ? 'Imagen guardada' : 'Subir imagen'),
              ),
            ] else
              const Text('Guarda el producto antes de agregar una imagen.'),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: vm.isSaving ? null : _save,
              icon: const Icon(Icons.save),
              label: Text(vm.isSaving ? 'Guardando...' : 'Guardar producto'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    _allergens.dispose();
    _storage.dispose();
    super.dispose();
  }
}
