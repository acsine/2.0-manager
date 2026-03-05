import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MatchsController extends GetxController {
  final isLoading = false.obs;
  final matchs = <Map<String, dynamic>>[].obs;
  final tousLesMembres = <Map<String, dynamic>>[].obs;
  RealtimeChannel? _channel;

  int get semaineActuelle => _weekNumber(DateTime.now());
  int get anneeActuelle => DateTime.now().year;

  int _weekNumber(DateTime date) {
    final startOfYear = DateTime(date.year, 1, 1);
    return ((date.difference(startOfYear).inDays + startOfYear.weekday - 1) / 7)
        .ceil();
  }

  @override
  void onInit() {
    super.onInit();
    fetchMatchs();
    fetchMembres();
    _setupRealtime();
  }

  void _setupRealtime() {
    _channel = SupabaseService.client
        .channel('public:matchs')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'matchs',
          callback: (payload) => fetchMatchs(),
        )
        .subscribe();
  }

  @override
  void onClose() {
    _channel?.unsubscribe();
    super.onClose();
  }

  Future<void> fetchMatchs() async {
    try {
      isLoading.value = true;
      final response = await SupabaseService.client
          .from('matchs')
          .select()
          .order('created_at', ascending: false);
      matchs.value = List<Map<String, dynamic>>.from(response);
    } catch (e) {
      Get.snackbar('Erreur', 'Impossible de charger les matchs');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchMembres() async {
    final response = await SupabaseService.client
        .from('membres')
        .select('id, nom, prenom')
        .eq('est_actif', true)
        .order('nom');
    tousLesMembres.value = List<Map<String, dynamic>>.from(response);
  }

  Future<void> creerMatch() async {
    try {
      // Récupérer la sélection de la semaine
      final selection = await SupabaseService.client
          .from('selections_capitaines')
          .select('id, equipes(id, equipe_numero)')
          .eq('semaine', semaineActuelle)
          .eq('annee', anneeActuelle)
          .maybeSingle();

      String? eq1Id, eq2Id;
      if (selection != null) {
        final equipes = selection['equipes'] as List? ?? [];
        final eq1 = equipes.firstWhere(
          (e) => e['equipe_numero'] == 1,
          orElse: () => null,
        );
        final eq2 = equipes.firstWhere(
          (e) => e['equipe_numero'] == 2,
          orElse: () => null,
        );
        eq1Id = eq1?['id'];
        eq2Id = eq2?['id'];
      }

      await SupabaseService.client.from('matchs').insert({
        'semaine': semaineActuelle,
        'annee': anneeActuelle,
        'date_match': DateTime.now().toIso8601String().split('T')[0],
        'selection_id': selection?['id'],
        'equipe_1_id': eq1Id,
        'equipe_2_id': eq2Id,
      });
      await fetchMatchs();
      Get.snackbar(
        'Succès',
        'Match créé',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar('Erreur', 'Impossible de créer le match');
    }
  }

  Future<void> saisirResultats({
    required String matchId,
    required int score1,
    required int score2,
    required List<Map<String, dynamic>> buts,
    required String notes,
    String? equipe1Id,
    String? equipe2Id,
  }) async {
    try {
      int? gagnant;
      if (score1 > score2)
        gagnant = 1;
      else if (score2 > score1)
        gagnant = 2;

      await SupabaseService.client
          .from('matchs')
          .update({
            'score_equipe_1': score1,
            'score_equipe_2': score2,
            'equipe_gagnante': gagnant,
            'notes': notes,
          })
          .eq('id', matchId);

      // Supprimer anciens buts puis réinsérer
      await SupabaseService.client
          .from('buts')
          .delete()
          .eq('match_id', matchId);

      if (buts.isNotEmpty) {
        final butsData = buts.map((b) {
          final equipeId = b['equipe_num'] == 1 ? equipe1Id : equipe2Id;
          return {
            'match_id': matchId,
            'membre_id': b['membre_id'],
            'equipe_id': equipeId,
            'minute': b['minute'],
            'type_but': b['type_but'],
          };
        }).toList();
        await SupabaseService.client.from('buts').insert(butsData);
      }

      // Automatically deduct 100 FCFA for all active members
      await SupabaseService.client.rpc('prelever_frais_match');

      await fetchMatchs();
      Get.snackbar(
        'Succès',
        'Résultats enregistrés',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar('Erreur', 'Impossible d\'enregistrer les résultats');
    }
  }
}
