import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart'; // themeNotifier পাওয়ার জন্য

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: const Color(0xFF534bae), // ছবির মতো বেগুনিAppBar
        foregroundColor: Colors.white,
      ),
      body: ValueListenableBuilder<ThemeMode>(
        valueListenable: themeNotifier,
        builder: (context, currentMode, child) {
          final isDarkMode = currentMode == ThemeMode.dark;

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            children: [
              // 1. Theme Display Status
              ListTile(
                leading: const Icon(Icons.palette_outlined),
                title: const Text('Theme'),
                subtitle: Text(isDarkMode ? 'Dark' : 'Light'),
              ),

              // 2. Change Theme Switch
              SwitchListTile(
                secondary: const Icon(Icons.palette_outlined),
                title: const Text('Change Theme'),
                subtitle: const Text('Light / Dark'),
                value: isDarkMode,
                onChanged: (bool value) async {
                  // ১. UI আপডেট (Global State)
                  themeNotifier.value =
                      value ? ThemeMode.dark : ThemeMode.light;

                  // ২. SharedPreferences এ সেভ করা
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool('isDarkMode', value);
                },
              ),

              const Divider(),

              // 3. About App
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('About App'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: 'Contact Management',
                    applicationVersion: '1.0.0',
                    applicationLegalese: '© 2026 All rights reserved',
                  );
                },
              ),

              const Divider(),

              // 4. Version
              const ListTile(
                leading: Icon(Icons.access_time),
                title: Text('Version'),
                trailing: Text(
                  '1.0.0',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}