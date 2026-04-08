import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'home_controller.dart';
import '../../routes/app_routes.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(HomeController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('CHAMPERLIN'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => controller.logout(),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return RefreshIndicator(
          onRefresh: controller.loadDashboard,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProfilCard(context),
                const SizedBox(height: 12),
                _buildPresenceBanner(context),
                _buildPendingBanner(context),
                const SizedBox(height: 20),
                _buildStatsRow(context),
                const SizedBox(height: 24),
                _buildSectionTitle(context, 'Gestion'),
                const SizedBox(height: 12),
                _buildMainActions(context),
                const SizedBox(height: 24),
                _buildSectionTitle(context, 'Semaine en cours'),
                const SizedBox(height: 12),
                _buildSemaineCard(context),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).primaryColor,
      ),
    );
  }

  Widget _buildPresenceBanner(BuildContext context) {
    return Obx(() {
      final statut = controller.presenceStatut.value;
      if (statut == 'expired' || controller.membreCurrent.value == null) {
        return const SizedBox.shrink();
      }

      if (statut != null) {
        final isPresent = statut == 'present';
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isPresent ? Colors.green.shade50 : Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isPresent ? Colors.green.shade200 : Colors.blue.shade200,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isPresent ? Icons.check_circle : Icons.info,
                color: isPresent ? Colors.green : Colors.blue,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  isPresent
                      ? 'Vous avez signalé votre présence cette semaine.'
                      : 'Vous avez signalé votre absence justifiée.',
                  style: TextStyle(
                    color: isPresent
                        ? Colors.green.shade800
                        : Colors.blue.shade800,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue.shade300, width: 2),
        ),
        child: Column(
          children: [
            const Row(
              children: [
                Icon(Icons.event_available, color: Colors.blue),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Serez-vous présent ce week-end ?',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: controller.isLoading.value
                        ? null
                        : () => controller.signalPresence('present'),
                    child: const Text('Présent'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red.shade700,
                      side: BorderSide(color: Colors.red.shade700),
                    ),
                    onPressed: controller.isLoading.value
                        ? null
                        : () => controller.signalPresence('absent_justifie'),
                    child: const Text('Absent (Justifié)'),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildPendingBanner(BuildContext context) {
    return Obx(() {
      final count = controller.inscriptionsEnAttente.value;
      if (count == 0) return const SizedBox.shrink();
      return GestureDetector(
        onTap: () => Get.toNamed(AppRoutes.MEMBRES_LIST),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.orange.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange.shade300),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.person_add,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$count inscription${count > 1 ? 's' : ''} en attente',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange.shade900,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'Appuie pour valider',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.orange.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.orange.shade700),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildProfilCard(BuildContext context) {
    final membre = controller.membreCurrent.value;
    if (membre == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Theme.of(context).primaryColor,
                child: const Icon(Icons.person, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 16),
              const Text('Profil non configuré'),
            ],
          ),
        ),
      );
    }
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 35,
              backgroundColor: Theme.of(context).primaryColor,
              backgroundImage: membre.photoUrl != null
                  ? NetworkImage(membre.photoUrl!)
                  : null,
              child: membre.photoUrl == null
                  ? Text(
                      membre.prenom[0] + membre.nom[0],
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    membre.nomComplet,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    membre.poste,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: membre.estAJour
                              ? Colors.green.shade50
                              : Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: membre.estAJour ? Colors.green : Colors.red,
                          ),
                        ),
                        child: Text(
                          membre.estAJour ? '✅ À jour' : '⚠️ Non à jour',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: membre.estAJour
                                ? Colors.green.shade700
                                : Colors.red.shade700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${membre.soldeActuel.toStringAsFixed(0)} FCFA',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: membre.soldeActuel >= 0
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context) {
    return Row(
      children: [
        _buildStatChip(
          context,
          '${controller.stats['total_membres'] ?? 0}',
          'Membres',
          Colors.blue,
        ),
        const SizedBox(width: 8),
        _buildStatChip(
          context,
          '${controller.stats['membres_a_jour'] ?? 0}',
          'À jour',
          Colors.green,
        ),
        const SizedBox(width: 8),
        _buildStatChip(
          context,
          '${controller.stats['membres_non_a_jour'] ?? 0}',
          'Non à jour',
          const Color.fromARGB(255, 221, 35, 60),
        ),
        const SizedBox(width: 8),
        _buildStatChip(
          context,
          '${controller.stats['total_matchs'] ?? 0}',
          'Matchs',
          Colors.purple,
        ),
      ],
    );
  }

  Widget _buildStatChip(
    BuildContext context,
    String value,
    String label,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 9, color: color.withOpacity(0.8)),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainActions(BuildContext context) {
    var actions = <_ActionItem>[
      _ActionItem('Membres', Icons.people, Colors.blue, AppRoutes.MEMBRES_LIST),
      _ActionItem(
        'Finances',
        Icons.account_balance_wallet,
        Colors.green,
        AppRoutes.FINANCES,
      ),
      _ActionItem(
        'Présences',
        Icons.fact_check,
        Colors.orange,
        AppRoutes.PRESENCES,
      ),
      if (controller.estCapitaine || controller.isAdmin)
        _ActionItem('Draft', Icons.group_add, Colors.purple, AppRoutes.DRAFT),
      _ActionItem('Matchs', Icons.sports_soccer, Colors.red, AppRoutes.MATCHS),
      _ActionItem('Infos', Icons.chat, Colors.lightBlue, AppRoutes.CHAT),
      _ActionItem('Stats', Icons.bar_chart, Colors.teal, AppRoutes.STATS),
      _ActionItem(
        'Classements',
        Icons.emoji_events,
        Colors.amber,
        AppRoutes.CLASSEMENTS,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 88,
      ),
      itemCount: actions.length,
      itemBuilder: (context, i) {
        final a = actions[i];
        return GestureDetector(
          onTap: () => Get.toNamed(a.route),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: a.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: a.color.withOpacity(0.3)),
                ),
                child: Icon(a.icon, color: a.color, size: 24),
              ),
              const SizedBox(height: 6),
              Text(
                a.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSemaineCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: Theme.of(context).primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Semaine ${controller.semaineActuelle}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            Obx(() {
              final caps = controller.capitainesSemaine.value;
              if (caps == null) {
                return Column(
                  children: [
                    const Text(
                      'Aucun capitaine désigné cette semaine.',
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    if (controller.isAdmin)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => Get.toNamed(AppRoutes.DRAFT),
                          icon: const Icon(Icons.group_add, size: 18),
                          label: const Text('Désigner les capitaines'),
                        ),
                      ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCapitaineRow(
                    '⚽ Capitaine 1',
                    caps['cap1_nom'] ?? '?',
                    Colors.blue,
                  ),
                  const SizedBox(height: 8),
                  _buildCapitaineRow(
                    '⚽ Capitaine 2',
                    caps['cap2_nom'] ?? '?',
                    Colors.red,
                  ),
                  const SizedBox(height: 12),
                  if (controller.estCapitaine || controller.isAdmin)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => Get.toNamed(AppRoutes.DRAFT),
                        icon: const Icon(Icons.edit, size: 18),
                        label: const Text('Gérer le draft'),
                      ),
                    ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCapitaineRow(String role, String nom, Color color) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          '$role : ',
          style: const TextStyle(fontSize: 13, color: Colors.grey),
        ),
        Text(
          nom,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _ActionItem {
  final String label;
  final IconData icon;
  final Color color;
  final String route;
  const _ActionItem(this.label, this.icon, this.color, this.route);
}
