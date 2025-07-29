import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ticket_zone/model/event.dart';
import 'package:ticket_zone/screens/event_details_screen.dart';
import 'package:ticket_zone/screens/category_events_screen.dart';
import 'package:ticket_zone/widgets/app_drawer.dart';
import 'package:search_page/search_page.dart';
import 'package:ticket_zone/widgets/home_header.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  List<Event> _searchResults = [];
  bool _showDropdown = false;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _fetchEvents();
    _searchController.addListener(() {
      _onSearchChanged(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchEvents() async {
    final snapshot =
        await FirebaseFirestore.instance
            .collection('events')
            .orderBy('startDateTime')
            .limit(50)
            .get();
    _searchResults =
        snapshot.docs
            .map((doc) => Event.fromJson(doc.data() as Map<String, dynamic>))
            .toList();
  }

  void _onSearchChanged(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _showDropdown = false;
      });
      return;
    }
    setState(() {
      _isSearching = true;
    });
    final snapshot =
        await FirebaseFirestore.instance.collection('events').get();
    final allEvents =
        snapshot.docs.map((doc) => Event.fromJson(doc.data())).toList();
    final results =
        allEvents.where((event) {
          final q = query.toLowerCase();
          return event.title.toLowerCase().contains(q) ||
              event.location.toLowerCase().contains(q) ||
              (event.category.toLowerCase().contains(q));
        }).toList();
    setState(() {
      _searchResults = results;
      _showDropdown = results.isNotEmpty;
      _isSearching = false;
    });
  }

  void _onDropdownItemTap(Event event) {
    setState(() {
      _showDropdown = false;
      _searchController.clear();
    });
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EventDetailsScreen(event: event)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text(
          'Ticket Zone',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        backgroundColor: Colors.deepPurple,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {
              Navigator.pushNamed(context, '/notifications');
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {
              Navigator.pushNamed(context, '/profile');
            },
          ),
        ],
      ),
      body: Container(
        color: Colors.grey[100],
        child: ListView(
          children: [
            TicketZoneHeader(),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search Field using search_page package
                  GestureDetector(
                    onTap: () async {
                      final snapshot =
                          await FirebaseFirestore.instance
                              .collection('events')
                              .orderBy('startDateTime')
                              .limit(50)
                              .get();
                      final events =
                          snapshot.docs
                              .map(
                                (doc) => Event.fromJson(
                                  doc.data() as Map<String, dynamic>,
                                ),
                              )
                              .toList();
                      showSearch(
                        context: context,
                        delegate: SearchPage<Event>(
                          items: events,
                          searchLabel: 'Search events, venues, or artists',
                          suggestion: const Center(
                            child: Text(
                              'Search for events by name, location, or category',
                            ),
                          ),
                          failure: const Center(
                            child: Text(
                              'No events found :(',
                              style: TextStyle(fontSize: 18),
                            ),
                          ),
                          filter:
                              (event) => [
                                event.title,
                                event.location,
                                event.category,
                              ],
                          builder:
                              (event) => Card(
                                margin: const EdgeInsets.symmetric(
                                  vertical: 8,
                                  horizontal: 2,
                                ),
                                elevation: 3,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 16,
                                  ),
                                  leading:
                                      event.posterImageUrl.isNotEmpty
                                          ? ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            child: Image.network(
                                              event.posterImageUrl,
                                              width: 80,
                                              height: 80,
                                              fit: BoxFit.cover,
                                            ),
                                          )
                                          : Container(
                                            width: 80,
                                            height: 80,
                                            decoration: BoxDecoration(
                                              color: Colors.deepPurple
                                                  .withOpacity(0.08),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: const Icon(
                                              Icons.event,
                                              color: Colors.deepPurple,
                                              size: 40,
                                            ),
                                          ),
                                  title: Text(
                                    event.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.location_on,
                                            size: 16,
                                            color: Colors.deepPurple,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              event.location,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                color: Colors.black87,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.calendar_today,
                                            size: 16,
                                            color: Colors.deepPurple,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            event.startDateTime
                                                .toLocal()
                                                .toString()
                                                .split(' ')[0],
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: Colors.black87,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        event.category,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.deepPurple,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        event.description.length > 60
                                            ? event.description.substring(
                                                  0,
                                                  60,
                                                ) +
                                                '...'
                                            : event.description,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ],
                                  ),
                                  trailing: const Icon(
                                    Icons.arrow_forward_ios,
                                    size: 20,
                                    color: Colors.deepPurple,
                                  ),
                                  onTap: () {
                                    Navigator.pop(context);
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (_) => EventDetailsScreen(
                                              event: event,
                                            ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                        ),
                      );
                    },
                    child: AbsorbPointer(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search events, venues, or artists',
                          prefixIcon: Icon(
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
                        enabled: false,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Upcoming Events',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: () {
                          (context as Element).markNeedsBuild();
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Event Types Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildEventTypeChip(
                      context,
                      'All',
                      Icons.star,
                      Colors.deepPurple,
                    ),
                    _buildEventTypeChip(
                      context,
                      'Music',
                      Icons.music_note,
                      Colors.pink,
                    ),
                    _buildEventTypeChip(
                      context,
                      'Sports',
                      Icons.sports_soccer,
                      Colors.green,
                    ),
                    _buildEventTypeChip(
                      context,
                      'Theatre',
                      Icons.theater_comedy,
                      Colors.orange,
                    ),
                    _buildEventTypeChip(
                      context,
                      'Festival',
                      Icons.festival,
                      Colors.blue,
                    ),
                    _buildEventTypeChip(
                      context,
                      'Conference',
                      Icons.business,
                      Colors.teal,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 320,
              child: StreamBuilder<QuerySnapshot>(
                stream:
                    FirebaseFirestore.instance
                        .collection('events')
                        .orderBy('startDateTime')
                        .limit(5)
                        .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('No events found.'));
                  }
                  final events =
                      snapshot.data!.docs
                          .map(
                            (doc) => Event.fromJson(
                              doc.data() as Map<String, dynamic>,
                            ),
                          )
                          .toList();
                  return ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: events.length,
                    separatorBuilder: (context, i) => const SizedBox(width: 20),
                    itemBuilder: (context, i) {
                      final event = events[i];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EventDetailsScreen(event: event),
                            ),
                          );
                        },
                        child: Container(
                          width: 260,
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
                                          width: 260,
                                          height: 160,
                                          fit: BoxFit.cover,
                                        )
                                        : Container(
                                          width: 260,
                                          height: 160,
                                          color: Colors.grey[300],
                                          child: const Icon(
                                            Icons.event,
                                            size: 60,
                                          ),
                                        ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      event.title,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.location_on,
                                          size: 16,
                                          color: Colors.deepPurple,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            event.location,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: Colors.grey,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.calendar_today,
                                          size: 16,
                                          color: Colors.deepPurple,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          event.startDateTime
                                              .toLocal()
                                              .toString()
                                              .split(' ')[0],
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
            // Add more pictorial sections here if needed
          ],
        ),
      ),
    );
  }

  Widget _buildEventTypeChip(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(right: 12.0),
      child: ActionChip(
        avatar: Icon(icon, color: Colors.white, size: 20),
        label: Text(label, style: const TextStyle(color: Colors.white)),
        backgroundColor: color,
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CategoryEventsScreen(category: label),
            ),
          );
        },
        elevation: 2,
      ),
    );
  }
}
