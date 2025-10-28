import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';

// Import your custom pages - make sure these files exist in your project
import 'jobspage.dart';
import 'login.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IT Experts App',
      theme: ThemeData(
        primarySwatch: Colors.red,
      ),
      home: FutureBuilder<Map<String, dynamic>>(
        future: _getClientData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return ClientHomePage(
            clientName: snapshot.data?['name'] ?? '',
            profileImageUrl: snapshot.data?['profileImageUrl'] ?? '',
          );
        },
      ),
    );
  }

  static Future<Map<String, dynamic>> _getClientData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final data = doc.data() ?? {};
      
      String? profileImageUrl;
      if (data['profileImagePath'] != null) {
        try {
          profileImageUrl = await FirebaseStorage.instance
              .ref(data['profileImagePath'])
              .getDownloadURL();
        } catch (e) {
          debugPrint('Error getting profile image URL: $e');
        }
      }

      return {
        'name': data['name'] ?? '',
        'profileImageUrl': profileImageUrl ?? '',
      };
    }
    return {'name': '', 'profileImageUrl': ''};
  }
}

class ClientHomePage extends StatefulWidget {
  final String clientName;
  final String profileImageUrl;

  const ClientHomePage({
    super.key,
    required this.clientName,
    required this.profileImageUrl,
  });

  @override
  _ClientHomePageState createState() => _ClientHomePageState();
}

class _ClientHomePageState extends State<ClientHomePage> {
  int _currentIndex = 0;
  late List<Widget> _pages;
  String _selectedLanguage = 'English';
  String? _profileImageUrl;
  BuildContext? _scaffoldContext;

  @override
  void initState() {
    super.initState();
    _profileImageUrl = widget.profileImageUrl;
    _initializePages();
  }

  void _initializePages() {
    _pages = [
      HomeContent(
        onExpertTap: _viewExpertProfile,
        language: _selectedLanguage,
      ),
      const MessagePage(expertId: '', expertName: ''),
      JobsPage(
        firestore: FirebaseFirestore.instance,
        auth: FirebaseAuth.instance,
        expertName: 'Client',
        expertSpecialization: 'Client',
      ),
      ClientProfilePage(profileImageUrl: _profileImageUrl ?? ''),
    ];
  }

  Future<String> _getCVDownloadUrl(String path) async {
    try {
      final ref = FirebaseStorage.instance.ref(path);
      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint('Error getting CV download URL: $e');
      throw Exception('Could not get CV URL');
    }
  }

