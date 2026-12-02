import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/security/session_storage.dart';
import '../domain/auth_repository.dart';

abstract interface class AuthDataSource {
  Stream<SessionEvent> get changes;
  Future<void> initialize();
  Future<Map<String, dynamic>?> currentProfile();
  Future<bool> register(String email, String password, String name);
  Future<void> signIn(String email, String password);
  Future<void> resendConfirmation(String email);
  Future<void> requestPasswordReset(String email);
  Future<void> updatePassword(String password);
  Future<void> updateProfile(String name, String? phone);
  Future<void> signOut();
  Future<void> dispose();
}

class SupabaseAuthDataSource implements AuthDataSource {
  SupabaseAuthDataSource(
    this.client,
    this.sessionStorage, {
    required this.redirectUrl,
    this.initialUri,
  });
  final SupabaseClient client;
  final SupabaseSessionStorage sessionStorage;
  final String redirectUrl;
  final Uri? initialUri;
  final _events = StreamController<SessionEvent>.broadcast();
  StreamSubscription<AuthState>? _authSubscription;
  StreamSubscription<Uri>? _linkSubscription;
  bool _initialized = false;
  Uri? _lastLink;
  @override
  Stream<SessionEvent> get changes => _events.stream;

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    _authSubscription = client.auth.onAuthStateChange.listen(
      (event) {
        _events.add(switch (event.event) {
          AuthChangeEvent.signedOut => SessionEvent.signedOut,
          AuthChangeEvent.passwordRecovery => SessionEvent.recovery,
          _ => SessionEvent.changed,
        });
      },
      onError: (Object error, StackTrace stack) =>
          _events.addError(error, stack),
    );
    if (kIsWeb) {
      await _handleLink(initialUri ?? Uri.base);
    } else {
      final links = AppLinks();
      _linkSubscription = links.uriLinkStream.listen(
        (uri) {
          unawaited(
            _handleLink(uri).catchError((Object error, StackTrace stack) {
              _events.addError(error, stack);
            }),
          );
        },
        onError: (Object error, StackTrace stack) =>
            _events.addError(error, stack),
      );
      final initial = await links.getInitialLink();
      if (initial != null) await _handleLink(initial);
    }
  }

  Future<void> _handleLink(Uri uri) async {
    final expected = Uri.parse(redirectUrl);
    if (uri.scheme != expected.scheme ||
        uri.host != expected.host ||
        uri.port != expected.port ||
        uri.path != expected.path ||
        uri.userInfo.isNotEmpty ||
        _lastLink == uri) {
      return;
    }
    final params = {
      ...uri.queryParameters,
      if (uri.fragment.isNotEmpty && !uri.fragment.startsWith('/'))
        ...Uri.splitQueryString(uri.fragment),
    };
    if (!params.containsKey('code') &&
        !params.containsKey('access_token') &&
        !params.containsKey('error')) {
      return;
    }
    if (!kIsWeb && params.containsKey('access_token')) {
      throw const AuthException(
        'Expected PKCE callback',
        code: 'flow_state_not_found',
      );
    }
    _lastLink = uri;
    // Never leave credentials or error payloads in browser history/router state.
    if (kIsWeb) {
      await SystemNavigator.routeInformationUpdated(
        uri: Uri.parse('/'),
        replace: true,
      );
    }
    try {
      await client.auth.getSessionFromUrl(uri);
    } catch (_) {
      _lastLink = null;
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>?> currentProfile() async {
    if (client.auth.currentSession == null) return null;
    if (client.auth.currentSession!.isExpired) {
      await client.auth.refreshSession();
    }
    final user = (await client.auth.getUser()).user;
    if (user == null) return null;
    final profile = await client
        .from('profiles')
        .select('id,full_name,phone,status')
        .eq('id', user.id)
        .single();
    final roles = await client
        .from('user_roles')
        .select('role')
        .eq('user_id', user.id);
    final memberships = await client
        .from('establishment_members')
        .select('role:membership_role')
        .eq('user_id', user.id);
    return {
      ...profile,
      'email': user.email ?? '',
      'roles': roles,
      'memberships': memberships,
    };
  }

  @override
  Future<bool> register(String email, String password, String name) async {
    final response = await client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': name},
      emailRedirectTo: redirectUrl,
    );
    return response.session != null;
  }

  @override
  Future<void> signIn(String email, String password) async {
    await client.auth.signInWithPassword(email: email, password: password);
  }

  @override
  Future<void> resendConfirmation(String email) async {
    await client.auth.resend(
      type: OtpType.signup,
      email: email,
      emailRedirectTo: redirectUrl,
    );
  }

  @override
  Future<void> requestPasswordReset(String email) =>
      client.auth.resetPasswordForEmail(email, redirectTo: redirectUrl);
  @override
  Future<void> updatePassword(String password) async {
    await client.auth.updateUser(UserAttributes(password: password));
  }

  @override
  Future<void> updateProfile(String name, String? phone) async {
    final user = (await client.auth.getUser()).user;
    if (user == null) {
      throw const AuthException('Session missing', code: 'session_not_found');
    }
    await client
        .from('profiles')
        .update({'full_name': name, 'phone': phone})
        .eq('id', user.id)
        .select('id')
        .single();
  }

  @override
  Future<void> signOut() async {
    try {
      await client.auth.signOut(scope: SignOutScope.local);
    } finally {
      // SDK persistence listeners are async. Explicitly await deletion on logout.
      await sessionStorage.removePersistedSession();
    }
  }

  @override
  Future<void> dispose() async {
    await _linkSubscription?.cancel();
    await _authSubscription?.cancel();
    await _events.close();
  }
}
