import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static const String supabaseUrl = 'https://sbjvjwezutuzmsunqdxs.supabase.co';

  static const String supabaseAnonKey =
      'sb_publishable_iMbIibAGJ7ofTTOkCaPpgw_nwtzymhI';

  static Future<void> init() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce, // 🔥 VERY IMPORTANT
      ),
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
  static GoTrueClient get auth => client.auth;
  static SupabaseQueryBuilder get tasks => client.from('tasks');
  static User? get currentUser => auth.currentUser;
}
