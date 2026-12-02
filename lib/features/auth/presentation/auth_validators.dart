abstract final class AuthValidators {
  static String? email(String? value) {
    final text = value?.trim() ?? '';
    return text.length <= 254 &&
            RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text)
        ? null
        : 'Ingresa un correo válido.';
  }

  static String? password(String? value) =>
      value == null || value.isEmpty ? 'Ingresa tu contraseña.' : null;
  static String? newPassword(String? value) => (value?.length ?? 0) < 12
      ? 'Usa al menos 12 caracteres.'
      : value!.length > 128
      ? 'Usa como máximo 128 caracteres.'
      : null;
  static String? name(String? value) => (value?.trim().isEmpty ?? true)
      ? 'Ingresa tu nombre.'
      : value!.trim().length > 120
      ? 'Usa como máximo 120 caracteres.'
      : null;
  static String? phone(String? value) => (value?.trim().length ?? 0) > 30
      ? 'Usa como máximo 30 caracteres.'
      : null;
}
