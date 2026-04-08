import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/supabase_service.dart';
import '../../routes/app_routes.dart';

class PendingValidationView extends StatelessWidget {
  const PendingValidationView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.hourglass_top,
                  size: 50,
                  color: Colors.orange.shade700,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'En attente de validation',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade800,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Ton inscription a été enregistrée avec succès !\n\n'
                'Un administrateur doit valider ton compte avant que tu puisses accéder à l\'application.\n\n'
                'Tu recevras une notification une fois ton compte activé.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    // Vérifier si le compte est maintenant validé
                    final userId = SupabaseService.currentUser?.id;
                    if (userId == null) {
                      Get.offAllNamed(AppRoutes.LOGIN);
                      return;
                    }
                    final membre = await SupabaseService.client
                        .from('membres')
                        .select('est_valide')
                        .eq('user_id', userId)
                        .maybeSingle();
                    if (membre != null && membre['est_valide'] == true) {
                      Get.offAllNamed(AppRoutes.HOME);
                    } else {
                      Get.snackbar(
                        'Patience',
                        'Ton compte n\'est pas encore validé.',
                        backgroundColor: Colors.orange.shade100,
                      );
                    }
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Vérifier mon statut'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: TextButton(
                  onPressed: () async {
                    await SupabaseService.client.auth.signOut();
                    Get.offAllNamed(AppRoutes.LOGIN);
                  },
                  child: const Text(
                    'Se déconnecter',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
