class SelectionCapitaine {
  final String id;
  final int semaine;
  final int annee;
  final String? capitaine1Id;
  final String? capitaine2Id;
  final String statut;
  final DateTime? draftDeadline;
  final DateTime createdAt;
  final DateTime updatedAt;

  SelectionCapitaine({
    required this.id,
    required this.semaine,
    required this.annee,
    this.capitaine1Id,
    this.capitaine2Id,
    required this.statut,
    this.draftDeadline,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SelectionCapitaine.fromJson(Map<String, dynamic> json) {
    return SelectionCapitaine(
      id: json['id'],
      semaine: json['semaine'],
      annee: json['annee'],
      capitaine1Id: json['capitaine_1_id'],
      capitaine2Id: json['capitaine_2_id'],
      statut: json['statut'],
      draftDeadline: json['draft_deadline'] != null
          ? DateTime.parse(json['draft_deadline'])
          : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'semaine': semaine,
      'annee': annee,
      'capitaine_1_id': capitaine1Id,
      'capitaine_2_id': capitaine2Id,
      'statut': statut,
      'draft_deadline': draftDeadline?.toIso8601String(),
    };
  }
}

class Equipe {
  final String id;
  final String selectionId;
  final int equipeNumero;
  final String? capitaineId;
  final List<int>? ordreSelection;
  final DateTime createdAt;

  Equipe({
    required this.id,
    required this.selectionId,
    required this.equipeNumero,
    this.capitaineId,
    this.ordreSelection,
    required this.createdAt,
  });

  factory Equipe.fromJson(Map<String, dynamic> json) {
    return Equipe(
      id: json['id'],
      selectionId: json['selection_id'],
      equipeNumero: json['equipe_numero'],
      capitaineId: json['capitaine_id'],
      ordreSelection: json['ordre_selection'] != null
          ? List<int>.from(json['ordre_selection'])
          : null,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
