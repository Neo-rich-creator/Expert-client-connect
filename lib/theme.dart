import 'package:flutter/material.dart';

class ThemeSettingsPage extends StatefulWidget {
  const ThemeSettingsPage({super.key});

  @override
  State<ThemeSettingsPage> createState() => _ThemeSettingsPageState();
}

class _ThemeSettingsPageState extends State<ThemeSettingsPage> {
  ThemeMode _selectedTheme = ThemeMode.system;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Theme Settings'),
        backgroundColor: Colors.redAccent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          RadioListTile<ThemeMode>(
            title: const Text('System Default'),
            value: ThemeMode.system,
            groupValue: _selectedTheme,
            onChanged: (value) => setState(() => _selectedTheme = value!),
            activeColor: Colors.redAccent,
          ),
          RadioListTile<ThemeMode>(
            title: const Text('Light Theme'),
            value: ThemeMode.light,
            groupValue: _selectedTheme,
            onChanged: (value) => setState(() => _selectedTheme = value!),
            activeColor: Colors.redAccent,
          ),
          RadioListTile<ThemeMode>(
            title: const Text('Dark Theme'),
            value: ThemeMode.dark,
            groupValue: _selectedTheme,
            onChanged: (value) => setState(() => _selectedTheme = value!),
            activeColor: Colors.redAccent,
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              minimumSize: const Size(double.infinity, 50),
            ),
            onPressed: () {
              // Apply theme changes
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Theme preference saved')),
              );
              Navigator.pop(context);
            },
            child: const Text('Apply Theme', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
