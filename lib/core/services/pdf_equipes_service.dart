import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfEquipesService {
  static Future<void> genererEtPartager({
    required int semaine,
    required int annee,
    required String cap1Nom,
    required String cap2Nom,
    required List<Map<String, dynamic>> equipe1,
    required List<Map<String, dynamic>> equipe2,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // En-tête
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(
                  color: PdfColors.green800,
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'CHAMPERLIN FC',
                          style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 22,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'Feuille d\'équipes — Semaine $semaine / $annee',
                          style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    pw.Text('⚽', style: const pw.TextStyle(fontSize: 36)),
                  ],
                ),
              ),

              pw.SizedBox(height: 24),

              // Deux colonnes
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Équipe 1
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _buildEquipeHeader(
                          'ÉQUIPE 1',
                          cap1Nom,
                          PdfColors.blue800,
                        ),
                        pw.SizedBox(height: 8),
                        ...equipe1.map((j) => _buildJoueurRow(j)),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          '${equipe1.length} joueur(s)',
                          style: pw.TextStyle(
                            fontSize: 10,
                            color: PdfColors.grey600,
                            fontStyle: pw.FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 24),
                  // Divider vertical
                  pw.Container(width: 1, height: 400, color: PdfColors.grey300),
                  pw.SizedBox(width: 24),
                  // Équipe 2
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _buildEquipeHeader(
                          'ÉQUIPE 2',
                          cap2Nom,
                          PdfColors.red800,
                        ),
                        pw.SizedBox(height: 8),
                        ...equipe2.map((j) => _buildJoueurRow(j)),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          '${equipe2.length} joueur(s)',
                          style: pw.TextStyle(
                            fontSize: 10,
                            color: PdfColors.grey600,
                            fontStyle: pw.FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              pw.SizedBox(height: 32),
              pw.Divider(color: PdfColors.grey300),
              pw.SizedBox(height: 8),
              pw.Text(
                'Match prévu : Samedi — Bonne chance à tous ! 💪',
                style: pw.TextStyle(
                  fontSize: 11,
                  color: PdfColors.grey600,
                  fontStyle: pw.FontStyle.italic,
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'equipes_semaine_$semaine.pdf',
    );
  }

  static pw.Widget _buildEquipeHeader(
    String titre,
    String capitaine,
    PdfColor color,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: pw.BoxDecoration(
        color: color,
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            titre,
            style: pw.TextStyle(
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
              fontSize: 14,
            ),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            'Capitaine : $capitaine',
            style: pw.TextStyle(color: PdfColors.white, fontSize: 10),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildJoueurRow(Map<String, dynamic> joueur) {
    final nom = '${joueur['prenom']} ${joueur['nom']}';
    final poste = joueur['poste'] ?? '';
    final sexe = joueur['sexe'] ?? '';
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 8),
      margin: const pw.EdgeInsets.only(bottom: 2),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(nom, style: const pw.TextStyle(fontSize: 11)),
          pw.Text(
            '$poste${sexe == 'Femme' ? ' ♀' : ''}',
            style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
          ),
        ],
      ),
    );
  }
}
