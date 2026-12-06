import 'package:go_router/go_router.dart';

import '../../auth/presentation/auth_view_model.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'establishment_view_model.dart';
import '../domain/establishment.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/app_error_state.dart';
import 'edit_establishment_screen.dart';
import 'manage_members_screen.dart';

class EstablishmentDetailScreen extends StatefulWidget {
  final String establishmentId;
  const EstablishmentDetailScreen({super.key, required this.establishmentId});

  @override
  State<EstablishmentDetailScreen> createState() =>
      _EstablishmentDetailScreenState();
}

class _EstablishmentDetailScreenState extends State<EstablishmentDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<EstablishmentViewModel>();
      vm.loadEstablishment(widget.establishmentId);
      vm.loadMembers(widget.establishmentId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<EstablishmentViewModel>(
      builder: (context, vm, _) {
        final est = vm.selectedEstablishment;
        final userId = context.watch<AuthViewModel>().profile?.id;
        final canEdit =
            userId != null && vm.canEdit(userId, widget.establishmentId);
        if (vm.isLoading && est == null) {
          return const Scaffold(body: AppLoading());
        }
        if (vm.failure != null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detalle')),
            body: AppErrorState(
              failure: vm.failure!,
              onRetry: () {
                vm.loadEstablishment(widget.establishmentId);
                vm.loadMembers(widget.establishmentId);
              },
            ),
          );
        }
        if (est == null) {
          return const Scaffold(
            body: Center(child: Text('Establecimiento no encontrado')),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(est.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: canEdit ? () => _navigateToEdit(context, est) : null,
                tooltip: 'Editar perfil',
              ),
              IconButton(
                icon: const Icon(Icons.people),
                onPressed: () => _navigateToMembers(context, est.id),
                tooltip: 'Consultar membresía',
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () async {
              await vm.loadEstablishment(widget.establishmentId);
              await vm.loadMembers(widget.establishmentId);
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (est.imageUrl != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        est.imageUrl!,
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox(height: 200),
                      ),
                    ),
                  const SizedBox(height: 16),
                  _InfoRow(
                    icon: Icons.location_on,
                    label: 'Dirección',
                    value: est.address,
                  ),
                  if (est.phone != null)
                    _InfoRow(
                      icon: Icons.phone,
                      label: 'Teléfono',
                      value: est.phone!,
                    ),
                  _InfoRow(
                    icon: Icons.calendar_today,
                    label: 'Creado',
                    value: _formatDate(est.createdAt),
                  ),
                  _InfoRow(
                    icon: Icons.update,
                    label: 'Actualizado',
                    value: _formatDate(est.updatedAt),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.edit),
                          label: const Text('Editar perfil'),
                          onPressed: canEdit
                              ? () => _navigateToEdit(context, est)
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          icon: const Icon(Icons.people),
                          label: const Text('Consultar membresía'),
                          onPressed: () => _navigateToMembers(context, est.id),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.inventory_2_outlined),
                      label: const Text('Gestionar productos'),
                      onPressed: () => context.push(
                        '/account/business/establishments/${est.id}/products',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.local_offer_outlined),
                      label: const Text('Gestionar ofertas'),
                      onPressed: () => context.push(
                        '/account/business/establishments/${est.id}/offers',
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.receipt_long),
                      label: const Text('Gestionar reservas'),
                      onPressed: () => context.push(
                        '/account/business/establishments/${est.id}/reservations',
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.bar_chart),
                      label: const Text('Estadísticas'),
                      onPressed: () => context.push(
                        '/account/business/establishments/${est.id}/impact',
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Miembros',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  if (vm.members.isEmpty)
                    const Text('No hay miembros registrados.')
                  else
                    ...vm.members.map((m) => _MemberTile(member: m)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _navigateToEdit(BuildContext context, Establishment est) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<EstablishmentViewModel>(),
          child: EditEstablishmentScreen(establishment: est),
        ),
      ),
    );
  }

  void _navigateToMembers(BuildContext context, String establishmentId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<EstablishmentViewModel>(),
          child: ManageMembersScreen(establishmentId: establishmentId),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(value, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({required this.member});
  final EstablishmentMember member;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(
            member.profile?.fullName.isNotEmpty == true
                ? member.profile!.fullName[0].toUpperCase()
                : '?',
          ),
        ),
        title: Text(member.profile?.fullName ?? 'Usuario desconocido'),
        subtitle: Text(member.profile?.phone ?? 'Sin teléfono'),
        trailing: Chip(
          label: Text(member.role.name.toUpperCase()),
          backgroundColor: _roleColor(member.role).withValues(alpha: 0.1),
          labelStyle: TextStyle(color: _roleColor(member.role), fontSize: 10),
        ),
      ),
    );
  }

  Color _roleColor(EstablishmentRole role) {
    switch (role) {
      case EstablishmentRole.owner:
        return Colors.purple;
      case EstablishmentRole.manager:
        return Colors.blue;
      case EstablishmentRole.staff:
        return Colors.green;
    }
  }
}
