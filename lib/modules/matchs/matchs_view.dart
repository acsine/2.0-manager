import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'matchs_controller.dart';

import '../dashboard/home_controller.dart';

class MatchsView extends GetView<MatchsController> {
  const MatchsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(MatchsController());
    return Scaffold(
      appBar: AppBar(title: const Text('Matchs')),
      body: Obx(() {
        if (controller.isLoading.value)
          return const Center(child: CircularProgressIndicator());
        if (controller.matchs.isEmpty) {
          return const Center(
            child: Text(
              'Aucun match enregistré',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: controller.fetchMatchs,
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: controller.matchs.length,
            itemBuilder: (ctx, i) {
              final m = controller.matchs[i];
              final s1 = m['score_equipe_1'];
              final s2 = m['score_equipe_2'];
              final hasScore = s1 != null && s2 != null;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Semaine ${m['semaine']} / ${m['annee']}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _teamBlock(
                            'Équipe 1',
                            Colors.blue,
                            hasScore ? '$s1' : '-',
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'VS',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                          _teamBlock(
                            'Équipe 2',
                            Colors.red,
                            hasScore ? '$s2' : '-',
                          ),
                        ],
                      ),
                      if (hasScore) ...[
                        const SizedBox(height: 8),
                        Text(
                          m['equipe_gagnante'] == null
                              ? '🤝 Match nul'
                              : '🏆 Équipe ${m['equipe_gagnante']} gagne',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                      if (Get.isRegistered<HomeController>() &&
                          Get.find<HomeController>().isAdmin) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => _showResultatsSheet(context, m),
                            icon: const Icon(Icons.edit, size: 16),
                            label: Text(
                              hasScore
                                  ? 'Modifier résultats'
                                  : 'Saisir résultats',
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
      floatingActionButton:
          (Get.isRegistered<HomeController>() &&
              Get.find<HomeController>().isAdmin)
          ? FloatingActionButton.extended(
              onPressed: () => _showCreateMatchDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Nouveau match'),
            )
          : null,
    );
  }

  Widget _teamBlock(String name, Color color, String score) {
    return Column(
      children: [
        Text(
          name,
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
        const SizedBox(height: 4),
        Text(
          score,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  void _showCreateMatchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Créer un match'),
        content: const Text('Un match sera créé pour la semaine en cours.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              controller.creerMatch();
            },
            child: const Text('Créer'),
          ),
        ],
      ),
    );
  }

  void _showResultatsSheet(BuildContext context, Map<String, dynamic> match) {
    final s1Ctrl = TextEditingController(
      text: match['score_equipe_1']?.toString() ?? '',
    );
    final s2Ctrl = TextEditingController(
      text: match['score_equipe_2']?.toString() ?? '',
    );
    final notesCtrl = TextEditingController(text: match['notes'] ?? '');

    // Buts locaux
    final buts = <Map<String, dynamic>>[].obs;
    
    // Charger membres des deux équipes
    controller.fetchTeamMembers(match['equipe_1_id'], match['equipe_2_id']);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => DraggableScrollableSheet(
          initialChildSize: 0.85,
          maxChildSize: 0.95,
          minChildSize: 0.5,
          expand: false,
          builder: (_, scrollCtrl) => Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
            ),
            child: ListView(
              controller: scrollCtrl,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Résultats du match',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                // Score (Affichage dynamique)
                Obx(() {
                  int s1 = buts.where((b) => b['equipe_num'] == 1).length;
                  int s2 = buts.where((b) => b['equipe_num'] == 2).length;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _teamScoreDisplay('Équipe 1', s1, Colors.blue),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          '—',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _teamScoreDisplay('Équipe 2', s2, Colors.red),
                    ],
                  );
                }),
                const SizedBox(height: 20),
                // Buts
                Row(
                  children: [
                    const Text(
                      'Buts',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => _ajouterBut(context, match['id'], buts),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Ajouter'),
                    ),
                  ],
                ),
                Obx(
                  () => Column(
                    children: buts
                        .map(
                          (b) => ListTile(
                            dense: true,
                            leading: Icon(
                              Icons.sports_soccer,
                              color: b['equipe_num'] == 1
                                  ? Colors.blue
                                  : Colors.red,
                            ),
                            title: Text(b['nom'] ?? ''),
                            subtitle: Text(
                              '${b['minute']}\' — ${b['type_but']}${b['passeur_nom'] != null ? ' (Passe: ${b['passeur_nom']})' : ''}',
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.close,
                                size: 18,
                                color: Colors.red,
                              ),
                              onPressed: () => buts.remove(b),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Notes / Commentaires',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      controller.saisirResultats(
                        matchId: match['id'],
                        buts: buts,
                        notes: notesCtrl.text,
                        equipe1Id: match['equipe_1_id'],
                        equipe2Id: match['equipe_2_id'],
                      );
                    },
                    child: const Text('Enregistrer'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _teamScoreDisplay(String label, int score, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        Text(
          '$score',
          style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  void _ajouterBut(BuildContext context, String matchId, RxList buts) {
    String? membreId;
    String? passeurId;
    int? equipeNum = 1;
    final minuteCtrl = TextEditingController();
    String typeBut = 'normal';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Ajouter un but'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: membreId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Joueur',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: (equipeNum == 1
                        ? controller.membresEquipe1
                        : controller.membresEquipe2)
                    .map(
                      (m) => DropdownMenuItem<String>(
                        value: m['id'] as String,
                        child: Text('${m['prenom']} ${m['nom']}'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => membreId = v,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: equipeNum,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Équipe',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: [1, 2]
                          .map(
                            (n) => DropdownMenuItem(
                              value: n,
                              child: Text('Équipe $n'),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        setState(() {
                          equipeNum = v;
                          membreId = null; // Reset selection
                          passeurId = null;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: minuteCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Minute',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: typeBut,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Type',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: ['normal', 'penalty', 'coup_franc']
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() => typeBut = v ?? 'normal'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: passeurId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Passeur (Optionnel)',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: (equipeNum == 1
                        ? controller.membresEquipe1
                        : controller.membresEquipe2)
                    .map(
                      (m) => DropdownMenuItem<String>(
                        value: m['id'] as String,
                        child: Text('${m['prenom']} ${m['nom']}'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => passeurId = v,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                if (membreId == null) return;
                final membre = controller.tousLesMembres.firstWhere(
                  (m) => m['id'] == membreId,
                );
                String? pNom;
                if (passeurId != null) {
                  final p = controller.tousLesMembres.firstWhere(
                    (m) => m['id'] == passeurId,
                  );
                  pNom = '${p['prenom']} ${p['nom']}';
                }
                buts.add({
                  'membre_id': membreId,
                  'nom': '${membre['prenom']} ${membre['nom']}',
                  'equipe_num': equipeNum,
                  'minute': int.tryParse(minuteCtrl.text) ?? 0,
                  'type_but': typeBut,
                  'passeur_id': passeurId,
                  'passeur_nom': pNom,
                });
                Navigator.pop(ctx);
              },
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );
  }
}
