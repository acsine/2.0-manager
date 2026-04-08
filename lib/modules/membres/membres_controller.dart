import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/supabase_service.dart';
import '../../core/models/membre_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../dashboard/home_controller.dart';

class MembresController extends GetxController
    with GetTickerProviderStateMixin {
  final isLoading = false.obs;
  final membres = <Membre>[].obs;
  final membresFiltres = <Membre>[].obs;
  final membresEnAttente = <Membre>[].obs;
  late TabController tabController;
  RealtimeChannel? _channel;
  String _recherche = '';
  int _tabIndex = 0;

  bool get isAdmin => Get.find<HomeController>().isAdmin;

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 4, vsync: this);
    tabController.addListener(() {
      _tabIndex = tabController.index;
      _appliquerFiltres();
    });
    fetchMembres();
    _setupRealtime();
  }

  void _setupRealtime() {
    _channel = SupabaseService.client
        .channel('public:membres_list')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'membres',
          callback: (_) => fetchMembres(),
        )
        .subscribe();
  }

  @override
  void onClose() {
    _channel?.unsubscribe();
    tabController.dispose();
    super.onClose();
  }

  Future<void> fetchMembres() async {
    try {
      isLoading.value = true;
      final response = await SupabaseService.client
          .from('membres')
          .select()
          .eq('est_actif', true)
          .order('nom');
      final tous = (response as List).map((e) => Membre.fromJson(e)).toList();
      membres.value = tous.where((m) => m.estValide).toList();
      membresEnAttente.value = tous.where((m) => !m.estValide).toList();
      _appliquerFiltres();
    } catch (e) {
      Get.snackbar(
        'Erreur chargement',
        e.toString(),
        duration: const Duration(seconds: 6),
        backgroundColor: Colors.red.shade100,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void rechercher(String query) {
    _recherche = query.toLowerCase();
    _appliquerFiltres();
  }

  void _appliquerFiltres() {
    if (_tabIndex == 3) {
      // Tab "En attente" — afficher les membres non validés
      membresFiltres.value = membresEnAttente;
      return;
    }
    List<Membre> liste = membres;
    if (_tabIndex == 1) liste = membres.where((m) => m.estAJour).toList();
    if (_tabIndex == 2) liste = membres.where((m) => !m.estAJour).toList();
    if (_recherche.isNotEmpty) {
      liste = liste
          .where(
            (m) =>
                m.nom.toLowerCase().contains(_recherche) ||
                m.prenom.toLowerCase().contains(_recherche) ||
                m.telephone.contains(_recherche),
          )
          .toList();
    }
    membresFiltres.value = liste;
  }

  Future<void> ajouterMembre(Map<String, dynamic> data) async {
    try {
      await SupabaseService.client.from('membres').insert(data);
      await fetchMembres();
      Get.back();
      Get.snackbar(
        'Succès',
        'Membre ajouté',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Erreur ajout',
        e.toString(),
        duration: const Duration(seconds: 8),
        backgroundColor: Colors.red.shade100,
      );
    }
  }

  Future<void> modifierMembre(String id, Map<String, dynamic> data) async {
    try {
      await SupabaseService.client.from('membres').update(data).eq('id', id);
      await fetchMembres();
      Get.back();
      Get.snackbar(
        'Succès',
        'Membre modifié',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Erreur modification',
        e.toString(),
        duration: const Duration(seconds: 8),
        backgroundColor: Colors.red.shade100,
      );
    }
  }

  Future<void> supprimerMembre(String id) async {
    try {
      await SupabaseService.client
          .from('membres')
          .update({'est_actif': false})
          .eq('id', id);
      await fetchMembres();
      Get.snackbar('OK', 'Membre désactivé');
    } catch (e) {
      Get.snackbar(
        'Erreur suppression',
        e.toString(),
        duration: const Duration(seconds: 8),
      );
    }
  }

  /// Valider une inscription en attente
  Future<void> validerMembre(String id) async {
    try {
      await SupabaseService.client
          .from('membres')
          .update({'est_valide': true, 'solde_actuel': 1000.0})
          .eq('id', id);
      await fetchMembres();
      Get.snackbar(
        'Succès',
        'Membre validé ! Il peut maintenant se connecter.',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Erreur validation',
        e.toString(),
        duration: const Duration(seconds: 8),
      );
    }
  }

  /// Refuser une inscription
  Future<void> refuserMembre(String id) async {
    try {
      await SupabaseService.client
          .from('membres')
          .update({'est_actif': false, 'est_valide': false})
          .eq('id', id);
      await fetchMembres();
      Get.snackbar('OK', 'Inscription refusée');
    } catch (e) {
      Get.snackbar('Erreur', e.toString());
    }
  }
}
