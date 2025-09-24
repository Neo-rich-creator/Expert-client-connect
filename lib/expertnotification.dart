import 'package:flutter/material.dart';

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() => _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  bool _emailNotifications = true;
  bool _pushNotifications = true;
  bool _smsNotifications = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Preferences'),
        backgroundColor: Colors.redAccent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text('Notification Types', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SwitchListTile(
            title: const Text('Email Notifications'),
            value: _emailNotifications,
            onChanged: (value) => setState(() => _emailNotifications = value),
            activeColor: Colors.redAccent,
          ),
          SwitchListTile(
            title: const Text('Push Notifications'),
            value: _pushNotifications,
            onChanged: (value) => setState(() => _pushNotifications = value),
            activeColor: Colors.redAccent,
          ),
          SwitchListTile(
            title: const Text('SMS Notifications'),
            value: _smsNotifications,
            onChanged: (value) => setState(() => _smsNotifications = value),
            activeColor: Colors.redAccent,
          ),
          const Divider(height: 32),
          const Text('Notification Frequency', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          RadioListTile<NotificationFrequency>(
            title: const Text('Immediately'),
            value: NotificationFrequency.immediately,
            groupValue: NotificationFrequency.immediately,
            onChanged: (value) {},
            activeColor: Colors.redAccent,
          ),
          RadioListTile<NotificationFrequency>(
            title: const Text('Daily Digest'),
            value: NotificationFrequency.daily,
            groupValue: NotificationFrequency.immediately,
            onChanged: (value) {},
            activeColor: Colors.redAccent,
          ),
          RadioListTile<NotificationFrequency>(
            title: const Text('Weekly Digest'),
            value: NotificationFrequency.weekly,
            groupValue: NotificationFrequency.immediately,
            onChanged: (value) {},
            activeColor: Colors.redAccent,
          ),
        ],
      ),
    );
  }
}

enum NotificationFrequency { immediately, daily, weekly }
