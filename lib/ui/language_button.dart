import 'dart:async';

import 'package:flutter/material.dart';

import '../services/app_language.dart';

/// Shows the current language and opens the list of the others.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key, required this.language});

  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final current = Localizations.localeOf(context).languageCode;
    return MenuAnchor(
      menuChildren: [
        for (final MapEntry(key: code, value: name) in AppLanguage.names.entries)
          MenuItemButton(
            leadingIcon: Icon(code == current ? Icons.check : null),
            onPressed: () => unawaited(language.select(code)),
            child: Text(name),
          ),
      ],
      builder: (context, menu, _) => TextButton.icon(
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
        icon: const Icon(Icons.language, size: 18),
        label: Text(AppLanguage.names[current]!),
      ),
    );
  }
}
