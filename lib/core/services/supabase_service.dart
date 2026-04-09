import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static late SupabaseClient client;

  static Future<void> initialize() async {
    // These should be replaced with actual credentials when available
    await Supabase.initialize(
      url: 'https://blrcrojkmotokxaumbxq.supabase.co',
      anonKey: 'sb_publishable_V37POE62kX8XUKIHiHGCsw_I0vi1-Yz',
    );

    client = Supabase.instance.client;
    print('✅ Supabase initialisé');
  }

  static SupabaseClient get instance => client;

  // Auth helpers
  static User? get currentUser => client.auth.currentUser;
  static bool get isAuthenticated => currentUser != null;

  // Stream d'authentification
  static Stream<AuthState> get authStateChanges =>
      client.auth.onAuthStateChange;

  /// Récupère les user_id de tous les admins et super_admins
  static Future<List<String>> getAdminUserIds() async {
    try {
      final res = await client
          .from('membres')
          .select('user_id')
          .inFilter('role', ['admin', 'super_admin']);
      
      return (res as List)
          .where((m) => m['user_id'] != null)
          .map((m) => m['user_id'] as String)
          .toList();
    } catch (e) {
      print('Erreur getAdminUserIds: $e');
      return [];
    }
  }
}
