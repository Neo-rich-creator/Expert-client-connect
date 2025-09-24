import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';

class ExpertDiscoveryPage extends StatefulWidget {
  const ExpertDiscoveryPage({super.key});

  @override
  State<ExpertDiscoveryPage> createState() => _ExpertDiscoveryPageState();
}

class _ExpertDiscoveryPageState extends State<ExpertDiscoveryPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _searchQuery = "";
  bool _isLoadingContacts = false;
  String? _selectedExpertId;

  Future<Map<String, dynamic>> _getExpertContactDetails(String expertId) async {
    try {
      debugPrint('Fetching details for expert: $expertId');
      final doc = await _firestore.collection('experts').doc(expertId).get();
      
      if (doc.exists) {
        final data = doc.data()!;
        debugPrint('Expert data: ${data.toString()}');
        
        return {
          'email': data['email'] ?? 'Not available',
          'phone': data['phone'] ?? 'Not available',
          'name': data['name'] ?? 'Expert',
        };
      }
      throw Exception('Expert not found');
    } catch (e) {
      debugPrint('Error getting expert details: $e');
      throw Exception('Could not fetch contact details');
    }
  }

  Widget _buildContactDetailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.redAccent),
        const SizedBox(width: 12),
        Text(text),
      ],
    );
  }

  Future<void> _launchPhoneCall(String phoneNumber) async {
    try {
      final uri = Uri.parse('tel:$phoneNumber');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        throw 'Could not launch phone call';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error making call: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _launchEmail(String email) async {
    try {
      final uri = Uri.parse('mailto:$email');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        throw 'Could not launch email';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sending email: ${e.toString()}')),
        );
      }
    }
  }

  void _showContactDetails(BuildContext context, String expertId) async {
    setState(() {
      _isLoadingContacts = true;
      _selectedExpertId = expertId;
    });

    try {
      final contactDetails = await _getExpertContactDetails(expertId);
      debugPrint('Contact details: $contactDetails');
      
      if (!mounted) return;
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("Contact ${contactDetails['name']}"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildContactDetailRow(Icons.email, contactDetails['email']),
              const SizedBox(height: 16),
              _buildContactDetailRow(Icons.phone, contactDetails['phone']),
              const SizedBox(height: 16),
              const Text(
                'You can contact this expert directly using the information above.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
            if (contactDetails['phone'] != 'Not available')
              TextButton(
                onPressed: () => _launchPhoneCall(contactDetails['phone']),
                child: const Text('Call'),
              ),
            if (contactDetails['email'] != 'Not available')
              TextButton(
                onPressed: () => _launchEmail(contactDetails['email']),
                child: const Text('Email'),
              ),
          ],
        ),
      );
    } catch (e) {
      debugPrint('Error showing contact details: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingContacts = false;
          _selectedExpertId = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expert Discovery'),
        backgroundColor: Colors.redAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search experts by name or specialization...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore.collection('experts').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    debugPrint('Stream error: ${snapshot.error}');
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('No experts available'));
                  }

                  final experts = snapshot.data!.docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final name = data['name']?.toString().toLowerCase() ?? '';
                    final specialization = data['specialization']?.toString().toLowerCase() ?? '';
                    final query = _searchQuery.toLowerCase();
                    return name.contains(query) || specialization.contains(query);
                  }).toList();

                  return ListView.builder(
                    itemCount: experts.length,
                    itemBuilder: (context, index) {
                      final expert = experts[index];
                      final expertData = expert.data() as Map<String, dynamic>;
                      final name = expertData['name'] ?? 'No Name';
                      final specialization = expertData['specialization'] ?? 'IT Specialist';
                      final rating = expertData['rating']?.toStringAsFixed(1) ?? 'N/A';
                      final profileImageUrl = expertData['profileImageUrl'] ?? '';

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 30,
                                    backgroundImage: profileImageUrl.isNotEmpty
                                        ? CachedNetworkImageProvider(profileImageUrl)
                                        : null,
                                    child: profileImageUrl.isEmpty
                                        ? const Icon(Icons.person, size: 30)
                                        : null,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(specialization),
                                        Row(
                                          children: [
                                            const Icon(Icons.star, 
                                                size: 16, 
                                                color: Colors.amber),
                                            const SizedBox(width: 4),
                                            Text(rating),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  if (_isLoadingContacts && _selectedExpertId == expert.id)
                                    const CircularProgressIndicator(),
                                  if (!(_isLoadingContacts && _selectedExpertId == expert.id))
                                    ElevatedButton.icon(
                                      onPressed: () => _showContactDetails(context, expert.id),
                                      icon: const Icon(Icons.contact_mail),
                                      label: const Text('Contact'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.redAccent,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}