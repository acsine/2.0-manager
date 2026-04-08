import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

enum UpdateStatus { none, recommended, mandatory }

class VersionService {
  static Future<Map<String, dynamic>?> getUpdateConfig() async {
    try {
      final response = await SupabaseService.client
          .from('app_config')
          .select()
          .order('id', ascending: false)
          .limit(1)
          .maybeSingle()
          .timeout(const Duration(seconds: 5));
      
      if (response == null) return null;

      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;
      final latestVersion = response['latest_version'] as String;
      final isMandatory = response['is_mandatory'] as bool? ?? false;

      if (_isVersionNewer(currentVersion, latestVersion)) {
        return {
          'status': isMandatory ? UpdateStatus.mandatory : UpdateStatus.recommended,
          'url': response['download_url'] ?? 'https://github.com/acsine/2.0-manager',
          'latest': latestVersion,
        };
      }
      
      return {'status': UpdateStatus.none};
    } catch (e) {
      print('DEBUG: VersionService error: $e');
      return null;
    }
  }

  static bool _isVersionNewer(String current, String latest) {
    if (current == latest) return false;
    
    final currentParts = current.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final latestParts = latest.split('.').map((e) => int.tryParse(e) ?? 0).toList();

    for (var i = 0; i < latestParts.length; i++) {
      final currentVal = i < currentParts.length ? currentParts[i] : 0;
      if (latestParts[i] > currentVal) return true;
      if (latestParts[i] < currentVal) return false;
    }
    
    return false;
  }
}
