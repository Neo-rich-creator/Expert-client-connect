import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Corrected import
import 'cloudinary_services.dart'; // Corrected file name (singular)

class UploadScreen extends StatefulWidget {
  const UploadScreen({Key? key}) : super(key: key); // Added const constructor

  @override
  _UploadScreenState createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final CloudinaryService _cloudinary = CloudinaryService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String? _imageUrl;
  bool _isLoading = false; // Added loading state

  @override
  void initState() {
    super.initState();
    _initializeFirebase();
  }

  Future<void> _initializeFirebase() async {
    await Firebase.initializeApp();
  }

  Future<void> _uploadImage() async {
    setState(() => _isLoading = true);
    
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      try {
        final url = await _cloudinary.uploadImage(pickedFile.path, 
          folder: 'user_uploads');
        
        setState(() {
          _imageUrl = url;
        });

        await _saveToFirestore(url);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e')));
      } finally {
        setState(() => _isLoading = false);
      }
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveToFirestore(String imageUrl) async {
    final user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection('posts').add({
        'imageUrl': imageUrl,
        'uploadedAt': FieldValue.serverTimestamp(),
        'userId': user.uid,
      });
    } else {
      throw Exception('User not authenticated');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Image')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: _isLoading ? null : _uploadImage,
              child: _isLoading 
                  ? const CircularProgressIndicator()
                  : const Text('Upload Image'),
            ),
            if (_imageUrl != null) ...[
              const SizedBox(height: 20),
              Image.network(_imageUrl!, height: 200),
              const SizedBox(height: 10),
              const Text('Upload successful!', 
                  style: TextStyle(color: Colors.green)),
            ],
          ],
        ),
      ),
    );
  }
}