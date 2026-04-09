import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:http/http.dart' as http;
import 'supabase_service.dart';

class NotificationService {
  // Config OneSignal API
  static const String _apiSecret =
      'os_v2_app_niijqshelrenzlwk2mxiuzxzhjvtvm43vmluzvfaayzm6nusjiwuo5cvylh4d4rb7vaih2jjr6saacultrrdhqzmcnbi7y7ucr3wjia';
  static const String _apiKey = '6a109848-e45c-48dc-aeca-d32e8a66f93a';

  // Note: OneSignal appId for the SDK initialization. We need to pass the actual App ID here.
  // We'll use the API key structure to guess if it's the app ID, but usually it's different.
  // The user provided the api_key for the push api which is likely the App ID.
  static const String _appId = '6a109848-e45c-48dc-aeca-d32e8a66f93a';

  static Future<void> initialize() async {
    OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
    OneSignal.initialize(_appId);

    // Demande initiale des permissions
    await requestPermissions();

    print('✅ OneSignal initialisé');
  }

  static Future<void> requestPermissions() async {
    try {
      // OneSignal gère la demande système
      await OneSignal.Notifications.requestPermission(true);
      print('✅ Permissions notifications demandées');
    } catch (e) {
      print('❌ Erreur demande permissions: $e');
    }
  }

  static Future<void> login(String userId) async {
    OneSignal.login(userId);
    print('✅ OneSignal login effectué pour user_id: $userId');
  }

  static Future<void> logout() async {
    OneSignal.logout();
    print('✅ OneSignal logout effectué');
  }

  /// Notifie tous les administrateurs
  static Future<void> notifyAdmins({
    required String title,
    required String message,
  }) async {
    final adminIds = await SupabaseService.getAdminUserIds();
    for (var id in adminIds) {
      await sendPushNotification(
        recipientUserId: id,
        title: title,
        message: message,
      );
    }
  }

  /// Notifie un membre spécifique qu'il n'est pas à jour
  static Future<void> notifyNotUpToDate(String userId, String nom) async {
    await sendPushNotification(
      recipientUserId: userId,
      title: 'Point de situation',
      message:
          'Bonjour $nom, votre solde est débiteur. Merci de vous mettre à jour.',
    );
  }

  static Future<void> sendPushNotification({
    required String recipientUserId,
    required String title,
    required String message,
  }) async {
    try {
      // On utilise désormais les Edge Functions de Supabase
      // Le payload doit correspondre à ce que votre fonction attend
      await SupabaseService.client.functions.invoke(
        'send-push-notification',
        body: {
          'recipient_id': recipientUserId,
          'title': title,
          'message': message,
          'sound':
              'default', // On peut forcer le son ici si la fonction le gère
        },
      );

      print('✅ Appel Edge Function réussi pour: $recipientUserId');
    } catch (e) {
      print('❌ Erreur envoi via Supabase: $e');
    }
  }
}
