import 'package:flutter/material.dart';

import '../localization/l10n_extension.dart';
import '../localization/locale_controller.dart';

/// Shows a modal sheet or dialog allowing the farmer to switch between
/// English, Tamil (தமிழ்), and Hindi (हिंदी).
Future<void> showLanguageSelectionDialog(BuildContext context) async {
  final currentCode = LocaleController.instance.languageCode;

  final selected = await showModalBottomSheet<String>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (modalContext) {
      final l10n = modalContext.l10n;
      final languages = [
        {'code': 'en', 'name': 'English', 'native': 'English', 'flag': '🇬🇧'},
        {'code': 'ta', 'name': 'Tamil', 'native': 'தமிழ்', 'flag': '🇮🇳'},
        {'code': 'hi', 'name': 'Hindi', 'native': 'हिंदी', 'flag': '🇮🇳'},
        {'code': 'te', 'name': 'Telugu', 'native': 'తెలుగు', 'flag': '🇮🇳'},
      ];

      return SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.language_rounded, color: Colors.green),
                        const SizedBox(width: 8),
                        Text(
                          l10n.selectLanguage,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(modalContext),
                    ),
                  ],
                ),
                const Divider(height: 24),
                ...languages.map((item) {
                  final code = item['code']!;
                  final isSelected = code == currentCode;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Material(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primaryContainer
                                .withValues(alpha: 0.5)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey.withValues(alpha: 0.2),
                            width: isSelected ? 1.8 : 1.0,
                          ),
                        ),
                        leading: CircleAvatar(
                          backgroundColor: isSelected
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey.shade200,
                          child: Text(
                            item['native']!.substring(0, 1),
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          item['native']!,
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Text(item['name']!),
                        trailing: isSelected
                            ? Icon(
                                Icons.check_circle_rounded,
                                color: Theme.of(context).colorScheme.primary,
                              )
                            : null,
                        onTap: () => Navigator.pop(modalContext, code),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      );
    },
  );

  if (selected != null && selected != currentCode) {
    await LocaleController.instance.setLanguageCode(selected);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.languageChangedSuccess),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}
