import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/services/supabase_service.dart';
import '../../core/services/notification_service.dart';

class SelectionsController extends GetxController {
  final isLoading = false.obs;
  final selectionExiste = false.obs;
  final selectionId = ''.obs;
  final statut = ''.obs;

  final capitaine1Id = RxnString();
  final capitaine2Id = RxnString();
  final cap1Nom = ''.obs;
  final cap2Nom = ''.obs;

  final membresEligibles = <Map<String, dynamic>>[].obs;
  final joueursDisponibles = <Map<String, dynamic>>[].obs;
  final absents = <String>{}.obs; // IDs des joueurs marqués absents
  final equipe1Id = ''.obs;
  final equipe2Id = ''.obs;
  final equipe1Joueurs = <Map<String, dynamic>>[].obs;
  final equipe2Joueurs = <Map<String, dynamic>>[].obs;
  final tourActuel = 1.obs;

  final currentMembreId = RxnString();
  RealtimeChannel? _draftChannel;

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
    _loadCurrentMembre();
    loadData();
    _setupRealtime();
  }

  @override
  void onClose() {
    _draftChannel?.unsubscribe();
    super.onClose();
  }

  Future<void> _loadCurrentMembre() async {
    final user = SupabaseService.currentUser;
    if (user != null) {
      final res = await SupabaseService.client
          .from('membres')
          .select('id')
          .eq('user_id', user.id)
          .maybeSingle();
      if (res != null) {
        currentMembreId.value = res['id'] as String;
      }
    }
  }

  void _setupRealtime() {
    _draftChannel = SupabaseService.client
        .channel('public:draft')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'compositions_equipes',
          callback: (payload) {
            loadSelectionSemaine(); // Recharge les données à chaque changement
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'selections_capitaines',
          callback: (payload) {
            loadSelectionSemaine();
          },
        )
        .subscribe();
  }

  Future<void> loadData() async {
    try {
      isLoading.value = true;
      await Future.wait([loadMembresEligibles(), loadSelectionSemaine()]);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMembresEligibles() async {
    final response = await SupabaseService.client
        .from('membres')
        .select('id, user_id, nom, prenom, poste, sexe')
        .eq('statut', 'a_jour')
        .eq('est_actif', true)
        .order('nom');
    membresEligibles.value = List<Map<String, dynamic>>.from(response);
  }

  Future<void> loadSelectionSemaine() async {
    final response = await SupabaseService.client
        .from('selections_capitaines')
        .select('''
          id, statut, capitaine_1_id, capitaine_2_id,
          capitaine1:capitaine_1_id(id, nom, prenom),
          capitaine2:capitaine_2_id(id, nom, prenom),
          equipes(id, equipe_numero, capitaine_id,
            compositions_equipes(membre_id, membres(id, nom, prenom, poste, sexe))
          )
        ''')
        .eq('semaine', semaineActuelle)
        .eq('annee', anneeActuelle)
        .maybeSingle();

    if (response == null) {
      selectionExiste.value = false;
      return;
    }

    selectionExiste.value = true;
    selectionId.value = response['id'] as String;
    statut.value = response['statut'] as String? ?? '';

    capitaine1Id.value = response['capitaine_1_id'] as String?;
    capitaine2Id.value = response['capitaine_2_id'] as String?;

    final c1 = response['capitaine1'];
    final c2 = response['capitaine2'];
    cap1Nom.value = c1 != null ? '${c1['prenom']} ${c1['nom']}' : '?';
    cap2Nom.value = c2 != null ? '${c2['prenom']} ${c2['nom']}' : '?';

    final equipes = response['equipes'] as List? ?? [];
    final eq1 = equipes.firstWhere(
      (e) => e['equipe_numero'] == 1,
      orElse: () => null,
    );
    final eq2 = equipes.firstWhere(
      (e) => e['equipe_numero'] == 2,
      orElse: () => null,
    );

    if (eq1 != null) {
      equipe1Id.value = eq1['id'] as String;
      equipe1Joueurs.value = _extractCompositions(eq1);
    }
    if (eq2 != null) {
      equipe2Id.value = eq2['id'] as String;
      equipe2Joueurs.value = _extractCompositions(eq2);
    }

    final selIds = {
      ...equipe1Joueurs.map((j) => j['id']),
      ...equipe2Joueurs.map((j) => j['id']),
      if (capitaine1Id.value != null) capitaine1Id.value,
      if (capitaine2Id.value != null) capitaine2Id.value,
    };
    joueursDisponibles.value = membresEligibles
        .where((m) => !selIds.contains(m['id']) && !absents.contains(m['id']))
        .toList();
    tourActuel.value = equipe1Joueurs.length + equipe2Joueurs.length + 1;
  }

  List<Map<String, dynamic>> _extractCompositions(Map equipe) {
    final comps = equipe['compositions_equipes'] as List? ?? [];
    return comps.map((c) {
      final m = c['membres'];
      return {
        'id': m['id'],
        'nom': m['nom'],
        'prenom': m['prenom'],
        'poste': m['poste'],
        'sexe': m['sexe'],
      };
    }).toList();
  }

  /// Marquer/démarquer un joueur comme absent
  void toggleAbsent(String membreId) {
    if (absents.contains(membreId)) {
      absents.remove(membreId);
    } else {
      absents.add(membreId);
    }
    // Mettre à jour la liste des disponibles
    final selIds = {
      ...equipe1Joueurs.map((j) => j['id']),
      ...equipe2Joueurs.map((j) => j['id']),
      if (capitaine1Id.value != null) capitaine1Id.value,
      if (capitaine2Id.value != null) capitaine2Id.value,
    };
    joueursDisponibles.value = membresEligibles
        .where((m) => !selIds.contains(m['id']) && !absents.contains(m['id']))
        .toList();
  }

  bool estAbsent(String membreId) => absents.contains(membreId);

  Future<void> designerCapitaines() async {
    if (capitaine1Id.value == null || capitaine2Id.value == null) {
      Get.snackbar('Erreur', 'Désignez les 2 capitaines');
      return;
    }
    try {
      isLoading.value = true;
      final deadline = DateTime.now().add(const Duration(days: 2));
      final selection = await SupabaseService.client
          .from('selections_capitaines')
          .insert({
            'semaine': semaineActuelle,
            'annee': anneeActuelle,
            'capitaine_1_id': capitaine1Id.value,
            'capitaine_2_id': capitaine2Id.value,
            'statut': 'en_attente',
            'draft_deadline': deadline.toUtc().toIso8601String(),
          })
          .select()
          .single();

      await SupabaseService.client.from('equipes').insert([
        {
          'selection_id': selection['id'],
          'equipe_numero': 1,
          'capitaine_id': capitaine1Id.value,
        },
        {
          'selection_id': selection['id'],
          'equipe_numero': 2,
          'capitaine_id': capitaine2Id.value,
        },
      ]);

      await loadData();

      // Notifications Push aux capitaines
      final c1 = membresEligibles.firstWhereOrNull(
        (m) => m['id'] == capitaine1Id.value,
      );
      final c2 = membresEligibles.firstWhereOrNull(
        (m) => m['id'] == capitaine2Id.value,
      );

      if (c1 != null && c1['user_id'] != null) {
        await NotificationService.sendPushNotification(
          recipientUserId: c1['user_id'] as String,
          title: 'Draft CHAMPERLIN',
          message:
              'L\'administrateur vous a désigné comme Capitaine de l\'Équipe 1 ! À vous de jouer.',
        );
      }
      if (c2 != null && c2['user_id'] != null) {
        await NotificationService.sendPushNotification(
          recipientUserId: c2['user_id'] as String,
          title: 'Draft CHAMPERLIN',
          message:
              'L\'administrateur vous a désigné comme Capitaine de l\'Équipe 2 ! À vous de jouer.',
        );
      }

      Get.snackbar(
        'Succès',
        'Draft démarré !',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar('Erreur', 'Impossible de démarrer le draft: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> selectionnerJoueur(String membreId, int numEquipe) async {
    if (statut.value == 'complete' || statut.value == 'tirage_auto') return;

    final eqNumTour = tourActuel.value % 2 == 1 ? 1 : 2;
    if (numEquipe != eqNumTour) {
      Get.snackbar('Attention', 'Ce n\'est pas à votre équipe de choisir');
      return;
    }

    if (numEquipe == 1 && currentMembreId.value != capitaine1Id.value) {
      Get.snackbar(
        'Erreur',
        'Seul le capitaine 1 peut sélectionner pour cette équipe',
      );
      return;
    }
    if (numEquipe == 2 && currentMembreId.value != capitaine2Id.value) {
      Get.snackbar(
        'Erreur',
        'Seul le capitaine 2 peut sélectionner pour cette équipe',
      );
      return;
    }

    final equipeId = numEquipe == 1 ? equipe1Id.value : equipe2Id.value;
    if (equipeId.isEmpty) return;

    try {
      await SupabaseService.client.from('compositions_equipes').insert({
        'equipe_id': equipeId,
        'membre_id': membreId,
        'tour_selection': tourActuel.value,
        'methode_selection': 'draft',
      });
      await SupabaseService.client
          .from('selections_capitaines')
          .update({'statut': 'en_cours'})
          .eq('id', selectionId.value);

      // Notification Push
      final joueur = joueursDisponibles.firstWhereOrNull(
        (j) => j['id'] == membreId,
      );
      if (joueur != null && joueur['user_id'] != null) {
        final nomDuCapitaine = numEquipe == 1 ? cap1Nom.value : cap2Nom.value;
        await NotificationService.sendPushNotification(
          recipientUserId: joueur['user_id'] as String,
          title: 'Draft CHAMPERLIN',
          message:
              'Vous avez été sélectionné dans l\'équipe $numEquipe par $nomDuCapitaine !',
        );
      }

      // We explicitly reload the selection manually to ensure immediate UI update
      // just in case Realtime events are delayed or blocked.
      await loadSelectionSemaine();
    } catch (e) {
      Get.snackbar('Erreur', 'Impossible de sélectionner ce joueur: $e');
    }
  }

  Future<void> tirageAuto() async {
    try {
      final restants = List<Map<String, dynamic>>.from(joueursDisponibles);
      restants.shuffle();
      for (int i = 0; i < restants.length; i++) {
        final equipeId = i % 2 == 0 ? equipe1Id.value : equipe2Id.value;
        await SupabaseService.client.from('compositions_equipes').insert({
          'equipe_id': equipeId,
          'membre_id': restants[i]['id'],
          'tour_selection': tourActuel.value + i,
          'methode_selection': 'tirage_auto',
        });
      }
      await SupabaseService.client
          .from('selections_capitaines')
          .update({'statut': 'tirage_auto'})
          .eq('id', selectionId.value);
      await loadSelectionSemaine();
      await _creerMatchAutomatique();

      Get.snackbar('OK', 'Tirage automatique effectué');
    } catch (e) {
      Get.snackbar('Erreur', 'Tirage impossible');
    }
  }

  Future<void> terminerDraft() async {
    try {
      await SupabaseService.client
          .from('selections_capitaines')
          .update({'statut': 'complete'})
          .eq('id', selectionId.value);
      statut.value = 'complete';

      await _creerMatchAutomatique();

      Get.snackbar(
        'Succès',
        'Draft terminé !',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar('Erreur', 'Impossible de terminer le draft');
    }
  }

  Future<void> _creerMatchAutomatique() async {
    try {
      // Create match
      await SupabaseService.client.from('matchs').insert({
        'semaine': semaineActuelle,
        'annee': anneeActuelle,
        'date_match': DateTime.now().toIso8601String().split('T')[0],
        'selection_id': selectionId.value,
        'equipe_1_id': equipe1Id.value,
        'equipe_2_id': equipe2Id.value,
      });

      // Send System Message to announce teams
      String c1 = cap1Nom.value;
      String c2 = cap2Nom.value;
      String msg =
          'Le Draft est terminé !\n\nÉquipe 1 (Capitaine $c1):\n${equipe1Joueurs.map((j) => j['prenom']).join(', ')}\n\nÉquipe 2 (Capitaine $c2):\n${equipe2Joueurs.map((j) => j['prenom']).join(', ')}';

      if (currentMembreId.value != null) {
        await SupabaseService.client.from('messages').insert({
          'sender_id': currentMembreId.value,
          'text': msg,
          'is_system': true,
        });
      }
    } catch (e) {
      print('Erreur creation match auto : $e');
    }
  }

  /// Réinitialiser la sélection (supprimer et recommencer)
  Future<void> reinitialiserSelection() async {
    try {
      isLoading.value = true;
      // Supprimer les compositions d'abord (FK), puis les equipes, puis la selection
      if (equipe1Id.value.isNotEmpty) {
        await SupabaseService.client
            .from('compositions_equipes')
            .delete()
            .eq('equipe_id', equipe1Id.value);
      }
      if (equipe2Id.value.isNotEmpty) {
        await SupabaseService.client
            .from('compositions_equipes')
            .delete()
            .eq('equipe_id', equipe2Id.value);
      }
      await SupabaseService.client
          .from('equipes')
          .delete()
          .eq('selection_id', selectionId.value);
      await SupabaseService.client
          .from('selections_capitaines')
          .delete()
          .eq('id', selectionId.value);

      // Reset état local
      selectionExiste.value = false;
      selectionId.value = '';
      statut.value = '';
      cap1Nom.value = '';
      cap2Nom.value = '';
      capitaine1Id.value = null;
      capitaine2Id.value = null;
      equipe1Id.value = '';
      equipe2Id.value = '';
      equipe1Joueurs.clear();
      equipe2Joueurs.clear();
      absents.clear();
      joueursDisponibles.value = membresEligibles;
      tourActuel.value = 1;

      Get.snackbar(
        'OK',
        'Sélection réinitialisée',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar('Erreur', 'Impossible de réinitialiser: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Données pour le PDF
  Map<String, dynamic> getDataPourPdf() {
    return {
      'semaine': semaineActuelle,
      'annee': anneeActuelle,
      'cap1': cap1Nom.value,
      'cap2': cap2Nom.value,
      'equipe1': equipe1Joueurs.toList(),
      'equipe2': equipe2Joueurs.toList(),
    };
  }
}
