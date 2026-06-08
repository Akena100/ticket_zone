import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:ticket_zone/model/event.dart';
import 'package:ticket_zone/model/ticket_type.dart';

class EventService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Create a new event
  Future<String> createEvent(Event event, List<TicketType> ticketTypes) async {
    try {
      // Create event document
      final eventRef = await _firestore.collection('events').add({
        'title': event.title,
        'description': event.description,
        'category': event.category,
        'organizerId': event.organizerId,
        'venue': event.venue,
        'location': event.location,
        'startDateTime': event.startDateTime,
        'endDateTime': event.endDateTime,
        'posterImageUrl': event.posterImageUrl,
        'isPublished': event.isPublished,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Create ticket types
      final batch = _firestore.batch();
      for (var ticketType in ticketTypes) {
        final ticketTypeRef =
            _firestore
                .collection('events')
                .doc(eventRef.id)
                .collection('ticketTypes')
                .doc();
        batch.set(ticketTypeRef, {
          'name': ticketType.name,
          'description': ticketType.description,
          'price': ticketType.price,
          'currency': ticketType.currency,
          'quantityAvailable': ticketType.quantityAvailable,
          'quantitySold': 0,
          'salesStartDate': ticketType.salesStartDate,
          'salesEndDate': ticketType.salesEndDate,
          'isRefundable': ticketType.isRefundable,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();

      return eventRef.id;
    } catch (e) {
      throw Exception('Failed to create event: $e');
    }
  }

  // Upload event poster image
  Future<String> uploadEventImage(String eventId, String imagePath) async {
    try {
      final ref = _storage.ref().child('events/$eventId/poster.jpg');
      final uploadTask = await ref.putFile(File(imagePath));
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload event image: $e');
    }
  }

  // Get event by ID
  Future<Event?> getEvent(String eventId) async {
    try {
      final doc = await _firestore.collection('events').doc(eventId).get();
      if (!doc.exists) return null;

      final data = doc.data()!;
      return Event(
        id: doc.id,
        title: data['title'],
        description: data['description'],
        category: data['category'],
        organizerId: data['organizerId'],
        venue: data['venue'],
        location: data['location'],
        startDateTime: (data['startDateTime'] as Timestamp).toDate(),
        endDateTime: (data['endDateTime'] as Timestamp).toDate(),
        posterImageUrl: data['posterImageUrl'],
        isPublished: data['isPublished'],
        createdAt: (data['createdAt'] as Timestamp).toDate(),
        updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      );
    } catch (e) {
      throw Exception('Failed to get event: $e');
    }
  }

  // Get ticket types for an event
  Future<List<TicketType>> getEventTicketTypes(String eventId) async {
    try {
      final snapshot =
          await _firestore
              .collection('events')
              .doc(eventId)
              .collection('ticketTypes')
              .get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return TicketType(
          id: doc.id,
          eventId: eventId,
          name: data['name'] ?? '',
          description: data['description'] ?? '',
          price:
              (data['price'] is int)
                  ? (data['price'] as int).toDouble()
                  : (data['price'] is double)
                  ? data['price']
                  : double.tryParse(data['price'].toString()) ?? 0.0,
          currency: data['currency'] ?? 'USD',
          quantityAvailable: data['quantityAvailable'] ?? 0,
          quantitySold: data['quantitySold'] ?? 0,
          salesStartDate:
              (data['salesStartDate'] is Timestamp)
                  ? (data['salesStartDate'] as Timestamp).toDate()
                  : DateTime.tryParse(
                        data['salesStartDate']?.toString() ?? '',
                      ) ??
                      DateTime.now(),
          salesEndDate:
              (data['salesEndDate'] is Timestamp)
                  ? (data['salesEndDate'] as Timestamp).toDate()
                  : DateTime.tryParse(data['salesEndDate']?.toString() ?? '') ??
                      DateTime.now().add(const Duration(days: 30)),
          isRefundable: data['isRefundable'] ?? false,
        );
      }).toList();
    } catch (e) {
      throw Exception('Failed to get ticket types: $e');
    }
  }

  // Update ticket quantity after purchase
  Future<void> updateTicketQuantity(
    String eventId,
    String ticketTypeId,
    int quantity,
  ) async {
    try {
      await _firestore
          .collection('events')
          .doc(eventId)
          .collection('ticketTypes')
          .doc(ticketTypeId)
          .update({'quantitySold': FieldValue.increment(quantity)});
    } catch (e) {
      throw Exception('Failed to update ticket quantity: $e');
    }
  }

  // Search events
  Future<List<Event>> searchEvents(String query) async {
    try {
      // TODO: Implement proper search with algolia or elastic search
      final snapshot =
          await _firestore.collection('events').orderBy('startDateTime').get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Event(
          id: doc.id,
          title: data['title'],
          description: data['description'],
          category: data['category'],
          organizerId: data['organizerId'],
          venue: data['venue'],
          location: data['location'],
          startDateTime: (data['startDateTime'] as Timestamp).toDate(),
          endDateTime: (data['endDateTime'] as Timestamp).toDate(),
          posterImageUrl: data['posterImageUrl'],
          isPublished: data['isPublished'],
          createdAt: (data['createdAt'] as Timestamp).toDate(),
          updatedAt: (data['updatedAt'] as Timestamp).toDate(),
        );
      }).toList();
    } catch (e) {
      throw Exception('Failed to search events: $e');
    }
  }
}
