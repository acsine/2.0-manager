import 'package:get/get.dart';
import '../../core/services/supabase_service.dart';

class StatsController extends GetxController {
  final isLoading = false.obs;
  final buteurs = <Map<String, dynamic>>[].obs;
  final recompenses = <Map<String, dynamic>>[].obs;
  final presenceStats = <Map<String, dynamic>>[].obs;
  final teamStandings = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadStats();
  }

  Future<void> loadStats() async {
    try {
      isLoading.value = true;
      await Future.wait([
        loadButeurs(),
        loadRecompenses(),
        loadPresences(),
        loadTeamStandings(),
      ]);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadButeurs() async {
    try {
      final response = await SupabaseService.client
          .from('buts')
          .select('membre_id, membres(id, nom, prenom, poste, sexe)');

      final Map<String, Map<String, dynamic>> grouped = {};
      for (final b in response as List) {
        final m = b['membres'];
        if (m == null) continue;
        final id = m['id'] as String;
        if (!grouped.containsKey(id)) {
          grouped[id] = {...m, 'total_buts': 0};
        }
        grouped[id]!['total_buts'] = (grouped[id]!['total_buts'] as int) + 1;
      }
      final sorted = grouped.values.toList()
        ..sort(
          (a, b) => (b['total_buts'] as int).compareTo(a['total_buts'] as int),
        );
      buteurs.value = sorted;
    } catch (e) {
      Get.snackbar('Erreur', 'Impossible de charger les buteurs');
    }
  }

  Future<void> loadRecompenses() async {
    try {
      final matchsResp = await SupabaseService.client.from('matchs').select('''
            homme_match_eq1_id, femme_match_eq1_id, fair_play_eq1_id,
            homme_match_eq2_id, femme_match_eq2_id, fair_play_eq2_id
          ''');

      final Map<String, Map<String, dynamic>> stats = {};

      void addStat(String? membreId, String field) {
        if (membreId == null) return;
        stats.putIfAbsent(
          membreId,
          () => {
            'membre_id': membreId,
            'fois_homme_match': 0,
            'fois_femme_match': 0,
            'fois_fair_play': 0,
            'victoires_capitaine': 0,
          },
        );
        stats[membreId]![field] = (stats[membreId]![field] as int) + 1;
      }

      for (final m in matchsResp as List) {
        addStat(m['homme_match_eq1_id'] as String?, 'fois_homme_match');
        addStat(m['homme_match_eq2_id'] as String?, 'fois_homme_match');
        addStat(m['femme_match_eq1_id'] as String?, 'fois_femme_match');
        addStat(m['femme_match_eq2_id'] as String?, 'fois_femme_match');
        addStat(m['fair_play_eq1_id'] as String?, 'fois_fair_play');
        addStat(m['fair_play_eq2_id'] as String?, 'fois_fair_play');
      }

      if (stats.isEmpty) {
        recompenses.value = [];
        return;
      }

      // Charger les noms
      final ids = stats.keys.toList();
      final membresResp = await SupabaseService.client
          .from('membres')
          .select('id, nom, prenom')
          .inFilter('id', ids);

      for (final m in membresResp as List) {
        if (stats.containsKey(m['id'] as String)) {
          stats[m['id'] as String]!['nom'] = m['nom'];
          stats[m['id'] as String]!['prenom'] = m['prenom'];
        }
      }

      recompenses.value = stats.values
          .where(
            (s) =>
                (s['fois_homme_match'] as int) > 0 ||
                (s['fois_femme_match'] as int) > 0 ||
                (s['fois_fair_play'] as int) > 0,
          )
          .toList();
    } catch (_) {}
  }

  Future<void> loadPresences() async {
    try {
      final membresResp = await SupabaseService.client
          .from('membres')
          .select('id, nom, prenom')
          .eq('est_actif', true)
          .order('nom');

      final presencesResp = await SupabaseService.client
          .from('presences')
          .select('membre_id, statut_presence');

      final Map<String, Map<String, dynamic>> pStats = {};
      for (final m in membresResp as List) {
        pStats[m['id'] as String] = {...m, 'total': 0, 'presents': 0};
      }
      for (final p in presencesResp as List) {
        final id = p['membre_id'] as String;
        if (!pStats.containsKey(id)) continue;
        pStats[id]!['total'] = (pStats[id]!['total'] as int) + 1;
        if (p['statut_presence'] == 'present') {
          pStats[id]!['presents'] = (pStats[id]!['presents'] as int) + 1;
        }
      }
      presenceStats.value = pStats.values
          .where((p) => (p['total'] as int) > 0)
          .toList();
    } catch (_) {}
  }

  Future<void> loadTeamStandings() async {
    try {
      final response = await SupabaseService.client.from('matchs').select('''
            id, score_equipe_1, score_equipe_2, equipe_gagnante,
            equipe1:equipe_1_id(id, capitaine_id, capitaine:capitaine_id(nom, prenom)),
            equipe2:equipe_2_id(id, capitaine_id, capitaine:capitaine_id(nom, prenom))
          ''');

      final Map<String, Map<String, dynamic>> standings = {};

      void addStats(Map? equipe, int points) {
        if (equipe == null || equipe['capitaine_id'] == null) return;
        final capId = equipe['capitaine_id'] as String;
        final cap = equipe['capitaine'];
        
        if (!standings.containsKey(capId)) {
          standings[capId] = {
            'capitaine_id': capId,
            'nom_equipe': 'Team ${cap['prenom']}',
            'points': 0,
            'joues': 0,
            'victoires': 0,
            'nuls': 0,
            'defaites': 0,
          };
        }
        
        standings[capId]!['joues'] = (standings[capId]!['joues'] as int) + 1;
        standings[capId]!['points'] = (standings[capId]!['points'] as int) + points;
        if (points == 3) standings[capId]!['victoires'] = (standings[capId]!['victoires'] as int) + 1;
        if (points == 1) standings[capId]!['nuls'] = (standings[capId]!['nuls'] as int) + 1;
        if (points == 0) standings[capId]!['defaites'] = (standings[capId]!['defaites'] as int) + 1;
      }

      for (final m in response as List) {
        if (m['score_equipe_1'] == null || m['score_equipe_2'] == null) continue;
        
        final s1 = m['score_equipe_1'] as int;
        final s2 = m['score_equipe_2'] as int;
        
        if (s1 > s2) {
          addStats(m['equipe1'], 3);
          addStats(m['equipe2'], 0);
        } else if (s2 > s1) {
          addStats(m['equipe1'], 0);
          addStats(m['equipe2'], 3);
        } else {
          addStats(m['equipe1'], 1);
          addStats(m['equipe2'], 1);
        }
      }

      final sorted = standings.values.toList()
        ..sort((a, b) => (b['points'] as int).compareTo(a['points'] as int));
      
      teamStandings.value = sorted;

      // Automated Finale Logic: If season end (manual trigger or date logic)
      // For now, just expose the top 2 for the UI to show "Finale prospective"
    } catch (_) {}
  }
}
