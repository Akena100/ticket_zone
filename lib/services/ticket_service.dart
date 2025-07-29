import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ticket_zone/model/ticket.dart';
import 'package:ticket_zone/model/ticket_type.dart';
import 'package:ticket_zone/services/qr_code_service.dart';

class TicketService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final QRCodeService _qrService = QRCodeService();

  // Create tickets after successful payment
  Future<List<Ticket>> createTickets({
    required String userId,
    required String eventId,
    required String ticketTypeId,
    required String orderId,
    required int quantity,
  }) async {
    try {
      final tickets = <Ticket>[];
      final batch = _firestore.batch();

      for (var i = 0; i < quantity; i++) {
        final ticketRef = _firestore.collection('tickets').doc();
        final ticketId = ticketRef.id;
        final issuedAt = DateTime.now();

        // Generate QR code data and upload image using issuedAt
        final qrData = _qrService.generateQRData(
          ticketId,
          eventId,
          userId,
          issuedAt,
        );
        final qrCodeUrl = await _qrService.uploadQRCode(ticketId, qrData);

        // Create ticket object with QR code URL
        final ticket = Ticket(
          id: ticketId,
          userId: userId,
          orderId: orderId,
          eventId: eventId,
          ticketTypeId: ticketTypeId,
          isUsed: false,
          usedAt: null,
          issuedAt: issuedAt,
          qrCodeImageUrl: qrCodeUrl,
        );

        // Add to batch
        batch.set(ticketRef, {
          'userId': userId,
          'orderId': orderId,
          'eventId': eventId,
          'ticketTypeId': ticketTypeId,
          'isUsed': false,
          'usedAt': null,
          'issuedAt': Timestamp.fromDate(issuedAt),
          'qrData': qrData,
          'qrCodeImageUrl': qrCodeUrl,
          'createdAt': FieldValue.serverTimestamp(),
        });

        tickets.add(ticket);
      }

      await batch.commit();
      return tickets;
    } catch (e) {
      throw Exception('Failed to create tickets: $e');
    }
  }

  // Get user's tickets
  Future<List<Ticket>> getUserTickets(String userId) async {
    try {
      final snapshot =
          await _firestore
              .collection('tickets')
              .where('userId', isEqualTo: userId)
              .orderBy('issuedAt', descending: true)
              .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Ticket(
          id: doc.id,
          userId: data['userId'],
          orderId: data['orderId'],
          eventId: data['eventId'],
          ticketTypeId: data['ticketTypeId'],
          isUsed: data['isUsed'] ?? false,
          usedAt:
              data['usedAt'] != null
                  ? (data['usedAt'] as Timestamp).toDate()
                  : null,
          issuedAt: (data['issuedAt'] as Timestamp).toDate(),
          qrCodeImageUrl: data['qrCodeImageUrl'],
        );
      }).toList();
    } catch (e) {
      throw Exception('Failed to get user tickets: $e');
    }
  }

  // Validate and use a ticket
  Future<bool> validateAndUseTicket(String qrData) async {
    try {
      // First validate QR code data
      if (!_qrService.validateQRCode(qrData)) {
        return false;
      }

      // Extract ticket details
      final details = _qrService.extractTicketDetails(qrData);
      if (details == null) return false;

      final ticketId = details['ticketId'];
      bool isValid = false;

      await _firestore.runTransaction((transaction) async {
        final ticketDoc = await transaction.get(
          _firestore.collection('tickets').doc(ticketId),
        );

        if (!ticketDoc.exists) {
          return false;
        }

        final ticketData = ticketDoc.data()!;
        if (ticketData['isUsed']) {
          return false;
        }

        // Update ticket as used
        transaction.update(ticketDoc.reference, {
          'isUsed': true,
          'usedAt': FieldValue.serverTimestamp(),
        });

        isValid = true;
      });

      return isValid;
    } catch (e) {
      throw Exception('Failed to validate ticket: $e');
    }
  }

  // Get ticket details
  Future<Map<String, dynamic>> getTicketDetails(String ticketId) async {
    try {
      final ticketDoc =
          await _firestore.collection('tickets').doc(ticketId).get();

      if (!ticketDoc.exists) {
        throw Exception('Ticket not found');
      }

      final ticketData = ticketDoc.data()!;

      // Get event details
      final eventDoc =
          await _firestore
              .collection('events')
              .doc(ticketData['eventId'])
              .get();

      if (!eventDoc.exists) {
        throw Exception('Event not found');
      }

      // Get ticket type details
      final ticketTypeDoc =
          await _firestore
              .collection('events')
              .doc(ticketData['eventId'])
              .collection('ticketTypes')
              .doc(ticketData['ticketTypeId'])
              .get();

      if (!ticketTypeDoc.exists) {
        throw Exception('Ticket type not found');
      }

      return {
        'ticket': ticketData,
        'event': eventDoc.data(),
        'ticketType': ticketTypeDoc.data(),
      };
    } catch (e) {
      throw Exception('Failed to get ticket details: $e');
    }
  }
}
