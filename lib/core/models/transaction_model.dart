import 'package:flutter/material.dart';

class Transaction {
  final String id;
  final String membreId;
  final String type;
  final double montant;
  final double soldeAvant;
  final double soldeApres;
  final String? motif;
  final String? moyenPaiement;
  final String? referenceExterne;
  final String? effectuePar;
  final DateTime createdAt;

  Transaction({
    required this.id,
    required this.membreId,
    required this.type,
    required this.montant,
    required this.soldeAvant,
    required this.soldeApres,
    this.motif,
    this.moyenPaiement,
    this.referenceExterne,
    this.effectuePar,
    required this.createdAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      membreId: json['membre_id'],
      type: json['type'],
      montant: (json['montant'] as num).toDouble(),
      soldeAvant: (json['solde_avant'] as num).toDouble(),
      soldeApres: (json['solde_apres'] as num).toDouble(),
      motif: json['motif'],
      moyenPaiement: json['moyen_paiement'],
      referenceExterne: json['reference_externe'],
      effectuePar: json['effectue_par'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  String get typeLabel {
    switch (type) {
      case 'cotisation':
        return 'Cotisation';
      case 'penalite_retard':
        return 'Pénalité Retard';
      case 'penalite_absence':
        return 'Pénalité Absence';
      case 'paiement':
        return 'Paiement';
      case 'ajustement':
        return 'Ajustement';
      default:
        return type;
    }
  }

  Color get typeColor {
    if (montant > 0) return Colors.green;
    return Colors.red;
  }

  IconData get typeIcon {
    if (montant > 0) return Icons.add_circle;
    return Icons.remove_circle;
  }
}
