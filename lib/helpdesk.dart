import 'package:flutter/material.dart';
import 'package:mitchy_connect/contactsupport.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class HelpDeskPage extends StatelessWidget {
  const HelpDeskPage({super.key});

  // Function to launch phone call
  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);

    // Save the call attempt to Firebase Firestore
    await FirebaseFirestore.instance.collection('support_calls').add({
      'phone': phoneNumber,
      'timestamp': DateTime.now(),
    });

    // Launch the dialer
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      throw 'Could not launch $phoneNumber';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help Desk'),
        backgroundColor: Colors.redAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Frequently Asked Questions',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const ExpansionTile(
              title: Text('How do I hire an expert?'),
              children: [
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Browse experts, view their profiles, and send them a message to discuss your project.',
                  ),
                ),
              ],
            ),
            const ExpansionTile(
              title: Text('How are payments processed?'),
              children: [
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Payments are securely processed through our platform. You only pay when work is completed to your satisfaction.',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            const Text(
              'Contact Support',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ListTile(
              leading: const Icon(Icons.email, color: Colors.redAccent),
              title: const Text('Email us'),
              subtitle: const Text('malingumunaomi@gmail.com'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ContactSupportPage(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.phone, color: Colors.redAccent),
              title: const Text('Call us'),
              subtitle: const Text('+255 758 105 575'),
              onTap: () {
                _makePhoneCall('+255758105575');
              },
            ),
          ],
        ),
      ),
    );
  }
}




