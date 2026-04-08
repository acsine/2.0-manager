import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/supabase_service.dart';
import '../../core/services/version_service.dart';
import '../../core/widgets/update_dialog.dart';
import '../../routes/app_routes.dart';

class SplashView extends StatefulWidget {
  const SplashView({Key? key}) : super(key: key);

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    // 1. Vérifier la version
    try {
      final config = await VersionService.getUpdateConfig();
      if (config != null && config['status'] != UpdateStatus.none) {
        await showDialog(
          context: context,
          barrierDismissible: config['status'] != UpdateStatus.mandatory,
          builder: (context) => UpdateDialog(
            status: config['status'],
            latestVersion: config['latest'],
            downloadUrl: config['url'],
          ),
        );
        
        // Si c'est obligatoire, on s'arrête ici (le dialogue ne se ferme pas)
        if (config['status'] == UpdateStatus.mandatory) return;
      }
    } catch (e) {
      print('DEBUG: Version check failed: $e');
    }

    await Future.delayed(const Duration(seconds: 1));

    if (!SupabaseService.isAuthenticated) {
      Get.offAllNamed(AppRoutes.LOGIN);
      return;
    }

    // Vérifier si le membre est validé
    final userId = SupabaseService.currentUser?.id;
    if (userId != null) {
      try {
        final membre = await SupabaseService.client
            .from('membres')
            .select('est_valide')
            .eq('user_id', userId)
            .maybeSingle();

        if (membre != null && membre['est_valide'] == false) {
          Get.offAllNamed(AppRoutes.PENDING_VALIDATION);
          return;
        }
      } catch (_) {}
    }

    Get.offAllNamed(AppRoutes.HOME);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.sports_soccer,
                size: 60,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'CHAMPERLIN',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Association Sportive',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
