import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/localization/l10n_extension.dart';
import 'package:mobile_app/core/localization/locale_controller.dart';
import 'package:mobile_app/core/widgets/language_selector_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('language picker changes and persists the selected locale', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'selected_language_code': 'en'});
    await LocaleController.instance.initialize();

    await tester.pumpWidget(
      ListenableBuilder(
        listenable: LocaleController.instance,
        builder: (context, _) => MaterialApp(
          locale: LocaleController.instance.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: [
                  Text(context.l10n.language),
                  const LanguageSelectorButton(isCompact: true),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.language_rounded));
    await tester.pumpAndSettle();

    expect(find.text('English'), findsNWidgets(2));
    expect(find.text('தமிழ்'), findsOneWidget);
    expect(find.text('हिंदी'), findsOneWidget);

    await tester.tap(find.text('தமிழ்'));
    await tester.pumpAndSettle();

    expect(LocaleController.instance.languageCode, 'ta');
    expect(find.text('மொழி'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getString(
        'selected_language_code',
      ),
      'ta',
    );
  });

  testWidgets('all supported locales render their own localized resources', (
    tester,
  ) async {
    const locales = [Locale('en'), Locale('ta'), Locale('hi')];
    const expectedTitles = [
      'Farming Assistant',
      'விவசாய உதவியாளர்',
      'कृषि सहायक',
    ];

    for (var index = 0; index < locales.length; index++) {
      await tester.pumpWidget(
        MaterialApp(
          locale: locales[index],
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(builder: (context) => Text(context.l10n.chatbotTitle)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(expectedTitles[index]), findsOneWidget);
    }
  });
}
