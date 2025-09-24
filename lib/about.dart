import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About'),
        backgroundColor: Colors.redAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: FlutterLogo(size: 100),
            ),
            const SizedBox(height: 20),
            const Text(
              'Expert Connect',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Version 1.0.0',
              style: TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            const Text(
              'About the App',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Expert Connect is a platform that connects IT experts with clients who need technical assistance. '
                  'Our mission is to make technical support accessible to everyone.',
            ),
            const SizedBox(height: 24),
            const Text(
              'Contact Us',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Email: support@expertconnect.com'),
            const Text('Phone: +1 (555) 123-4567'),
            const SizedBox(height: 24),
            const Text(
              'Legal',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('© 2025 Expert Connect Inc. All rights reserved.'),
            const Spacer(),
            Center(
              child: TextButton(
                onPressed: () {
                  // Show licenses
                  showLicensePage(
                    context: context,
                    applicationName: 'Expert Connect',
                    applicationVersion: '1.0.0',
                  );
                },
                child: const Text('View Licenses'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}