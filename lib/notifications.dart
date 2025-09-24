import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final CollectionReference _notificationsCollection =
      FirebaseFirestore.instance.collection('notifications');
  final String? _currentUserId = 'user123'; // Replace with your auth system

  bool _indexErrorOccurred = false;
  bool _isLoading = true;
  bool _hasInitialLoadCompleted = false;

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    await _setupFirebaseMessaging();
    await _requestNotificationPermission();
    await _registerDeviceToken();
    await _loadNotifications();
  }

  Future<void> _registerDeviceToken() async {
    try {
      String? token = await _firebaseMessaging.getToken();
      if (token != null && _currentUserId != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(_currentUserId)
            .update({'fcmToken': token});
      }
    } catch (e) {
      debugPrint('Error registering device token: $e');
    }
  }

  Future<void> _requestNotificationPermission() async {
    try {
      await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );
    } catch (e) {
      debugPrint('Error requesting notification permission: $e');
    }
  }

  Future<void> _setupFirebaseMessaging() async {
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _handleIncomingMessage(message);
    });

    // Handle notification taps when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleIncomingMessage(message, wasOpened: true);
    });

    // Handle initial notification when app is opened from terminated state
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _handleIncomingMessage(initialMessage, wasOpened: true);
    }
  }

  void _handleIncomingMessage(RemoteMessage message, {bool wasOpened = false}) {
    // Add to notifications collection
    if (message.notification != null || message.data.isNotEmpty) {
      final notificationData = {
        'title': message.notification?.title ?? 'New notification',
        'body': message.notification?.body ?? 'You have a new message',
        'timestamp': FieldValue.serverTimestamp(),
        'isRead': wasOpened,
        'type': message.data['type'] ?? 'general',
        'senderId': message.data['senderId'],
        'userId': _currentUserId,
        ...message.data,
      };

      _notificationsCollection.add(notificationData);
    }

    if (wasOpened && message.notification != null) {
      _handleNotificationTap(message.notification!);
    } else if (message.notification != null) {
      _showNotificationInApp(message.notification!);
    }
  }

  void _showNotificationInApp(RemoteNotification notification) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(notification.title ?? 'New notification'),
        action: SnackBarAction(
          label: 'View',
          onPressed: () => _handleNotificationTap(notification),
        ),
      ),
    );
  }

  void _handleNotificationTap(RemoteNotification notification) {
    // Navigate to appropriate screen based on notification
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NotificationDetailPage(
          title: notification.title ?? 'Notification',
          body: notification.body ?? '',
        ),
      ),
    );
  }

  Future<void> _loadNotifications() async {
    try {
      setState(() => _isLoading = true);
      
      // Test the query to check for index requirements
      await _notificationsCollection
          .where('userId', isEqualTo: _currentUserId)
          .orderBy('timestamp', descending: true)
          .limit(1)
          .get();
      
      setState(() {
        _indexErrorOccurred = false;
        _hasInitialLoadCompleted = true;
      });
    } catch (e) {
      if (e.toString().contains('index')) {
        setState(() => _indexErrorOccurred = true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading notifications: ${e.toString()}')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _markAllAsRead() async {
    try {
      final query = await _notificationsCollection
          .where('userId', isEqualTo: _currentUserId)
          .where('isRead', isEqualTo: false)
          .get();

      final batch = FirebaseFirestore.instance.batch();
      for (final doc in query.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error marking as read: ${e.toString()}')),
      );
    }
  }

  Future<void> _openFirebaseConsole() async {
    const url = 'https://console.firebase.google.com/';
    try {
      if (await canLaunch(url)) {
        await launch(url);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Firebase console')),
      );
    }
  }

  String _formatTimestamp(Timestamp timestamp) {
    final dateTime = timestamp.toDate();
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 7) {
      return DateFormat('MMM d, y').format(dateTime);
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  Widget _buildNotificationIcon(String? type) {
    switch (type) {
      case 'message':
        return const Icon(Icons.message, color: Colors.blue);
      case 'alert':
        return const Icon(Icons.warning, color: Colors.orange);
      case 'system':
        return const Icon(Icons.notifications, color: Colors.green);
      default:
        return const Icon(Icons.notifications_active, color: Colors.redAccent);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.redAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNotifications,
          ),
          IconButton(
            icon: const Icon(Icons.mark_email_read),
            onPressed: _markAllAsRead,
          ),
        ],
      ),
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_indexErrorOccurred) {
      return _buildIndexErrorWidget();
    }

    if (_isLoading && !_hasInitialLoadCompleted) {
      return const Center(child: CircularProgressIndicator());
    }

    return StreamBuilder<QuerySnapshot>(
      stream: _notificationsCollection
          .where('userId', isEqualTo: _currentUserId)
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          if (snapshot.error.toString().contains('index')) {
            return _buildIndexErrorWidget();
          }
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (snapshot.connectionState == ConnectionState.waiting && !_hasInitialLoadCompleted) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final doc = snapshot.data!.docs[index];
            final data = doc.data() as Map<String, dynamic>;
            return _buildNotificationItem(doc, data);
          },
        );
      },
    );
  }

  Widget _buildNotificationItem(DocumentSnapshot doc, Map<String, dynamic> data) {
    final isRead = data['isRead'] ?? false;
    final notificationType = data['type'];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: isRead ? Colors.white : Colors.redAccent.withOpacity(0.1),
      child: ListTile(
        leading: _buildNotificationIcon(notificationType),
        title: Text(
          data['title'] ?? 'New notification',
          style: TextStyle(
            fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        subtitle: Text(data['body'] ?? 'You have a new notification'),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _formatTimestamp(data['timestamp']),
              style: const TextStyle(color: Colors.grey),
            ),
            if (!isRead)
              const Icon(Icons.brightness_1, 
                size: 12, 
                color: Colors.redAccent),
          ],
        ),
        onTap: () {
          doc.reference.update({'isRead': true});
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => NotificationDetailPage(
                title: data['title'] ?? 'Notification',
                body: data['body'] ?? '',
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildIndexErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.orange),
            const SizedBox(height: 20),
            const Text(
              'Index Configuration Required',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'This query requires a Firestore index to be created.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 5),
            const Text(
              'Please click the button below to go to Firebase Console',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _openFirebaseConsole,
              child: const Text('Open Firebase Console'),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: _loadNotifications,
              child: const Text('I created the index - Refresh'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.notifications_off, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            'No notifications yet',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Text(
            'Messages from your connections will appear here',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}

class NotificationDetailPage extends StatelessWidget {
  final String title;
  final String body;

  const NotificationDetailPage({
    super.key,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            Text(
              body,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}