import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_info.dart';
import '../l10n/app_localizations.dart';

/// Opens the dialog with licence, source code, privacy and third-party notices.
class AboutButton extends StatelessWidget {
  const AboutButton({super.key});

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () =>
        unawaited(showDialog<void>(context: context, builder: (_) => const _InfoDialog())),
    child: Text(AppLocalizations.of(context).about),
  );
}

/// Opens the author's PayPal page.
class DonateButton extends StatelessWidget {
  const DonateButton({super.key});

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: () => unawaited(launchUrl(AppInfo.donate)),
    icon: const Icon(Icons.favorite, size: 18),
    label: Text(AppLocalizations.of(context).donate),
  );
}

class _InfoDialog extends StatelessWidget {
  const _InfoDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    return AlertDialog(
      title: const Text('Baby Melodies'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.advice),
            const SizedBox(height: 12),
            Text(l10n.license(AppInfo.version, AppInfo.copyright)),
            const SizedBox(height: 12),
            _Link(l10n.sourceCode, () => launchUrl(AppInfo.source)),
            _Link(l10n.privacy, () => launchUrl(AppInfo.privacy(languageCode))),
            _Link(l10n.thirdParty, () async {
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
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.close))],
    );
  }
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
