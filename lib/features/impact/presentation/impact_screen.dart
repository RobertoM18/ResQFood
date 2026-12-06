import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'impact_view_model.dart';

class ImpactScreen extends StatefulWidget {
  const ImpactScreen({super.key, this.establishmentId});

  final String? establishmentId;

  @override
  State<ImpactScreen> createState() => _ImpactScreenState();
}

class _ImpactScreenState extends State<ImpactScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  void _load() {
    context.read<ImpactViewModel>().load(
      establishmentId: widget.establishmentId,
    );
  }

  Widget metric(String title, String value, IconData icon) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(20),
        leading: Icon(icon, size: 36),
        title: Text(title),
        subtitle: Text(
          value,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ImpactViewModel>();
    final data = vm.summary;
    final business = widget.establishmentId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(business ? 'Estadísticas' : 'Mi impacto'),
        actions: [
          IconButton(
            onPressed: vm.isLoading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : vm.errorMessage != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(vm.errorMessage!),
                  TextButton(onPressed: _load, child: const Text('Reintentar')),
                ],
              ),
            )
          : data == null
          ? const Center(child: Text('Sin datos'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Resultados basados en reservas entregadas.'),
                const SizedBox(height: 16),
                metric(
                  'Productos rescatados',
                  '${data.rescuedUnits}',
                  Icons.eco_outlined,
                ),
                metric(
                  'Reservas entregadas',
                  '${data.deliveredReservations}',
                  Icons.task_alt,
                ),
                if (business)
                  metric(
                    'Valor de ventas entregadas',
                    '\$${data.revenue.toStringAsFixed(2)}',
                    Icons.storefront,
                  )
                else
                  metric(
                    'Ahorro económico',
                    '\$${data.savings.toStringAsFixed(2)}',
                    Icons.savings_outlined,
                  ),
                if (business) ...[
                  metric(
                    'Ofertas agotadas',
                    '${data.exhaustedOffers}',
                    Icons.inventory_2_outlined,
                  ),
                  metric(
                    'Reservas no recogidas',
                    '${data.uncollectedReservations}',
                    Icons.event_busy,
                  ),
                ],
                if (!business)
                  OutlinedButton(
                    onPressed: () => context.push('/reservations'),
                    child: const Text('Historial de actividad'),
                  ),
                if (business) const Text('Valor registrado. Pago presencial.'),
              ],
            ),
    );
  }
}
