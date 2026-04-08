import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/supabase_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/models/membre_model.dart';
import '../../routes/app_routes.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeController extends GetxController {
  final isLoading = false.obs;
  final membreCurrent = Rx<Membre?>(null);
  final stats = <String, dynamic>{}.obs;
  final capitainesSemaine = Rx<Map<String, dynamic>?>(null);
  final inscriptionsEnAttente = 0.obs;
  RealtimeChannel? _channelMembres;
  RealtimeChannel? _channelMatchs;
  RealtimeChannel? _channelSelections;
  RealtimeChannel? _channelPresences;

  bool get isAdmin => membreCurrent.value?.estAdmin ?? false;
  bool get estComptable => membreCurrent.value?.estComptable ?? false;
  bool get estCapitaine => membreCurrent.value?.estCapitaine ?? false;
  bool get peutGererFinances => membreCurrent.value?.peutGererFinances ?? false;
  int get semaineActuelle => _weekNumber(DateTime.now());

  int _weekNumber(DateTime date) {
    final startOfYear = DateTime(date.year, 1, 1);
    final diff = date.difference(startOfYear).inDays;
    return ((diff + startOfYear.weekday - 1) / 7).ceil();
  }

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
    _setupRealtime();
  }

  void _setupRealtime() {
    _channelMembres = SupabaseService.client
        .channel('public:home_membres')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'membres',
          callback: (_) {
            loadStats();
            loadInscriptionsEnAttente();
          },
        )
        .subscribe();
    _channelMatchs = SupabaseService.client
        .channel('public:home_matchs')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'matchs',
          callback: (_) => loadStats(),
        )
        .subscribe();
    _channelSelections = SupabaseService.client
        .channel('public:home_selections')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'selections_capitaines',
          callback: (_) => loadCapitainesSemaine(),
        )
        .subscribe();
    _channelPresences = SupabaseService.client
        .channel('public:home_presences')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'presences',
          callback: (_) => loadPresenceActuelle(),
        )
        .subscribe();
  }

  @override
  void onClose() {
    _channelMembres?.unsubscribe();
    _channelMatchs?.unsubscribe();
    _channelSelections?.unsubscribe();
    _channelPresences?.unsubscribe();
    super.onClose();
  }

  Future<void> loadDashboard() async {
    try {
      isLoading.value = true;
      await Future.wait([
        loadCurrentMembre(),
        loadStats(),
        loadCapitainesSemaine(),
        loadInscriptionsEnAttente(),
      ]);
      await loadPresenceActuelle(); // Needs membreCurrent
    } catch (e) {
      print('DEBUG: loadMembreCurrent error: $e');
      Get.snackbar(
        'Erreur Profil',
        'Impossible de charger vos infos : $e',
        backgroundColor: Colors.red.shade100,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadCurrentMembre() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;
    try {
      final response = await SupabaseService.client
          .from('membres')
          .select()
          .eq('user_id', userId)
          .maybeSingle();
      if (response != null) {
        membreCurrent.value = Membre.fromJson(response);
      }
    } catch (_) {}
  }

  Future<void> loadStats() async {
    try {
      final totalMembres = await SupabaseService.client
          .from('membres')
          .select()
          .count();
      final membresAJour = await SupabaseService.client
          .from('membres')
          .select()
          .eq('statut', 'a_jour')
          .count();
      final membresNonAJour = await SupabaseService.client
          .from('membres')
          .select()
          .eq('statut', 'non_a_jour')
          .count();
      final totalMatchs = await SupabaseService.client
          .from('matchs')
          .select()
          .count();

      stats.value = {
        'total_membres': totalMembres.count,
        'membres_a_jour': membresAJour.count,
        'membres_non_a_jour': membresNonAJour.count,
        'total_matchs': totalMatchs.count,
      };
    } catch (_) {}
  }

  Future<void> loadCapitainesSemaine() async {
    try {
      final now = DateTime.now();
      final semaine = _weekNumber(now);
      final annee = now.year;

      final response = await SupabaseService.client
          .from('selections_capitaines')
          .select('''
            id, statut,
            capitaine1:capitaine_1_id(id, nom, prenom),
            capitaine2:capitaine_2_id(id, nom, prenom)
          ''')
          .eq('semaine', semaine)
          .eq('annee', annee)
          .maybeSingle();

      if (response != null) {
        final c1 = response['capitaine1'];
        final c2 = response['capitaine2'];
        capitainesSemaine.value = {
          'id': response['id'],
          'statut': response['statut'],
          'cap1_nom': c1 != null ? '${c1['prenom']} ${c1['nom']}' : '?',
          'cap2_nom': c2 != null ? '${c2['prenom']} ${c2['nom']}' : '?',
        };
      } else {
        capitainesSemaine.value = null;
      }
    } catch (_) {}
  }

  final presenceStatut = RxnString();

  Future<void> loadInscriptionsEnAttente() async {
    if (!isAdmin) return; // Only admins see this
    try {
      final result = await SupabaseService.client
          .from('membres')
          .select()
          .eq('est_actif', true)
          .eq('est_valide', false)
          .count();
      inscriptionsEnAttente.value = result.count;
    } catch (_) {}
  }

  Future<void> loadPresenceActuelle() async {
    // Only fetch if before Wednesday (weekday < 3)
    if (DateTime.now().weekday >= 3) {
      presenceStatut.value = 'expired';
      return;
    }

    final userId = SupabaseService.currentUser?.id;
    if (userId == null || membreCurrent.value == null) return;
    try {
      final res = await SupabaseService.client
          .from('presences')
          .select('statut_presence')
          .eq('membre_id', membreCurrent.value!.id)
          .eq('semaine', semaineActuelle)
          .eq('annee', DateTime.now().year)
          .maybeSingle();

      if (res != null) {
        presenceStatut.value = res['statut_presence'] as String?;
      } else {
        presenceStatut.value = null; // Awaiting user action
      }
    } catch (_) {}
  }

  Future<void> signalPresence(String statut) async {
    if (membreCurrent.value == null) return;
    try {
      isLoading.value = true;
      await SupabaseService.client.from('presences').upsert({
        'membre_id': membreCurrent.value!.id,
        'semaine': semaineActuelle,
        'annee': DateTime.now().year,
        'statut_presence': statut,
        'traite': false,
      }, onConflict: 'membre_id,semaine,annee');

      presenceStatut.value = statut;

      // Envoyer un message système dans le chat
      final nomMsg = statut == 'present'
          ? 'présent(e)'
          : 'absent(e) justifié(e)';
      await SupabaseService.client.from('messages').insert({
        'sender_id': membreCurrent.value!.id,
        'text':
            '${membreCurrent.value!.prenom} a signalé qu\'il/elle sera $nomMsg cette semaine.',
        'is_system': true,
      });

      Get.snackbar('Succès', 'Votre présence a été enregistrée');
    } catch (e) {
      Get.snackbar('Erreur', 'Impossible d\'enregistrer votre choix');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await NotificationService.logout();
    await SupabaseService.client.auth.signOut();
    Get.offAllNamed(AppRoutes.LOGIN);
  }
}
