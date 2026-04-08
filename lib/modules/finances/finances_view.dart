import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'finances_controller.dart';

import '../dashboard/home_controller.dart';

class FinancesView extends GetView<FinancesController> {
  const FinancesView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(FinancesController());
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Finances'),
          bottom: TabBar(
            tabs: [
              Tab(
                text: controller.peutGerer ? 'Soldes membres' : 'Ma Finance',
              ),
              Tab(text: 'Transactions'),
            ],
          ),
        ),
        body: TabBarView(
          children: [_buildSoldes(context), _buildTransactions(context)],
        ),
      ),
    );
  }

  Widget _buildSoldes(BuildContext context) {
    if (!controller.peutGerer) return _buildPersonalFinance(context);
    final isAdmin = controller.peutGerer;
    return Obx(() {
      if (controller.isLoading.value)
        return const Center(child: CircularProgressIndicator());
      return RefreshIndicator(
        onRefresh: controller.loadData,
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: controller.membres.length,
          itemBuilder: (ctx, i) {
            final m = controller.membres[i];
            final solde = m['solde_actuel'] as num? ?? 0;
            final aJour = (m['statut'] as String?) == 'a_jour';
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: aJour ? Colors.green : Colors.red,
                      radius: 20,
                      child: Text(
                        '${(m['prenom'] as String? ?? '?')[0]}${(m['nom'] as String? ?? '?')[0]}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${m['prenom']} ${m['nom']}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            m['telephone'] ?? '',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${solde.toStringAsFixed(0)} FCFA',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: solde >= 0
                                ? Colors.green.shade700
                                : Colors.red.shade700,
                          ),
                        ),
                        Row(
                          children: [
                            if (isAdmin)
                              IconButton(
                                icon: const Icon(
                                  Icons.add_circle,
                                  color: Colors.green,
                                  size: 20,
                                ),
                                tooltip: 'Paiement',
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () => _showPaiementDialog(
                                  context,
                                  m['id'],
                                  m['prenom'],
                                  m['nom'],
                                  false,
                                ),
                              ),
                            if (isAdmin) const SizedBox(width: 4),
                            if (isAdmin)
                              IconButton(
                                icon: const Icon(
                                  Icons.remove_circle,
                                  color: Colors.red,
                                  size: 20,
                                ),
                                tooltip: 'Pénalité',
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () => _showPaiementDialog(
                                  context,
                                  m['id'],
                                  m['prenom'],
                                  m['nom'],
                                  true,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    });
  }

  Widget _buildPersonalFinance(BuildContext context) {
    final m = controller.homeController.membreCurrent.value;
    if (m == null) return const Center(child: Text('Profil non chargé'));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            color: Theme.of(context).primaryColor,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    'SOLDE ACTUEL',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${m.soldeActuel.toStringAsFixed(0)} FCFA',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      m.estAJour
                          ? '✅ Situation en règle'
                          : '⚠️ Situation à régulariser',
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Récapitulatif',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          _buildPersonalStatTile(
            context,
            'Total payé',
            '0 FCFA',
            Icons.account_balance_wallet,
            Colors.green,
          ),
          _buildPersonalStatTile(
            context,
            'Total sanctions',
            '0 FCFA',
            Icons.warning_amber_rounded,
            Colors.red,
          ),
          _buildPersonalStatTile(
            context,
            'Dettes',
            '0 FCFA',
            Icons.money_off,
            Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalStatTile(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(label),
        trailing: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildTransactions(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value)
        return const Center(child: CircularProgressIndicator());
      if (controller.transactions.isEmpty) {
        return const Center(
          child: Text(
            'Aucune transaction',
            style: TextStyle(color: Colors.grey),
          ),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: controller.transactions.length,
        itemBuilder: (ctx, i) {
          final t = controller.transactions[i];
          final montant = t['montant'] as num? ?? 0;
          final isPositif = montant >= 0;
          final date = t['created_at'] != null
              ? DateTime.parse(t['created_at']).toLocal()
              : DateTime.now();
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isPositif
                    ? Colors.green.shade50
                    : Colors.red.shade50,
                child: Icon(
                  isPositif ? Icons.arrow_upward : Icons.arrow_downward,
                  color: isPositif ? Colors.green : Colors.red,
                ),
              ),
              title: Text(
                t['type'] ?? '',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(t['motif'] ?? '—'),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${isPositif ? '+' : ''}${montant.toStringAsFixed(0)} FCFA',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isPositif ? Colors.green : Colors.red,
                    ),
                  ),
                  Text(
                    '${date.day}/${date.month}/${date.year}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  void _showPaiementDialog(
    BuildContext context,
    String membreId,
    String prenom,
    String nom,
    bool isPenalite,
  ) {
    final montantCtrl = TextEditingController();
    final motifCtrl = TextEditingController();
    String moyen = 'cash';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(
            isPenalite ? 'Pénalité — $prenom $nom' : 'Paiement — $prenom $nom',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: montantCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Montant (FCFA)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: motifCtrl,
                decoration: InputDecoration(
                  labelText: 'Motif',
                  hintText: isPenalite
                      ? 'Ex: Pénalité absence'
                      : 'Ex: Cotisation Février',
                  border: const OutlineInputBorder(),
                ),
              ),
              if (!isPenalite) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: moyen,
                  decoration: const InputDecoration(
                    labelText: 'Moyen de paiement',
                    border: OutlineInputBorder(),
                  ),
                  items: ['cash', 'orange_money', 'mtn_momo', 'virement']
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) => setState(() => moyen = v!),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isPenalite ? Colors.red : Colors.green,
              ),
              onPressed: () {
                final montant = double.tryParse(montantCtrl.text) ?? 0;
                if (montant <= 0) return;
                Navigator.pop(ctx);
                if (isPenalite) {
                  controller.appliquerPenalite(
                    membreId: membreId,
                    montant: montant,
                    motif: motifCtrl.text,
                  );
                } else {
                  controller.enregistrerPaiement(
                    membreId: membreId,
                    montant: montant,
                    motif: motifCtrl.text,
                    moyen: moyen,
                  );
                }
              },
              child: Text(
                isPenalite ? 'Appliquer' : 'Enregistrer',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