  Future<void> _launchCV(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
      } else {
        throw 'Could not launch $url';
      }
    } catch (e) {
      if (_scaffoldContext != null && mounted) {
        ScaffoldMessenger.of(_scaffoldContext!).showSnackBar(
          SnackBar(content: Text('Error opening CV: ${e.toString()}')),
        );
      }
    }
  }

  void _viewExpertProfile(String expertId) {
    showDialog(
      context: _scaffoldContext!,
      builder: (context) => AlertDialog(
        title: const Text("Expert Profile"),
        content: FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance.collection('experts').doc(expertId).get(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            
            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Text("Expert profile not found");
            }
            
            final expertData = snapshot.data!.data() as Map<String, dynamic>;
            final name = expertData['name'] ?? 'Unknown Expert';
            final specialization = expertData['specialization'] ?? 'IT Specialist';
            final rating = expertData['rating']?.toStringAsFixed(1) ?? 'N/A';
            final profileImageUrl = expertData['profileImageUrl'] ?? '';
            final bio = expertData['bio'] ?? 'No bio available';
            final cvPath = expertData['cvPath'];
            
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: profileImageUrl.isNotEmpty
                        ? CachedNetworkImageProvider(profileImageUrl)
                        : null,
                    child: profileImageUrl.isEmpty 
                        ? const Icon(Icons.person, size: 50)
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(specialization, style: TextStyle(color: Colors.grey[600])),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.star, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text(rating),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(bio, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  if (cvPath != null)
                    FutureBuilder<String>(
                      future: _getCVDownloadUrl(cvPath),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const CircularProgressIndicator();
                        }
                        if (snapshot.hasError || !snapshot.hasData) {
                          return const Text('CV not available');
                        }
                        return ElevatedButton(
                          onPressed: () => _launchCV(snapshot.data!),
                          child: const Text('View CV'),
                        );
                      },
                    ),
                ],
              ),
            );
          },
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

  void _changeLanguage(String? language) {
    if (language != null) {
      setState(() {
        _selectedLanguage = language;
        _initializePages();
      });
    }
  }

  void _logout() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushAndRemoveUntil(
      _scaffoldContext!,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  Widget _buildProfileAvatar() {
    if (_profileImageUrl?.isNotEmpty ?? false) {
      return CircleAvatar(
        radius: 20,
        backgroundImage: CachedNetworkImageProvider(_profileImageUrl!),
      );
    } else {
      return const CircleAvatar(
        radius: 20,
        backgroundColor: Colors.redAccent,
        child: Icon(Icons.person, color: Colors.white),
      );
    }
  }

  Widget _buildDrawerHeader() {
    return DrawerHeader(
      decoration: const BoxDecoration(color: Colors.redAccent),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _profileImageUrl?.isNotEmpty ?? false
              ? CircleAvatar(
                  radius: 40,
                  backgroundImage: CachedNetworkImageProvider(_profileImageUrl!),
                )
              : const CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 40, color: Colors.redAccent),
                ),
          const SizedBox(height: 10),
          Text(
            widget.clientName,
            style: const TextStyle(color: Colors.white, fontSize: 18),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _scaffoldContext = context;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.redAccent,
        title: Text(
          widget.clientName.isNotEmpty 
              ? 'Welcome, ${widget.clientName}' 
              : 'Welcome',
          style: const TextStyle(fontSize: 18),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: _buildProfileAvatar(),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _buildDrawerHeader(),
            ListTile(
              leading: const Icon(Icons.notifications, color: Colors.redAccent),
              title: const Text('Notifications'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const NotificationsPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.help_outline, color: Colors.redAccent),
              title: const Text('Help Desk'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const HelpDeskPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.search, color: Colors.redAccent),
              title: const Text('Expert Discovery'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ExpertDiscoveryPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.language, color: Colors.redAccent),
              title: const Text('Language'),
              trailing: DropdownButton<String>(
                value: _selectedLanguage,
                icon: const Icon(Icons.arrow_drop_down),
                onChanged: _changeLanguage,
                items: ['English', 'Swahili'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text('Logout'),
              onTap: _logout,
            ),
          ],
        ),
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: Colors.redAccent,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chats'),
          BottomNavigationBarItem(icon: Icon(Icons.work), label: 'Jobs'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class HomeContent extends StatefulWidget {
  final Function(String) onExpertTap;
  final String language;

  const HomeContent({
    super.key,
    required this.onExpertTap,
    required this.language,
  });

  @override
  _HomeContentState createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> with SingleTickerProviderStateMixin {
  late PageController _pageController;
  late Timer _timer;
  int _currentPage = 0;
  String _searchQuery = "";

  final List<Map<String, dynamic>> _services = [
    {'image': 'assets/web1.jpg', 'name': 'Web Development'},
    {'image': 'assets/app1.jpg', 'name': 'App Development'},
    {'image': 'assets/cloud1.jpg', 'name': 'Cloud Services'},
    {'image': 'assets/Cyber1.jpg', 'name': 'Cybersecurity'},
    {'image': 'assets/data1.jpg', 'name': 'Data Analytics'},
    {'image': 'assets/devop1.jpg', 'name': 'DevOps'},
    {'image': 'assets/UI1.jpg', 'name': 'UI/UX Design'},
    {'image': 'assets/IT1.jpg', 'name': 'IT Consulting'},
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.8);
    _startAutoScroll();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _timer.cancel();
    super.dispose();
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_currentPage < _services.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Our IT Services',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.redAccent,
              ),
            ),
            const SizedBox(height: 15),
            SizedBox(
              height: 200, // Increased height to accommodate service names
              child: Column(
                children: [
                  SizedBox(
                    height: 150,
                    child: PageView.builder(
                      controller: _pageController,
                      onPageChanged: (int page) {
                        setState(() {
                          _currentPage = page;
                        });
                      },
                      itemCount: _services.length,
                      itemBuilder: (context, index) {
                        return AnimatedServiceCard(
                          service: _services[index],
                          isCurrent: index == _currentPage,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _services[_currentPage]['name'],
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List<Widget>.generate(
                _services.length,
                (index) => Container(
                  width: 8.0,
                  height: 8.0,
                  margin: const EdgeInsets.symmetric(horizontal: 4.0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentPage == index
                        ? Colors.redAccent
                        : Colors.grey.withOpacity(0.4),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Recommended Experts:', 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
              decoration: InputDecoration(
                hintText: 'Search by name e.g. George Mgodo',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 10),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('experts').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Error loading experts'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No experts available'));
                }

                final experts = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final name = data['name']?.toString() ?? '';
                  return name.toLowerCase().contains(_searchQuery.toLowerCase());
                }).toList();

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: experts.length,
                  itemBuilder: (context, index) {
                    final expert = experts[index];
                    final expertData = expert.data() as Map<String, dynamic>;
                    final name = expertData['name'] ?? 'No Name';
                    final role = expertData['specialization'] ?? 'IT Specialist';
                    final rating = expertData['rating']?.toStringAsFixed(1) ?? 'N/A';
                    final profileImageUrl = expertData['profileImageUrl'] ?? '';
                    final cvPath = expertData['cvPath'];

                    return StaticExpertCard(
                      expertId: expert.id,
                      name: name,
                      role: role,
                      rating: double.tryParse(rating) ?? 0.0,
                      profileImageUrl: profileImageUrl,
                      cvPath: cvPath,
                      onTap: () => widget.onExpertTap(expert.id),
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
}

class StaticExpertCard extends StatelessWidget {
  final String expertId;
  final String name;
  final String role;
  final double rating;
  final String profileImageUrl;
  final String? cvPath;
  final VoidCallback onTap;

  const StaticExpertCard({
    super.key,
    required this.expertId,
    required this.name,
    required this.role,
    required this.rating,
    required this.profileImageUrl,
    this.cvPath,
    required this.onTap,
  });

  Future<void> _viewCV(BuildContext context) async {
    if (cvPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No CV available for this expert')),
      );
      return;
    }

    try {
      final ref = FirebaseStorage.instance.ref(cvPath!);
      final url = await ref.getDownloadURL();
      
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(
          Uri.parse(url),
          mode: LaunchMode.externalApplication,
        );
      } else {
        throw 'Could not launch CV';
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error viewing CV: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          radius: 25,
          backgroundImage: profileImageUrl.isNotEmpty
              ? CachedNetworkImageProvider(profileImageUrl)
              : null,
          child: profileImageUrl.isEmpty ? const Icon(Icons.person) : null,
        ),
        title: Text(
          name,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text('$role | ⭐ ${rating.toStringAsFixed(1)}'),
        trailing: cvPath != null
            ? IconButton(
                icon: const Icon(Icons.picture_as_pdf, color: Colors.red),
                onPressed: () => _viewCV(context),
              )
            : null,
      ),
    );
  }
}

class AnimatedServiceCard extends StatelessWidget {
  final Map<String, dynamic> service;
  final bool isCurrent;

  const AnimatedServiceCard({
    super.key,
    required this.service,
    this.isCurrent = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: EdgeInsets.symmetric(
        horizontal: 8,
        vertical: isCurrent ? 0 : 8,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isCurrent ? 0.3 : 0.1),
            blurRadius: isCurrent ? 10 : 5,
            spreadRadius: isCurrent ? 2 : 1,
            offset: Offset(0, isCurrent ? 5 : 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Image.asset(
          service['image'],
          height: isCurrent ? 150 : 130,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              height: isCurrent ? 150 : 130,
              width: double.infinity,
              color: Colors.grey[300],
              child: const Icon(Icons.image, size: 50, color: Colors.grey),
            );
          },
        ),
      ),
    );
  }
}

// Placeholder classes for the imported pages - Replace these with your actual implementations
class MessagePage extends StatelessWidget {
  final String expertId;
  final String expertName;

  const MessagePage({super.key, required this.expertId, required this.expertName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Chat with $expertName')),
      body: const Center(child: Text('Messages Page')),
    );
  }
}

class ClientProfilePage extends StatelessWidget {
  final String profileImageUrl;

  const ClientProfilePage({super.key, required this.profileImageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: const Center(child: Text('Profile Page')),
    );
  }
}

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: const Center(child: Text('Notifications Page')),
    );
  }
}

class HelpDeskPage extends StatelessWidget {
  const HelpDeskPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help Desk')),
      body: const Center(child: Text('Help Desk Page')),
    );
  }
}

class ExpertDiscoveryPage extends StatelessWidget {
  const ExpertDiscoveryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Expert Discovery')),
      body: const Center(child: Text('Expert Discovery Page')),
    );
  }
}