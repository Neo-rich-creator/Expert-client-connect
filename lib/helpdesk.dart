import 'package:flutter/material.dart';

class HelpDeskPage extends StatelessWidget {
  const HelpDeskPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Help Desk'),
        backgroundColor: Colors.redAccent,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Frequently Asked Questions',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            ExpansionTile(
              title: Text('How do I hire an expert?'),
              children: [
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Browse experts, view their profiles, and send them a message to discuss your project.'),
                ),
              ],
            ),
            ExpansionTile(
              title: Text('How are payments processed?'),
              children: [
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Payments are securely processed through our platform. You only pay when work is completed to your satisfaction.'),
                ),
              ],
            ),
            SizedBox(height: 30),
            Text(
              'Contact Support',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            ListTile(
              leading: Icon(Icons.email, color: Colors.redAccent),
              title: Text('Email us'),
              subtitle: Text('malingumunaomi@gmail.com'),
              onTap: () {
                // Open email client
              },
            ),
            ListTile(
              leading: Icon(Icons.phone, color: Colors.redAccent),
              title: Text('Call us'),
              subtitle: Text('+255 758 105 575'),
              onTap: () {
                // Initiate phone call
              },
            ),
          ],
        ),
      ),
    );
  }
}