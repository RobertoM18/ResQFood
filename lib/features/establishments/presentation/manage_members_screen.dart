import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'establishment_view_model.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/app_error_state.dart';

class ManageMembersScreen extends StatelessWidget {
  const ManageMembersScreen({super.key, required this.establishmentId});

  final String establishmentId;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EstablishmentViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Mi membresía')),
      body: vm.isLoading
          ? const Center(child: AppLoading())
          : vm.failure != null
          ? Center(
              child: AppErrorState(
                failure: vm.failure!,
                onRetry: () => vm.loadMembers(establishmentId),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Las membresías son administradas por personal autorizado.',
                ),
                const SizedBox(height: 16),
                if (vm.members.isEmpty)
                  const Text('No hay membresías disponibles.'),
                for (final member in vm.members)
                  if (member.establishmentId == establishmentId)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.person),
                        title: Text(member.profile?.fullName ?? 'Usuario'),
                        subtitle: Text(member.role.name.toUpperCase()),
                      ),
                    ),
              ],
            ),
    );
  }
}
