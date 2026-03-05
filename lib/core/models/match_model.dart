class Match {
  final String id;
  final String selectionId;
  final int semaine;
  final int annee;
  final DateTime dateMatch;
  final String? equipe1Id;
  final String? equipe2Id;
  final int? scoreEquipe1;
  final int? scoreEquipe2;
  final int? equipeGagnante;
  final String? hommeMatchEq1;
  final String? femmeMatchEq1;
  final String? fairPlayEq1;
  final String? hommeMatchEq2;
  final String? femmeMatchEq2;
  final String? fairPlayEq2;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Match({
    required this.id,
    required this.selectionId,
    required this.semaine,
    required this.annee,
    required this.dateMatch,
    this.equipe1Id,
    this.equipe2Id,
    this.scoreEquipe1,
    this.scoreEquipe2,
    this.equipeGagnante,
    this.hommeMatchEq1,
    this.femmeMatchEq1,
    this.fairPlayEq1,
    this.hommeMatchEq2,
    this.femmeMatchEq2,
    this.fairPlayEq2,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Match.fromJson(Map<String, dynamic> json) {
    return Match(
      id: json['id'],
      selectionId: json['selection_id'],
      semaine: json['semaine'],
      annee: json['annee'],
      dateMatch: DateTime.parse(json['date_match']),
      equipe1Id: json['equipe_1_id'],
      equipe2Id: json['equipe_2_id'],
      scoreEquipe1: json['score_equipe_1'],
      scoreEquipe2: json['score_equipe_2'],
      equipeGagnante: json['equipe_gagnante'],
      hommeMatchEq1: json['homme_match_eq1_id'],
      femmeMatchEq1: json['femme_match_eq1_id'],
      fairPlayEq1: json['fair_play_eq1_id'],
      hommeMatchEq2: json['homme_match_eq2_id'],
      femmeMatchEq2: json['femme_match_eq2_id'],
      fairPlayEq2: json['fair_play_eq2_id'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'selection_id': selectionId,
      'semaine': semaine,
      'annee': annee,
      'date_match': dateMatch.toIso8601String(),
      'equipe_1_id': equipe1Id,
      'equipe_2_id': equipe2Id,
      'score_equipe_1': scoreEquipe1,
      'score_equipe_2': scoreEquipe2,
      'equipe_gagnante': equipeGagnante,
      'homme_match_eq1_id': hommeMatchEq1,
      'femme_match_eq1_id': femmeMatchEq1,
      'fair_play_eq1_id': fairPlayEq1,
      'homme_match_eq2_id': hommeMatchEq2,
      'femme_match_eq2_id': femmeMatchEq2,
      'fair_play_eq2_id': fairPlayEq2,
      'notes': notes,
    };
  }
}
