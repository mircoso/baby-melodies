import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_info.dart';

/// Opens the dialog with licence, source code, privacy and third-party notices.
class AboutButton extends StatelessWidget {
  const AboutButton({super.key});

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () =>
        unawaited(showDialog<void>(context: context, builder: (_) => const _InfoDialog())),
    child: const Text('Informazioni'),
  );
}

/// Opens the author's PayPal page.
class DonateButton extends StatelessWidget {
  const DonateButton({super.key});

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: () => unawaited(launchUrl(AppInfo.donate)),
    icon: const Icon(Icons.favorite, size: 18),
    label: const Text('Dona'),
  );
}

class _InfoDialog extends StatelessWidget {
  const _InfoDialog();

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Baby Melodies'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Versione ${AppInfo.version}\n${AppInfo.copyright}\n\n'
            'Software libero con licenza GNU AGPL v3 o successiva, distribuito '
            'senza alcuna garanzia.',
          ),
          const SizedBox(height: 12),
          _Link('Codice sorgente', () => launchUrl(AppInfo.source)),
          _Link('Privacy', () => launchUrl(AppInfo.privacy)),
          _Link('Licenze di terze parti', () async {
            showLicensePage(
              context: context,
              applicationName: 'Baby Melodies',
              applicationVersion: AppInfo.version,
              applicationLegalese: AppInfo.copyright,
            );
          }),
        ],
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Chiudi')),
    ],
  );
}

class _Link extends StatelessWidget {
  const _Link(this.label, this.onTap);

  final String label;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    style: TextButton.styleFrom(
      padding: EdgeInsets.zero,
      alignment: AlignmentDirectional.centerStart,
    ),
    onPressed: () => unawaited(onTap()),
    child: Text(label),
  );
}
