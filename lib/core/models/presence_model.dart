class Presence {
  final String id;
  final String membreId;
  final int semaine;
  final int annee;
  final String statutPresence;
  final String? motifAbsence;
  final double penaliteAppliquee;
  final bool traite;
  final DateTime createdAt;
  final DateTime updatedAt;

  Presence({
    required this.id,
    required this.membreId,
    required this.semaine,
    required this.annee,
    required this.statutPresence,
    this.motifAbsence,
    required this.penaliteAppliquee,
    required this.traite,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Presence.fromJson(Map<String, dynamic> json) {
    return Presence(
      id: json['id'],
      membreId: json['membre_id'],
      semaine: json['semaine'],
      annee: json['annee'],
      statutPresence: json['statut_presence'],
      motifAbsence: json['motif_absence'],
      penaliteAppliquee: (json['penalite_appliquee'] as num).toDouble(),
      traite: json['traite'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'membre_id': membreId,
      'semaine': semaine,
      'annee': annee,
      'statut_presence': statutPresence,
      'motif_absence': motifAbsence,
      'penalite_appliquee': penaliteAppliquee,
      'traite': traite,
    };
  }
}
