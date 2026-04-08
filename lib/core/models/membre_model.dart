import 'package:flutter/material.dart';

class Membre {
  final String id;
  final String? userId;
  final String nom;
  final String prenom;
  final String sexe;
  final DateTime? dateNaissance;
  final String telephone;
  final String? email;
  final String? photoUrl;
  final String poste;
  final int? numeroMaillot;
  final double soldeActuel;
  final String statut;
  final String role;
  final bool estActif;
  final bool estValide;
  final bool estMembreHonneur;
  final DateTime createdAt;
  final DateTime updatedAt;

  Membre({
    required this.id,
    this.userId,
    required this.nom,
    required this.prenom,
    required this.sexe,
    this.dateNaissance,
    required this.telephone,
    this.email,
    this.photoUrl,
    required this.poste,
    this.numeroMaillot,
    required this.soldeActuel,
    required this.statut,
    required this.role,
    required this.estActif,
    required this.estValide,
    this.estMembreHonneur = false,
    required this.createdAt,
    required this.updatedAt,
  });

  // Getters
  String get nomComplet => '$prenom $nom';
  bool get estAJour => statut == 'a_jour';
  bool get estAdmin => role == 'admin' || role == 'super_admin';
  bool get estSuperAdmin => role == 'super_admin';
  bool get estComptable => role == 'comptable' || role == 'tresoriere' || role == 'admin' || role == 'super_admin';
  bool get estTresoriere => role == 'tresoriere';
  bool get estCapitaine => role == 'capitaine' || role == 'admin' || role == 'super_admin';

  bool get peutEditerMembres => estAdmin;
  bool get peutGererFinances => estComptable || estTresoriere;
  bool get peutGererMatchs => estAdmin;
  bool get peutVoirToutPresence => estAdmin || estComptable;
  bool get peutVoterDraft => estCapitaine || estAdmin;

  Color get statutColor => estAJour ? Colors.green : Colors.red;
  IconData get statutIcon => estAJour ? Icons.check_circle : Icons.warning;

  factory Membre.fromJson(Map<String, dynamic> json) {
    return Membre(
      id: json['id'],
      userId: json['user_id'],
      nom: json['nom'],
      prenom: json['prenom'],
      sexe: json['sexe'],
      dateNaissance: json['date_naissance'] != null
          ? DateTime.parse(json['date_naissance'])
          : null,
      telephone: json['telephone'],
      email: json['email'],
      photoUrl: json['photo_url'],
      poste: json['poste'],
      numeroMaillot: json['numero_maillot'],
      soldeActuel: (json['solde_actuel'] as num).toDouble(),
      statut: json['statut'],
      role: json['role'] ?? 'membre',
      estActif: json['est_actif'] ?? true,
      estValide: json['est_valide'] ?? true,
      estMembreHonneur: json['est_membre_honneur'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'nom': nom,
      'prenom': prenom,
      'sexe': sexe,
      'date_naissance': dateNaissance?.toIso8601String(),
      'telephone': telephone,
      'email': email,
      'photo_url': photoUrl,
      'poste': poste,
      'numero_maillot': numeroMaillot,
      'solde_actuel': soldeActuel,
      'statut': statut,
      'role': role,
      'est_actif': estActif,
      'est_valide': estValide,
      'est_membre_honneur': estMembreHonneur,
    };
  }

  Membre copyWith({
    String? nom,
    String? prenom,
    String? sexe,
    DateTime? dateNaissance,
    String? telephone,
    String? email,
    String? photoUrl,
    String? poste,
    int? numeroMaillot,
    double? soldeActuel,
    String? statut,
    String? role,
    bool? estActif,
    bool? estValide,
    bool? estMembreHonneur,
  }) {
    return Membre(
      id: id,
      userId: userId,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      sexe: sexe ?? this.sexe,
      dateNaissance: dateNaissance ?? this.dateNaissance,
      telephone: telephone ?? this.telephone,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      poste: poste ?? this.poste,
      numeroMaillot: numeroMaillot ?? this.numeroMaillot,
      soldeActuel: soldeActuel ?? this.soldeActuel,
      statut: statut ?? this.statut,
      role: role ?? this.role,
      estActif: estActif ?? this.estActif,
      estValide: estValide ?? this.estValide,
      estMembreHonneur: estMembreHonneur ?? this.estMembreHonneur,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
