import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ticket_zone/model/event.dart';
import 'package:ticket_zone/screens/event_details_screen.dart';

class CategoryEventsScreen extends StatefulWidget {
  final String category;
  const CategoryEventsScreen({super.key, required this.category});

  @override
  State<CategoryEventsScreen> createState() => _CategoryEventsScreenState();
}

class _CategoryEventsScreenState extends State<CategoryEventsScreen> {
  String _searchQuery = '';
  Stream<QuerySnapshot> _getEventsStream() {
    Query query = FirebaseFirestore.instance.collection('events');

    // First add the filter for published events
    query = query.where('isPublished', isEqualTo: true);

    // Then add the category filter if needed
    if (widget.category != 'All') {
      query = query.where('category', isEqualTo: widget.category);
    }

    // Order by startDateTime but show all events for now
    return query
        .orderBy('startDateTime', descending: true)
        .snapshots()
        .handleError((error) {
          debugPrint('Error fetching events: $error');
          return Stream.empty();
        });
  }

  List<Event> _filterEvents(List<Event> events, String query) {
    if (query.isEmpty) return events;
    final q = query.toLowerCase();
    return events.where((event) {
      return event.title.toLowerCase().contains(q) ||
          event.location.toLowerCase().contains(q) ||
          event.category.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.category == 'All' ? 'All Events' : '${widget.category} Events',
        ),
        backgroundColor: Colors.deepPurple,
      ),
      body: Container(
        color: Colors.grey[100],
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search events in this category...',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Colors.deepPurple,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 0,
                    horizontal: 16,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (query) {
                  setState(() {
                    _searchQuery = query.trim();
                  });
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _getEventsStream(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text(
                        'No events available.',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    );
                  }
                  final allEvents =
                      snapshot.data!.docs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        debugPrint(
                          'Event data: ${doc.id} - ${data['title']} - isPublished: ${data['isPublished']} - startDateTime: ${data['startDateTime']}',
                        );
                        return Event.fromJson({
                          ...data,
                          'id': doc.id,
                          'title': data['title'] ?? '',
                          'description': data['description'] ?? '',
                          'location': data['location'] ?? '',
                          'venue': data['venue'] ?? '',
                          'category': data['category'] ?? '',
                          'posterImageUrl': data['posterImageUrl'] ?? '',
                          'startDateTime':
                              data['startDateTime'] ?? Timestamp.now(),
                          'endDateTime': data['endDateTime'] ?? Timestamp.now(),
                          'isPublished': data['isPublished'] ?? false,
                        });
                      }).toList();

                  final filteredEvents = _filterEvents(allEvents, _searchQuery);

                  if (filteredEvents.isEmpty) {
                    return const Center(
                      child: Text(
                        'No events match your search.',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredEvents.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 20),
                    itemBuilder: (context, index) {
                      final event = filteredEvents[index];
                      return _buildEventCard(context, event);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventCard(BuildContext context, Event event) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EventDetailsScreen(event: event)),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.deepPurple.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
              child:
                  event.posterImageUrl.isNotEmpty
                      ? Image.network(
                        event.posterImageUrl,
                        width: double.infinity,
                        height: 180,
                        fit: BoxFit.cover,
                        // Add error handling and loading placeholder
                        errorBuilder: (context, error, stackTrace) {
                          return _buildPlaceholder();
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return _buildPlaceholder();
                        },
                      )
                      : _buildPlaceholder(),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildInfoRow(Icons.location_on, event.location),
                  const SizedBox(height: 10),
                  _buildInfoRow(
                    Icons.calendar_today,
                    _formatDate(event.startDateTime),
                  ),
                  const SizedBox(height: 10),
                  if (event.category.isNotEmpty)
                    _buildCategoryChip(event.category),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: double.infinity,
      height: 180,
      color: Colors.grey[300],
      child: const Icon(Icons.event, size: 60, color: Colors.grey),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.deepPurple),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 15, color: Colors.grey),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryChip(String category) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.deepPurple.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        category,
        style: const TextStyle(
          color: Colors.deepPurple,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
