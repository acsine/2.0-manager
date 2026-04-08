import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'membres_controller.dart';
import 'membre_form_sheet.dart';
import '../dashboard/home_controller.dart';

class MembresListView extends GetView<MembresController> {
  const MembresListView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(MembresController());
    return Scaffold(
      appBar: AppBar(
        title: const Text('Membres'),
        bottom: TabBar(
          controller: controller.tabController,
          isScrollable: true,
          tabs: [
            const Tab(text: 'Tous'),
            const Tab(text: 'À jour'),
            const Tab(text: 'Non à jour'),
            Tab(
              child: Obx(
                () => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('En attente'),
                    if (controller.membresEnAttente.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${controller.membresEnAttente.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Rechercher un membre...',
                prefixIcon: const Icon(Icons.search),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
              onChanged: controller.rechercher,
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              // Tab "En attente" → affichage spécial
              if (controller.tabController.index == 3) {
                return _buildEnAttenteList(context);
              }

              // Tabs normaux
              if (controller.membresFiltres.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.people_outline, size: 60, color: Colors.grey),
                      SizedBox(height: 12),
                      Text(
                        'Aucun membre trouvé',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: controller.fetchMembres,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: controller.membresFiltres.length,
                  itemBuilder: (context, i) {
                    final m = controller.membresFiltres[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: m.estAJour
                              ? Colors.green
                              : Colors.red,
                          backgroundImage: m.photoUrl != null
                              ? NetworkImage(m.photoUrl!)
                              : null,
                          child: m.photoUrl == null
                              ? Text(
                                  m.prenom[0] + m.nom[0],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              : null,
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                m.nomComplet,
                                style:
                                    const TextStyle(fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (m.estMembreHonneur) ...[
                              const SizedBox(width: 8),
                              const Tooltip(
                                message: 'Membre d\'honneur',
                                child:
                                    Text('🎖️', style: TextStyle(fontSize: 16)),
                              ),
                            ],
                          ],
                        ),
                        subtitle: Text('${m.poste} • ${m.telephone}'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${m.soldeActuel.toStringAsFixed(0)} FCFA',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: m.soldeActuel >= 0
                                    ? Colors.green
                                    : Colors.red,
                                fontSize: 13,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: m.estAJour
                                    ? Colors.green.shade50
                                    : Colors.red.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                m.estAJour ? 'À jour' : 'Non à jour',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: m.estAJour
                                      ? Colors.green.shade700
                                      : Colors.red.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        onTap: controller.isAdmin
                            ? () => MembreFormSheet.show(context, membre: m)
                            : null,
                        onLongPress: controller.isAdmin
                            ? () => _confirmDelete(context, m.id, m.nomComplet)
                            : null,
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: controller.isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => MembreFormSheet.show(context),
              icon: const Icon(Icons.person_add),
              label: const Text('Ajouter'),
            )
          : null,
    );
  }

  /// Liste des inscriptions en attente de validation
  Widget _buildEnAttenteList(BuildContext context) {
    if (controller.membresEnAttente.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.how_to_reg, size: 60, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              'Aucune inscription en attente',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: controller.fetchMembres,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: controller.membresEnAttente.length,
        itemBuilder: (context, i) {
          final m = controller.membresEnAttente[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            color: Colors.orange.shade50,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.orange,
                        child: Text(
                          m.prenom[0] + m.nom[0],
                          style: const TextStyle(
                            color: Colors.white,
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
                              m.nomComplet,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              '${m.poste} • ${m.sexe}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade200,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          '⏳ En attente',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '📞 ${m.telephone}  •  📧 ${m.email ?? "—"}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  if (Get.isRegistered<HomeController>() &&
                      Get.find<HomeController>().isAdmin) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                _confirmRefus(context, m.id, m.nomComplet),
                            icon: const Icon(
                              Icons.close,
                              size: 18,
                              color: Colors.red,
                            ),
                            label: const Text(
                              'Refuser',
                              style: TextStyle(color: Colors.red),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.red),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => controller.validerMembre(m.id),
                            icon: const Icon(Icons.check, size: 18),
                            label: const Text('Valider'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, String id, String nom) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer'),
        content: Text('Désactiver $nom ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              controller.supprimerMembre(id);
            },
            child: const Text(
              'Supprimer',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmRefus(BuildContext context, String id, String nom) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Refuser l\'inscription'),
        content: Text('Refuser l\'inscription de $nom ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              controller.refuserMembre(id);
            },
            child: const Text('Refuser', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
