import 'package:flutter/material.dart';
import 'expertchangepassword.dart';
import 'expertnotification.dart';
import 'theme.dart';
import 'about.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.redAccent,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(Icons.lock, color: Colors.redAccent),
            title: const Text('Change Password'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ChangePasswordPage()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.notifications, color: Colors.redAccent),
            title: const Text('Notification Preferences'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const NotificationSettingsPage()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.color_lens, color: Colors.redAccent),
            title: const Text('Theme'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ThemeSettingsPage()),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info, color: Colors.redAccent),
            title: const Text('About'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AboutPage()),
            ),
          ),
        ],
      ),
    );
  }
}



