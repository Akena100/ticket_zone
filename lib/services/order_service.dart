import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ticket_zone/model/orders.dart';
import 'package:ticket_zone/services/ticket_service.dart';
import 'package:ticket_zone/services/event_service.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TicketService _ticketService = TicketService();
  final EventService _eventService = EventService();

  // Create a new order
  Future<String> createOrder({
    required String userId,
    required String eventId,
    required String ticketTypeId,
    required int quantity,
    required double totalAmount,
    required String currency,
  }) async {
    try {
      // Start a new transaction
      String orderId = '';
      await _firestore.runTransaction((transaction) async {
        // Create order document
        final orderRef = _firestore.collection('orders').doc();
        orderId = orderRef.id;

        transaction.set(orderRef, {
          'userId': userId,
          'eventId': eventId,
          'ticketTypeId': ticketTypeId,
          'quantity': quantity,
          'totalAmount': totalAmount,
          'currency': currency,
          'status': 'confirmed',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });

        // Update ticket quantity
        await _eventService.updateTicketQuantity(
          eventId,
          ticketTypeId,
          quantity,
        );

        // Create tickets
        await _ticketService.createTickets(
          userId: userId,
          eventId: eventId,
          ticketTypeId: ticketTypeId,
          orderId: orderId,
          quantity: quantity,
        );
      });

      return orderId;
    } catch (e) {
      throw Exception('Failed to create order: $e');
    }
  }

  // Get user's orders
  Future<List<Orders>> getUserOrders(String userId) async {
    try {
      final snapshot =
          await _firestore
              .collection('orders')
              .where('userId', isEqualTo: userId)
              .orderBy('createdAt', descending: true)
              .get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Orders(
          id: doc.id,
          userId: data['userId'],
          eventId: data['eventId'],
          ticketTypeId: data['ticketTypeId'],
          quantity: data['quantity'],
          totalAmount: data['totalAmount'],
          currency: data['currency'],
          status: data['status'],
          createdAt: (data['createdAt'] as Timestamp).toDate(),
          updatedAt: (data['updatedAt'] as Timestamp).toDate(),
        );
      }).toList();
    } catch (e) {
      throw Exception('Failed to get user orders: $e');
    }
  }

  // Get order details
  Future<Map<String, dynamic>> getOrderDetails(String orderId) async {
    try {
      final orderDoc = await _firestore.collection('orders').doc(orderId).get();

      if (!orderDoc.exists) {
        throw Exception('Order not found');
      }

      final orderData = orderDoc.data()!;

      // Get event details
      final eventDoc =
          await _firestore.collection('events').doc(orderData['eventId']).get();

      if (!eventDoc.exists) {
        throw Exception('Event not found');
      }

      // Get ticket type details
      final ticketTypeDoc =
          await _firestore
              .collection('events')
              .doc(orderData['eventId'])
              .collection('ticketTypes')
              .doc(orderData['ticketTypeId'])
              .get();

      if (!ticketTypeDoc.exists) {
        throw Exception('Ticket type not found');
      }

      // Get tickets for this order
      final tickets =
          await _firestore
              .collection('tickets')
              .where('orderId', isEqualTo: orderId)
              .get();

      return {
        'order': orderData,
        'event': eventDoc.data(),
        'ticketType': ticketTypeDoc.data(),
        'tickets': tickets.docs.map((doc) => doc.data()).toList(),
      };
    } catch (e) {
      throw Exception('Failed to get order details: $e');
    }
  }

  // Update order status
  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update order status: $e');
    }
  }

  // Request refund
  Future<void> requestRefund(String orderId) async {
    try {
      await _firestore.runTransaction((transaction) async {
        final orderDoc = await transaction.get(
          _firestore.collection('orders').doc(orderId),
        );

        if (!orderDoc.exists) {
          throw Exception('Order not found');
        }

        final orderData = orderDoc.data()!;
        if (orderData['status'] != 'confirmed') {
          throw Exception('Cannot refund order in current status');
        }

        transaction.update(orderDoc.reference, {
          'status': 'refund_requested',
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } catch (e) {
      throw Exception('Failed to request refund: $e');
    }
  }
}
