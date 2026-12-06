import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/features/admin/screens/admin_dashboard_screen.dart';
import 'package:mobile_app/l10n/generated/app_localizations.dart';

void main() {
  Widget createTestWidget(Widget child) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: child,
    );
  }

  testWidgets('AdminDashboardScreen renders all four tabs', (tester) async {
    await tester.pumpWidget(
      createTestWidget(const AdminDashboardScreen()),
    );

    // Verify title and tab labels
    expect(find.text('Admin Dashboard'), findsOneWidget);
    expect(find.text('System Overview'), findsOneWidget);
    expect(find.text('User Management'), findsOneWidget);
    expect(find.text('Disease Monitoring'), findsOneWidget);
    expect(find.text('Community Moderation'), findsOneWidget);
  });
}

