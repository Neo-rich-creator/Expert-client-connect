import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class ProfileSettingsPage extends StatefulWidget {
  const ProfileSettingsPage({super.key});

  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _specializationController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _hourlyRateController = TextEditingController();
  final TextEditingController _experienceController = TextEditingController();

  String _selectedExpertise = 'Cybersecurity';
  bool _isEditing = false;
  File? _profileImage;
  bool _isLoading = true;
  String? _profileImageUrl;
  double _uploadProgress = 0.0;
  bool _isUploading = false;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  final List<String> _expertiseOptions = [
    'Cybersecurity',
    'Network Engineering',
    'Cloud Computing',
    'Data Recovery',
    'IT Consulting'
  ];

  @override
  void initState() {
    super.initState();
    _initializeFirebaseAndLoadData();
  }

  Future<void> _initializeFirebaseAndLoadData() async {
    try {
      // Ensure Firebase is initialized
      await Firebase.initializeApp();
      await _loadProfileData();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackbar('Failed to initialize: $e');
    }
  }

  Future<void> _loadProfileData() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        // Verify authentication state
        await user.reload();
        user = _auth.currentUser;

        DocumentSnapshot expertDoc = await _firestore.collection('experts').doc(user?.uid).get();

        if (expertDoc.exists) {
          Map<String, dynamic> data = expertDoc.data() as Map<String, dynamic>;
          setState(() {
            _nameController.text = data['name'] ?? '';
            _specializationController.text = data['specialization'] ?? '';
            _bioController.text = data['bio'] ?? '';
            _hourlyRateController.text = data['hourlyRate']?.toString() ?? '';
            _experienceController.text = data['experience']?.toString() ?? '';
            _selectedExpertise = data['expertise'] ?? 'Cybersecurity';
            _profileImageUrl = data['profileImageUrl'];
            _isLoading = false;
          });
        } else {
          await _firestore.collection('experts').doc(user?.uid).set({
            'name': user?.displayName ?? '',
            'specialization': '',
            'bio': '',
            'hourlyRate': 0,
            'experience': 0,
            'expertise': 'Cybersecurity',
            'profileImageUrl': '',
            'createdAt': FieldValue.serverTimestamp(),
          });
          setState(() {
            _isLoading = false;
          });
        }
      } else {
        throw Exception('User not authenticated');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackbar('Error loading profile: $e');
    }
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 800,
      );
      
      if (pickedFile != null) {
        setState(() {
          _profileImage = File(pickedFile.path);
          _uploadProgress = 0.0;
        });
      }
    } catch (e) {
      _showErrorSnackbar('Error picking image: $e');
    }
  }

  Future<String> _uploadProfileImage() async {
    if (_profileImage == null) return _profileImageUrl ?? '';

    try {
      setState(() {
        _isUploading = true;
        _uploadProgress = 0.0;
      });

      User? user = _auth.currentUser;
      if (user == null || user.uid.isEmpty) {
        throw Exception('User not authenticated');
      }

      // Create reference with user-specific path
      final Reference storageRef = _storage
          .ref()
          .child('experts_profile_images/${user.uid}/${DateTime.now().millisecondsSinceEpoch}.jpg');

      // Set metadata including content type
      final SettableMetadata metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {
          'uploadedBy': user.uid,
          'uploadedAt': DateTime.now().toIso8601String(),
        },
      );

      // Start upload task
      final UploadTask uploadTask = storageRef.putFile(_profileImage!, metadata);

      // Listen to progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        setState(() {
          _uploadProgress = snapshot.bytesTransferred / snapshot.totalBytes;
        });
      });

      // Wait for upload to complete
      final TaskSnapshot snapshot = await uploadTask;
      
      // Get download URL
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      setState(() {
        _isUploading = false;
      });

      return downloadUrl;
    } on FirebaseException catch (e) {
      setState(() {
        _isUploading = false;
      });
      debugPrint('Firebase Storage Error: ${e.code} - ${e.message}');
      throw Exception('Storage error: ${e.message}');
    } catch (e) {
      setState(() {
        _isUploading = false;
      });
      debugPrint('Upload Error: $e');
      throw Exception('Failed to upload image: $e');
    }
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
      if (!_isEditing) {
        _profileImage = null; // Clear selected image when canceling edit
      }
    });
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      try {
        setState(() {
          _isLoading = true;
        });

        User? user = _auth.currentUser;
        if (user == null) {
          throw Exception('User not authenticated');
        }

        // Verify authentication
        await user.reload();
        user = _auth.currentUser;

        if (user == null || user.uid.isEmpty) {
          throw Exception('Invalid user ID');
        }

        // Upload image first if changed
        String imageUrl = _profileImage != null 
            ? await _uploadProfileImage() 
            : _profileImageUrl ?? '';

        // Update profile data
        await _firestore.collection('experts').doc(user.uid).update({
          'name': _nameController.text,
          'specialization': _specializationController.text,
          'bio': _bioController.text,
          'hourlyRate': double.tryParse(_hourlyRateController.text) ?? 0,
          'experience': int.tryParse(_experienceController.text) ?? 0,
          'expertise': _selectedExpertise,
          'profileImageUrl': imageUrl,
          'updatedAt': FieldValue.serverTimestamp(),
        });

        setState(() {
          _profileImageUrl = imageUrl;
          _isEditing = false;
          _isLoading = false;
          _profileImage = null;
          _uploadProgress = 0.0;
        });

        _showSuccessSnackbar('Profile saved successfully');
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        _showErrorSnackbar('Error saving profile: $e');
      }
    }
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile Settings'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _toggleEdit,
            )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Picture Section
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundImage: _getProfileImage(),
                      child: _profileImageUrl == null && _profileImage == null
                          ? const Icon(Icons.person, size: 60, color: Colors.white)
                          : null,
                    ),
                    if (_isEditing)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.camera_alt, color: Colors.white),
                            onPressed: _pickImage,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              
              if (_isUploading) 
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: LinearProgressIndicator(
                    value: _uploadProgress,
                    backgroundColor: Colors.grey[200],
                    color: Colors.blue,
                  ),
                ),

              const SizedBox(height: 30),

              // Personal Information Section
              const Text(
                'Personal Information',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Divider(height: 20),

              _buildEditableField(
                label: 'Full Name',
                controller: _nameController,
                icon: Icons.person,
                enabled: _isEditing,
              ),

              _buildEditableField(
                label: 'Specialization',
                controller: _specializationController,
                icon: Icons.work,
                enabled: _isEditing,
              ),

              // Expertise Dropdown
              if (_isEditing) ...[
                const SizedBox(height: 16),
                const Text('Primary Expertise', style: TextStyle(color: Colors.grey)),
                DropdownButtonFormField<String>(
                  value: _selectedExpertise,
                  items: _expertiseOptions.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      _selectedExpertise = newValue!;
                    });
                  },
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.star, color: Colors.blue),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ] else ...[
                _buildReadOnlyField(
                  label: 'Expertise',
                  value: _selectedExpertise,
                  icon: Icons.star,
                ),
              ],

              const SizedBox(height: 30),

              // Professional Details Section
              const Text(
                'Professional Details',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Divider(height: 20),

              _buildEditableField(
                label: 'Hourly Rate (\$)',
                controller: _hourlyRateController,
                icon: Icons.attach_money,
                keyboardType: TextInputType.number,
                enabled: _isEditing,
              ),

              _buildEditableField(
                label: 'Years of Experience',
                controller: _experienceController,
                icon: Icons.timeline,
                keyboardType: TextInputType.number,
                enabled: _isEditing,
              ),

              const SizedBox(height: 30),

              // Bio Section
              const Text(
                'About Me',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Divider(height: 20),

              TextFormField(
                controller: _bioController,
                maxLines: 4,
                enabled: _isEditing,
                decoration: InputDecoration(
                  hintText: 'Tell clients about yourself...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your bio';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 30),

              // Save/Cancel Buttons
              if (_isEditing)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: _toggleEdit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                      ),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                      ),
                      child: const Text('Save'),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  ImageProvider? _getProfileImage() {
    if (_profileImage != null) {
      return FileImage(_profileImage!);
    } else if (_profileImageUrl != null && _profileImageUrl!.isNotEmpty) {
      return NetworkImage(_profileImageUrl!);
    }
    return null;
  }

  Widget _buildEditableField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool enabled = true,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.blue),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter $label';
          }
          if (keyboardType == TextInputType.number && double.tryParse(value) == null) {
            return 'Please enter a valid number';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildReadOnlyField({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: TextEditingController(text: value),
        enabled: false,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.blue),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _specializationController.dispose();
    _bioController.dispose();
    _hourlyRateController.dispose();
    _experienceController.dispose();
    super.dispose();
  }
}