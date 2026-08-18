import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/contact_list_screen.dart';

// Global ValueNotifier
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

void main() async {
  // 👈 Flutter Engine নিশ্চিত করা
  WidgetsFlutterBinding.ensureInitialized();

  // 👈 সেভ থাকা থিম সঠিকভাবে পড়া
  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('isDarkMode') ?? false;

  // 👈 অ্যাপ চালু হওয়ার আগেই ValueNotifier এ সেভ হওয়া ভ্যালু সেট করে দেওয়া
  themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MaterialApp(
          title: 'My Contacts',
          debugShowCheckedModeBanner: false,

          // Light Theme Design
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorSchemeSeed: Colors.indigo,
          ),

          // Dark Theme Design
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorSchemeSeed: Colors.indigo,
          ),

          themeMode: currentMode, // 👈 ডাইনামিক থিম
          home: const ContactListScreen(),
        );
      },
    );
  }
}