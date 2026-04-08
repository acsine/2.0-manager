import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/supabase_service.dart';
import '../../core/services/notification_service.dart';
import '../../routes/app_routes.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({Key? key}) : super(key: key);

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _nomCtrl = TextEditingController();
  final _prenomCtrl = TextEditingController();
  final _telCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _isLoading = false;
  bool _obscure1 = true;
  bool _obscure2 = true;
  String _sexe = 'Homme';
  String _poste = 'Milieu';

  @override
  void dispose() {
    _nomCtrl.dispose();
    _prenomCtrl.dispose();
    _telCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordCtrl.text != _confirmCtrl.text) {
      Get.snackbar(
        'Erreur',
        'Les mots de passe ne correspondent pas',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Créer le compte Auth Supabase (avec email)
      final authResponse = await SupabaseService.client.auth.signUp(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      );

      final userId = authResponse.user?.id;
      if (userId == null) throw Exception('Erreur création compte');

      // 2. Créer le membre avec est_valide = false
      await SupabaseService.client.from('membres').insert({
        'user_id': userId,
        'nom': _nomCtrl.text.trim().toUpperCase(),
        'prenom': _prenomCtrl.text.trim(),
        'sexe': _sexe,
        'telephone': _telCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'poste': _poste,
        'solde_actuel': 0.00,
        'statut': 'non_a_jour',
        'role': 'membre',
        'est_actif': true,
        'est_valide': false,
      });

      // Fetch Admins to notify
      try {
        final admins = await SupabaseService.client
            .from('membres')
            .select('user_id')
            .eq('role', 'admin');

        for (var admin in admins) {
          if (admin['user_id'] != null) {
            await NotificationService.sendPushNotification(
              recipientUserId: admin['user_id'] as String,
              title: 'Nouvelle Inscription',
              message:
                  '${_nomCtrl.text} ${_prenomCtrl.text} vient de s\'inscrire et attend validation.',
            );
          }
        }
      } catch (e) {
        print('Erreur envoi notification admin: $e');
      }

      // 3. Aller vers l'écran "en attente"
      await NotificationService.login(userId);
      Get.offAllNamed(AppRoutes.PENDING_VALIDATION);
    } catch (e) {
      Get.snackbar(
        'Erreur',
        e.toString(),
        backgroundColor: Colors.red.shade100,
        duration: const Duration(seconds: 8),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person_add,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Inscription',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Crée ton compte pour rejoindre CHAMPERLIN',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Prénom + Nom
                Row(
                  children: [
                    Expanded(
                      child: _buildField(_prenomCtrl, 'Prénom', Icons.person),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildField(_nomCtrl, 'Nom', Icons.person_outline),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                _buildField(
                  _telCtrl,
                  'Téléphone',
                  Icons.phone,
                  keyboard: TextInputType.phone,
                ),
                const SizedBox(height: 14),

                _buildField(
                  _emailCtrl,
                  'Email',
                  Icons.email,
                  keyboard: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Email requis';
                    if (!v.contains('@')) return 'Email invalide';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Sexe + Poste
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _sexe,
                        decoration: const InputDecoration(
                          labelText: 'Sexe',
                          border: OutlineInputBorder(),
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                        ),
                        items: ['Homme', 'Femme']
                            .map(
                              (s) => DropdownMenuItem(value: s, child: Text(s)),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _sexe = v!),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _poste,
                        decoration: const InputDecoration(
                          labelText: 'Poste',
                          border: OutlineInputBorder(),
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                        ),
                        items: ['Gardien', 'Défenseur', 'Milieu', 'Attaquant']
                            .map(
                              (p) => DropdownMenuItem(
                                value: p,
                                child: Text(p, style: TextStyle(fontSize: 13)),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _poste = v!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Mot de passe
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: _obscure1,
                  decoration: InputDecoration(
                    labelText: 'Mot de passe',
                    prefixIcon: const Icon(Icons.lock),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure1 ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () => setState(() => _obscure1 = !_obscure1),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Mot de passe requis';
                    if (v.length < 6) return 'Min 6 caractères';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _confirmCtrl,
                  obscureText: _obscure2,
                  decoration: InputDecoration(
                    labelText: 'Confirmer le mot de passe',
                    prefixIcon: const Icon(Icons.lock_outline),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure2 ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () => setState(() => _obscure2 = !_obscure2),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Confirmation requise';
                    return null;
                  },
                ),
                const SizedBox(height: 28),

                // Bouton S'inscrire
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _register,
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "S'inscrire",
                            style: TextStyle(fontSize: 16),
                          ),
                  ),
                ),
                const SizedBox(height: 16),

                // Lien vers login
                Center(
                  child: TextButton(
                    onPressed: () => Get.offAllNamed(AppRoutes.LOGIN),
                    child: const Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'Déjà un compte ? ',
                            style: TextStyle(color: Colors.grey),
                          ),
                          TextSpan(
                            text: 'Se connecter',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType? keyboard,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      validator:
          validator ??
          (v) => (v == null || v.trim().isEmpty) ? '$label requis' : null,
    );
  }
}
