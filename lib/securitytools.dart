import 'package:flutter/material.dart';

class SecurityToolsPage extends StatelessWidget {
  const SecurityToolsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Security Tools'),
        backgroundColor: Colors.redAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            _buildSecurityCard(
              icon: Icons.vpn_key,
              title: 'Password Generator',
              subtitle: 'Generate strong passwords',
              onTap: () => _showPasswordGenerator(context),
            ),
            const SizedBox(height: 16),
            _buildSecurityCard(
              icon: Icons.lock,  // Changed from Icons.encrypted to Icons.lock
              title: 'Encryption Tools',
              subtitle: 'Encrypt/decrypt sensitive data',
              onTap: () => _showEncryptionTools(context),
            ),
            const SizedBox(height: 16),
            _buildSecurityCard(
              icon: Icons.security,
              title: 'Security Audit',
              subtitle: 'Check system security status',
              onTap: () => _runSecurityAudit(context),
            ),
            const SizedBox(height: 16),
            _buildSecurityCard(
              icon: Icons.network_check,
              title: 'Network Scanner',
              subtitle: 'Scan network for vulnerabilities',
              onTap: () => _runNetworkScan(context),
            ),
            const SizedBox(height: 16),
            _buildSecurityCard(
              icon: Icons.report_problem,
              title: 'Threat Detection',
              subtitle: 'Identify potential security threats',
              onTap: () => _runThreatDetection(context),
            ),
            const SizedBox(height: 16),
            _buildSecurityCard(
              icon: Icons.history,
              title: 'Security Logs',
              subtitle: 'View recent security events',
              onTap: () => _showSecurityLogs(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecurityCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Icon(icon, size: 40, color: Colors.redAccent),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  void _showPasswordGenerator(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Password Generator'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Generated Password:'),
            SizedBox(height: 10),
            Text(
              'Xk8#pL9!qW2@',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Length: 12'),
                Text('Strength: Strong'),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // Copy to clipboard
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Password copied to clipboard')),
              );
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Copy', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showEncryptionTools(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text('Encryption Tools'),
            backgroundColor: Colors.redAccent,
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    children: [
                      _buildEncryptionOption(
                        title: 'Text Encryption',
                        description: 'Encrypt/decrypt text messages',
                        onTap: () => _showTextEncryption(context),
                      ),
                      _buildEncryptionOption(
                        title: 'File Encryption',
                        description: 'Encrypt/decrypt files',
                        onTap: () => _showFileEncryption(context),
                      ),
                      _buildEncryptionOption(
                        title: 'Secure Messaging',
                        description: 'End-to-end encrypted chat',
                        onTap: () => _showSecureMessaging(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEncryptionOption({
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        leading: const Icon(Icons.lock, color: Colors.redAccent),
        title: Text(title),
        subtitle: Text(description),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  void _runSecurityAudit(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Security Audit'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text('Running security audit...'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    // Simulate audit completion
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pop(context); // Close progress dialog
      _showAuditResults(context);
    });
  }

  void _showAuditResults(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Audit Results'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.check_circle, color: Colors.green),
              title: Text('Password Strength'),
              subtitle: Text('Strong'),
            ),
            ListTile(
              leading: Icon(Icons.warning, color: Colors.orange),
              title: Text('2FA Status'),
              subtitle: Text('Not enabled'),
            ),
            ListTile(
              leading: Icon(Icons.check_circle, color: Colors.green),
              title: Text('Session Security'),
              subtitle: Text('Secure'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              // Implement fix action
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Security recommendations applied')),
              );
            },
            child: const Text('Fix Issues'),
          ),
        ],
      ),
    );
  }

  void _runNetworkScan(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text('Network Scanner'),
            backgroundColor: Colors.redAccent,
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: const [
                    ListTile(
                      leading: Icon(Icons.devices, color: Colors.redAccent),
                      title: Text('Device 1 (192.168.1.1)'),
                      subtitle: Text('Router - Secure'),
                    ),
                    ListTile(
                      leading: Icon(Icons.devices, color: Colors.redAccent),
                      title: Text('Device 2 (192.168.1.2)'),
                      subtitle: Text('Smartphone - Secure'),
                    ),
                    ListTile(
                      leading: Icon(Icons.warning, color: Colors.orange),
                      title: Text('Device 3 (192.168.1.3)'),
                      subtitle: Text('Unknown device - Investigate'),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  onPressed: () {
                    // Rescan network
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Rescanning network...')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text('Rescan Network', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _runThreatDetection(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Threat Detection'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.security, size: 50, color: Colors.green),
            SizedBox(height: 20),
            Text('No active threats detected', textAlign: TextAlign.center),
            SizedBox(height: 10),
            Text('Last scan: Just now', style: TextStyle(color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Running deep threat scan...')),
              );
            },
            child: const Text('Deep Scan'),
          ),
        ],
      ),
    );
  }

  void _showSecurityLogs(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text('Security Logs'),
            backgroundColor: Colors.redAccent,
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: const [
              ListTile(
                leading: Icon(Icons.login, color: Colors.redAccent),
                title: Text('Successful login'),
                subtitle: Text('Today, 10:30 AM from 192.168.1.2'),
                trailing: Text('Info'),
              ),
              Divider(),
              ListTile(
                leading: Icon(Icons.password, color: Colors.orange),
                title: Text('Password change'),
                subtitle: Text('Yesterday, 3:45 PM'),
                trailing: Text('Warning'),
              ),
              Divider(),
              ListTile(
                leading: Icon(Icons.security_update_good, color: Colors.green),
                title: Text('Security update applied'),
                subtitle: Text('2 days ago'),
                trailing: Text('Info'),
              ),
              Divider(),
              ListTile(
                leading: Icon(Icons.warning, color: Colors.red),
                title: Text('Failed login attempt'),
                subtitle: Text('3 days ago from 103.45.67.89'),
                trailing: Text('Alert'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Placeholder methods for encryption tools
  void _showTextEncryption(BuildContext context) {
    // Implement text encryption functionality
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Text Encryption'),
        content: const Text('Text encryption/decryption functionality would go here'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showFileEncryption(BuildContext context) {
    // Implement file encryption functionality
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('File Encryption'),
        content: const Text('File encryption/decryption functionality would go here'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showSecureMessaging(BuildContext context) {
    // Implement secure messaging functionality
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Secure Messaging'),
        content: const Text('End-to-end encrypted messaging would go here'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}