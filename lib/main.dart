import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'Api/firebase_api.dart';
import 'welcome.dart';
import 'login.dart';
import 'signup.dart';
import 'experthomepage.dart';
import 'clienthomepage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await FirebaseApi().initNotifications();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IT Experts App',
      theme: ThemeData(primarySwatch: Colors.blue),
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomePage(),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const SignUpPage(),
        '/expert-home': (context) => ExpertHomePage(
              expertName: ModalRoute.of(context)?.settings.arguments as String? ?? '',
            ),
        '/client-home': (context) => FutureBuilder(
              future: _getCurrentUserName(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                return ClientHomePage(
                  clientName: snapshot.data ?? 'Guest', profileImageUrl: '',
                );
              },
            ),
      },
    );
  }

  static Future<String?> _getCurrentUserName() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        return doc.data()?['name'] as String?;
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching user name: $e');
      return null;
    }
  }
}
