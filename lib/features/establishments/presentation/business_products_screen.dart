import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'business_product_view_model.dart';
import 'business_product_image.dart';
import 'business_product_form_screen.dart';

class BusinessProductsScreen extends StatefulWidget {
  const BusinessProductsScreen({
    super.key,
    required this.establishmentId,
    required this.canEdit,
  });

  final String establishmentId;
  final bool canEdit;

  @override
  State<BusinessProductsScreen> createState() => _BusinessProductsScreenState();
}

class _BusinessProductsScreenState extends State<BusinessProductsScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<BusinessProductViewModel>().load(widget.establishmentId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BusinessProductViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis productos'),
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
                  child: vm.products.isEmpty
                      ? const Center(
                          child: Text('No hay productos registrados.'),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: vm.products.length,
                          itemBuilder: (context, index) {
                            final product = vm.products[index];

                            return Card(
                              child: ListTile(
                                leading: BusinessProductImage(
                                  url: product.imageUrl,
                                  height: 48,
                                  width: 48,
                                ),
                                title: Text(product.name),
                                subtitle: Text(
                                  '\$${product.price.toStringAsFixed(2)}'
                                  ' · ${product.isActive ? "Activo" : "Inactivo"}',
                                ),
                                onTap: vm.canEdit && !vm.isSaving
                                    ? () => Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              ChangeNotifierProvider.value(
                                                value: vm,
                                                child:
                                                    BusinessProductFormScreen(
                                                      establishmentId: widget
                                                          .establishmentId,
                                                      product: product,
                                                    ),
                                              ),
                                        ),
                                      )
                                    : null,
                                trailing: Switch(
                                  value: product.isActive,
                                  onChanged: vm.canEdit && !vm.isSaving
                                      ? (_) => vm.toggleProduct(
                                          widget.establishmentId,
                                          product,
                                        )
                                      : null,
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
              onPressed: vm.isSaving || vm.isLoading
                  ? null
                  : () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider.value(
                          value: vm,
                          child: BusinessProductFormScreen(
                            establishmentId: widget.establishmentId,
                          ),
                        ),
                      ),
                    ),
              icon: const Icon(Icons.add),
              label: const Text('Nuevo producto'),
            )
          : null,
    );
  }
}
