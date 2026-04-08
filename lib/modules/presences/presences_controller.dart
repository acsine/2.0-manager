import 'package:get/get.dart';
import '../../core/services/supabase_service.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../dashboard/home_controller.dart';

class PresencesController extends GetxController {
  final isLoading = false.obs;
  final isSaving = false.obs;
  final membres = <Map<String, dynamic>>[].obs;
  final presences = <String, String>{}.obs;
  RealtimeChannel? _channel;

  int get semaineActuelle => _weekNumber(DateTime.now());
  int get anneeActuelle => DateTime.now().year;

  final homeController = Get.find<HomeController>();
  bool get peutVoirTout => homeController.membreCurrent.value?.peutVoirToutPresence ?? false;
  String? get currentMembreId => homeController.membreCurrent.value?.id;

  int _weekNumber(DateTime date) {
    final startOfYear = DateTime(date.year, 1, 1);
    return ((date.difference(startOfYear).inDays + startOfYear.weekday - 1) / 7)
        .ceil();
  }

  @override
  void onInit() {
    super.onInit();
    loadData();
    _setupRealtime();
  }

  void _setupRealtime() {
    _channel = SupabaseService.client
        .channel('public:presences_list')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'presences',
          callback: (_) => loadData(),
        )
        .subscribe();
  }

  @override
  void onClose() {
    _channel?.unsubscribe();
    super.onClose();
  }

  Future<void> loadData() async {
    try {
      isLoading.value = true;
      final membresResp = await SupabaseService.client
          .from('membres')
          .select('id, nom, prenom')
          .eq('est_actif', true)
          .order('nom');
      membres.value = List<Map<String, dynamic>>.from(membresResp);

      // Initialiser tous à "present" par défaut
      final defaultPresences = <String, String>{};
      for (final m in membres) {
        defaultPresences[m['id'] as String] = 'present';
      }

      // Charger présences existantes pour cette semaine
      final existingResp = await SupabaseService.client
          .from('presences')
          .select('membre_id, statut_presence')
          .eq('semaine', semaineActuelle)
          .eq('annee', anneeActuelle);

      for (final p in existingResp as List) {
        defaultPresences[p['membre_id'] as String] =
            p['statut_presence'] as String;
      }
      presences.value = defaultPresences;
    } catch (e) {
      Get.snackbar(
        'Erreur chargement',
        e.toString(),
        duration: const Duration(seconds: 6),
      );
    } finally {
      isLoading.value = false;
    }
  }

  void setPresence(String membreId, String statut) {
    presences[membreId] = statut;
  }

  Future<void> sauvegarderPresences() async {
    try {
      isSaving.value = true;
      final batch = presences.entries
          .map(
            (e) => {
              'membre_id': e.key,
              'semaine': semaineActuelle,
              'annee': anneeActuelle,
              'statut_presence': e.value,
              'traite': false,
            },
          )
          .toList();

      await SupabaseService.client
          .from('presences')
          .upsert(batch, onConflict: 'membre_id,semaine,annee');

      // Check for any untreated absences and instantly apply penalties
      await SupabaseService.client.rpc('appliquer_penalites_hebdomadaires');

      Get.snackbar(
        'Succès',
        'Présences enregistrées et pénalités appliquées',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Erreur sauvegarde',
        e.toString(),
        duration: const Duration(seconds: 8),
        backgroundColor: Colors.red.shade100,
      );
    } finally {
      isSaving.value = false;
    }
  }
}
