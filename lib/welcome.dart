import 'package:flutter/material.dart';
import 'login.dart';

class WelcomePage extends StatelessWidget {
  final String? userName; // Optional user name for personalization

  const WelcomePage({super.key, this.userName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Red accent welcome section (reduced height)
          Container(
            height: MediaQuery.of(context).size.height * 0.35, // Reduced from 0.4 to 0.35
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.redAccent,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.redAccent.withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Stack(
              children: [
                // Decorative circles
                Positioned(
                  top: -50,
                  right: -50,
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.1),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -30,
                  left: -30,
                  child: Container(
                    width: 150,
                    height: 150, // Fixed typo (was 50)
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.1),
                    ),
                  ),
                ),
                
                // Welcome content
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0), // Reduced vertical padding
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName != null ? 'Welcome, $userName!' : 'Welcome!',
                        style: const TextStyle(
                          fontSize: 28, // Reduced from 32
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 15), // Reduced from 25
                      const Text(
                        'To IT Expert-Client Connect',
                        style: TextStyle(
                          fontSize: 18, // Reduced from 20
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // White background content section
          Expanded(
            child: SingleChildScrollView( // Added scroll view for safety
              child: Container(
                padding: const EdgeInsets.all(24.0), // Reduced from 32.0
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo
                    Hero(
                      tag: 'app-logo',
                      child: Container(
                        padding: const EdgeInsets.all(16), // Reduced from 20
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.2),
                              blurRadius: 15, // Reduced from 20
                              spreadRadius: 3, // Reduced from 5
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.people_alt_outlined,
                          size: 70, // Reduced from 80
                          color: Colors.redAccent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20), // Reduced from 30
                    
                    // App name
                    const Text(
                      'Connecting IT Experts with their clients',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24, // Reduced from 28
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8), // Reduced from 10
                    
                    // Tagline
                    const Text(
                      'Bridging the gap between IT professionals and solutions',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14, // Reduced from 16
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 30), // Reduced from 40
                    
                    // Get Started button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const LoginPage()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14), // Reduced from 16
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 4, // Reduced from 5
                          shadowColor: Colors.redAccent.withOpacity(0.3),
                        ),
                        child: const Text(
                          'GET STARTED',
                          style: TextStyle(
                            fontSize: 16, // Reduced from 18
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0, // Reduced from 1.2
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16), // Reduced from 20
                    
                    // Already have an account
                    TextButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const LoginPage()),
                        );
                      },
                      child: const Text(
                        'Already have an account? Sign In',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 13, // Reduced from 14
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}