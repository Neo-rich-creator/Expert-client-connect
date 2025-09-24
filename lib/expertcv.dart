import 'package:flutter/material.dart';

class ExpertCVPage extends StatelessWidget {
  final Map<String, dynamic> expert;

  const ExpertCVPage({super.key, required this.expert});

  @override
  Widget build(BuildContext context) {
    final String profileImage = expert['profileImage'] ?? '';
    final bool isNetworkImage = profileImage.startsWith('http');

    return Scaffold(
      appBar: AppBar(
        title: Text(expert['name']),
        backgroundColor: Colors.redAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 60,
                backgroundImage: isNetworkImage
                    ? NetworkImage(profileImage)
                    : AssetImage(profileImage) as ImageProvider,
                backgroundColor: Colors.grey.shade200,
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Column(
                children: [
                  Text(
                    expert['name'],
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    expert['role'],
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Rating: ⭐ ${expert['rating'].toStringAsFixed(1)}',
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
            const Divider(height: 30, thickness: 1),
            const Text(
              'Education Level:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              expert['education'] ?? 'Not specified',
              style: const TextStyle(fontSize: 16),
            ),
            const Divider(height: 30, thickness: 1),
            const Text(
              'Skills:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: (expert['skills'] as List<dynamic>)
                  .map((skill) => Chip(
                label: Text(skill),
                backgroundColor: Colors.redAccent.shade100,
              ))
                  .toList(),
            ),
            const Divider(height: 30, thickness: 1),
            const Text(
              'Professional Experience:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...(expert['experience'] as List<dynamic>).map((exp) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.work, color: Colors.redAccent),
                title: Text(
                  exp['title'],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(exp['description']),
              ),
            )),
            const Divider(height: 30, thickness: 1),
            const Text(
              'CV Summary:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              expert['cv'],
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.justify,
            ),
            const SizedBox(height: 32),
            Center(
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => HireRequestFormPage(expert: expert),
                    ),
                  );
                },
                icon: const Icon(Icons.work_outline),
                label: const Text('Hire this Expert'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class HireRequestFormPage extends StatefulWidget {
  final Map<String, dynamic> expert;

  const HireRequestFormPage({super.key, required this.expert});

  @override
  State<HireRequestFormPage> createState() => _HireRequestFormPageState();
}

class _HireRequestFormPageState extends State<HireRequestFormPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController timelineController = TextEditingController();
  final TextEditingController budgetController = TextEditingController();
  final TextEditingController contactController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hire Request Form'),
        backgroundColor: Colors.redAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Project Title'),
                validator: (value) => value!.isEmpty ? 'Enter a project title' : null,
              ),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Description of Work'),
                maxLines: 4,
                validator: (value) => value!.isEmpty ? 'Enter project description' : null,
              ),
              TextFormField(
                controller: timelineController,
                decoration: const InputDecoration(labelText: 'Timeline'),
                validator: (value) => value!.isEmpty ? 'Enter a timeline' : null,
              ),
              TextFormField(
                controller: budgetController,
                decoration: const InputDecoration(labelText: 'Budget'),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? 'Enter a budget amount' : null,
              ),
              TextFormField(
                controller: contactController,
                decoration: const InputDecoration(labelText: 'Your Contact Info'),
                validator: (value) => value!.isEmpty ? 'Enter contact info' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    // Simulate sending a message to the expert and navigate to confirmation/payment
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Request sent to expert. Awaiting confirmation.')),
                    );
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                child: const Text('Submit Request'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
