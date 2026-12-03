import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/price_display.dart';
import '../../catalog/domain/catalog.dart';
import '../../catalog/presentation/catalog_widgets.dart';
import '../../catalog/presentation/catalog_view_models.dart';
import '../domain/reservation.dart';
import 'reservation_view_model.dart';

String reservationStatusLabel(ReservationStatus status) => switch (status) {
  ReservationStatus.confirmed => 'Confirmada',
  ReservationStatus.ready => 'Lista para retiro',
  ReservationStatus.delivered => 'Entregada',
  ReservationStatus.cancelled => 'Cancelada',
  ReservationStatus.expired => 'Expirada',
};

class ReservationsScreen extends StatefulWidget {
  const ReservationsScreen({super.key});
  @override
  State<ReservationsScreen> createState() => _ReservationsState();
}

class _ReservationsState extends State<ReservationsScreen> {
  int offset = 0;
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    key: ValueKey(offset),
    create: (context) => CatalogDetailViewModel<CatalogPage<Reservation>>(
      () => context.read<ReservationRepository>().list(offset: offset),
    )..load(),
    child: Builder(
      builder: (context) {
        final vm = context
            .watch<CatalogDetailViewModel<CatalogPage<Reservation>>>();
        return CatalogScaffold(
          title: 'Mis reservas',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Historial consultado desde el servidor. Estados al momento de actualizar. Pago presencial.',
              ),
              TextButton(
                onPressed: vm.status == CatalogStatus.loading ? null : vm.load,
                child: const Text('Actualizar reservas'),
              ),
              if (vm.status == CatalogStatus.loading)
                const AppLoading()
              else if (vm.status == CatalogStatus.error)
                AppErrorState(failure: vm.failure!, onRetry: vm.load)
              else if (vm.data == null || vm.data!.items.isEmpty)
                const AppEmptyState(
                  title: 'No hay reservas',
                  message:
                      'Explora las ofertas para realizar tu primera reserva.',
                )
              else
                for (final r in vm.data!.items)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            r.establishmentName,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(reservationStatusLabel(r.status)),
                          PriceDisplay(priceInCents: r.total),
                          Text(
                            'Retiro: ${localDate(r.pickupStart)} — ${localDate(r.pickupEnd)}',
                          ),
                          TextButton(
                            onPressed: () =>
                                context.go('/reservations/${r.id}'),
                            child: const Text('Ver reserva'),
                          ),
                        ],
                      ),
                    ),
                  ),
              Wrap(
                spacing: 12,
                children: [
                  TextButton(
                    onPressed: offset == 0
                        ? null
                        : () => setState(() => offset -= 20),
                    child: const Text('Anterior'),
                  ),
                  TextButton(
                    onPressed: vm.data?.hasMore == true
                        ? () => setState(() => offset += 20)
                        : null,
                    child: const Text('Siguiente'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  );
}

class ReservationDetailScreen extends StatelessWidget {
  const ReservationDetailScreen({
    super.key,
    required this.id,
    this.justConfirmed = false,
  });
  final String id;
  final bool justConfirmed;
  @override
  Widget build(BuildContext context) {
    if (!CatalogIds.valid(id)) {
      return const CatalogScaffold(
        title: 'Reserva',
        child: AppEmptyState(
          title: 'Dirección no válida',
          message: 'Selecciona una reserva desde tu historial.',
        ),
      );
    }
    return ChangeNotifierProvider(
      create: (context) => ReservationDetailViewModel(
        context.read<ReservationRepository>(),
        id,
        context.read<ReservationViewModel>(),
      )..load(),
      child: _ReservationDetail(justConfirmed: justConfirmed),
    );
  }
}

class _ReservationDetail extends StatelessWidget {
  const _ReservationDetail({required this.justConfirmed});
  final bool justConfirmed;
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReservationDetailViewModel>();
    final r = vm.data;
    final code = vm.session.codes[vm.id];
    return CatalogScaffold(
      title: 'Detalle de reserva',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: vm.loading || vm.busy ? null : vm.load,
              icon: const Icon(Icons.refresh),
              label: const Text('Actualizar reserva'),
            ),
          ),
          if (vm.loading)
            const AppLoading()
          else ...[
            if (vm.failure != null)
              AppErrorState(failure: vm.failure!, onRetry: vm.load),
            if (r == null && vm.failure == null)
              const AppEmptyState(
                title: 'Reserva no encontrada',
                message: 'No existe o no pertenece a tu cuenta.',
              ),
            if (r != null) ...[
              _ReservationCard(
                title: 'Estado de la reserva',
                icon: switch (r.status) {
                  ReservationStatus.confirmed => Icons.check_circle_outline,
                  ReservationStatus.ready => Icons.shopping_bag_outlined,
                  ReservationStatus.delivered => Icons.task_alt,
                  ReservationStatus.cancelled => Icons.cancel_outlined,
                  ReservationStatus.expired => Icons.timer_off_outlined,
                },
                highlighted: true,
                children: [
                  Text(
                    reservationStatusLabel(r.status),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (justConfirmed &&
                      (r.status == ReservationStatus.confirmed ||
                          r.status == ReservationStatus.ready)) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'Reserva registrada. Pago presencial pendiente.',
                    ),
                  ],
                  if (r.status == ReservationStatus.ready)
                    const Text('El horario de retiro está abierto.'),
                  const SizedBox(height: 16),
                  SelectableText(
                    'Reserva: ${r.id}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    'Creada: ${localDate(r.createdAt)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Text('Estado al actualizar.'),
                ],
              ),
              _ReservationCard(
                title: 'Establecimiento y retiro',
                icon: Icons.storefront_outlined,
                children: [
                  Text(
                    r.establishmentName,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(r.address),
                  const Divider(height: 32),
                  Text('Desde: ${localDate(r.pickupStart)}'),
                  const SizedBox(height: 8),
                  Text('Hasta: ${localDate(r.pickupEnd)}'),
                  const SizedBox(height: 12),
                  const Text('Horarios en la zona horaria de tu dispositivo.'),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 12),
                child: Text(
                  'Productos reservados',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              for (final item in r.items)
                _ReservationCard(
                  title: item.name,
                  icon: Icons.restaurant_outlined,
                  children: [
                    Text('Cantidad: ${item.quantity} unidades'),
                    const SizedBox(height: 12),
                    const Text('Precio por unidad'),
                    PriceDisplay(
                      priceInCents: item.unitPrice,
                      originalPriceInCents: item.originalPrice,
                    ),
                    const SizedBox(height: 12),
                    const Text('Subtotal'),
                    PriceDisplay(priceInCents: item.unitPrice * item.quantity),
                    const Divider(height: 32),
                    Text('Alérgenos al reservar: ${item.allergens}'),
                    const SizedBox(height: 12),
                    Text('Conservación al reservar: ${item.storageConditions}'),
                  ],
                ),
              _ReservationCard(
                title: 'Resumen de pago',
                icon: Icons.payments_outlined,
                children: [
                  const Text('Total reservado'),
                  PriceDisplay(priceInCents: r.total),
                  const SizedBox(height: 12),
                  const Text(
                    'Pago presencial. Este comprobante no acredita un pago electrónico.',
                  ),
                ],
              ),
              if (r.canRotateCode)
                _ReservationCard(
                  title: 'Código de retiro',
                  icon: Icons.key_outlined,
                  children: [
                    if (code != null) ...[
                      const Text(
                        'Código de retiro: compártelo únicamente al retirar en el establecimiento.',
                      ),
                      const SizedBox(height: 12),
                      SelectableText(code),
                      TextButton.icon(
                        onPressed: vm.busy
                            ? null
                            : () async {
                                await Clipboard.setData(
                                  ClipboardData(text: code),
                                );
                              },
                        icon: const Icon(Icons.copy_outlined),
                        label: const Text('Copiar código'),
                      ),
                    ] else
                      const Text(
                        'El código no se guarda en este dispositivo. Puedes generar uno nuevo; el anterior dejará de funcionar.',
                      ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: vm.busy ? null : vm.rotate,
                      child: Text(
                        vm.busy
                            ? 'Procesando…'
                            : code == null
                            ? 'Generar código de retiro'
                            : 'Reemplazar código de retiro',
                      ),
                    ),
                  ],
                ),
              if (r.canCancel ||
                  r.status == ReservationStatus.confirmed ||
                  r.status == ReservationStatus.ready)
                _ReservationCard(
                  title: 'Gestionar reserva',
                  icon: Icons.event_busy_outlined,
                  children: [
                    if (r.canCancel) ...[
                      const Text(
                        'Puedes cancelar antes de que comience el horario de retiro.',
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: vm.busy
                            ? null
                            : () async {
                                final accepted = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('¿Cancelar reserva?'),
                                    content: const Text(
                                      'El servidor validará el horario y devolverá las unidades al inventario cuando corresponda.',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, false),
                                        child: const Text('Conservar'),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, true),
                                        child: const Text('Cancelar reserva'),
                                      ),
                                    ],
                                  ),
                                );
                                if (accepted == true && context.mounted) {
                                  await vm.cancel();
                                }
                              },
                        child: const Text('Cancelar reserva'),
                      ),
                    ] else
                      const Text(
                        'No se permite cancelar una vez iniciado el horario de retiro.',
                      ),
                  ],
                ),
            ],
          ],
          TextButton(
            onPressed: () => context.go('/reservations'),
            child: const Text('Volver a Mis reservas'),
          ),
        ],
      ),
    );
  }
}

/// Content-sized cards allow long addresses, identifiers and enlarged text to wrap.
class _ReservationCard extends StatelessWidget {
  const _ReservationCard({
    required this.title,
    required this.icon,
    required this.children,
    this.highlighted = false,
  });
  final String title;
  final IconData icon;
  final List<Widget> children;
  final bool highlighted;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: highlighted ? theme.colorScheme.primaryContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  color: highlighted
                      ? theme.colorScheme.onPrimaryContainer
                      : theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}
