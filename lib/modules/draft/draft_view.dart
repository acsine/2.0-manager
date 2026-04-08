import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/pdf_equipes_service.dart';
import 'selections_controller.dart';

import '../dashboard/home_controller.dart';

class DraftView extends GetView<SelectionsController> {
  const DraftView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(SelectionsController());
    return Scaffold(
      appBar: AppBar(
        title: const Text('Draft Équipes'),
        actions: [
          // PDF — visible seulement si draft terminé
          Obx(() {
            final done =
                controller.statut.value == 'complete' ||
                controller.statut.value == 'tirage_auto';
            if (!done || !controller.selectionExiste.value)
              return const SizedBox.shrink();
            return IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              tooltip: 'Générer PDF',
              onPressed: () => _genererPdf(),
            );
          }),
          // Réinitialiser — visible si sélection existe et isAdmin
          Obx(() {
            final isAdmin = Get.isRegistered<HomeController>()
                ? Get.find<HomeController>().isAdmin
                : false;
            if (!controller.selectionExiste.value || !isAdmin)
              return const SizedBox.shrink();
            return IconButton(
              icon: const Icon(Icons.restart_alt),
              tooltip: 'Réinitialiser la sélection',
              onPressed: () => _confirmReinitialiser(context),
            );
          }),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!controller.selectionExiste.value) {
          return _buildDesignationCapitaines(context);
        }
        return _buildDraft(context);
      }),
    );
  }

  // ── ÉTAPE 1 : Désignation des capitaines ───────────────────────────────────
  Widget _buildDesignationCapitaines(BuildContext context) {
    final isAdmin = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>().isAdmin
        : false;
    if (!isAdmin) {
      return const Center(
        child: Text(
          'Aucun draft en cours.',
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            color: Theme.of(context).primaryColor.withOpacity(0.08),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Désignez 2 capitaines, puis marquez les absents avant de démarrer le draft.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Capitaine 1
          const Text(
            'Capitaine 1',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 8),
          Obx(
            () => _membresDropdown(
              value: controller.capitaine1Id.value,
              onChanged: (v) => controller.capitaine1Id.value = v,
              exclude: controller.capitaine2Id.value,
            ),
          ),
          const SizedBox(height: 16),

          // Capitaine 2
          const Text(
            'Capitaine 2',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 8),
          Obx(
            () => _membresDropdown(
              value: controller.capitaine2Id.value,
              onChanged: (v) => controller.capitaine2Id.value = v,
              exclude: controller.capitaine1Id.value,
            ),
          ),
          const SizedBox(height: 24),

          // Absents
          Row(
            children: [
              const Text(
                'Marquer les absents',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const Spacer(),
              Obx(
                () => Text(
                  '${controller.absents.length} absent(s)',
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Obx(() {
            final membres = controller.membresEligibles;
            return Column(
              children: membres.map((m) {
                final id = m['id'] as String;
                final isAbsent = controller.estAbsent(id);
                return Card(
                  color: isAbsent ? Colors.red.shade50 : null,
                  margin: const EdgeInsets.only(bottom: 4),
                  child: CheckboxListTile(
                    dense: true,
                    value: isAbsent,
                    activeColor: Colors.red,
                    title: Text(
                      '${m['prenom']} ${m['nom']}',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        decoration: isAbsent
                            ? TextDecoration.lineThrough
                            : null,
                        color: isAbsent ? Colors.red : null,
                      ),
                    ),
                    subtitle: Text(
                      '${m['poste']} • ${m['sexe']}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    secondary: Icon(
                      isAbsent ? Icons.person_off : Icons.person,
                      color: isAbsent ? Colors.red : Colors.grey,
                      size: 20,
                    ),
                    controlAffinity: ListTileControlAffinity.trailing,
                    onChanged: (_) => controller.toggleAbsent(id),
                  ),
                );
              }).toList(),
            );
          }),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => controller.designerCapitaines(),
              icon: const Icon(Icons.sports),
              label: const Text(
                'Démarrer le Draft',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _membresDropdown({
    String? value,
    required Function(String?) onChanged,
    String? exclude,
  }) {
    final items = controller.membresEligibles
        .where((m) => m['id'] != exclude)
        .toList();
    final validValue = items.any((m) => m['id'] == value) ? value : null;
    return DropdownButtonFormField<String>(
      value: validValue,
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        isDense: true,
      ),
      hint: const Text('Sélectionner un capitaine'),
      items: items
          .map(
            (m) => DropdownMenuItem<String>(
              value: m['id'] as String,
              child: Text('${m['prenom']} ${m['nom']} — ${m['poste']}'),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }

  // ── ÉTAPE 2 : Draft ────────────────────────────────────────────────────────
  Widget _buildDraft(BuildContext context) {
    return Column(
      children: [
        // Statut
        Obx(() {
          final s = controller.statut.value;
          final isDone = s == 'complete' || s == 'tirage_auto';
          if (isDone) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              color: Colors.green.shade50,
              child: const Center(
                child: Text(
                  '✅ Draft terminé — équipes prêtes !',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }
          final tourEq = controller.tourActuel.value % 2 == 1 ? 1 : 2;
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            color: (tourEq == 1 ? Colors.blue : Colors.red).withOpacity(0.1),
            child: Center(
              child: Text(
                'Tour ${controller.tourActuel.value} — À Équipe $tourEq de choisir',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: tourEq == 1 ? Colors.blue : Colors.red,
                ),
              ),
            ),
          );
        }),

        // En-têtes équipes
        Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Expanded(child: _buildEquipeHeader(context, 1, Colors.blue)),
              const SizedBox(width: 8),
              Expanded(child: _buildEquipeHeader(context, 2, Colors.red)),
            ],
          ),
        ),

        // Joueurs disponibles
        Obx(() {
          final disponibles = controller.joueursDisponibles;
          if (disponibles.isEmpty &&
              (controller.statut.value == 'complete' ||
                  controller.statut.value == 'tirage_auto')) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Tous les joueurs sont sélectionnés.',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Joueurs disponibles (${disponibles.length})',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          );
        }),

        Expanded(
          child: Obx(() {
            final s = controller.statut.value;
            final peutSelectionner = s != 'complete' && s != 'tirage_auto';
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: controller.joueursDisponibles.length,
              itemBuilder: (ctx, i) {
                final j = controller.joueursDisponibles[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 6),
                  child: ListTile(
                    dense: true,
                    leading: CircleAvatar(
                      radius: 18,
                      backgroundColor: Theme.of(
                        context,
                      ).primaryColor.withOpacity(0.12),
                      child: Text(
                        '${(j['prenom'] as String)[0]}${(j['nom'] as String)[0]}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      '${j['prenom']} ${j['nom']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    subtitle: Text(
                      '${j['poste']} • ${j['sexe']}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    trailing: peutSelectionner
                        ? Builder(
                            builder: (context) {
                              final isMyTurnCap1 =
                                  controller.currentMembreId.value ==
                                      controller.capitaine1Id.value &&
                                  controller.tourActuel.value % 2 != 0;
                              final isMyTurnCap2 =
                                  controller.currentMembreId.value ==
                                      controller.capitaine2Id.value &&
                                  controller.tourActuel.value % 2 == 0;

                              if (isMyTurnCap1) {
                                return _selectBtn(
                                  'Choisir',
                                  Colors.blue,
                                  () =>
                                      controller.selectionnerJoueur(j['id'], 1),
                                );
                              } else if (isMyTurnCap2) {
                                return _selectBtn(
                                  'Choisir',
                                  Colors.red,
                                  () =>
                                      controller.selectionnerJoueur(j['id'], 2),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          )
                        : null,
                  ),
                );
              },
            );
          }),
        ),

        // Boutons bas
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Obx(() {
              final isAdmin = Get.isRegistered<HomeController>()
                  ? Get.find<HomeController>().isAdmin
                  : false;
              final done =
                  controller.statut.value == 'complete' ||
                  controller.statut.value == 'tirage_auto';
              if (done) {
                return SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () => _genererPdf(),
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('Générer PDF des équipes'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                  ),
                );
              }
              if (!isAdmin) return const SizedBox.shrink();
              return Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => controller.tirageAuto(),
                      icon: const Icon(Icons.shuffle, size: 18),
                      label: const Text('Tirage auto'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => controller.terminerDraft(),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Terminer'),
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildEquipeHeader(BuildContext context, int num, Color color) {
    return Obx(() {
      final joueurs = num == 1
          ? controller.equipe1Joueurs
          : controller.equipe2Joueurs;
      final capNom = num == 1
          ? controller.cap1Nom.value
          : controller.cap2Nom.value;
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Équipe $num',
              style: TextStyle(fontWeight: FontWeight.bold, color: color),
            ),
            Text(
              'Cap: $capNom',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
            Text(
              '${joueurs.length} joueur(s)',
              style: const TextStyle(fontSize: 11),
            ),
          ],
        ),
      );
    });
  }

  Widget _selectBtn(String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.13),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.5)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Future<void> _genererPdf() async {
    final data = controller.getDataPourPdf();
    await PdfEquipesService.genererEtPartager(
      semaine: data['semaine'] as int,
      annee: data['annee'] as int,
      cap1Nom: data['cap1'] as String,
      cap2Nom: data['cap2'] as String,
      equipe1: List<Map<String, dynamic>>.from(data['equipe1']),
      equipe2: List<Map<String, dynamic>>.from(data['equipe2']),
    );
  }

  void _confirmReinitialiser(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('⚠️ Réinitialiser la sélection ?'),
        content: const Text(
          'Cette action supprimera définitivement la sélection, les équipes et toutes les compositions de cette semaine. Voulez-vous continuer ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              controller.reinitialiserSelection();
            },
            child: const Text(
              'Réinitialiser',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
