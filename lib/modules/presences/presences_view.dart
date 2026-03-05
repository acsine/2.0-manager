import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'presences_controller.dart';

class PresencesView extends GetView<PresencesController> {
  const PresencesView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(PresencesController());
    return Scaffold(
      appBar: AppBar(
        title: const Text('Présences'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Chip(
              label: Text(
                'Sem. ${controller.semaineActuelle} / ${controller.anneeActuelle}',
                style: const TextStyle(fontSize: 12),
              ),
              backgroundColor: Theme.of(context).primaryColor.withOpacity(0.15),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value)
          return const Center(child: CircularProgressIndicator());
        if (controller.membres.isEmpty) {
          return const Center(
            child: Text(
              'Aucun membre actif trouvé.',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }
        return Column(
          children: [
            // Légende
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.grey.shade50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _legend('✅ Présent', Colors.green),
                  _legend('⏰ Retard', Colors.orange),
                  _legend('🚫 Abs. NJ', Colors.red),
                  _legend('✔️ Abs. J', Colors.blue),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: controller.membres.length,
                itemBuilder: (ctx, i) {
                  final m = controller.membres[i];
                  final id = m['id'] as String;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${m['prenom']} ${m['nom']}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Obx(() {
                            final statut =
                                controller.presences[id] ?? 'present';
                            return Wrap(
                              spacing: 6,
                              children: [
                                _chip(
                                  'Présent',
                                  'present',
                                  statut,
                                  Colors.green,
                                  () => controller.setPresence(id, 'present'),
                                ),
                                _chip(
                                  'Retard',
                                  'retard',
                                  statut,
                                  Colors.orange,
                                  () => controller.setPresence(id, 'retard'),
                                ),
                                _chip(
                                  'Abs. NJ',
                                  'absent_non_justifie',
                                  statut,
                                  Colors.red,
                                  () => controller.setPresence(
                                    id,
                                    'absent_non_justifie',
                                  ),
                                ),
                                _chip(
                                  'Abs. J',
                                  'absent_justifie',
                                  statut,
                                  Colors.blue,
                                  () => controller.setPresence(
                                    id,
                                    'absent_justifie',
                                  ),
                                ),
                              ],
                            );
                          }),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: Obx(
                    () => ElevatedButton.icon(
                      onPressed: controller.isSaving.value
                          ? null
                          : controller.sauvegarderPresences,
                      icon: controller.isSaving.value
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save),
                      label: Text(
                        controller.isSaving.value
                            ? 'Enregistrement...'
                            : 'Enregistrer les présences',
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _legend(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }

  Widget _chip(
    String label,
    String value,
    String current,
    Color color,
    VoidCallback onTap,
  ) {
    final selected = current == value;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? color : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(selected ? 1 : 0.4)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: selected ? Colors.white : color,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
