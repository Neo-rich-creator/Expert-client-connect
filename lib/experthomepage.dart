/*import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'expertmessage.dart';
import 'profilesetting.dart';
import 'session.dart';
import 'login.dart';

class ExpertHomePage extends StatefulWidget {
  const ExpertHomePage({super.key, required this.expertName});
  final String expertName;

  @override
  State<ExpertHomePage> createState() => _ExpertHomePageState();
}

class _ExpertHomePageState extends State<ExpertHomePage> {
  int _selectedIndex = 0;
  String? expertName;
  String? expertSpecialization;
  String? profileImageUrl;
  String? cvUrl;
  String? cvFileName;
  String? contactDetailsUrl;
  String? contactDetailsFileName;
  bool isCvUploaded = false;
  bool isContactDetailsUploaded = false;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _contactDetailsController = TextEditingController();

  // CV Form Fields
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _educationController = TextEditingController();
  final TextEditingController _experienceController = TextEditingController();
  final TextEditingController _skillsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    expertName = widget.expertName;
    _loadExpertData();
  }

  Future<void> _loadExpertData() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        DocumentSnapshot userDoc = await _firestore.collection('experts').doc(user.uid).get();
        if (userDoc.exists) {
          Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
          setState(() {
            expertName = data['name'] ?? 'Expert';
            expertSpecialization = data['specialization'] ?? 'Cybersecurity Expert';
            profileImageUrl = data['profileImageUrl'];
            cvUrl = data['cvUrl'];
            cvFileName = data['cvFileName'];
            contactDetailsUrl = data['contactDetailsUrl'];
            contactDetailsFileName = data['contactDetailsFileName'];
            isCvUploaded = cvUrl != null && cvUrl!.isNotEmpty;
            isContactDetailsUploaded = contactDetailsUrl != null && contactDetailsUrl!.isNotEmpty;
            
            if (data['cvData'] != null) {
              Map<String, dynamic> cvData = data['cvData'];
              _fullNameController.text = cvData['fullName'] ?? '';
              _emailController.text = cvData['email'] ?? '';
              _phoneController.text = cvData['phone'] ?? '';
              _educationController.text = cvData['education'] ?? '';
              _experienceController.text = cvData['experience'] ?? '';
              _skillsController.text = cvData['skills'] ?? '';
            }

            if (data['manualContactDetails'] != null) {
              _contactDetailsController.text = data['manualContactDetails'];
            }
          });
        }
      }
    } catch (e) {
      debugPrint("Error loading expert data: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _showCVForm() async {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Enter CV Details'),
          content: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.6,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _fullNameController,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                  ),
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  TextField(
                    controller: _phoneController,
                    decoration: const InputDecoration(labelText: 'Phone Number'),
                    keyboardType: TextInputType.phone,
                  ),
                  TextField(
                    controller: _educationController,
                    decoration: const InputDecoration(labelText: 'Education'),
                    maxLines: 3,
                  ),
                  TextField(
                    controller: _experienceController,
                    decoration: const InputDecoration(labelText: 'Work Experience'),
                    maxLines: 5,
                  ),
                  TextField(
                    controller: _skillsController,
                    decoration: const InputDecoration(labelText: 'Skills'),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_fullNameController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter your full name')),
                  );
                  return;
                }
                await _uploadCV();
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Upload CV'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _uploadCV() async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return;

      if (_fullNameController.text.isEmpty) {
        throw Exception('Full name is required');
      }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // First save the CV data
      await _firestore.collection('experts').doc(user.uid).update({
        'cvData': {
          'fullName': _fullNameController.text,
          'email': _emailController.text,
          'phone': _phoneController.text,
          'education': _educationController.text,
          'experience': _experienceController.text,
          'skills': _skillsController.text,
        }
      });

      // Then upload the CV file if selected
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
      );

      if (result != null) {
        PlatformFile file = result.files.first;
        if (file.path != null) {
          final Reference storageRef = _storage.ref().child('expert_cvs/${user.uid}/${file.name}');
          final UploadTask uploadTask = storageRef.putFile(File(file.path!));
          final TaskSnapshot snapshot = await uploadTask;
          final String downloadUrl = await snapshot.ref.getDownloadURL();

          await _firestore.collection('experts').doc(user.uid).update({
            'cvUrl': downloadUrl,
            'cvFileName': file.name,
          });

          if (mounted) {
            setState(() {
              cvUrl = downloadUrl;
              cvFileName = file.name;
              isCvUploaded = true;
            });
          }
        }
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('CV information saved successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save CV: ${e.toString()}')),
        );
      }
      debugPrint("Error uploading CV: $e");
    }
  }

  Future<void> _uploadContactDetails() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt'],
      );

      if (result == null) return;

      PlatformFile file = result.files.first;
      if (file.path == null) return;

      User? user = _auth.currentUser;
      if (user == null) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final Reference storageRef = _storage.ref().child('expert_contacts/${user.uid}/${file.name}');
      final UploadTask uploadTask = storageRef.putFile(File(file.path!));
      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      await _firestore.collection('experts').doc(user.uid).update({
        'contactDetailsUrl': downloadUrl,
        'contactDetailsFileName': file.name,
        'manualContactDetails': FieldValue.delete(), // Clear manual details if file uploaded
      });

      if (mounted) {
        Navigator.of(context).pop();
        setState(() {
          contactDetailsUrl = downloadUrl;
          contactDetailsFileName = file.name;
          isContactDetailsUploaded = true;
          _contactDetailsController.clear();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Contact details uploaded successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to upload contact details: ${e.toString()}')),
        );
      }
      debugPrint("Error uploading contact details: $e");
    }
  }

  Future<void> _viewContactDetails() async {
    if (contactDetailsUrl == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No contact details uploaded yet')),
        );
      }
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(contactDetailsFileName ?? 'Your Contact Details'),
        content: SizedBox(
          height: 200,
          child: Column(
            children: [
              const Icon(Icons.contact_page, size: 60, color: Colors.blue),
              const SizedBox(height: 16),
              Text('File: ${contactDetailsFileName ?? 'contact_details.pdf'}'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  // Implement file opening logic here
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Opening Contact Details...')),
                    );
                  }
                },
                child: const Text('Open File'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      User? user = _auth.currentUser;
      if (user == null) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final Reference storageRef = _storage.ref().child('expert_profile_images/${user.uid}');
      final UploadTask uploadTask = storageRef.putFile(File(image.path));
      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      await _firestore.collection('experts').doc(user.uid).update({
        'profileImageUrl': downloadUrl,
      });

      if (mounted) {
        Navigator.of(context).pop();
        setState(() {
          profileImageUrl = downloadUrl;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile image updated!')),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update image: ${e.toString()}')),
        );
      }
      debugPrint("Error updating profile image: $e");
    }
  }

  Future<void> _logout() async {
    try {
      await _auth.signOut();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    } catch (e) {
      debugPrint("Error logging out: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: ${e.toString()}')),
      );
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildHomeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Center(
            child: Column(
              children: [
                GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 60,
                    backgroundImage: profileImageUrl != null
                        ? NetworkImage(profileImageUrl!)
                        : const AssetImage('assets/default_profile.png') as ImageProvider,
                    child: profileImageUrl == null
                        ? const Icon(Icons.person, size: 60)
                        : null,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  expertName ?? 'Expert',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Text(
                  expertSpecialization ?? 'Cybersecurity Expert',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _buildCVSection(),
          const SizedBox(height: 32),
          _buildContactDetailsSection(),
          const SizedBox(height: 32),
          const Text("Upcoming Sessions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Text("No upcoming sessions", style: TextStyle(color: Colors.grey)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCVSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("CV Upload", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: _showCVForm,
              icon: const Icon(Icons.upload_file),
              label: const Text("Upload CV"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isCvUploaded ? "Status: Uploaded \u2713" : "Status: Not Uploaded"),
                if (cvFileName != null)
                  Text(
                    cvFileName!,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            )
          ],
        )
      ],
    );
  }

  Widget _buildContactDetailsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Contact Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: _uploadContactDetails,
              icon: const Icon(Icons.contact_mail),
              label: const Text("Upload Contacts"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            ),
            const SizedBox(width: 16),
            if (isContactDetailsUploaded)
              ElevatedButton.icon(
                onPressed: _viewContactDetails,
                icon: const Icon(Icons.visibility),
                label: const Text("View Contacts"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
              ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isContactDetailsUploaded ? "Status: Uploaded \u2713" : "Status: Not Uploaded"),
                if (contactDetailsFileName != null)
                  Text(
                    contactDetailsFileName!,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            )
          ],
        ),
        const SizedBox(height: 16),
        const Text("Or enter contact details manually:"),
        TextField(
          controller: _contactDetailsController,
          decoration: InputDecoration(
            hintText: 'Phone, email, social media links...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: () async {
            if (_contactDetailsController.text.isEmpty) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter contact details')),
                );
              }
              return;
            }
            
            User? user = _auth.currentUser;
            if (user == null) return;

            try {
              await _firestore.collection('experts').doc(user.uid).update({
                'manualContactDetails': _contactDetailsController.text,
                'contactDetailsUrl': FieldValue.delete(), // Clear file if manual details entered
                'contactDetailsFileName': FieldValue.delete(),
              });

              if (mounted) {
                setState(() {
                  contactDetailsUrl = null;
                  contactDetailsFileName = null;
                  isContactDetailsUploaded = false;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Contact details saved!')),
                );
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to save: ${e.toString()}')),
                );
              }
            }
          },
          child: const Text("Save Contact Details"),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(expertName ?? 'Expert Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileSettingsPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildHomeTab(),
          const SessionHistoryPage(),
          const MessagesPage(clientId: ''),
          JobsPage(
            firestore: _firestore,
            auth: _auth,
            expertName: expertName ?? 'Expert',
            cvUrl: cvUrl,
            expertSpecialization: expertSpecialization ?? 'Cybersecurity Expert',
            profileImageUrl: profileImageUrl,
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Sessions',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.message),
            label: 'Messages',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.work),
            label: 'Jobs',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.redAccent,
        unselectedItemColor: Colors.grey,
        selectedIconTheme: const IconThemeData(color: Colors.redAccent),
        unselectedIconTheme: const IconThemeData(color: Colors.grey),
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        onTap: _onItemTapped,
      ),
    );
  }
}

class JobsPage extends StatefulWidget {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;
  final String expertName;
  final String? cvUrl;
  final String expertSpecialization;
  final String? profileImageUrl;

  const JobsPage({
    super.key,
    required this.firestore,
    required this.auth,
    required this.expertName,
    required this.expertSpecialization,
    this.cvUrl,
    this.profileImageUrl,
  });

  @override
  State<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends State<JobsPage> {
  final TextEditingController _proposalController = TextEditingController();
  final TextEditingController _bidAmountController = TextEditingController();

  @override
  void dispose() {
    _proposalController.dispose();
    _bidAmountController.dispose();
    super.dispose();
  }

  Future<void> _applyForJob(String jobId, String clientId, String jobTitle, String jobBudget, BuildContext context) async {
    final user = widget.auth.currentUser;
    if (user == null) return;

    if (widget.cvUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload your CV first')),
      );
      return;
    }

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Apply for $jobTitle'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _proposalController,
                decoration: const InputDecoration(
                  labelText: 'Your Proposal',
                  hintText: 'Explain why you are the best fit for this job...',
                ),
                maxLines: 5,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _bidAmountController,
                decoration: InputDecoration(
                  labelText: 'Your Bid Amount',
                  hintText: jobBudget.isNotEmpty ? 'Current budget: $jobBudget' : 'Enter your bid amount',
                  prefixText: '\$',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              const SizedBox(height: 16),
              const Text('Your CV and profile will be shared with the client'),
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
              if (_proposalController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter your proposal')),
                );
                return;
              }

              try {
                final applicationId = widget.firestore.collection('jobApplications').doc().id;
                final bidAmount = _bidAmountController.text.isNotEmpty 
                    ? _bidAmountController.text 
                    : jobBudget;

                // Batch write to ensure all operations succeed or fail together
                final batch = widget.firestore.batch();

                // Create application document
                final applicationRef = widget.firestore.collection('jobApplications').doc(applicationId);
                batch.set(applicationRef, {
                  'applicationId': applicationId,
                  'jobId': jobId,
                  'clientId': clientId,
                  'expertId': user.uid,
                  'expertName': widget.expertName,
                  'expertSpecialization': widget.expertSpecialization,
                  'profileImageUrl': widget.profileImageUrl,
                  'cvUrl': widget.cvUrl,
                  'proposal': _proposalController.text,
                  'bidAmount': bidAmount,
                  'status': 'pending',
                  'createdAt': FieldValue.serverTimestamp(),
                  'updatedAt': FieldValue.serverTimestamp(),
                });

                // Add to expert's applications subcollection
                final expertApplicationRef = widget.firestore
                    .collection('experts')
                    .doc(user.uid)
                    .collection('jobApplications')
                    .doc(applicationId);
                batch.set(expertApplicationRef, {
                  'applicationId': applicationId,
                  'jobId': jobId,
                  'clientId': clientId,
                  'jobTitle': jobTitle,
                  'status': 'pending',
                  'appliedAt': FieldValue.serverTimestamp(),
                  'updatedAt': FieldValue.serverTimestamp(),
                });

                // Update job application count
                final jobRef = widget.firestore.collection('jobs').doc(jobId);
                batch.update(jobRef, {
                  'applicationCount': FieldValue.increment(1),
                });

                await batch.commit();

                Navigator.pop(context);
                _proposalController.clear();
                _bidAmountController.clear();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Application submitted successfully!')),
                );
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to submit application: ${e.toString()}')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Submit Application'),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'pending':
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.auth.currentUser;
    if (user == null) {
      return const Center(child: Text('Please log in to view jobs'));
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Jobs'),
          bottom: TabBar(
            onTap: (index) {
              setState(() {
              });
            },
            tabs: const [
              Tab(text: 'Available Jobs', icon: Icon(Icons.search)),
              Tab(text: 'My Applications', icon: Icon(Icons.list)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Available Jobs Tab
            StreamBuilder<QuerySnapshot>(
              stream: widget.firestore
                  .collection('jobs')
                  .where('status', isEqualTo: 'open')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No jobs available'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final job = snapshot.data!.docs[index];
                    final jobData = job.data() as Map<String, dynamic>;
                    final jobId = job.id;
                    final clientId = jobData['clientId'] ?? '';
                    final budget = jobData['budget'] ?? 'Not specified';
                    final deadline = jobData['deadline'] != null 
                        ? (jobData['deadline'] as Timestamp).toDate()
                        : null;
                    final applicationCount = jobData['applicationCount'] ?? 0;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              jobData['title'] ?? 'No Title',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(jobData['description'] ?? 'No description'),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                const Icon(Icons.attach_money, size: 20),
                                Text(' $budget'),
                                const Spacer(),
                                if (deadline != null) ...[
                                  const Icon(Icons.calendar_today, size: 16),
                                  const SizedBox(width: 4),
                                  Text(DateFormat('MMM dd, yyyy').format(deadline)),
                                  const Spacer(),
                                ],
                                Chip(
                                  label: Text('$applicationCount ${applicationCount == 1 ? 'application' : 'applications'}'),
                                  backgroundColor: Colors.grey[200],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => _applyForJob(
                                jobId, 
                                clientId, 
                                jobData['title'] ?? 'Job', 
                                budget,
                                context
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                minimumSize: const Size(double.infinity, 50),
                              ),
                              child: const Text('Apply Now'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),

            // My Applications Tab
            StreamBuilder<QuerySnapshot>(
              stream: widget.firestore
                  .collection('experts')
                  .doc(user.uid)
                  .collection('jobApplications')
                  .orderBy('appliedAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No applications yet'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final application = snapshot.data!.docs[index];
                    final applicationData = application.data() as Map<String, dynamic>;
                    final status = applicationData['status'] ?? 'pending';
                    final jobId = applicationData['jobId'] ?? '';
                    final applicationId = applicationData['applicationId'] ?? '';

                    return FutureBuilder<DocumentSnapshot>(
                      future: widget.firestore.collection('jobs').doc(jobId).get(),
                      builder: (context, jobSnapshot) {
                        if (jobSnapshot.hasError) {
                          return ListTile(
                            title: const Text('Error loading job'),
                            subtitle: Text(jobSnapshot.error.toString()),
                          );
                        }

                        if (!jobSnapshot.hasData) {
                          return const ListTile(title: Text('Loading job details...'));
                        }

                        final jobData = jobSnapshot.data!.data() as Map<String, dynamic>? ?? {};
                        final jobTitle = jobData['title'] ?? 'Unknown Job';

                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      jobTitle,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Chip(
                                      label: Text(
                                        status.toUpperCase(),
                                        style: TextStyle(
                                          color: _getStatusColor(status).withOpacity(0.9),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      backgroundColor: _getStatusColor(status).withOpacity(0.2),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                FutureBuilder<DocumentSnapshot>(
                                  future: widget.firestore
                                      .collection('jobApplications')
                                      .doc(applicationId)
                                      .get(),
                                  builder: (context, appSnapshot) {
                                    if (appSnapshot.hasError) {
                                      return Text('Error: ${appSnapshot.error}');
                                    }

                                    if (!appSnapshot.hasData) {
                                      return const Text('Loading application details...');
                                    }

                                    final fullAppData = appSnapshot.data!.data() as Map<String, dynamic>? ?? {};
                                    final proposal = fullAppData['proposal'] ?? 'No proposal submitted';
                                    final bidAmount = fullAppData['bidAmount'] ?? 'Not specified';
                                    final appliedDate = fullAppData['createdAt'] != null
                                        ? (fullAppData['createdAt'] as Timestamp).toDate()
                                        : null;

                                    return Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Proposal: ${proposal.length > 100 ? '${proposal.substring(0, 100)}...' : proposal}',
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            const Icon(Icons.attach_money, size: 16),
                                            Text(' $bidAmount'),
                                            const Spacer(),
                                            if (appliedDate != null) ...[
                                              const Icon(Icons.calendar_today, size: 16),
                                              const SizedBox(width: 4),
                                              Text(DateFormat('MMM dd, yyyy').format(appliedDate)),
                                            ],
                                          ],
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}*/



