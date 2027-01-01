import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_info.dart';
import '../l10n/app_localizations.dart';
import 'about_page.dart';

/// Opens the page with licence, source code, privacy and third-party notices.
class AboutButton extends StatelessWidget {
  const AboutButton({super.key});

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => unawaited(
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AboutPage())),
    ),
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
