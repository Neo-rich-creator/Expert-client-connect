/*import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminDashboard extends StatelessWidget {
  AdminDashboard({super.key});
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> _logout(BuildContext context) async {
    try {
      await _auth.signOut();
      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context, 
          '/login', 
          (route) => false
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logout failed: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        centerTitle: true,
        backgroundColor: Colors.redAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatsRow(context),
            const SizedBox(height: 20),
            _buildSectionHeader('Recent Sessions'),
            const SizedBox(height: 10),
            _buildRecentSessions(),
            const SizedBox(height: 20),
            _buildSectionHeader('User Management'),
            const SizedBox(height: 10),
            _buildUserManagement(context),
            const SizedBox(height: 20),
            _buildSectionHeader('System Analytics'),
            const SizedBox(height: 10),
            _buildAnalyticsChart(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context) {
    return SizedBox(
      height: 120,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          const SizedBox(width: 8),
          _buildStatCard(
            context: context,
            title: 'Total Experts',
            value: '24',
            icon: Icons.people,
            color: Colors.blue,
          ),
          const SizedBox(width: 10),
          _buildStatCard(
            context: context,
            title: 'Active Clients',
            value: '156',
            icon: Icons.person,
            color: Colors.green,
          ),
          const SizedBox(width: 10),
          _buildStatCard(
            context: context,
            title: 'Sessions Today',
            value: '18',
            icon: Icons.calendar_today,
            color: Colors.orange,
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.45,
      child: Card(
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      title,
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(icon, color: color),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                value,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentSessions() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('sessions')
          .orderBy('date', descending: true)
          .limit(5)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        return Card(
          elevation: 3,
          margin: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: snapshot.data!.docs.map((doc) {
                final session = doc.data() as Map<String, dynamic>;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
                  leading: const Icon(Icons.event, color: Colors.redAccent),
                  title: Text('${session['expertName']} → ${session['clientName']}'),
                  subtitle: Text('${session['serviceType']} - ${session['status']}'),
                  trailing: Text(session['date']),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildUserManagement(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
            leading: const Icon(Icons.person_add, color: Colors.green),
            title: const Text('Add New Expert'),
            onTap: () => _showAddExpertDialog(context),
          ),
          const Divider(height: 1),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
            leading: const Icon(Icons.verified_user, color: Colors.blue),
            title: const Text('Verify Users'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const UserVerificationPage()),
            ),
          ),
          const Divider(height: 1),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
            leading: const Icon(Icons.report, color: Colors.red),
            title: const Text('Reported Issues'),
            trailing: const Chip(label: Text('3'), backgroundColor: Colors.red),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ReportedIssuesPage()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsChart() {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 8.0),
      child: const Padding(
        padding: EdgeInsets.all(16.0),
        child: SizedBox(
          height: 200,
          child: Center(
            child: Text('Sessions Growth Chart', style: TextStyle(fontSize: 16)),
          ),
        ),
      ),
    );
  }

  void _showAddExpertDialog(BuildContext context) {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final specializationController = TextEditingController();
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Add New Expert'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: specializationController,
                    decoration: const InputDecoration(
                      labelText: 'Specialization',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordController,
                    decoration: const InputDecoration(
                      labelText: 'Temporary Password',
                      border: OutlineInputBorder(),
                    ),
                    obscureText: true,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (nameController.text.isEmpty || 
                      emailController.text.isEmpty || 
                      specializationController.text.isEmpty ||
                      passwordController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please fill all fields')),
                    );
                    return;
                  }

                  try {
                    // Create user in Firebase Auth
                    final credential = await _auth.createUserWithEmailAndPassword(
                      email: emailController.text.trim(),
                      password: passwordController.text.trim(),
                    );

                    // Add expert to Firestore
                    await _firestore.collection('experts').doc(credential.user?.uid).set({
                      'name': nameController.text.trim(),
                      'email': emailController.text.trim(),
                      'specialization': specializationController.text.trim(),
                      'role': 'expert',
                      'createdAt': FieldValue.serverTimestamp(),
                      'status': 'active',
                      'profileImageUrl': '',
                    });

                    // Send email verification
                    await credential.user?.sendEmailVerification();

                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Expert added successfully!'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  } on FirebaseAuthException catch (e) {
                    String errorMessage = 'An error occurred';
                    if (e.code == 'weak-password') {
                      errorMessage = 'The password provided is too weak';
                    } else if (e.code == 'email-already-in-use') {
                      errorMessage = 'The account already exists for that email';
                    } else if (e.code == 'invalid-email') {
                      errorMessage = 'The email address is invalid';
                    }

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(errorMessage),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error: ${e.toString()}'),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: const Text('Add Expert'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class UserVerificationPage extends StatelessWidget {
  const UserVerificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Verification'),
        backgroundColor: Colors.redAccent,
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified_user, size: 64, color: Colors.blue),
            SizedBox(height: 20),
            Text(
              'User Verification',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text('User verification functionality will be implemented here.'),
          ],
        ),
      ),
    );
  }
}

class ReportedIssuesPage extends StatelessWidget {
  const ReportedIssuesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reported Issues'),
        backgroundColor: Colors.redAccent,
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.report, size: 64, color: Colors.red),
            SizedBox(height: 20),
            Text(
              'Reported Issues',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Text('List of reported issues will appear here'),
          ],
        ),
      ),
    );
  }
}*/