/*import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:contacts_service/contacts_service.dart';
import 'package:mitchy_connect/jobspage.dart';
import 'package:permission_handler/permission_handler.dart';

import 'expertmessage.dart';
import 'profilesetting.dart';
import 'session.dart';
import 'login.dart';

class ExpertHomePage extends StatefulWidget {
  const ExpertHomePage({super.key, required this.expertName});
  final String expertName;

  @override
  State<ExpertHomePage> createState() => _ExpertHomePageState();
}

class _ExpertHomePageState extends State<ExpertHomePage> {
  int _selectedIndex = 0;
  String? expertName;
  String? expertSpecialization;
  String? profileImageUrl;
  String? cvUrl;
  String? cvFileName;
  bool isCvUploaded = false;
  bool isContactDetailsUploaded = false;
  List<Contact> selectedContacts = [];
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _contactDetailsController = TextEditingController();

  // CV Form Fields
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _educationController = TextEditingController();
  final TextEditingController _experienceController = TextEditingController();
  final TextEditingController _skillsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    expertName = widget.expertName;
    _loadExpertData();
  }

  Future<void> _loadExpertData() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        DocumentSnapshot userDoc = await _firestore.collection('experts').doc(user.uid).get();
        if (userDoc.exists) {
          Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
          setState(() {
            expertName = data['name'] ?? 'Expert';
            expertSpecialization = data['specialization'] ?? 'Cybersecurity Expert';
            profileImageUrl = data['profileImageUrl'];
            cvUrl = data['cvUrl'];
            cvFileName = data['cvFileName'];
            isCvUploaded = cvUrl != null && cvUrl!.isNotEmpty;
            isContactDetailsUploaded = data['selectedContacts'] != null && (data['selectedContacts'] as List).isNotEmpty;

            if (data['cvData'] != null) {
              Map<String, dynamic> cvData = data['cvData'];
              _fullNameController.text = cvData['fullName'] ?? '';
              _emailController.text = cvData['email'] ?? '';
              _phoneController.text = cvData['phone'] ?? '';
              _educationController.text = cvData['education'] ?? '';
              _experienceController.text = cvData['experience'] ?? '';
              _skillsController.text = cvData['skills'] ?? '';
            }

            if (data['manualContactDetails'] != null) {
              _contactDetailsController.text = data['manualContactDetails'];
            }

            // Load saved contacts
            if (data['selectedContacts'] != null) {
              List<dynamic> contactsData = data['selectedContacts'];
              selectedContacts = contactsData.map((contactData) {
                return Contact()
                  ..displayName = contactData['displayName']
                  ..phones = [Item(value: contactData['phone'])];
              }).toList();
            }
          });
        }
      }
    } catch (e) {
      debugPrint("Error loading expert data: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _showCVForm() async {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Enter CV Details'),
          content: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.6,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _fullNameController,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                  ),
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  TextField(
                    controller: _phoneController,
                    decoration: const InputDecoration(labelText: 'Phone Number'),
                    keyboardType: TextInputType.phone,
                  ),
                  TextField(
                    controller: _educationController,
                    decoration: const InputDecoration(labelText: 'Education'),
                    maxLines: 3,
                  ),
                  TextField(
                    controller: _experienceController,
                    decoration: const InputDecoration(labelText: 'Work Experience'),
                    maxLines: 5,
                  ),
                  TextField(
                    controller: _skillsController,
                    decoration: const InputDecoration(labelText: 'Skills'),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_fullNameController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter your full name')),
                  );
                  return;
                }
                await _uploadCV();
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Upload CV'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _uploadCV() async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return;

      if (_fullNameController.text.isEmpty) {
        throw Exception('Full name is required');
      }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // First save the CV data
      await _firestore.collection('experts').doc(user.uid).update({
        'cvData': {
          'fullName': _fullNameController.text,
          'email': _emailController.text,
          'phone': _phoneController.text,
          'education': _educationController.text,
          'experience': _experienceController.text,
          'skills': _skillsController.text,
        }
      });

      // Then upload the CV file if selected
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
      );

      if (result != null) {
        PlatformFile file = result.files.first;
        if (file.path != null) {
          final Reference storageRef = _storage.ref().child('expert_cvs/${user.uid}/${file.name}');
          final UploadTask uploadTask = storageRef.putFile(File(file.path!));
          final TaskSnapshot snapshot = await uploadTask;
          final String downloadUrl = await snapshot.ref.getDownloadURL();

          await _firestore.collection('experts').doc(user.uid).update({
            'cvUrl': downloadUrl,
            'cvFileName': file.name,
          });

          if (mounted) {
            setState(() {
              cvUrl = downloadUrl;
              cvFileName = file.name;
              isCvUploaded = true;
            });
          }
        }
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('CV information saved successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save CV: ${e.toString()}')),
        );
      }
      debugPrint("Error uploading CV: $e");
    }
  }

  Future<void> _selectContacts() async {
    try {
      // Request contacts permission
      final PermissionStatus status = await Permission.contacts.request();
      
      if (status != PermissionStatus.granted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Contacts permission is required to select contacts')),
          );
        }
        return;
      }

      // Open contacts picker
      final List<Contact> contacts = await ContactsService.getContacts();
      
      if (!mounted) return;

      // Show contact selection dialog
      final List<Contact>? selected = await showDialog<List<Contact>>(
        context: context,
        builder: (context) => ContactSelectionDialog(contacts: contacts),
      );

      if (selected != null) {
        setState(() {
          selectedContacts = selected;
        });

        // Save selected contacts to Firebase
        await _saveSelectedContacts(selected);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${selected.length} contact(s) selected successfully!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to select contacts: ${e.toString()}')),
        );
      }
      debugPrint("Error selecting contacts: $e");
    }
  }

  Future<void> _saveSelectedContacts(List<Contact> contacts) async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return;

      // Convert contacts to serializable format
      List<Map<String, dynamic>> contactsData = contacts.map((contact) {
        return {
          'displayName': contact.displayName ?? 'Unknown',
          'phone': contact.phones?.isNotEmpty == true ? contact.phones!.first.value : 'No phone',
          'email': contact.emails?.isNotEmpty == true ? contact.emails!.first.value : 'No email',
        };
      }).toList();

      await _firestore.collection('experts').doc(user.uid).update({
        'selectedContacts': contactsData,
        'manualContactDetails': FieldValue.delete(), // Clear manual details
      });

      setState(() {
        isContactDetailsUploaded = contacts.isNotEmpty;
      });
    } catch (e) {
      debugPrint("Error saving contacts: $e");
      rethrow;
    }
  }

  Future<void> _viewSelectedContacts() async {
    if (selectedContacts.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No contacts selected yet')),
        );
      }
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Selected Contacts'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: selectedContacts.length,
            itemBuilder: (context, index) {
              final contact = selectedContacts[index];
              return ListTile(
                leading: const Icon(Icons.person, color: Colors.blue),
                title: Text(contact.displayName ?? 'Unknown'),
                subtitle: Text(contact.phones?.isNotEmpty == true 
                    ? contact.phones!.first.value ?? 'No phone'
                    : 'No phone'),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () => _selectContacts(),
            child: const Text('Edit Contacts'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      User? user = _auth.currentUser;
      if (user == null) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final Reference storageRef = _storage.ref().child('expert_profile_images/${user.uid}');
      final UploadTask uploadTask = storageRef.putFile(File(image.path));
      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      await _firestore.collection('experts').doc(user.uid).update({
        'profileImageUrl': downloadUrl,
      });

      if (mounted) {
        Navigator.of(context).pop();
        setState(() {
          profileImageUrl = downloadUrl;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile image updated!')),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update image: ${e.toString()}')),
        );
      }
      debugPrint("Error updating profile image: $e");
    }
  }

  Future<void> _logout() async {
    try {
      await _auth.signOut();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    } catch (e) {
      debugPrint("Error logging out: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: ${e.toString()}')),
      );
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildHomeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Center(
            child: Column(
              children: [
                GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 60,
                    backgroundImage: profileImageUrl != null
                        ? NetworkImage(profileImageUrl!)
                        : const AssetImage('assets/default_profile.png') as ImageProvider,
                    child: profileImageUrl == null
                        ? const Icon(Icons.person, size: 60)
                        : null,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  expertName ?? 'Expert',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Text(
                  expertSpecialization ?? 'Cybersecurity Expert',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _buildCVSection(),
          const SizedBox(height: 32),
          _buildContactDetailsSection(),
          const SizedBox(height: 32),
          const Text("Upcoming Sessions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Text("No upcoming sessions", style: TextStyle(color: Colors.grey)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCVSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("CV Upload", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: _showCVForm,
              icon: const Icon(Icons.upload_file),
              label: const Text("Upload CV"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isCvUploaded ? "Status: Uploaded \u2713" : "Status: Not Uploaded"),
                if (cvFileName != null)
                  Text(
                    cvFileName!,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            )
          ],
        )
      ],
    );
  }

  Widget _buildContactDetailsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Contact Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: _selectContacts,
              icon: const Icon(Icons.contact_mail),
              label: const Text("Select Contacts"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            ),
            const SizedBox(width: 16),
            if (isContactDetailsUploaded)
              ElevatedButton.icon(
                onPressed: _viewSelectedContacts,
                icon: const Icon(Icons.visibility),
                label: const Text("View Contacts"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
              ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isContactDetailsUploaded 
                    ? "Status: ${selectedContacts.length} contact(s) selected \u2713" 
                    : "Status: Not Selected"),
                if (selectedContacts.isNotEmpty)
                  Text(
                    '${selectedContacts.length} contact(s)',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
              ],
            )
          ],
        ),
        const SizedBox(height: 16),
        const Text("Or enter contact details manually:"),
        TextField(
          controller: _contactDetailsController,
          decoration: InputDecoration(
            hintText: 'Phone, email, social media links...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: () async {
            if (_contactDetailsController.text.isEmpty) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter contact details')),
                );
              }
              return;
            }
            
            User? user = _auth.currentUser;
            if (user == null) return;

            try {
              await _firestore.collection('experts').doc(user.uid).update({
                'manualContactDetails': _contactDetailsController.text,
                'selectedContacts': FieldValue.delete(), // Clear selected contacts if manual details entered
              });

              if (mounted) {
                setState(() {
                  selectedContacts.clear();
                  isContactDetailsUploaded = false;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Contact details saved!')),
                );
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to save: ${e.toString()}')),
                );
              }
            }
          },
          child: const Text("Save Contact Details"),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(expertName ?? 'Expert Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileSettingsPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildHomeTab(),
          const SessionHistoryPage(),
          const MessagesPage(clientId: ''),
          JobsPage(
            firestore: _firestore,
            auth: _auth,
            expertName: expertName ?? 'Expert',
            cvUrl: cvUrl,
            expertSpecialization: expertSpecialization ?? 'Cybersecurity Expert',
            profileImageUrl: profileImageUrl,
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Sessions',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.message),
            label: 'Messages',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.work),
            label: 'Jobs',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.redAccent,
        unselectedItemColor: Colors.grey,
        selectedIconTheme: const IconThemeData(color: Colors.redAccent),
        unselectedIconTheme: const IconThemeData(color: Colors.grey),
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        onTap: _onItemTapped,
      ),
    );
  }
}

class ContactSelectionDialog extends StatefulWidget {
  final List<Contact> contacts;

  const ContactSelectionDialog({super.key, required this.contacts});

  @override
  State<ContactSelectionDialog> createState() => _ContactSelectionDialogState();
}

class _ContactSelectionDialogState extends State<ContactSelectionDialog> {
  final List<Contact> _selectedContacts = [];
  final TextEditingController _searchController = TextEditingController();
  List<Contact> _filteredContacts = [];

  @override
  void initState() {
    super.initState();
    _filteredContacts = widget.contacts;
  }

  void _filterContacts(String query) {
    setState(() {
      _filteredContacts = widget.contacts.where((contact) {
        final name = contact.displayName ?? '';
        final phone = contact.phones?.isNotEmpty == true 
            ? contact.phones!.first.value ?? ''
            : '';
        return name.toLowerCase().contains(query.toLowerCase()) ||
               phone.contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Select Contacts'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search contacts...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: _filterContacts,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _filteredContacts.isEmpty
                  ? const Center(child: Text('No contacts found'))
                  : ListView.builder(
                      itemCount: _filteredContacts.length,
                      itemBuilder: (context, index) {
                        final contact = _filteredContacts[index];
                        final isSelected = _selectedContacts.contains(contact);
                        
                        return CheckboxListTile(
                          value: isSelected,
                          onChanged: (bool? value) {
                            setState(() {
                              if (value == true) {
                                _selectedContacts.add(contact);
                              } else {
                                _selectedContacts.remove(contact);
                              }
                            });
                          },
                          title: Text(contact.displayName ?? 'Unknown'),
                          subtitle: Text(
                            contact.phones?.isNotEmpty == true 
                                ? contact.phones!.first.value ?? 'No phone'
                                : 'No phone'
                          ),
                          secondary: const Icon(Icons.person),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(_selectedContacts),
          child: Text('Select (${_selectedContacts.length})'),
        ),
      ],
    );
  }
}

// JobsPage class remains the same as in your original code...
// [Include the entire JobsPage class from your original code here]
*/


