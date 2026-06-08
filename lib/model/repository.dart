import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:ticket_zone/model/event.dart';
import 'package:ticket_zone/model/notification.dart';
import 'package:ticket_zone/model/orders.dart' as my_order;
import 'package:ticket_zone/model/payment.dart';
import 'package:ticket_zone/model/review.dart';
import 'package:ticket_zone/model/ticket.dart';
import 'package:ticket_zone/model/ticket_type.dart';
import 'package:ticket_zone/model/user.dart';

class Repository extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Generic add for any model with toJson() and id getter
  Future<void> addModel<T>(
    String collection,
    T model,
    String id,
    Map<String, dynamic> Function(T) toJson,
  ) async {
    await _firestore.collection(collection).doc(id).set(toJson(model));
  }

  // Generic update
  Future<void> updateModel<T>(
    String collection,
    String id,
    Map<String, dynamic> data,
  ) async {
    await _firestore.collection(collection).doc(id).update(data);
  }

  // Generic delete
  Future<void> deleteModel(String collection, String id) async {
    await _firestore.collection(collection).doc(id).delete();
  }

  // === Users ===
  Future<void> addUser(AppUser user) =>
      addModel('users', user, user.id, (u) => u.toJson());
  Future<void> updateUser(String id, Map<String, dynamic> data) =>
      updateModel('users', id, data);
  Future<void> deleteUser(String id) => deleteModel('users', id);

  // === Tickets ===
  Future<void> addTicket(Ticket ticket) =>
      addModel('tickets', ticket, ticket.id, (t) => t.toJson());
  Future<void> updateTicket(String id, Map<String, dynamic> data) =>
      updateModel('tickets', id, data);
  Future<void> deleteTicket(String id) => deleteModel('tickets', id);

  // === Events ===
  Future<void> addEvent(Event event) =>
      addModel('events', event, event.id, (e) => e.toJson());
  Future<void> updateEvent(String id, Map<String, dynamic> data) =>
      updateModel('events', id, data);
  Future<void> deleteEvent(String id) => deleteModel('events', id);

  // === Ticket Types ===
  // Updated to use subcollection under each event
  Future<void> addTicketType(String eventId, TicketType ticketType) async {
    await _firestore
        .collection('events')
        .doc(eventId)
        .collection('ticketTypes')
        .doc(ticketType.id)
        .set(ticketType.toJson());
  }

  Future<void> updateTicketType(
    String eventId,
    String ticketTypeId,
    Map<String, dynamic> data,
  ) async {
    await _firestore
        .collection('events')
        .doc(eventId)
        .collection('ticketTypes')
        .doc(ticketTypeId)
        .update(data);
  }

  Future<void> deleteTicketType(String eventId, String ticketTypeId) async {
    await _firestore
        .collection('events')
        .doc(eventId)
        .collection('ticketTypes')
        .doc(ticketTypeId)
        .delete();
  }

  // === Reviews ===
  Future<void> addReview(Review review) =>
      addModel('reviews', review, review.id, (r) => r.toJson());
  Future<void> updateReview(String id, Map<String, dynamic> data) =>
      updateModel('reviews', id, data);
  Future<void> deleteReview(String id) => deleteModel('reviews', id);

  // === Notifications ===
  Future<void> addNotification(AppNotification notification) => addModel(
    'notifications',
    notification,
    notification.id,
    (n) => n.toJson(),
  );
  Future<void> updateNotification(String id, Map<String, dynamic> data) =>
      updateModel('notifications', id, data);
  Future<void> deleteNotification(String id) =>
      deleteModel('notifications', id);

  // === Orders ===
  Future<void> addOrder(my_order.Orders order) =>
      addModel('orders', order, order.id, (o) => o.toJson());
  Future<void> updateOrder(String id, Map<String, dynamic> data) =>
      updateModel('orders', id, data);
  Future<void> deleteOrder(String id) => deleteModel('orders', id);

  // === Payments ===
  Future<void> addPayment(Payment payment) =>
      addModel('payments', payment, payment.id, (p) => p.toJson());
  Future<void> updatePayment(String id, Map<String, dynamic> data) =>
      updateModel('payments', id, data);
  Future<void> deletePayment(String id) => deleteModel('payments', id);
}
