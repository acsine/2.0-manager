import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../dashboard/home_controller.dart';

class FinancesController extends GetxController {
  final isLoading = false.obs;
  final membres = <Map<String, dynamic>>[].obs;
  final transactions = <Map<String, dynamic>>[].obs;
  RealtimeChannel? _channelTransactions;
  RealtimeChannel? _channelMembres;

  final homeController = Get.find<HomeController>();
  bool get peutGerer => homeController.membreCurrent.value?.peutGererFinances ?? false;
  String? get currentMembreId => homeController.membreCurrent.value?.id;

  @override
  void onInit() {
    super.onInit();
    loadData();
    _setupRealtime();
  }

  void _setupRealtime() {
    _channelTransactions = SupabaseService.client
        .channel('public:transactions')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'transactions',
          callback: (_) => loadTransactions(),
        )
        .subscribe();

    _channelMembres = SupabaseService.client
        .channel('public:finances_membres')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'membres',
          callback: (_) => loadMembres(),
        )
        .subscribe();
  }

  @override
  void onClose() {
    _channelTransactions?.unsubscribe();
    _channelMembres?.unsubscribe();
    super.onClose();
  }

  Future<void> loadData() async {
    try {
      isLoading.value = true;
      await Future.wait([loadMembres(), loadTransactions()]);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMembres() async {
    if (!peutGerer) {
      membres.value = [];
      return;
    }
    final response = await SupabaseService.client
        .from('membres')
        .select('id, nom, prenom, telephone, solde_actuel, statut')
        .eq('est_actif', true)
        .order('nom');
    membres.value = List<Map<String, dynamic>>.from(response);
  }

  Future<void> loadTransactions() async {
    var query = SupabaseService.client
        .from('transactions')
        .select('*, membre:membre_id(nom, prenom)');
    
    if (!peutGerer && currentMembreId != null) {
      query = query.eq('membre_id', currentMembreId!);
    }
    
    final response = await query
        .order('created_at', ascending: false)
        .limit(100);
    transactions.value = List<Map<String, dynamic>>.from(response);
  }

  Future<void> enregistrerPaiement({
    required String membreId,
    required double montant,
    required String motif,
    required String moyen,
  }) async {
    try {
      final membreData = await SupabaseService.client
          .from('membres')
          .select('solde_actuel')
          .eq('id', membreId)
          .single();
      final soldeAvant = (membreData['solde_actuel'] as num).toDouble();
      final soldeApres = soldeAvant + montant;

      await SupabaseService.client
          .from('membres')
          .update({'solde_actuel': soldeApres})
          .eq('id', membreId);

      await SupabaseService.client.from('transactions').insert({
        'membre_id': membreId,
        'type': 'paiement',
        'montant': montant,
        'solde_avant': soldeAvant,
        'solde_apres': soldeApres,
        'motif': motif.isEmpty ? 'Paiement' : motif,
        'moyen_paiement': moyen,
      });

      await loadData();
      Get.snackbar(
        'Succès',
        'Paiement enregistré',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Erreur paiement',
        e.toString(),
        duration: const Duration(seconds: 8),
        backgroundColor: Colors.red.shade100,
      );
    }
  }

  Future<void> appliquerPenalite({
    required String membreId,
    required double montant,
    required String motif,
  }) async {
    try {
      final membreData = await SupabaseService.client
          .from('membres')
          .select('solde_actuel')
          .eq('id', membreId)
          .single();
      final soldeAvant = (membreData['solde_actuel'] as num).toDouble();
      final soldeApres = soldeAvant - montant;

      await SupabaseService.client
          .from('membres')
          .update({'solde_actuel': soldeApres})
          .eq('id', membreId);

      await SupabaseService.client.from('transactions').insert({
        'membre_id': membreId,
        'type': 'ajustement',
        'montant': -montant,
        'solde_avant': soldeAvant,
        'solde_apres': soldeApres,
        'motif': motif.isEmpty ? 'Pénalité manuelle' : motif,
      });

      await loadData();
      Get.snackbar('OK', 'Pénalité appliquée');
    } catch (e) {
      Get.snackbar(
        'Erreur pénalité',
        e.toString(),
        duration: const Duration(seconds: 8),
        backgroundColor: Colors.red.shade100,
      );
    }
  }
}
