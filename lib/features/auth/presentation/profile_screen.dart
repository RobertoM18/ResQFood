import '../../../core/services/notification_service.dart';

import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_bottom_navigation.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/section_header.dart';
import 'auth_view_model.dart';
import 'auth_form_screen.dart';
import 'auth_validators.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: context.read<AuthViewModel>().profile!.name,
  );
  late final _phone = TextEditingController(
    text: context.read<AuthViewModel>().profile!.phone,
  );
  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    final profile = vm.profile;
    if (profile == null) return const SizedBox.shrink();
    return AppScaffold(
      title: 'Mi perfil',
      centerTitle: true,
      bottomNavigationBar: const AppBottomNavigation(fallbackPath: '/account'),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: 'Hola, ${profile.name}',
                  subtitle: profile.email,
                  centered: true,
                ),
                const SizedBox(height: 16),
                Text(
                  profile.roles.contains('admin')
                      ? 'Acceso autorizado: administración'
                      : profile.memberRoles.isNotEmpty
                      ? 'Acceso autorizado: equipo de establecimiento'
                      : 'Acceso autorizado: consumidor',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Explora establecimientos, productos y ofertas disponibles desde el catálogo.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                AppTextField(
                  label: 'Nombre',
                  controller: _name,
                  validator: AuthValidators.name,
                  enabled: !vm.busy,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Teléfono (opcional)',
                  controller: _phone,
                  validator: AuthValidators.phone,
                  keyboardType: TextInputType.phone,
                  enabled: !vm.busy,
                ),
                const SizedBox(height: 20),
                if (profile.memberRoles.isNotEmpty) ...[
                  AppButton(
                    label: 'Panel comercial',
                    onPressed: () =>
                        context.push('/account/business/establishments'),
                  ),
                  const SizedBox(height: 12),
                ],
                OutlinedButton.icon(
                  onPressed: () => context.push('/account/impact'),
                  icon: const Icon(Icons.eco_outlined),
                  label: const Text('Mi impacto'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => context.push('/account/map'),
                  icon: const Icon(Icons.map_outlined),
                  label: const Text('Establecimientos cercanos'),
                ),
                const SizedBox(height: 12),
                if (NotificationService.instance.supported) ...[
                  OutlinedButton.icon(
                    icon: const Icon(Icons.notifications_active),
                    label: const Text('Activar recordatorios'),
                    onPressed: () async {
                      final ok = await NotificationService.instance
                          .setReminders(true);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? 'Recordatorios activados'
                                : 'Permiso no concedido',
                          ),
                        ),
                      );
                    },
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.notifications_off),
                    label: const Text('Desactivar recordatorios'),
                    onPressed: () async {
                      await NotificationService.instance.setReminders(false);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Recordatorios desactivados'),
                        ),
                      );
                    },
                  ),
                ],
                AuthFeedback(vm: vm),
                AppButton(
                  label: 'Guardar perfil',
                  isLoading: vm.busy,
                  onPressed: () {
                    if (_form.currentState!.validate()) {
                      vm.saveProfile(_name.text, _phone.text);
                    }
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: vm.busy
                      ? null
                      : () async {
                          try {
                            await NotificationService.instance.setReminders(
                              false,
                            );
                          } catch (_) {
                            // Notification failures must not prevent signing out.
                          }
                          await vm.signOut();
                        },
                  child: const Text('Cerrar sesión'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
