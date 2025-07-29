import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ticket_zone/services/auth_service.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:ticket_zone/model/event.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Event _convertToEvent(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Event.fromJson({
      ...data,
      'id': doc.id,
      'title': data['title'] ?? '',
      'description': data['description'] ?? '',
      'category': data['category'] ?? '',
      'organizerId': data['organizerId'] ?? '',
      'venue': data['venue'] ?? '',
      'location': data['location'] ?? '',
      'startDateTime': data['startDateTime'] ?? Timestamp.now(),
      'endDateTime': data['endDateTime'] ?? Timestamp.now(),
      'posterImageUrl': data['posterImageUrl'] ?? '',
      'isPublished': data['isPublished'] ?? false,
      'createdAt': data['createdAt'] ?? Timestamp.now(),
      'updatedAt': data['updatedAt'] ?? Timestamp.now(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text('Not signed in')));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Colors.deepPurple,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream:
            FirebaseFirestore.instance
                .collection('events')
                .where('organizerId', isEqualTo: user.uid)
                .snapshots(),
        builder: (context, eventsSnapshot) {
          if (eventsSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final eventDocs = eventsSnapshot.data?.docs ?? [];
          final events = eventDocs.map(_convertToEvent).toList();

          return FutureBuilder<Map<String, num>>(
            future: _calculateMetrics(events),
            builder: (context, metricsSnapshot) {
              if (metricsSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final metrics =
                  metricsSnapshot.data ??
                  {'revenue': 0.0, 'tickets': 0, 'upcoming': 0};
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildMetricsGrid(
                    totalRevenue: metrics['revenue']?.toDouble() ?? 0.0,
                    totalTickets: metrics['tickets']?.toInt() ?? 0,
                    upcomingEvents: metrics['upcoming']?.toInt() ?? 0,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Recent Events',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildRecentEventsList(events),
                  const SizedBox(height: 24),
                  const Text(
                    'Quick Actions',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildQuickActions(context),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Future<Map<String, num>> _calculateMetrics(List<Event> events) async {
    double totalRevenue = 0;
    int totalTickets = 0;
    int upcomingEvents = 0;

    for (final event in events) {
      if (event.startDateTime.isAfter(DateTime.now())) {
        upcomingEvents++;
      }

      // Get ticket types for this event
      final ticketTypesSnapshot =
          await FirebaseFirestore.instance
              .collection('events')
              .doc(event.id)
              .collection('ticketTypes')
              .get();

      for (final doc in ticketTypesSnapshot.docs) {
        final data = doc.data();
        final quantitySold = data['quantitySold'] as int? ?? 0;
        final price =
            (data['price'] is int)
                ? (data['price'] as int).toDouble()
                : (data['price'] is double)
                ? data['price'] as double
                : double.tryParse(data['price'].toString()) ?? 0.0;

        totalTickets += quantitySold;
        totalRevenue += price * quantitySold;
      }
    }

    return {
      'revenue': totalRevenue,
      'tickets': totalTickets,
      'upcoming': upcomingEvents,
    };
  }

  Widget _buildMetricsGrid({
    required double totalRevenue,
    required int totalTickets,
    required int upcomingEvents,
  }) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      children: [
        _buildMetricCard(
          icon: Icons.attach_money,
          title: 'Revenue',
          value: NumberFormat.currency(symbol: '\$').format(totalRevenue),
          color: Colors.green,
        ),
        _buildMetricCard(
          icon: Icons.confirmation_number,
          title: 'Tickets Sold',
          value: totalTickets.toString(),
          color: Colors.blue,
        ),
        _buildMetricCard(
          icon: Icons.event,
          title: 'Upcoming',
          value: upcomingEvents.toString(),
          color: Colors.orange,
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentEventsList(List<Event> events) {
    final sortedEvents = List.from(events);
    sortedEvents.sort((a, b) => b.startDateTime.compareTo(a.startDateTime));

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sortedEvents.take(5).length,
      itemBuilder: (context, index) {
        final event = sortedEvents[index];
        final dateString = DateFormat.yMMMd().format(event.startDateTime);

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            title: Text(event.title),
            subtitle: Text(dateString),
            trailing: const Text(
              'TBA',
            ), // TODO: Add ticket counts to Event model if needed
            onTap: () {
              Navigator.pushNamed(
                context,
                '/event-details',
                arguments: {'event': event},
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        ElevatedButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Create Event'),
          onPressed: () {
            Navigator.pushNamed(context, '/create-event');
          },
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),
      ],
    );
  }
}
