import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/section_header.dart';
import '../domain/catalog.dart';
import 'catalog_view_models.dart';
import 'catalog_widgets.dart';

class CatalogBrowseScreen extends StatelessWidget {
  const CatalogBrowseScreen({
    super.key,
    required this.kind,
    this.establishmentId,
    this.productId,
    this.embedded = false,
  });
  final CatalogKind kind;
  final String? establishmentId, productId;
  final bool embedded;
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => CatalogListViewModel(
      context.read<CatalogRepository>(),
      kind,
      establishmentId: establishmentId,
      productId: productId,
    )..load(),
    child: _BrowseContent(kind: kind, embedded: embedded),
  );
}

class _BrowseContent extends StatefulWidget {
  const _BrowseContent({required this.kind, required this.embedded});
  final CatalogKind kind;
  final bool embedded;
  @override
  State<_BrowseContent> createState() => _BrowseContentState();
}

class _BrowseContentState extends State<_BrowseContent> {
  final _search = TextEditingController();
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CatalogListViewModel>();
    final title = switch (widget.kind) {
      CatalogKind.offers => 'Ofertas disponibles',
      CatalogKind.products => 'Explora productos',
      CatalogKind.establishments => 'Establecimientos',
    };
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: title,
          subtitle: widget.kind == CatalogKind.offers
              ? 'Encuentra alimentos para rescatar. Actualiza para consultar la disponibilidad más reciente.'
              : 'Conoce los alimentos y establecimientos de tu comunidad.',
        ),
        const SizedBox(height: 20),
        if (!widget.embedded) ...[
          TextField(
            controller: _search,
            maxLength: 100,
            onChanged: vm.setSearch,
            onSubmitted: (_) => vm.load(),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              labelText: widget.kind == CatalogKind.establishments
                  ? 'Buscar establecimiento por nombre'
                  : 'Buscar producto por nombre',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                tooltip: 'Limpiar búsqueda',
                onPressed: () {
                  _search.clear();
                  vm.setSearch('');
                },
                icon: const Icon(Icons.clear),
              ),
            ),
          ),
          if (widget.kind != CatalogKind.establishments)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: DropdownButtonFormField<String>(
                key: ValueKey(
                  '${vm.categoryId}-${vm.categories.map((c) => c.id).join()}',
                ),
                initialValue: vm.categories.any((c) => c.id == vm.categoryId)
                    ? vm.categoryId
                    : null,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Categoría'),
                items: [
                  const DropdownMenuItem<String>(
                    value: null,
                    child: Text('Todas las categorías'),
                  ),
                  for (final category in vm.categories)
                    DropdownMenuItem(
                      value: category.id,
                      child: Text(
                        category.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: vm.setCategory,
              ),
            ),
        ],
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: vm.status == CatalogStatus.loading ? null : vm.load,
            icon: const Icon(Icons.refresh),
            label: const Text('Actualizar'),
          ),
        ),
        const SizedBox(height: 12),
        switch (vm.status) {
          CatalogStatus.loading => const AppLoading(),
          CatalogStatus.error => AppErrorState(
            failure: vm.failure!,
            onRetry: vm.load,
          ),
          CatalogStatus.empty => AppEmptyState(
            title: 'No hay resultados',
            message: widget.kind == CatalogKind.offers
                ? 'No hay ofertas disponibles con estos criterios. Prueba otra búsqueda o actualiza más tarde.'
                : 'No encontramos registros con estos criterios. Prueba otra búsqueda o actualiza más tarde.',
          ),
          CatalogStatus.ready => CatalogCards(items: vm.items),
        },
        const SizedBox(height: 20),
        if (vm.offset > 0 || vm.hasMore)
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppButton(
                label: 'Anterior',
                onPressed: vm.offset == 0 || vm.status == CatalogStatus.loading
                    ? null
                    : vm.previous,
              ),
              Text('Página ${vm.offset ~/ CatalogFilter.pageSize + 1}'),
              AppButton(
                label: 'Siguiente',
                onPressed: !vm.hasMore || vm.status == CatalogStatus.loading
                    ? null
                    : vm.next,
              ),
            ],
          ),
      ],
    );
    return widget.embedded
        ? content
        : CatalogScaffold(
            title: widget.kind == CatalogKind.offers ? 'Inicio' : title,
            child: content,
          );
  }
}
