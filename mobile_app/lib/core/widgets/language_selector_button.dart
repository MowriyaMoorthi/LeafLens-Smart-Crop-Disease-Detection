import 'package:flutter/material.dart';

import '../localization/l10n_extension.dart';
import '../localization/locale_controller.dart';
import 'language_selector_dialog.dart';

/// An action button that displays current language code and opens the language picker.
class LanguageSelectorButton extends StatelessWidget {
  const LanguageSelectorButton({super.key, this.isCompact = false});

  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        final code = LocaleController.instance.languageCode.toUpperCase();

        if (isCompact) {
          return IconButton(
            tooltip: context.l10n.selectLanguage,
            icon: const Icon(Icons.language_rounded, color: Colors.white),
            onPressed: () => showLanguageSelectionDialog(context),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white70),
              backgroundColor: Colors.white.withValues(alpha: 0.15),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
              minimumSize: const Size(60, 36),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            icon: const Icon(
              Icons.language_rounded,
              size: 18,
              color: Colors.white,
            ),
            label: Text(
              code,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Colors.white,
              ),
            ),
            onPressed: () => showLanguageSelectionDialog(context),
          ),
        );
      },
    );
  }
}
