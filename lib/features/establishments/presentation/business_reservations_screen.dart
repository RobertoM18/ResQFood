import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../domain/business_reservation.dart';
import 'business_reservation_view_model.dart';

class BusinessReservationsScreen extends StatefulWidget {
  const BusinessReservationsScreen({super.key, required this.establishmentId});

  final String establishmentId;

  @override
  State<BusinessReservationsScreen> createState() =>
      _BusinessReservationsScreenState();
}

class _BusinessReservationsScreenState extends State<BusinessReservationsScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BusinessReservationViewModel>().load(widget.establishmentId);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<BusinessReservationViewModel>().refreshTime();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  String _status(String status) => switch (status) {
    'confirmed' => 'Confirmada',
    'ready' => 'Lista para retirar',
    'expired' => 'Expirada',
    'cancelled' => 'Cancelada',
    'delivered' => 'Entregada',
    _ => status,
  };

  String _date(DateTime value) {
    final d = value.toLocal();
    return '${d.day}/${d.month}/${d.year} '
        '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _changeStatus(
    BusinessReservation reservation,
    bool cancel,
  ) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(cancel ? 'Cancelar reserva' : 'Marcar como lista'),
        content: Text(
          cancel
              ? 'Confirma la cancelacion comercial de la reserva.'
              : 'Confirma que el pedido esta preparado.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );

    if (!mounted || accepted != true) return;

    final vm = context.read<BusinessReservationViewModel>();
    final success = await vm.changeStatus(
      widget.establishmentId,
      reservation,
      cancel,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Reserva actualizada.'
              : vm.errorMessage ?? 'Operacion rechazada.',
        ),
      ),
    );
  }

  Future<void> _scan(BusinessReservation reservation) async {
    bool detected = false;

    final code = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (scanContext) => Scaffold(
          appBar: AppBar(title: const Text('Escanear código QR')),
          body: MobileScanner(
            onDetect: (capture) {
              if (detected || !scanContext.mounted) return;

              for (final barcode in capture.barcodes) {
                final value = barcode.rawValue;
                if (value == null || value.isEmpty) continue;

                detected = true;
                Navigator.pop(scanContext, value);
                break;
              }
            },
          ),
        ),
      ),
    );

    if (!mounted || code == null) return;

    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmar entrega'),
        content: const Text('Se ha leído el código. ¿Registrar la entrega?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );

    if (!mounted || accepted != true) return;

    final vm = context.read<BusinessReservationViewModel>();
    final success = await vm.deliver(widget.establishmentId, reservation, code);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Entrega registrada correctamente.'
              : vm.errorMessage ?? 'Entrega rechazada.',
        ),
      ),
    );
  }

  Future<void> _deliver(BusinessReservation reservation) async {
    String code = '';

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmar entrega'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Código de recogida'),
          onChanged: (value) => code = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, code.trim()),
            child: const Text('Validar entrega'),
          ),
        ],
      ),
    );

    if (!mounted || result == null) return;

    final vm = context.read<BusinessReservationViewModel>();

    final success = await vm.deliver(
      widget.establishmentId,
      reservation,
      result,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Entrega registrada correctamente.'
              : vm.errorMessage ?? 'Entrega rechazada.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BusinessReservationViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reservas recibidas'),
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
                if (vm.isSaving) const LinearProgressIndicator(),
                Expanded(
                  child: vm.reservations.isEmpty
                      ? const Center(child: Text('No hay reservas recibidas.'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: vm.reservations.length,
                          itemBuilder: (context, index) {
                            final r = vm.reservations[index];
                            final now = vm.now;

                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Reserva ${r.id.substring(0, 8)}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    Text('Estado: ${_status(r.statusAt(now))}'),
                                    Text(
                                      'Total: \$${r.total.toStringAsFixed(2)}',
                                    ),
                                    Text('Recogida: ${_date(r.pickupStart)}'),
                                    Text('Hasta: ${_date(r.pickupEnd)}'),
                                    if (r.canManageAt(now)) ...[
                                      if (vm.canManage && r.readyAt == null)
                                        OutlinedButton.icon(
                                          onPressed: vm.isSaving
                                              ? null
                                              : () => _changeStatus(r, false),
                                          icon: const Icon(Icons.check_circle),
                                          label: const Text(
                                            'Marcar como lista',
                                          ),
                                        ),
                                      if (vm.canManage)
                                        OutlinedButton.icon(
                                          onPressed: vm.isSaving
                                              ? null
                                              : () => _changeStatus(r, true),
                                          icon: const Icon(
                                            Icons.cancel_outlined,
                                          ),
                                          label: const Text('Cancelar reserva'),
                                        ),

                                      OutlinedButton.icon(
                                        onPressed:
                                            vm.isSaving || !r.canDeliverAt(now)
                                            ? null
                                            : () => _scan(r),
                                        icon: const Icon(Icons.qr_code_scanner),
                                        label: const Text('Escanear QR'),
                                      ),

                                      const SizedBox(height: 12),
                                      FilledButton.icon(
                                        onPressed:
                                            vm.isSaving || !r.canDeliverAt(now)
                                            ? null
                                            : () => _deliver(r),
                                        icon: const Icon(Icons.verified),
                                        label: const Text('Confirmar entrega'),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
