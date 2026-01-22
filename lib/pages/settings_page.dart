import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../providers/theme_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../core/storage.dart';
import '../l10n/app_localizations.dart';

import 'debug_fcm_page.dart';
import 'app_health_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final auth = context.watch<AuthProvider>();
    final localeProvider = context.watch<LocaleProvider>();
    final t = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.get('settings')),
      ),
      body: ListView(
        children: [
          /// 🌙 THEME
          SwitchListTile(
            title: Text(t.get('Dark Mode')),
            value: theme.isDark,
            onChanged: (_) => context.read<ThemeProvider>().toggle(),
          ),

          const Divider(),

          /// 👤 ACCOUNT
          ListTile(
            leading: const Icon(Icons.person),
            title: Text(t.get('Signed in as')),
            subtitle: Text(auth.email ?? '-'),
          ),

          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(t.get('Sign out')),
            onTap: () async {
              await context.read<AuthProvider>().signOut();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(t.get('signed_out'))),
              );
            },
          ),

          const Divider(),

          /// 🔔 FCM TOKEN
          ListTile(
            leading: const Icon(Icons.notifications),
            title: Text(t.get('FCM Token')),
            subtitle: Text(t.get('View Firebase Cloud Messaging token')),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const DebugFCMPage(),
                ),
              );
            },
          ),

          const Divider(),

          /// ❤️ APP HEALTH (BACKEND MONITOR)
          ListTile(
            leading: const Icon(Icons.health_and_safety),
            title: const Text('App Health'),
            subtitle: const Text('Backend & system status'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AppHealthPage(),
                ),
              );
            },
          ),

          const Divider(),

          /// 🧹 CLEAR PREFS
          ListTile(
            leading: const Icon(Icons.delete_forever),
            title: Text(t.get('clear prefs')),
            subtitle: Text(t.get('clear prefs desc')),
            onTap: () async {
              await AppStorage.clearAll();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(t.get('prefs cleared'))),
              );
            },
          ),

          const Divider(),

          /// 🔐 PHOTO PERMISSION
          ListTile(
            leading: const Icon(Icons.security),
            title: Text(t.get('Photo Permission')),
            subtitle: Text(t.get('photo permission ')),
            onTap: () async {
              await openAppSettings();
            },
          ),

          const Divider(),

          /// 🌐 LANGUAGE
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(t.get('language')),
            subtitle: Text(
              localeProvider.locale.languageCode == 'en'
                  ? 'English'
                  : 'Bahasa Indonesia',
            ),
            onTap: () => _showLanguageDialog(context),
          ),
        ],
      ),
    );
  }

  /// 🌐 LANGUAGE DIALOG — FIXED (NO DEPRECATED API)
  void _showLanguageDialog(BuildContext context) {
    final localeProvider = context.read<LocaleProvider>();
    final t = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.get('select_language')),
        content: RadioGroup<Locale>(
          groupValue: localeProvider.locale,
          onChanged: (value) {
            if (value == null) return;
            localeProvider.setLocale(value);
            Navigator.pop(context);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              RadioListTile(
                title: Text('English'),
                value: Locale('en'),
              ),
              RadioListTile(
                title: Text('Bahasa Indonesia'),
                value: Locale('id'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
