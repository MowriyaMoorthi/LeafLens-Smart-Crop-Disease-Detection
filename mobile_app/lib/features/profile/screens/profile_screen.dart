import 'package:flutter/material.dart';

import '../../../app/routes/app_navigator.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/localization/locale_controller.dart';
import '../../../core/storage/token_storage.dart';
import '../../../core/widgets/language_selector_dialog.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await TokenStorage.clearToken();

    if (!context.mounted) return;

    await AppNavigator.replaceNamed(context, AppRoutes.login);
  }

  Future<void> _showLogoutDialog(BuildContext context) async {
    final l10n = context.l10n;

    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.logout),
          content: Text(l10n.logoutConfirm),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(l10n.logout),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true && context.mounted) {
      await _logout(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileTitle),
        actions: [
          IconButton(
            tooltip: l10n.selectLanguage,
            icon: const Icon(Icons.language_rounded),
            onPressed: () => showLanguageSelectionDialog(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 20),

          const Center(
            child: CircleAvatar(
              radius: 50,
              child: Icon(Icons.person, size: 55),
            ),
          ),

          const SizedBox(height: 20),

          Center(
            child: Text(
              l10n.cropFarmer,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),

          const SizedBox(height: 6),

          Center(
            child: Text(
              l10n.smartFarmingUser,
              style: const TextStyle(color: Colors.grey, fontSize: 15),
            ),
          ),

          const SizedBox(height: 35),

          Card(
            child: ListTile(
              leading: const Icon(Icons.person_outline, color: Colors.green),
              title: Text(
                l10n.account,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(l10n.accountSubtitle),
            ),
          ),

          const SizedBox(height: 12),

          // Language Selector Setting
          ListenableBuilder(
            listenable: LocaleController.instance,
            builder: (context, _) {
              final activeLangName = LocaleController.getLanguageName(
                LocaleController.instance.languageCode,
              );

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.language_rounded, color: Colors.green),
                  title: Text(
                    l10n.language,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(activeLangName),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showLanguageSelectionDialog(context),
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          Card(
            child: ListTile(
              leading: const Icon(Icons.psychology, color: Colors.green),
              title: Text(
                l10n.diseaseDetection,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(l10n.onboardingTitle1),
            ),
          ),

          const SizedBox(height: 12),

          FutureBuilder<bool>(
            future: TokenStorage.isAdmin(),
            builder: (context, snapshot) {
              if (snapshot.data != true) {
                return const SizedBox.shrink();
              }
              return Column(
                children: [
                  Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.admin_panel_settings_outlined,
                        color: Colors.deepPurple,
                      ),
                      title: Text(
                        l10n.adminDashboard,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(l10n.adminOverview),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => AppNavigator.pushNamed(
                        context,
                        AppRoutes.adminDashboard,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              );
            },
          ),

          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline, color: Colors.green),
              title: Text(
                l10n.aboutApp,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(l10n.appSubtitle),
            ),
          ),

          const SizedBox(height: 30),

          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _showLogoutDialog(context),
              icon: const Icon(Icons.logout),
              label: Text(l10n.logout),
            ),
          ),

          const SizedBox(height: 25),

          Center(
            child: Text(
              l10n.appSubtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
