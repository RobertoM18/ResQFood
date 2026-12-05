import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'establishment_view_model.dart';
import '../domain/establishment.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';

class MyEstablishmentsScreen extends StatefulWidget {
  const MyEstablishmentsScreen({super.key});

  @override
  State<MyEstablishmentsScreen> createState() => _MyEstablishmentsScreenState();
}

class _MyEstablishmentsScreenState extends State<MyEstablishmentsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EstablishmentViewModel>().loadMyEstablishments();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis establecimientos')),
      body: Consumer<EstablishmentViewModel>(
        builder: (context, vm, _) {
          if (vm.isLoading && vm.establishments.isEmpty) {
            return const AppLoading();
          }
          if (vm.failure != null) {
            return AppErrorState(
              failure: vm.failure!,
              onRetry: () => vm.loadMyEstablishments(),
            );
          }
          if (vm.establishments.isEmpty) {
            return AppEmptyState(
              icon: Icons.storefront,
              title: 'Sin establecimientos',
              message: 'Aún no tienes establecimientos registrados.',
            );
          }
          return RefreshIndicator(
            onRefresh: () => vm.loadMyEstablishments(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: vm.establishments.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final est = vm.establishments[index];
                return _EstablishmentCard(establishment: est);
              },
            ),
          );
        },
      ),
    );
  }
}

class _EstablishmentCard extends StatelessWidget {
  const _EstablishmentCard({required this.establishment});
  final Establishment establishment;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _navigateToDetail(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (establishment.imageUrl != null)
              Image.network(
                establishment.imageUrl!,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox(height: 160),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          establishment.name,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      _StatusChip(status: establishment.status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    establishment.address,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (establishment.phone != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.phone,
                          size: 16,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          establishment.phone!,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _navigateToDetail(BuildContext context) async {
    final vm = context.read<EstablishmentViewModel>();

    await context.push('/account/business/establishments/${establishment.id}');

    if (!context.mounted) return;

    await vm.loadMyEstablishments();
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case 'approved':
        color = Colors.green;
        break;
      case 'pending':
        color = Colors.orange;
        break;
      case 'suspended':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }
    return Chip(
      label: Text(
        status.toUpperCase(),
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
      ),
      backgroundColor: color.withValues(alpha: 0.1),
      side: BorderSide(color: color),
      labelStyle: TextStyle(color: color),
      visualDensity: VisualDensity.compact,
    );
  }
}
