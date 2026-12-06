import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/features/auth/screens/login_screen.dart';
import 'package:mobile_app/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('login screen shows auth options in English', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LoginScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with email code'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('login screen renders localized text in Tamil', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('ta'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LoginScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Google மூலம் தொடரவும்'), findsOneWidget);
    expect(find.text('மின்னஞ்சல் குறியீட்டுடன் தொடரவும்'), findsOneWidget);
    expect(find.text('உள்நுழை'), findsOneWidget);
  });

  testWidgets('login screen renders localized text in Hindi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('hi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LoginScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Google के साथ जारी रखें'), findsOneWidget);
    expect(find.text('ईमेल कोड के साथ जारी रखें'), findsOneWidget);
    expect(find.text('लॉग इन'), findsOneWidget);
  });
}