import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminDashboard extends StatelessWidget {
  AdminDashboard({super.key});
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> _showLogoutConfirmation(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: <Widget>[
            TextButton(
              child: const Text('No'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Yes'),
              onPressed: () async {
                Navigator.of(context).pop();
                await _logout(context);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _logout(BuildContext context) async {
    try {
      await _auth.signOut();
      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context, 
          '/login', 
          (route) => false
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logout failed: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        centerTitle: true,
        backgroundColor: Colors.redAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _showLogoutConfirmation(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatsRow(context),
            const SizedBox(height: 20),
            _buildSectionHeader('Recent Sessions'),
            const SizedBox(height: 10),
            _buildRecentSessions(),
            const SizedBox(height: 20),
            _buildSectionHeader('User Management'),
            const SizedBox(height: 10),
            _buildUserManagement(context),
            const SizedBox(height: 20),
            _buildSectionHeader('System Analytics'),
            const SizedBox(height: 10),
            _buildAnalyticsChart(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context) {
    return SizedBox(
      height: 120,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          const SizedBox(width: 8),
          _buildStatCard(
            context: context,
            title: 'Total Experts',
            value: '24',
            icon: Icons.people,
            color: Colors.blue,
          ),
          const SizedBox(width: 10),
          _buildStatCard(
            context: context,
            title: 'Active Clients',
            value: '156',
            icon: Icons.person,
            color: Colors.green,
          ),
          const SizedBox(width: 10),
          _buildStatCard(
            context: context,
            title: 'Sessions Today',
            value: '18',
            icon: Icons.calendar_today,
            color: Colors.orange,
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.45,
      child: Card(
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      title,
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(icon, color: color),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                value,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentSessions() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('sessions')
          .orderBy('date', descending: true)
          .limit(5)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        return Card(
          elevation: 3,
          margin: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: snapshot.data!.docs.map((doc) {
                final session = doc.data() as Map<String, dynamic>;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
                  leading: const Icon(Icons.event, color: Colors.redAccent),
                  title: Text('${session['expertName']} → ${session['clientName']}'),
                  subtitle: Text('${session['serviceType']} - ${session['status']}'),
                  trailing: Text(session['date']),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildUserManagement(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
            leading: const Icon(Icons.person_add, color: Colors.green),
            title: const Text('Add New Expert'),
            onTap: () => _showAddExpertDialog(context),
          ),
          const Divider(height: 1),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
            leading: const Icon(Icons.verified_user, color: Colors.blue),
            title: const Text('Verify Users'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const UserVerificationPage()),
            ),
          ),
          const Divider(height: 1),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
            leading: const Icon(Icons.report, color: Colors.red),
            title: const Text('Reported Issues'),
            trailing: const Chip(label: Text('3'), backgroundColor: Colors.red),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ReportedIssuesPage()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsChart() {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 8.0),
      child: const Padding(
        padding: EdgeInsets.all(16.0),
        child: SizedBox(
          height: 200,
          child: Center(
            child: Text('Sessions Growth Chart', style: TextStyle(fontSize: 16)),
          ),
        ),
      ),
    );
  }

  void _showAddExpertDialog(BuildContext context) {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final specializationController = TextEditingController();
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Add New Expert'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: specializationController,
                    decoration: const InputDecoration(
                      labelText: 'Specialization',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordController,
                    decoration: const InputDecoration(
                      labelText: 'Temporary Password',
                      border: OutlineInputBorder(),
                    ),
                    obscureText: true,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (nameController.text.isEmpty || 
                      emailController.text.isEmpty || 
                      specializationController.text.isEmpty ||
                      passwordController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please fill all fields')),
                    );
                    return;
                  }

                  try {
                    final credential = await _auth.createUserWithEmailAndPassword(
                      email: emailController.text.trim(),
                      password: passwordController.text.trim(),
                    );

                    await _firestore.collection('experts').doc(credential.user?.uid).set({
                      'name': nameController.text.trim(),
                      'email': emailController.text.trim(),
                      'specialization': specializationController.text.trim(),
                      'role': 'expert',
                      'createdAt': FieldValue.serverTimestamp(),
                      'status': 'active',
                      'profileImageUrl': '',
                    });

                    await credential.user?.sendEmailVerification();

                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Expert added successfully!'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  } on FirebaseAuthException catch (e) {
                    String errorMessage = 'An error occurred';
                    if (e.code == 'weak-password') {
                      errorMessage = 'The password provided is too weak';
                    } else if (e.code == 'email-already-in-use') {
                      errorMessage = 'The account already exists for that email';
                    } else if (e.code == 'invalid-email') {
                      errorMessage = 'The email address is invalid';
                    }

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(errorMessage),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error: ${e.toString()}'),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: const Text('Add Expert'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class UserVerificationPage extends StatelessWidget {
  const UserVerificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Verification'),
        backgroundColor: Colors.redAccent,
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified_user, size: 64, color: Colors.blue),
            SizedBox(height: 20),
            Text(
              'User Verification',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text('User verification functionality will be implemented here.'),
          ],
        ),
      ),
    );
  }
}

class ReportedIssuesPage extends StatelessWidget {
  const ReportedIssuesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reported Issues'),
        backgroundColor: Colors.redAccent,
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.report, size: 64, color: Colors.red),
            SizedBox(height: 20),
            Text(
              'Reported Issues',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Text('List of reported issues will appear here'),
          ],
        ),
      ),
    );
  }
}
