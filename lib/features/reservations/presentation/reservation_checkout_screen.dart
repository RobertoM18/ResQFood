import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/price_display.dart';
import '../../catalog/presentation/catalog_widgets.dart';
import 'reservation_view_model.dart';

class ReservationCheckoutScreen extends StatefulWidget {
  const ReservationCheckoutScreen({super.key, required this.offerId});
  final String offerId;
  @override
  State<ReservationCheckoutScreen> createState() => _CheckoutState();
}

class _CheckoutState extends State<ReservationCheckoutScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ReservationViewModel>().loadOffer(widget.offerId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReservationViewModel>();
    final offer = vm.offer;
    return CatalogScaffold(
      title: vm.reviewing ? 'Resumen de reserva' : 'Selecciona la cantidad',
      child: vm.loading
          ? const AppLoading()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                if (offer == null) ...[
                  const AppEmptyState(
                    title: 'Oferta no disponible',
                    message: 'Puede estar agotada, vencida o retirada. Actualiza o vuelve al catálogo.',
                  ),
                  TextButton(
                    onPressed: () => vm.loadOffer(widget.offerId),
                    child: const Text('Reintentar'),
                  ),
                ] else ...[
                  if (vm.intent != null && vm.reservationId == null)
                    const Text(
                      'Esta solicitud se conserva al navegar. Los reintentos no crean otra reserva.',
                    ),
                  Text(
                    offer.product.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(offer.product.establishment.name),
                  const SizedBox(height: 16),
                  OfferInformation(value: offer),
                  const SizedBox(height: 16),
                  Text('Alérgenos: ${offer.product.allergens}'),
                  Text('Conservación: ${offer.product.storageConditions}'),
                  const SizedBox(height: 16),
                  if (!vm.reviewing) ...[
                    TextFormField(
                      key: ValueKey(offer.offer.id),
                      initialValue: vm.quantity.toString(),
                      keyboardType: TextInputType.number,
                      enabled: !vm.busy,
                      decoration: const InputDecoration(
                        labelText: 'Cantidad de unidades',
                      ),
                      onChanged: (value) =>
                          vm.setQuantity(int.tryParse(value) ?? 0),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: vm.acknowledged,
                      onChanged: vm.busy
                          ? null
                          : (value) => vm.acknowledge(value ?? false),
                      title: const Text(
                        'He revisado los alérgenos y las condiciones de conservación.',
                      ),
                    ),
                    FilledButton(
                      onPressed: vm.busy ? null : vm.review,
                      child: const Text('Revisar reserva'),
                    ),
                  ] else ...[
                    Text('Cantidad: ${vm.quantity}'),
                    const Text('Total previsto a pagar en el establecimiento'),
                    PriceDisplay(
                      priceInCents: offer.offer.priceInCents * vm.quantity,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Pago presencial. Confirmar reserva no realiza un pago electrónico. El servidor verificará precio, cantidad y horario.',
                    ),
                    const Text(
                      'Solo puedes cancelar antes de que comience el horario de retiro.',
                    ),
                    const SizedBox(height: 16),
                    if (vm.uncertain)
                      const Text(
                        'La conexión se interrumpió y la reserva podría haberse creado. Reintenta esta misma solicitud. Si reinicias la aplicación, revisa Mis reservas antes de reservar otra vez.',
                      ),
                    FilledButton(
                      onPressed: vm.busy
                          ? null
                          : () async {
                              final id = await vm.submit();
                              if (context.mounted && id != null) {
                                context.go('/reservations/$id?confirmed=1');
                              }
                            },
                      child: Text(
                        vm.busy
                            ? 'Confirmando…'
                            : vm.uncertain
                            ? 'Reintentar misma reserva'
                            : 'Confirmar reserva',
                      ),
                    ),
                    TextButton(
                      onPressed: vm.busy || vm.uncertain ? null : vm.edit,
                      child: const Text('Editar cantidad'),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: vm.busy || vm.uncertain
                        ? null
                        : () {
                            vm.edit();
                            vm.loadOffer(widget.offerId);
                          },
                    child: const Text('Actualizar oferta'),
                  ),
                  TextButton(
                    onPressed: () => context.go('/reservations'),
                    child: const Text('Consultar Mis reservas'),
                  ),
                ],
              ],
            ),
    );
  }
}
