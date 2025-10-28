/*import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jobs Management',
      theme: ThemeData(
        primarySwatch: Colors.red,
      ),
      home: const JobsPage(firestore: null,, expertName: '',, auth: null,, expertSpecialization: '',),
    );
  }
}

class JobsPage extends StatefulWidget {
  const JobsPage({super.key, required FirebaseFirestore firestore, String? cvUrl, required String expertName, required FirebaseAuth auth, required String expertSpecialization, String? profileImageUrl});

  @override
  State<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends State<JobsPage> {
  List<Map<String, dynamic>> jobs = [
    {
      'title': 'Website Development',
      'status': 'In Progress',
      'description': 'Need a web developer to build a portfolio site',
      'applications': [
        'Expert 1 - Proposal: "I can do this job in 3 days"',
        'Expert 2 - Proposal: "Let\'s discuss further"',
      ],
    },
    {
      'title': 'Network Setup',
      'status': 'Completed',
      'description': 'Setup secure office network with firewall',
      'applications': [],
    },
    {
      'title': 'Mobile App',
      'status': 'Pending',
      'description': 'Develop a mobile app for school management',
      'applications': [],
    },
  ];

  void _addJob() {
    showDialog(
      context: context,
      builder: (context) {
        String title = '';
        String description = '';
        return AlertDialog(
          title: const Text('Post New Job'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: const InputDecoration(labelText: 'Job Title'),
                  onChanged: (value) => title = value,
                ),
                TextField(
                  decoration: const InputDecoration(labelText: 'Description'),
                  onChanged: (value) => description = value,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: const Text('Post'),
              onPressed: () {
                if (title.isNotEmpty) {
                  setState(() {
                    jobs.add({
                      'title': title,
                      'status': 'Pending',
                      'description': description,
                      'applications': [],
                    });
                  });
                  Navigator.pop(context);
                }
              },
            )
          ],
        );
      },
    );
  }

  void _editJob(int index) {
    String title = jobs[index]['title'];
    String description = jobs[index]['description'];
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Job'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: TextEditingController(text: title),
                  decoration: const InputDecoration(labelText: 'Job Title'),
                  onChanged: (value) => title = value,
                ),
                TextField(
                  controller: TextEditingController(text: description),
                  decoration: const InputDecoration(labelText: 'Description'),
                  onChanged: (value) => description = value,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: const Text('Save'),
              onPressed: () {
                setState(() {
                  jobs[index]['title'] = title;
                  jobs[index]['description'] = description;
                });
                Navigator.pop(context);
              },
            )
          ],
        );
      },
    );
  }

  void _deleteJob(int index) {
    setState(() => jobs.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Jobs'),
        backgroundColor: Colors.redAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addJob,
          )
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: jobs.length,
        itemBuilder: (context, index) {
          final job = jobs[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.work, color: Colors.redAccent),
              title: Text(job['title']),
              subtitle: Text(job['description']),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Chip(
                    label: Text(job['status']),
                    backgroundColor: Colors.redAccent.withOpacity(0.2),
                    labelStyle: const TextStyle(color: Colors.redAccent),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') _editJob(index);
                      if (value == 'delete') _deleteJob(index);
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                      const PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  )
                ],
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => JobDetailsPage(job: job),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class JobDetailsPage extends StatelessWidget {
  final Map<String, dynamic> job;
  const JobDetailsPage({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(job['title']),
        backgroundColor: Colors.redAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Description',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(job['description'] ?? ''),
            const SizedBox(height: 20),
            Text(
              'Status',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Chip(
              label: Text(job['status']),
              backgroundColor: Colors.redAccent.withOpacity(0.2),
              labelStyle: const TextStyle(color: Colors.redAccent),
            ),
            const SizedBox(height: 20),
            if (job['applications'] != null && job['applications'].isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Applications',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  ...job['applications'].map<Widget>((app) => Text(app)).toList(),
                  const SizedBox(height: 20),
                  Text(
                    'Actions',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ElevatedButton(
                        onPressed: () {},
                        child: const Text('Hire Expert 1'),
                      ),
                      ElevatedButton(
                        onPressed: () {},
                        child: const Text('Reject Expert 2'),
                      ),
                    ],
                  ),
                ],
              ),
            const SizedBox(height: 40), // Extra padding at bottom
          ],
        ),
      ),
    );
  }
}*/


