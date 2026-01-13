import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mini_taskhub/core/supabase_client.dart';

class AuthService {
  static final _auth = SupabaseService.auth;

  static Future<AuthResponse> signUp(String email, String password) async {
    try {
      final response = await _auth.signUp(email: email, password: password);
      return response;
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Sign up failed');
    }
  }

  static Future<AuthResponse> signIn(String email, String password) async {
    try {
      final response = await _auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response;
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Sign in failed');
    }
  }

  static Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Sign out failed');
    }
  }

  static User? get currentUser => SupabaseService.currentUser;

  static Stream<AuthState> get authStateChanges => _auth.onAuthStateChange;
}
