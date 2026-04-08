import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'stats_controller.dart';

class StatsView extends GetView<StatsController> {
  const StatsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(StatsController());
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Statistiques'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Buteurs'),
              Tab(text: 'Récompenses'),
              Tab(text: 'Présences'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildButeurs(context),
            _buildRecompenses(context),
            _buildPresences(context),
          ],
        ),
      ),
    );
  }

  Widget _buildButeurs(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value)
        return const Center(child: CircularProgressIndicator());
      if (controller.buteurs.isEmpty) {
        return const Center(
          child: Text(
            'Aucun but enregistré',
            style: TextStyle(color: Colors.grey),
          ),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: controller.buteurs.length,
        itemBuilder: (ctx, i) {
          final b = controller.buteurs[i];
          final isTop3 = i < 3;
          return Card(
            color: isTop3 ? Colors.amber.shade50 : null,
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isTop3 ? Colors.amber : Colors.grey.shade300,
                child: Text(
                  '${i + 1}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isTop3 ? Colors.white : Colors.grey.shade700,
                  ),
                ),
              ),
              title: Text(
                '${b['prenom']} ${b['nom']}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(b['poste'] ?? ''),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.sports_soccer, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    '${b['total_buts']}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildRecompenses(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value)
        return const Center(child: CircularProgressIndicator());
      if (controller.recompenses.isEmpty) {
        return const Center(
          child: Text(
            'Aucune récompense',
            style: TextStyle(color: Colors.grey),
          ),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: controller.recompenses.length,
        itemBuilder: (ctx, i) {
          final r = controller.recompenses[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${r['prenom']} ${r['nom']}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      if ((r['fois_homme_match'] as int? ?? 0) > 0)
                        _badge(
                          '🏅 Homme du match x${r['fois_homme_match']}',
                          Colors.blue,
                        ),
                      if ((r['fois_femme_match'] as int? ?? 0) > 0)
                        _badge(
                          '🏅 Femme du match x${r['fois_femme_match']}',
                          Colors.pink,
                        ),
                      if ((r['fois_fair_play'] as int? ?? 0) > 0)
                        _badge(
                          '🤝 Fair-play x${r['fois_fair_play']}',
                          Colors.green,
                        ),
                      if ((r['victoires_capitaine'] as int? ?? 0) > 0)
                        _badge(
                          '⭐ Capitaine vainqueur x${r['victoires_capitaine']}',
                          Colors.purple,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildPresences(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value)
        return const Center(child: CircularProgressIndicator());
      if (controller.presenceStats.isEmpty) {
        return const Center(
          child: Text('Aucune donnée', style: TextStyle(color: Colors.grey)),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: controller.presenceStats.length,
        itemBuilder: (ctx, i) {
          final p = controller.presenceStats[i];
          final total = (p['total'] as int? ?? 0);
          final presents = (p['presents'] as int? ?? 0);
          final pct = total > 0 ? presents / total : 0.0;
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '${p['prenom']} ${p['nom']}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      Text(
                        '$presents/$total',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: pct >= 0.7
                              ? Colors.green
                              : pct >= 0.5
                              ? Colors.orange
                              : Colors.red,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: pct,
                    backgroundColor: Colors.grey.shade200,
                    color: pct >= 0.7
                        ? Colors.green
                        : pct >= 0.5
                        ? Colors.orange
                        : Colors.red,
                    minHeight: 6,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(pct * 100).toStringAsFixed(0)}% de présence',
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

  Widget _badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
