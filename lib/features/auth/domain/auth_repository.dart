class AuthProfile {
  const AuthProfile({
    required this.id,
    required this.email,
    required this.name,
    required this.phone,
    required this.roles,
    required this.memberRoles,
  });
  final String id;
  final String email;
  final String name;
  final String? phone;
  final Set<String> roles;
  final Set<String> memberRoles;
  String get initialRoute => roles.contains('admin')
      ? '/account/admin'
      : memberRoles.isNotEmpty
      ? '/account/business'
      : '/discover';
}

enum SessionEvent { changed, signedOut, recovery }

abstract interface class AuthRepository {
  Stream<SessionEvent> get changes;
  Future<void> initialize();
  Future<AuthProfile?> currentProfile();
  Future<bool> register(String email, String password, String name);
  Future<void> signIn(String email, String password);
  Future<void> resendConfirmation(String email);
  Future<void> requestPasswordReset(String email);
  Future<void> updatePassword(String password);
  Future<void> updateProfile(String name, String? phone);
  Future<void> signOut();
  Future<void> dispose();
}
