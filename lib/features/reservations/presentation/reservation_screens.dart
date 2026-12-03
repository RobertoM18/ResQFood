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
          TextButton(
            onPressed: vm.loading || vm.busy ? null : vm.load,
            child: const Text('Actualizar reserva'),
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
              if (justConfirmed &&
                  (r.status == ReservationStatus.confirmed ||
                      r.status == ReservationStatus.ready))
                const Text('Reserva registrada. Pago presencial pendiente.'),
              Text(
                reservationStatusLabel(r.status),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              if (r.status == ReservationStatus.ready)
                const Text('El horario de retiro está abierto.'),
              Text(r.establishmentName),
              Text(r.address),
              SelectableText('Reserva: ${r.id}'),
              Text('Creada: ${localDate(r.createdAt)}'),
              Text(
                'Retiro: ${localDate(r.pickupStart)} — ${localDate(r.pickupEnd)}',
              ),
              const Text(
                'Horarios en la zona horaria de tu dispositivo. Estado al actualizar.',
              ),
              const SizedBox(height: 16),
              for (final item in r.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('${item.quantity} × ${item.name}'),
                      PriceDisplay(
                        priceInCents: item.unitPrice,
                        originalPriceInCents: item.originalPrice,
                      ),
                      Text('Alérgenos al reservar: ${item.allergens}'),
                      Text(
                        'Conservación al reservar: ${item.storageConditions}',
                      ),
                    ],
                  ),
                ),
              const Text('Total reservado'),
              PriceDisplay(priceInCents: r.total),
              const Text(
                'Pago presencial. Este comprobante no acredita un pago electrónico.',
              ),
              const SizedBox(height: 16),
              if (r.canRotateCode) ...[
                if (code != null) ...[
                  const Text(
                    'Código de retiro: compártelo únicamente al retirar en el establecimiento.',
                  ),
                  SelectableText(code),
                  TextButton(
                    onPressed: vm.busy
                        ? null
                        : () async {
                            await Clipboard.setData(ClipboardData(text: code));
                          },
                    child: const Text('Copiar código'),
                  ),
                ] else
                  const Text(
                    'El código no se guarda en este dispositivo. Puedes generar uno nuevo; el anterior dejará de funcionar.',
                  ),
                TextButton(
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
              if (r.canCancel)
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
                                  onPressed: () => Navigator.pop(context, true),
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
              if (!r.canCancel &&
                  (r.status == ReservationStatus.confirmed ||
                      r.status == ReservationStatus.ready))
                const Text(
                  'No se permite cancelar una vez iniciado el horario de retiro.',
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
