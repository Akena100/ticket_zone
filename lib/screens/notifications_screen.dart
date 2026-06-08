import 'package:flutter/material.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.deepPurple,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildNotificationTile(
            icon: Icons.event_available,
            title: 'Event Reminder',
            subtitle: 'Your event starts in 2 hours',
            timestamp: '2 hours ago',
          ),
          _buildNotificationTile(
            icon: Icons.confirmation_number,
            title: 'Ticket Purchased',
            subtitle: 'You purchased tickets for Tech Conference 2024',
            timestamp: '1 day ago',
          ),
          _buildNotificationTile(
            icon: Icons.check_circle,
            title: 'Payment Successful',
            subtitle: 'Your payment has been processed',
            timestamp: '3 days ago',
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String timestamp,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.deepPurple.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.deepPurple),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(subtitle),
            const SizedBox(height: 4),
            Text(
              timestamp,
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }
}