import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jobs Management',
      theme: ThemeData(
        primarySwatch: Colors.red,
      ),
      home: JobsPage(
        firestore: FirebaseFirestore.instance,
        auth: FirebaseAuth.instance,
        expertName: 'Expert User',
        expertSpecialization: 'Cybersecurity',
      ),
    );
  }
}

class JobsPage extends StatefulWidget {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;
  final String expertName;
  final String expertSpecialization;
  final String? cvUrl;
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
  List<Map<String, dynamic>> jobs = [
    {
      'title': 'Website Development',
      'status': 'In Progress',
      'description': 'Need a web developer to build a portfolio site',
      'applications': [
        'Expert 1 - Proposal: "I can do this job in 3 days"',
        'Expert 2 - Proposal: "Let\'s discuss further"',
      ],
    },
    {
      'title': 'Network Setup',
      'status': 'Completed',
      'description': 'Setup secure office network with firewall',
      'applications': [],
    },
    {
      'title': 'Mobile App',
      'status': 'Pending',
      'description': 'Develop a mobile app for school management',
      'applications': [],
    },
  ];

  void _addJob() {
    showDialog(
      context: context,
      builder: (context) {
        String title = '';
        String description = '';
        return AlertDialog(
          title: const Text('Post New Job'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: const InputDecoration(labelText: 'Job Title'),
                  onChanged: (value) => title = value,
                ),
                TextField(
                  decoration: const InputDecoration(labelText: 'Description'),
                  onChanged: (value) => description = value,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: const Text('Post'),
              onPressed: () {
                if (title.isNotEmpty) {
                  setState(() {
                    jobs.add({
                      'title': title,
                      'status': 'Pending',
                      'description': description,
                      'applications': [],
                    });
                  });
                  Navigator.pop(context);
                }
              },
            )
          ],
        );
      },
    );
  }

  void _editJob(int index) {
    String title = jobs[index]['title'];
    String description = jobs[index]['description'];
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Job'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: TextEditingController(text: title),
                  decoration: const InputDecoration(labelText: 'Job Title'),
                  onChanged: (value) => title = value,
                ),
                TextField(
                  controller: TextEditingController(text: description),
                  decoration: const InputDecoration(labelText: 'Description'),
                  onChanged: (value) => description = value,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: const Text('Save'),
              onPressed: () {
                setState(() {
                  jobs[index]['title'] = title;
                  jobs[index]['description'] = description;
                });
                Navigator.pop(context);
              },
            )
          ],
        );
      },
    );
  }

  void _deleteJob(int index) {
    setState(() => jobs.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Jobs'),
        backgroundColor: Colors.redAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addJob,
          )
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: jobs.length,
        itemBuilder: (context, index) {
          final job = jobs[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.work, color: Colors.redAccent),
              title: Text(job['title']),
              subtitle: Text(job['description']),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Chip(
                    label: Text(job['status']),
                    backgroundColor: Colors.redAccent.withOpacity(0.2),
                    labelStyle: const TextStyle(color: Colors.redAccent),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') _editJob(index);
                      if (value == 'delete') _deleteJob(index);
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                      const PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  )
                ],
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => JobDetailsPage(job: job),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class JobDetailsPage extends StatelessWidget {
  final Map<String, dynamic> job;
  const JobDetailsPage({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(job['title']),
        backgroundColor: Colors.redAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Description',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(job['description'] ?? ''),
            const SizedBox(height: 20),
            Text(
              'Status',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Chip(
              label: Text(job['status']),
              backgroundColor: Colors.redAccent.withOpacity(0.2),
              labelStyle: const TextStyle(color: Colors.redAccent),
            ),
            const SizedBox(height: 20),
            if (job['applications'] != null && (job['applications'] as List).isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Applications',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  ...(job['applications'] as List).map<Widget>((app) => 
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Text(app.toString()),
                    )).toList(),
                  const SizedBox(height: 20),
                  Text(
                    'Actions',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                        ),
                        child: const Text('Hire Expert 1'),
                      ),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                        ),
                        child: const Text('Reject Expert 2'),
                      ),
                    ],
                  ),
                ],
              ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
