import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/section_header.dart';
import 'auth_view_model.dart';
import 'auth_validators.dart';

enum AuthFormKind { login, register, verify, recover, reset }

class AuthFormScreen extends StatefulWidget {
  const AuthFormScreen({super.key, required this.kind});
  final AuthFormKind kind;
  @override
  State<AuthFormScreen> createState() => _AuthFormScreenState();
}

class _AuthFormScreenState extends State<AuthFormScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _name = TextEditingController();
  bool _showPassword = false;
  @override
  void initState() {
    super.initState();
    final vm = context.read<AuthViewModel>();
    if (widget.kind == AuthFormKind.verify) {
      _email.text = vm.confirmationEmail ?? '';
    }
  }

  @override
  void dispose() {
    for (final controller in [_email, _password, _confirm, _name]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final vm = context.read<AuthViewModel>();
    final ok = await switch (widget.kind) {
      AuthFormKind.login => vm.signIn(_email.text, _password.text),
      AuthFormKind.register => vm.register(
        _email.text,
        _password.text,
        _name.text,
      ),
      AuthFormKind.verify => vm.resend(_email.text),
      AuthFormKind.recover => vm.recover(_email.text),
      AuthFormKind.reset => vm.changePassword(_password.text),
    };
    if (!mounted) return;
    if (ok &&
        widget.kind == AuthFormKind.register &&
        vm.confirmationEmail != null) {
      _password.clear();
      _confirm.clear();
      context.go('/verify-email');
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    final kind = widget.kind;
    final title = switch (kind) {
      AuthFormKind.login => 'Inicia sesión',
      AuthFormKind.register => 'Crea tu cuenta',
      AuthFormKind.verify => 'Verifica tu correo',
      AuthFormKind.recover => 'Recupera tu contraseña',
      AuthFormKind.reset => 'Elige una nueva contraseña',
    };
    final hasPassword = const [
      AuthFormKind.login,
      AuthFormKind.register,
      AuthFormKind.reset,
    ].contains(kind);
    final newPassword = kind != AuthFormKind.login;
    return AppScaffold(
      title: title,
      centerTitle: true,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: AutofillGroup(
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader(
                    title: title,
                    centered: true,
                    subtitle: switch (kind) {
                      AuthFormKind.verify => 'Abre el enlace enviado a tu correo. Si ya lo confirmaste, puedes iniciar sesión. No compartas el enlace.',
                      AuthFormKind.recover => 'Te enviaremos un enlace seguro para restablecer tu contraseña.',
                      AuthFormKind.register =>
                        'Únete a ResQFood y empieza por crear tu perfil.',
                      AuthFormKind.reset => 'Usa una contraseña larga y diferente de las anteriores.',
                      _ => 'Bienvenido de nuevo a ResQFood.',
                    },
                  ),
                  const SizedBox(height: 24),
                  if (kind == AuthFormKind.register) ...[
                    AppTextField(
                      label: 'Nombre',
                      controller: _name,
                      validator: AuthValidators.name,
                      enabled: !vm.busy,
                      autofillHints: const [AutofillHints.name],
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (kind != AuthFormKind.reset) ...[
                    AppTextField(
                      label: 'Correo electrónico',
                      controller: _email,
                      validator: AuthValidators.email,
                      enabled: !vm.busy,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (hasPassword) ...[
                    AppTextField(
                      label: newPassword ? 'Nueva contraseña' : 'Contraseña',
                      controller: _password,
                      validator: newPassword
                          ? AuthValidators.newPassword
                          : AuthValidators.password,
                      obscureText: !_showPassword,
                      enabled: !vm.busy,
                      autofillHints: [
                        newPassword
                            ? AutofillHints.newPassword
                            : AutofillHints.password,
                      ],
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () =>
                            setState(() => _showPassword = !_showPassword),
                        child: Text(
                          _showPassword
                              ? 'Ocultar contraseña'
                              : 'Mostrar contraseña',
                        ),
                      ),
                    ),
                    if (newPassword) ...[
                      AppTextField(
                        label: 'Confirma la contraseña',
                        controller: _confirm,
                        obscureText: !_showPassword,
                        enabled: !vm.busy,
                        validator: (v) => v != _password.text
                            ? 'Las contraseñas no coinciden.'
                            : AuthValidators.newPassword(v),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ],
                  AuthFeedback(vm: vm),
                  AppButton(
                    label: switch (kind) {
                      AuthFormKind.login => 'Entrar',
                      AuthFormKind.register => 'Crear cuenta',
                      AuthFormKind.verify => 'Reenviar confirmación',
                      AuthFormKind.recover => 'Enviar enlace',
                      AuthFormKind.reset => 'Guardar contraseña',
                    },
                    isLoading: vm.busy,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 12),
                  if (kind == AuthFormKind.login) ...[
                    TextButton(
                      onPressed: vm.busy
                          ? null
                          : () {
                              vm.clearFeedback();
                              context.go('/recover');
                            },
                      child: const Text('Olvidé mi contraseña'),
                    ),
                    TextButton(
                      onPressed: vm.busy
                          ? null
                          : () {
                              vm.clearFeedback();
                              context.go('/register');
                            },
                      child: const Text('Crear una cuenta'),
                    ),
                  ] else if (kind == AuthFormKind.reset)
                    TextButton(
                      onPressed: vm.busy ? null : vm.signOut,
                      child: const Text('Cancelar y cerrar sesión'),
                    )
                  else
                    TextButton(
                      onPressed: vm.busy
                          ? null
                          : () {
                              vm.clearFeedback();
                              context.go('/login');
                            },
                      child: const Text('Ir a iniciar sesión'),
                    ),
                  TextButton(
                    onPressed: vm.busy ? null : () => context.go('/'),
                    child: const Text('Volver al inicio'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AuthFeedback extends StatelessWidget {
  const AuthFeedback({super.key, required this.vm});
  final AuthViewModel vm;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (vm.failure != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Semantics(
            liveRegion: true,
            child: Text(
              vm.failure!.message,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ),
      if (vm.message != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Semantics(liveRegion: true, child: Text(vm.message!)),
        ),
    ],
  );
}
