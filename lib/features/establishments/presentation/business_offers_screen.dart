import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../domain/business_product_repository.dart';
import 'business_offer_view_model.dart';
import 'business_offer_form_screen.dart';

class BusinessOffersScreen extends StatefulWidget {
  const BusinessOffersScreen({super.key, required this.establishmentId});

  final String establishmentId;

  @override
  State<BusinessOffersScreen> createState() => _BusinessOffersScreenState();
}

class _BusinessOffersScreenState extends State<BusinessOffersScreen> {
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BusinessOfferViewModel>().load(widget.establishmentId);
    });
  }

  Future<void> _newOffer() async {
    if (_opening) return;
    setState(() => _opening = true);

    final vm = context.read<BusinessOfferViewModel>();
    final repository = context.read<BusinessProductRepository>();

    try {
      final products = await repository.getProducts(widget.establishmentId);

      if (!mounted) return;

      final active = products.where((p) => p.isActive).toList();

      if (active.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No tienes productos activos.')),
        );
        return;
      }

      if (!vm.canEdit) return;

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider.value(
            value: vm,
            child: BusinessOfferFormScreen(
              establishmentId: widget.establishmentId,
              products: active,
            ),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudieron cargar los productos.')),
      );
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  String _date(DateTime value) {
    final d = value.toLocal();
    return '${d.day}/${d.month}/${d.year} '
        '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BusinessOfferViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis ofertas'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: vm.isLoading || vm.isSaving
                ? null
                : () => vm.load(widget.establishmentId),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (vm.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(vm.errorMessage!),
                  ),
                Expanded(
                  child: vm.offers.isEmpty
                      ? const Center(child: Text('No hay ofertas registradas.'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: vm.offers.length,
                          itemBuilder: (context, index) {
                            final offer = vm.offers[index];

                            return Card(
                              child: ListTile(
                                leading: const Icon(Icons.local_offer),
                                title: Text(
                                  'Oferta de \$${offer.offerPrice.toStringAsFixed(2)}',
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SwitchListTile(
                                      contentPadding: EdgeInsets.zero,
                                      title: const Text('Descuento dinámico'),
                                      subtitle: Text(
                                        'Mínimo: \$${offer.minimumPrice.toStringAsFixed(2)}',
                                      ),
                                      value: offer.dynamicDiscountEnabled,
                                      onChanged: !vm.canEdit || vm.isSaving
                                          ? null
                                          : (_) => vm.toggleDiscount(
                                              widget.establishmentId,
                                              offer,
                                            ),
                                    ),
                                    Text(
                                      'Disponibles: ${offer.availableQuantity}'
                                      '/${offer.initialQuantity}\n'
                                      'Recogida: ${_date(offer.pickupStart)}\n'
                                      'Hasta: ${_date(offer.pickupEnd)}\n'
                                      '${offer.isActive ? "Activa" : "Inactiva"}',
                                    ),
                                  ],
                                ),
                                trailing: Switch(
                                  value: offer.isActive,
                                  onChanged: !vm.canEdit || vm.isSaving
                                      ? null
                                      : (_) => vm.toggle(
                                          widget.establishmentId,
                                          offer,
                                        ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: vm.canEdit
          ? FloatingActionButton.extended(
              onPressed: vm.isLoading || vm.isSaving || _opening
                  ? null
                  : _newOffer,
              icon: const Icon(Icons.add),
              label: const Text('Nueva oferta'),
            )
          : null,
    );
  }
}
