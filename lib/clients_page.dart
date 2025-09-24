import 'package:flutter/material.dart';

class ClientsPage extends StatelessWidget {
  const ClientsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final connectedClients = [
      {'name': 'Acme Corp', 'status': 'Active'},
      {'name': 'Tech Solutions', 'status': 'Idle'},
      {'name': 'Global Bank', 'status': 'Disconnected'},
      {'name': 'Retail Corp', 'status': 'Active'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clients'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.people, size: 32, color: Colors.blueGrey),
                SizedBox(width: 8),
                Text(
                  'Clients Management',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: connectedClients.length,
                itemBuilder: (context, index) {
                  final client = connectedClients[index];
                  final status = client['status'] as String;
                  Color statusColor;
                  switch (status) {
                    case 'Active':
                      statusColor = Colors.green;
                      break;
                    case 'Idle':
                      statusColor = Colors.orange;
                      break;
                    case 'Disconnected':
                      statusColor = Colors.red;
                      break;
                    default:
                      statusColor = Colors.grey;
                  }

                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: statusColor.withOpacity(0.2),
                        child: Icon(Icons.business, color: statusColor),
                      ),
                      title: Text(client['name'] as String),
                      subtitle: Text('Status: $status'),
                      trailing: Icon(Icons.more_vert),
                      onTap: () {
                        // Handle tap on client item
                      },
                    ),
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
