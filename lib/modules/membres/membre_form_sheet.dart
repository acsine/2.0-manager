import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/models/membre_model.dart';
import 'membres_controller.dart';

class MembreFormSheet {
  static void show(BuildContext context, {Membre? membre}) {
    final controller = Get.find<MembresController>();
    final nomCtrl = TextEditingController(text: membre?.nom ?? '');
    final prenomCtrl = TextEditingController(text: membre?.prenom ?? '');
    final telCtrl = TextEditingController(text: membre?.telephone ?? '');
    final emailCtrl = TextEditingController(text: membre?.email ?? '');
    final mailCtrl = TextEditingController(
      text: membre?.numeroMaillot?.toString() ?? '',
    );
    final formKey = GlobalKey<FormState>();
    String sexe = membre?.sexe ?? 'Homme';
    String poste = membre?.poste ?? 'Milieu';
    String role = membre?.role ?? 'membre';
    bool estMembreHonneur = membre?.estMembreHonneur ?? false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                      Text(
                        membre == null
                            ? 'Ajouter un membre'
                            : 'Modifier ${membre.nomComplet}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: _field(
                              prenomCtrl,
                              'Prénom',
                              validator: _required,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _field(nomCtrl, 'Nom', validator: _required),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _field(
                        telCtrl,
                        'Téléphone',
                        keyboard: TextInputType.phone,
                        validator: _required,
                      ),
                      const SizedBox(height: 12),
                      _field(
                        emailCtrl,
                        'Email (optionnel)',
                        keyboard: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: sexe,
                              decoration: _dec('Sexe'),
                              items: ['Homme', 'Femme']
                                  .map(
                                    (s) => DropdownMenuItem(
                                      value: s,
                                      child: Text(s),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) => setState(() => sexe = v!),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: poste,
                              decoration: _dec('Poste'),
                              items:
                                  [
                                        'Gardien',
                                        'Défenseur',
                                        'Milieu',
                                        'Attaquant',
                                      ]
                                      .map(
                                        (p) => DropdownMenuItem(
                                          value: p,
                                          child: Text(p),
                                        ),
                                      )
                                      .toList(),
                              onChanged: (v) => setState(() => poste = v!),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _field(
                              mailCtrl,
                              'N° Maillot',
                              keyboard: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: role,
                              decoration: _dec('Rôle'),
                              items: [
                                'membre',
                                'capitaine',
                                'comptable',
                                'tresoriere',
                                'admin',
                                'super_admin'
                              ]
                                  .map(
                                    (r) => DropdownMenuItem(
                                      value: r,
                                      child: Text(r),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) => setState(() => role = v!),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        title: const Text('Membre d\'honneur'),
                        subtitle: const Text('Titre honorifique'),
                        value: estMembreHonneur,
                        onChanged: (v) => setState(() => estMembreHonneur = v),
                        contentPadding: EdgeInsets.zero,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            if (!formKey.currentState!.validate()) return;
                            final data = {
                              'nom': nomCtrl.text.trim().toUpperCase(),
                              'prenom': prenomCtrl.text.trim(),
                              'sexe': sexe,
                              'telephone': telCtrl.text.trim(),
                              'email': emailCtrl.text.trim().isEmpty
                                  ? null
                                  : emailCtrl.text.trim(),
                              'poste': poste,
                              'role': role,
                              'est_membre_honneur': estMembreHonneur,
                              'numero_maillot': mailCtrl.text.trim().isEmpty
                                  ? null
                                  : int.tryParse(mailCtrl.text),
                            };
                            if (membre == null) {
                              data['solde_actuel'] = 0.0;
                              data['statut'] = 'a_jour';
                              data['est_actif'] = true;
                              controller.ajouterMembre(data);
                            } else {
                              controller.modifierMembre(membre.id, data);
                            }
                          },
                          child: Text(
                            membre == null ? 'Ajouter' : 'Enregistrer',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  static InputDecoration _dec(String label) => InputDecoration(
    labelText: label,
    border: const OutlineInputBorder(),
    isDense: true,
  );

  static Widget _field(
    TextEditingController ctrl,
    String label, {
    TextInputType? keyboard,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboard,
      validator: validator,
      decoration: _dec(label),
    );
  }

  static String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Champ requis' : null;
}