import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:mitchy_connect/jobspage.dart';
import 'package:url_launcher/url_launcher.dart';

// Import your other pages
import 'expertmessage.dart';
import 'profilesetting.dart';
import 'session.dart';
import 'login.dart';

class ExpertHomePage extends StatefulWidget {
  const ExpertHomePage({super.key, required this.expertName});
  final String expertName;

  @override
  State<ExpertHomePage> createState() => _ExpertHomePageState();
}

class _ExpertHomePageState extends State<ExpertHomePage> {
  int _selectedIndex = 0;
  String? expertName;
  String? expertSpecialization;
  String? profileImageUrl;
  String? cvUrl;
  String? cvFileName;
  bool isCvUploaded = false;
  bool isContactDetailsUploaded = false;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _contactDetailsController = TextEditingController();

  // CV Form Fields
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _educationController = TextEditingController();
  final TextEditingController _experienceController = TextEditingController();
  final TextEditingController _skillsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    expertName = widget.expertName;
    _loadExpertData();
  }

  Future<void> _loadExpertData() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        DocumentSnapshot userDoc = await _firestore.collection('experts').doc(user.uid).get();
        if (userDoc.exists) {
          Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
          setState(() {
            expertName = data['name'] ?? 'Expert';
            expertSpecialization = data['specialization'] ?? 'Cybersecurity Expert';
            profileImageUrl = data['profileImageUrl'];
            cvUrl = data['cvUrl'];
            cvFileName = data['cvFileName'];
            isCvUploaded = cvUrl != null && cvUrl!.isNotEmpty;
            isContactDetailsUploaded = data['manualContactDetails'] != null && data['manualContactDetails'].isNotEmpty;

            if (data['cvData'] != null) {
              Map<String, dynamic> cvData = data['cvData'];
              _fullNameController.text = cvData['fullName'] ?? '';
              _emailController.text = cvData['email'] ?? '';
              _phoneController.text = cvData['phone'] ?? '';
              _educationController.text = cvData['education'] ?? '';
              _experienceController.text = cvData['experience'] ?? '';
              _skillsController.text = cvData['skills'] ?? '';
            }

            if (data['manualContactDetails'] != null) {
              _contactDetailsController.text = data['manualContactDetails'];
            }
          });
        }
      }
    } catch (e) {
      debugPrint("Error loading expert data: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _showCVForm() async {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Enter CV Details'),
          content: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.6,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _fullNameController,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                  ),
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  TextField(
                    controller: _phoneController,
                    decoration: const InputDecoration(labelText: 'Phone Number'),
                    keyboardType: TextInputType.phone,
                  ),
                  TextField(
                    controller: _educationController,
                    decoration: const InputDecoration(labelText: 'Education'),
                    maxLines: 3,
                  ),
                  TextField(
                    controller: _experienceController,
                    decoration: const InputDecoration(labelText: 'Work Experience'),
                    maxLines: 5,
                  ),
                  TextField(
                    controller: _skillsController,
                    decoration: const InputDecoration(labelText: 'Skills'),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_fullNameController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter your full name')),
                  );
                  return;
                }
                await _uploadCV();
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Upload CV'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _uploadCV() async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return;

      if (_fullNameController.text.isEmpty) {
        throw Exception('Full name is required');
      }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // First save the CV data
      await _firestore.collection('experts').doc(user.uid).update({
        'cvData': {
          'fullName': _fullNameController.text,
          'email': _emailController.text,
          'phone': _phoneController.text,
          'education': _educationController.text,
          'experience': _experienceController.text,
          'skills': _skillsController.text,
        }
      });

      // Then upload the CV file if selected
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
      );

      if (result != null) {
        PlatformFile file = result.files.first;
        if (file.path != null) {
          final Reference storageRef = _storage.ref().child('expert_cvs/${user.uid}/${file.name}');
          final UploadTask uploadTask = storageRef.putFile(File(file.path!));
          final TaskSnapshot snapshot = await uploadTask;
          final String downloadUrl = await snapshot.ref.getDownloadURL();

          await _firestore.collection('experts').doc(user.uid).update({
            'cvUrl': downloadUrl,
            'cvFileName': file.name,
          });

          if (mounted) {
            setState(() {
              cvUrl = downloadUrl;
              cvFileName = file.name;
              isCvUploaded = true;
            });
          }
        }
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('CV information saved successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save CV: ${e.toString()}')),
        );
      }
      debugPrint("Error uploading CV: $e");
    }
  }

  Future<void> _addContactManually() async {
    return showDialog(
      context: context,
      builder: (context) {
        final nameController = TextEditingController();
        final phoneController = TextEditingController();
        final emailController = TextEditingController();

        return AlertDialog(
          title: const Text('Add Contact'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Contact Name'),
                ),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                  keyboardType: TextInputType.phone,
                ),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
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
                if (nameController.text.isEmpty || phoneController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter at least name and phone number')),
                  );
                  return;
                }

                final contactInfo = 'Name: ${nameController.text}\nPhone: ${phoneController.text}\nEmail: ${emailController.text}';
                
                // Append to existing contact details
                final newContactDetails = _contactDetailsController.text.isEmpty
                    ? contactInfo
                    : '${_contactDetailsController.text}\n\n$contactInfo';

                _contactDetailsController.text = newContactDetails;
                
                // Save to Firebase
                await _saveContactDetails(newContactDetails);
                
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Add Contact'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveContactDetails(String contactDetails) async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return;

      await _firestore.collection('experts').doc(user.uid).update({
        'manualContactDetails': contactDetails,
      });

      setState(() {
        isContactDetailsUploaded = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contact details saved!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save contact details: ${e.toString()}')),
      );
    }
  }

  Future<void> _viewContactDetails() async {
    if (!isContactDetailsUploaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No contact details available')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact Details'),
        content: SingleChildScrollView(
          child: Text(_contactDetailsController.text),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: _addContactManually,
            child: const Text('Add More'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      User? user = _auth.currentUser;
      if (user == null) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final Reference storageRef = _storage.ref().child('expert_profile_images/${user.uid}');
      final UploadTask uploadTask = storageRef.putFile(File(image.path));
      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      await _firestore.collection('experts').doc(user.uid).update({
        'profileImageUrl': downloadUrl,
      });

      if (mounted) {
        Navigator.of(context).pop();
        setState(() {
          profileImageUrl = downloadUrl;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile image updated!')),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update image: ${e.toString()}')),
        );
      }
      debugPrint("Error updating profile image: $e");
    }
  }

  Future<void> _logout() async {
    try {
      await _auth.signOut();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    } catch (e) {
      debugPrint("Error logging out: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: ${e.toString()}')),
      );
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildHomeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Center(
            child: Column(
              children: [
                GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 60,
                    backgroundImage: profileImageUrl != null
                        ? NetworkImage(profileImageUrl!)
                        : const AssetImage('assets/default_profile.png') as ImageProvider,
                    child: profileImageUrl == null
                        ? const Icon(Icons.person, size: 60)
                        : null,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  expertName ?? 'Expert',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Text(
                  expertSpecialization ?? 'Cybersecurity Expert',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _buildCVSection(),
          const SizedBox(height: 32),
          _buildContactDetailsSection(),
          const SizedBox(height: 32),
          const Text("Upcoming Sessions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Text("No upcoming sessions", style: TextStyle(color: Colors.grey)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCVSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("CV Upload", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: _showCVForm,
              icon: const Icon(Icons.upload_file),
              label: const Text("Upload CV"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isCvUploaded ? "Status: Uploaded \u2713" : "Status: Not Uploaded"),
                if (cvFileName != null)
                  Text(
                    cvFileName!,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            )
          ],
        )
      ],
    );
  }

  Widget _buildContactDetailsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Contact Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: _addContactManually,
              icon: const Icon(Icons.contact_mail),
              label: const Text("Add Contacts"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            ),
            const SizedBox(width: 16),
            if (isContactDetailsUploaded)
              ElevatedButton.icon(
                onPressed: _viewContactDetails,
                icon: const Icon(Icons.visibility),
                label: const Text("View Contacts"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
              ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isContactDetailsUploaded ? "Status: Added \u2713" : "Status: Not Added"),
              ],
            )
          ],
        ),
        const SizedBox(height: 16),
        const Text("Or enter contact details manually:"),
        TextField(
          controller: _contactDetailsController,
          decoration: InputDecoration(
            hintText: 'Phone, email, social media links...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: () async {
            if (_contactDetailsController.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please enter contact details')),
              );
              return;
            }
            
            await _saveContactDetails(_contactDetailsController.text);
          },
          child: const Text("Save Contact Details"),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(expertName ?? 'Expert Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileSettingsPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildHomeTab(),
          const SessionHistoryPage(),
          const MessagesPage(clientId: ''),
          JobsPage(
            firestore: _firestore,
            auth: _auth,
            expertName: expertName ?? 'Expert',
            cvUrl: cvUrl,
            expertSpecialization: expertSpecialization ?? 'Cybersecurity Expert',
            profileImageUrl: profileImageUrl,
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Sessions',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.message),
            label: 'Messages',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.work),
            label: 'Jobs',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.redAccent,
        unselectedItemColor: Colors.grey,
        selectedIconTheme: const IconThemeData(color: Colors.redAccent),
        unselectedIconTheme: const IconThemeData(color: Colors.grey),
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        onTap: _onItemTapped,
      ),
    );
  }
}

// Placeholder classes for the imported pages
class SessionHistoryPage extends StatelessWidget {
  const SessionHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Session History Page')),
    );
  }
}

class MessagesPage extends StatelessWidget {
  final String clientId;
  
  const MessagesPage({super.key, required this.clientId});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Messages Page')),
    );
  }
}

class ProfileSettingsPage extends StatelessWidget {
  const ProfileSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile Settings')),
      body: const Center(child: Text('Profile Settings Page')),
    );
  }
}

// JobsPage class remains the same as in your original code...
// [Include the JobsPage class from your previous working version]