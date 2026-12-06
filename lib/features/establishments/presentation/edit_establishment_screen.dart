import 'package:geolocator/geolocator.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'establishment_view_model.dart';
import '../domain/establishment.dart';
import '../../../core/widgets/app_loading.dart';

class EditEstablishmentScreen extends StatefulWidget {
  final Establishment establishment;
  const EditEstablishmentScreen({super.key, required this.establishment});

  @override
  State<EditEstablishmentScreen> createState() =>
      _EditEstablishmentScreenState();
}

class _EditEstablishmentScreenState extends State<EditEstablishmentScreen> {
  final _formKey = GlobalKey<FormState>();
  double? _latitude;
  double? _longitude;
  bool _locating = false;
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _addressController;
  late final TextEditingController _phoneController;
  late final TextEditingController _imageUrlController;

  @override
  void initState() {
    super.initState();
    _latitude = widget.establishment.latitude;
    _longitude = widget.establishment.longitude;
    _nameController = TextEditingController(text: widget.establishment.name);
    _descriptionController = TextEditingController(
      text: widget.establishment.description,
    );
    _addressController = TextEditingController(
      text: widget.establishment.address,
    );
    _phoneController = TextEditingController(
      text: widget.establishment.phone ?? '',
    );
    _imageUrlController = TextEditingController(
      text: widget.establishment.imageUrl ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar establecimiento')),
      body: Consumer<EstablishmentViewModel>(
        builder: (context, vm, _) {
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (vm.failure != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      vm.failure!.message,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                if (vm.successMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      vm.successMessage!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      v?.trim().isEmpty == true ? 'Requerido' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Descripción *',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                  validator: (v) =>
                      v?.trim().isEmpty == true ? 'Requerido' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: 'Dirección *',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                  validator: (v) =>
                      v?.trim().isEmpty == true ? 'Requerido' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Teléfono',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _imageUrlController,
                  decoration: const InputDecoration(
                    labelText: 'URL de imagen (HTTPS)',
                    border: OutlineInputBorder(),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: vm.isLoading || _locating ? null : _useLocation,
                  icon: const Icon(Icons.my_location),
                  label: Text(
                    _locating
                        ? 'Obteniendo ubicación...'
                        : 'Usar ubicación actual',
                  ),
                ),
                const Text(
                  'Utiliza esta opción únicamente si estás en el establecimiento.',
                ),
                if (_latitude != null && _longitude != null)
                  Text('Coordenadas: $_latitude, $_longitude'),
                const SizedBox(height: 16),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: vm.isLoading || _locating ? null : _submit,
                  child: vm.isLoading
                      ? const AppLoading()
                      : const Text('Guardar cambios'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _useLocation() async {
    if (_locating) return;

    setState(() => _locating = true);

    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw StateError('Ubicación desactivada');
      }

      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw StateError('Permiso denegado');
      }

      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      if (!mounted) return;

      setState(() {
        _latitude = p.latitude;
        _longitude = p.longitude;
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo obtener la ubicación.')),
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<EstablishmentViewModel>();
    vm
        .updateEstablishment(
          id: widget.establishment.id,
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          address: _addressController.text.trim(),
          latitude: _latitude,
          longitude: _longitude,
          phone: _phoneController.text.trim().isEmpty
              ? null
              : _phoneController.text.trim(),
          imageUrl: _imageUrlController.text.trim().isEmpty
              ? null
              : _imageUrlController.text.trim(),
        )
        .then((_) {
          if (mounted && vm.failure == null && vm.successMessage != null) {
            Navigator.of(context).pop();
          }
        });
  }
}
