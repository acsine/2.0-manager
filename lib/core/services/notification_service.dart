import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:http/http.dart' as http;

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
    OneSignal.Notifications.requestPermission(true);
    print('✅ OneSignal initialisé');
  }

  static Future<void> login(String userId) async {
    OneSignal.login(userId);
    print('✅ OneSignal login effectué pour user_id: $userId');
  }

  static Future<void> logout() async {
    OneSignal.logout();
    print('✅ OneSignal logout effectué');
  }

  static Future<void> sendPushNotification({
    required String recipientUserId,
    required String title,
    required String message,
  }) async {
    try {
      final url = Uri.parse(
        'https://notification-app-jm3r.vercel.app/v1/notification/send-push/',
      );

      final body = {
        'api_secret': _apiSecret,
        'api_key': _apiKey,
        'title': title,
        'message': message,
        'recipients': recipientUserId,
        'use_external_ids': 'true',
        'segments': '',
        'additional_data': '',
        'action_url': '',
        'ttl': '',
        'icon': '',
      };

      final response = await http.post(
        url,
        headers: {
          'accept': 'application/json',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: body,
      );

      if (response.statusCode == 200) {
        print('✅ Notification draft envoyée avec succès');
      } else {
        print('❌ Erreur d\'envoi notification: ${response.body}');
      }
    } catch (e) {
      print('❌ Exception envoi notification: $e');
    }
  }
}
