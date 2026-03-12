import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:zenith/core/supabase.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final _client  = SupabaseConfig.client;
  final _storage = const FlutterSecureStorage();

  /// Sign up with email and password.
  Future<AuthResponse> signUp(String email, String password) async {
    try {
      final res = await _client.auth.signUp(email: email, password: password);
      await _persistToken(res.session);
      return res;
    } catch (e) {
      rethrow;
    }
  }

  /// Sign in with email and password.
  Future<AuthResponse> signIn(String email, String password) async {
    try {
      final res = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      await _persistToken(res.session);
      return res;
    } catch (e) {
      rethrow;
    }
  }

  /// Sign out and clear stored token.
  Future<void> signOut() async {
    await _client.auth.signOut();
    await _storage.delete(key: 'supabase_access_token');
  }

  /// Current session (may be null if not logged in).
  Session? get currentSession => _client.auth.currentSession;

  /// Stream of auth state changes — use in GoRouter to react to login/logout.
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  // ─── Private ──────────────────────────────────────────────────────────────

  Future<void> _persistToken(Session? session) async {
    if (session != null) {
      await _storage.write(
        key: 'supabase_access_token',
        value: session.accessToken,
      );
    }
  }
}
