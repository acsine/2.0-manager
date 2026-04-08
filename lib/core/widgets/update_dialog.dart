import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/version_service.dart';

class UpdateDialog extends StatelessWidget {
  final UpdateStatus status;
  final String latestVersion;
  final String downloadUrl;

  const UpdateDialog({
    Key? key,
    required this.status,
    required this.latestVersion,
    required this.downloadUrl,
  }) : super(key: key);

  Future<void> _launchURL() async {
    final Uri url = Uri.parse(downloadUrl);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $downloadUrl');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMandatory = status == UpdateStatus.mandatory;

    return WillPopScope(
      onWillPop: () async => !isMandatory,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              isMandatory ? Icons.system_update : Icons.new_releases,
              color: isMandatory ? Colors.red : Colors.blue,
            ),
            const SizedBox(width: 12),
            const Text('Mise à jour disponible'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Une nouvelle version ($latestVersion) est disponible.',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              isMandatory
                  ? 'Cette mise à jour est obligatoire pour continuer à utiliser l\'application.'
                  : 'Nous vous recommandons de mettre à jour pour bénéficier des dernières améliorations.',
            ),
          ],
        ),
        actions: [
          if (!isMandatory)
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Plus tard'),
            ),
          ElevatedButton(
            onPressed: () => _launchURL(),
            style: ElevatedButton.styleFrom(
              backgroundColor: isMandatory ? Colors.red : Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Mettre à jour'),
          ),
        ],
      ),
    );
  }
}
