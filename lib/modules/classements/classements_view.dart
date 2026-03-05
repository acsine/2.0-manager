import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../stats/stats_controller.dart';

class ClassementsView extends StatelessWidget {
  const ClassementsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StatsController(), tag: 'classements');
    return Scaffold(
      appBar: AppBar(title: const Text('Classements')),
      body: Obx(() {
        if (controller.isLoading.value)
          return const Center(child: CircularProgressIndicator());
        return RefreshIndicator(
          onRefresh: controller.loadStats,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle(context, '🥅 Top Buteurs'),
                const SizedBox(height: 12),
                _buildPodium(context, controller),
                const SizedBox(height: 24),
                _sectionTitle(context, '🏅 Récompenses'),
                const SizedBox(height: 12),
                ...controller.recompenses
                    .take(5)
                    .map((r) => _recompenseCard(r)),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildPodium(BuildContext context, StatsController controller) {
    if (controller.buteurs.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('Aucun buteur', style: TextStyle(color: Colors.grey)),
        ),
      );
    }
    final top = controller.buteurs.take(5).toList();
    final medals = ['🥇', '🥈', '🥉', '4️⃣', '5️⃣'];
    final colors = [
      Colors.amber,
      Colors.blueGrey.shade300,
      Colors.brown.shade300,
    ];
    return Column(
      children: top.asMap().entries.map((entry) {
        final i = entry.key;
        final b = entry.value;
        final color = i < 3 ? colors[i] : Colors.grey.shade200;
        return Card(
          color: i < 3 ? color.withOpacity(0.12) : null,
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Text(medals[i], style: const TextStyle(fontSize: 24)),
            title: Text(
              '${b['prenom']} ${b['nom']}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(b['poste'] ?? ''),
            trailing: Text(
              '${b['total_buts']} but${(b['total_buts'] as int) > 1 ? 's' : ''}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: i < 3 ? color : Colors.grey,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _recompenseCard(Map<String, dynamic> r) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.amber.shade100,
              child: Text(
                '${(r['prenom'] as String? ?? '?')[0]}${(r['nom'] as String? ?? '?')[0]}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.amber,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${r['prenom']} ${r['nom']}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  children: [
                    if ((r['fois_homme_match'] as int? ?? 0) > 0)
                      Text('🏅x${r['fois_homme_match']}'),
                    if ((r['fois_femme_match'] as int? ?? 0) > 0)
                      Text('💃x${r['fois_femme_match']}'),
                    if ((r['fois_fair_play'] as int? ?? 0) > 0)
                      Text('🤝x${r['fois_fair_play']}'),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
