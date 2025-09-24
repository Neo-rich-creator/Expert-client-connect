import 'package:flutter/material.dart' show AlertDialog, Align, Alignment, BorderRadius, BoxDecoration, BuildContext, Card, Chip, Colors, Column, Container, CrossAxisAlignment, EdgeInsets, Expanded, FloatingActionButton, FontWeight, Icon, Icons, ListView, MainAxisAlignment, MainAxisSize, Navigator, Padding, RoundedRectangleBorder, Row, Scaffold, SingleChildScrollView, SizedBox, StatelessWidget, Text, TextButton, TextStyle, Theme, Widget, showDialog;
import 'package:intl/intl.dart';

class SessionHistoryPage extends StatelessWidget {
  const SessionHistoryPage({super.key});

  // Sample session data - in a real app, this would come from Firestore
  final List<Map<String, dynamic>> _sessions = const [
    {
      'clientName': 'Lucy Willy',
      'service': 'Network Security Audit',
      'date': '2025-11-15 14:00:00',
      'duration': '1.5 hours',
      'status': 'Completed',
      'rating': 4.5,
      'notes': 'Client needs follow-up on firewall configuration',
    },
    {
      'clientName': 'Tech Startup Inc.',
      'service': 'Cloud Infrastructure Setup',
      'date': '2025-10-10 10:30:00',
      'duration': '2 hours',
      'status': 'Completed',
      'rating': 5.0,
      'notes': 'Successfully migrated their on-premise servers to AWS',
    },
    {
      'clientName': 'Sarah Malingumu',
      'service': 'Data Recovery',
      'date': '2025-09-05 09:00:00',
      'duration': '3 hours',
      'status': 'Completed',
      'rating': 4.0,
      'notes': 'Recovered 95% of lost files from corrupted drive',
    },
    {
      'clientName': 'ABC Corporation',
      'service': 'Penetration Testing',
      'date': '2025-09-28 13:00:00',
      'duration': '4 hours',
      'status': 'Completed',
      'rating': 4.8,
      'notes': 'Identified 3 critical vulnerabilities in their system',
    },
  ];

  void _showSessionDetails(BuildContext context, Map<String, dynamic> session) {
    final dateTime = DateTime.parse(session['date']);
    final formattedDate = DateFormat('MMMM d, y').format(dateTime);
    final formattedTime = DateFormat('h:mm a').format(dateTime);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Session Details', style: Theme.of(context).textTheme.titleLarge),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Client:', session['clientName']),
              const SizedBox(height: 12),
              _buildDetailRow('Service:', session['service']),
              const SizedBox(height: 12),
              _buildDetailRow('Date:', formattedDate),
              const SizedBox(height: 12),
              _buildDetailRow('Time:', formattedTime),
              const SizedBox(height: 12),
              _buildDetailRow('Duration:', session['duration']),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Status:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      session['status'],
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Rating:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  Icon(Icons.star, size: 20, color: Colors.amber.shade600),
                  const SizedBox(width: 4),
                  Text(
                    '${session['rating']}',
                    style: TextStyle(
                      color: Colors.amber.shade600,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (session['notes'] != null && session['notes'].isNotEmpty) ...[
                const Text('Notes:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(session['notes']),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CLOSE'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(width: 8),
        Expanded(child: Text(value)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Past Sessions',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Chip(
                  backgroundColor: Colors.redAccent.withOpacity(0.2),
                  label: Text(
                    '${_sessions.length} sessions',
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _sessions.length,
              itemBuilder: (context, index) {
                final session = _sessions[index];
                final dateTime = DateTime.parse(session['date']);
                final formattedDate = DateFormat('MMM d, y').format(dateTime);
                final formattedTime = DateFormat('h:mm a').format(dateTime);

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              session['clientName'],
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                session['status'],
                                style: TextStyle(
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          session['service'],
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(Icons.calendar_today,
                                size: 16, color: Colors.grey.shade600),
                            const SizedBox(width: 4),
                            Text(
                              '$formattedDate at $formattedTime',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                            const SizedBox(width: 16),
                            Icon(Icons.timer,
                                size: 16, color: Colors.grey.shade600),
                            const SizedBox(width: 4),
                            Text(
                              session['duration'],
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(Icons.star,
                                size: 16, color: Colors.amber.shade600),
                            const SizedBox(width: 4),
                            Text(
                              '${session['rating']}',
                              style: TextStyle(
                                color: Colors.amber.shade600,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (session['notes'] != null && session['notes'].isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Notes:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                session['notes'],
                                style: TextStyle(color: Colors.grey.shade700),
                              ),
                            ],
                          ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              _showSessionDetails(context, session);
                            },
                            child: const Text(
                              'VIEW DETAILS',
                              style: TextStyle(color: Colors.redAccent),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Action for exporting session history
        },
        icon: const Icon(Icons.import_export),
        label: const Text('Export History'),
        backgroundColor: Colors.redAccent,
      ),
    );
  }
}