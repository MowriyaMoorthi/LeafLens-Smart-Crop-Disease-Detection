import 'package:flutter/widgets.dart';
import '../../l10n/generated/app_localizations.dart';

export '../../l10n/generated/app_localizations.dart';

/// Extension on [BuildContext] for ergonomic access to [AppLocalizations].
extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  String localizedSeverity(String severity) {
    return switch (severity.trim().toLowerCase()) {
      'healthy' => l10n.healthy,
      'mild' => l10n.mild,
      'moderate' => l10n.severityModerate,
      'high' => l10n.severityHigh,
      'severe' => l10n.severitySevere,
      _ => severity,
    };
  }
}
